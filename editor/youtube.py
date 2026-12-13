"""YouTube comments on the church's own channel: fetch unanswered viewer comments, let Claude draft replies,
post only the replies a person approved.

Auth is OAuth for the channel owner (YouTube Data API v3, scope youtube.force-ssl):
- `youtube_client_secret.json` (Google Cloud → OAuth client ID → Desktop app) in the project folder,
  or the path in `YOUTUBE_CLIENT_SECRET`.
- The first call opens a browser for consent and stores the token in `youtube_token.json`.
Both files are gitignored. Paths are read from the environment on every call (never cached at import).

Quota (default 10,000 units/day): listing comments costs 1 unit per page, posting a reply 50 units.
"""
from __future__ import annotations

import html
import json
import os
import re
import time
from datetime import datetime, timedelta, timezone
from pathlib import Path

from . import ai, load_env

ROOT = Path(__file__).resolve().parent.parent
STATE_DIR = ROOT / "jobs" / "_comments"
STATE_FILE = STATE_DIR / "state.json"
SCOPES = ["https://www.googleapis.com/auth/youtube.force-ssl"]
MAX_REPLY_CHARS = 1000  # our own cap; YouTube allows more, but church replies should stay short


def secret_path() -> Path:
    p = os.environ.get("YOUTUBE_CLIENT_SECRET")
    return Path(p) if p else ROOT / "youtube_client_secret.json"


def token_path() -> Path:
    p = os.environ.get("YOUTUBE_TOKEN")
    return Path(p) if p else ROOT / "youtube_token.json"


def available() -> bool:
    load_env()
    return secret_path().exists() or token_path().exists()


def _service():
    """Authorised YouTube client. Refreshes the stored token, or runs the browser consent flow once."""
    try:
        from google.auth.transport.requests import Request
        from google.oauth2.credentials import Credentials
        from google_auth_oauthlib.flow import InstalledAppFlow
        from googleapiclient.discovery import build
    except ImportError as e:
        raise RuntimeError("유튜브 연동 패키지가 없습니다. `pip install -r requirements.txt` 를 실행해 주세요.") from e
    load_env()
    tok = token_path()
    creds = Credentials.from_authorized_user_file(str(tok), SCOPES) if tok.exists() else None
    if creds and creds.expired and creds.refresh_token:
        try:
            creds.refresh(Request())
        except Exception:
            creds = None  # revoked or expired refresh token: ask again
    if not creds or not creds.valid:
        sec = secret_path()
        if not sec.exists():
            raise RuntimeError(f"유튜브 OAuth 클라이언트 파일이 없습니다: {sec.name} (README 의 '유튜브 댓글 답글' 참고)")
        creds = InstalledAppFlow.from_client_secrets_file(str(sec), SCOPES).run_local_server(port=0, open_browser=True)
        tok.write_text(creds.to_json(), encoding="utf-8")
    return build("youtube", "v3", credentials=creds, cache_discovery=False)


# ---------- local state: which comments were already handled ----------

def load_state() -> dict:
    if STATE_FILE.exists():
        try:
            return json.loads(STATE_FILE.read_text(encoding="utf-8"))
        except Exception:
            pass
    return {"handled": {}, "guide": ""}


def save_state(state: dict) -> None:
    STATE_DIR.mkdir(parents=True, exist_ok=True)
    tmp = STATE_FILE.with_suffix(".tmp")
    tmp.write_text(json.dumps(state, ensure_ascii=False, indent=1), encoding="utf-8")
    tmp.replace(STATE_FILE)


def mark(comment_id: str, how: str) -> None:
    state = load_state()
    state["handled"][comment_id] = {"how": how, "at": time.strftime("%Y-%m-%d %H:%M")}
    save_state(state)


# ---------- fetching ----------

def _plain(snippet: dict) -> str:
    """textOriginal is only guaranteed for the comment's author; fall back to textDisplay (HTML)."""
    t = snippet.get("textOriginal")
    if not t:
        t = re.sub(r"<br\s*/?>", "\n", snippet.get("textDisplay", ""))
        t = html.unescape(re.sub(r"<[^>]+>", "", t))
    return t.strip()


def video_id_from(text: str) -> str:
    """Accept a bare id or any youtube.com / youtu.be URL."""
    text = (text or "").strip()
    m = re.search(r"(?:v=|youtu\.be/|shorts/|live/|embed/)([A-Za-z0-9_-]{11})", text)
    return m.group(1) if m else text


def my_channel_id(yt) -> str:
    items = yt.channels().list(part="id", mine=True).execute().get("items", [])
    if not items:
        raise RuntimeError("로그인한 구글 계정에 유튜브 채널이 없습니다. 교회 채널 계정으로 다시 로그인해 주세요 (youtube_token.json 삭제 후 재시도).")
    return items[0]["id"]


