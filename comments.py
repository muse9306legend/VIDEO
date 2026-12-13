"""YouTube comment replies from the command line. Every reply is shown and confirmed before it is posted.

    .venv\\Scripts\\python comments.py                       # all videos, last 14 days
    .venv\\Scripts\\python comments.py --video https://youtu.be/XXXXXXXXXXX --days 30
"""
import argparse

from editor import youtube

p = argparse.ArgumentParser(description="유튜브 시청자 댓글 답글 (확인 후 게시)")
p.add_argument("--video", default="", help="영상 주소 또는 ID (비우면 채널 전체)")
p.add_argument("--days", type=int, default=14)
p.add_argument("--limit", type=int, default=50)
p.add_argument("--guide", default=None, help="채널 안내 (교회 이름, 서명, 말투). 비우면 저장된 값 사용")
a = p.parse_args()

state = youtube.load_state()
guide = a.guide if a.guide is not None else state.get("guide", "")
if a.guide is not None:
    state["guide"] = a.guide
    youtube.save_state(state)

rows = youtube.draft(youtube.fetch_unanswered(a.video, a.days, a.limit), guide)
youtube.save_log(rows)
posted = 0
for i, r in enumerate(rows, 1):
    print(f"\n[{i}/{len(rows)}] {r['video_title']}\n  {r['author']} ({r['published']}): {r['text']}")
    print(f"  판단: {r['action']} · {r['reason']}")
    if r["reply"]:
        print(f"  초안: {r['reply']}")
    ans = input("  y=게시 / e=고쳐서 게시 / s=숨기기 / Enter=나중에 > ").strip().lower()
    if ans == "e":
        r["reply"] = input("  답글: ").strip()
        ans = "y"
    if ans == "y" and r["reply"]:
        youtube.post_reply(r["id"], r["reply"])
        posted += 1
        print("  → 게시함")
    elif ans == "s":
        youtube.mark(r["id"], "skipped")
print(f"\n답글 {posted}개를 올렸습니다.")