def _replied_by(yt, thread: dict, channel_id: str) -> bool:
    replies = thread.get("replies", {}).get("comments", [])
    if any(r["snippet"].get("authorChannelId", {}).get("value") == channel_id for r in replies):
        return True
    total = thread["snippet"].get("totalReplyCount", 0)
    if total <= len(replies):
        return False
    # commentThreads returns at most 5 replies: page through the rest.
    req = yt.comments().list(part="snippet", parentId=thread["id"], maxResults=100, textFormat="plainText")
    while req is not None:
        resp = req.execute()
        if any(c["snippet"].get("authorChannelId", {}).get("value") == channel_id for c in resp.get("items", [])):
            return True
        req = yt.comments().list_next(req, resp)
    return False


def fetch_unanswered(video: str = "", days: int = 14, limit: int = 50, log=print) -> list[dict]:
    """Top-level viewer comments (newest first) that the channel has not answered and we have not handled yet.
    `video` empty = every video on the channel."""
    yt = _service()
    me = my_channel_id(yt)
    handled = load_state()["handled"]
    since = datetime.now(timezone.utc) - timedelta(days=days)
    kw = dict(part="snippet,replies", maxResults=100, order="time", textFormat="plainText", moderationStatus="published")
    if video:
        kw["videoId"] = video_id_from(video)
    else:
        kw["allThreadsRelatedToChannelId"] = me
    out: list[dict] = []
    req = yt.commentThreads().list(**kw)
    done = False
    while req is not None and not done:
        resp = req.execute()
        for th in resp.get("items", []):
            top = th["snippet"]["topLevelComment"]
            s = top["snippet"]
            published = datetime.fromisoformat(s["publishedAt"].replace("Z", "+00:00"))
            if published < since:
                done = True  # ordered by time: everything after this is older
                break
            if (top["id"] in handled or not th["snippet"].get("canReply", True)
                    or s.get("authorChannelId", {}).get("value") == me or _replied_by(yt, th, me)):
                continue
            out.append({"id": top["id"], "video_id": th["snippet"]["videoId"], "author": s.get("authorDisplayName", ""),
                        "text": _plain(s), "published": s["publishedAt"][:16].replace("T", " "), "likes": s.get("likeCount", 0)})
            if len(out) >= limit:
                done = True
                break
        req = None if done else yt.commentThreads().list_next(req, resp)
    # video titles give Claude context
    ids = sorted({c["video_id"] for c in out})
    titles: dict[str, str] = {}
    for i in range(0, len(ids), 50):
        for v in yt.videos().list(part="snippet", id=",".join(ids[i:i + 50])).execute().get("items", []):
            titles[v["id"]] = v["snippet"]["title"]
    for c in out:
        c["video_title"] = titles.get(c["video_id"], "")
    log(f"답글이 없는 댓글 {len(out)}개 (최근 {days}일)")
    return out


# ---------- drafting / posting ----------

def draft(comments: list[dict], guide: str = "", log=print) -> list[dict]:
    """Adds action / reply / reason to every comment. Without Claude every comment is left for a person."""
    if not comments:
        return []
    if not ai.available():
        log("Claude 키가 없어 답글 초안을 만들지 않았습니다. 직접 작성해 주세요.")
        return [{**c, "action": "human", "reply": "", "reason": "Claude 키 없음"} for c in comments]
    by_id: dict[str, dict] = {}
    for i in range(0, len(comments), 30):
        chunk = comments[i:i + 30]
        try:
            for d in ai.draft_replies(chunk, guide):
                by_id[d["id"]] = d
        except Exception as e:
            log(f"답글 초안 실패 ({i + 1}~{i + len(chunk)}번째): {e}")
    out = []
    for c in comments:
        d = by_id.get(c["id"], {"action": "human", "reply": "", "reason": "초안 없음"})
        out.append({**c, "action": d["action"], "reply": d["reply"][:MAX_REPLY_CHARS].strip(), "reason": d["reason"]})
    return out


def post_reply(comment_id: str, text: str) -> str:
    text = (text or "").strip()
    if not text:
        raise ValueError("빈 답글은 올릴 수 없습니다.")
    yt = _service()
    resp = yt.comments().insert(part="snippet", body={"snippet": {"parentId": comment_id, "textOriginal": text}}).execute()
    mark(comment_id, "replied")
    return resp["id"]


def save_log(rows: list[dict]) -> Path:
    STATE_DIR.mkdir(parents=True, exist_ok=True)
    p = STATE_DIR / f"{time.strftime('%Y%m%d_%H%M%S')}.json"
    p.write_text(json.dumps(rows, ensure_ascii=False, indent=1), encoding="utf-8")
    return p
