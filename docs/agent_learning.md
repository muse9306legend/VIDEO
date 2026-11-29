# agent_learning — 24시간 자동 학습 시스템 설치 안내 (트윈루지 Supabase)

> **설치 완료 (2026-11-29)**: twinroozi_hompage(`hfxxsviprhhlyfzxnejy`)에 테이블 13개, 첫 학습 자료 39건(`db/agent_learning_seed_docs.sql`), 워커는 **`clever-task`** 라는 이름으로 배포(코드는 `supabase/functions/embed-worker/index.ts`), pg_cron `agent-learning-embed`(1분)·`agent-learning-daily`(매일 03:17 KST) 동작 중. 호출 키는 legacy service_role(Vault `embed_worker_key`) — 2027년 초 legacy 키 종료 전에 새 키 방식으로 바꿔야 함.

과제 화면(`agent_learning` 스키마, 테이블 13개)과 같은 구성을 트윈루지 프로젝트에 만든다.
PC가 꺼져 있어도 Supabase 클라우드에서 계속 돈다.

## 구성
| 테이블 | 역할 |
|---|---|
| `runs` | 작업 1회 기록 (Claude·Codex·텔레그램·수동) |
| `events` | 작업 중 일어난 일 |
| `feedback` | 평가·시청자 반응 |
| `decisions` | 무엇을 왜 골랐는지 |
| `policies` | 작업 유형별 규칙 (근거가 약하면 자동 은퇴) |
| `run_insights` | 작업에서 뽑은 인사이트 |
| `retrieval_documents` | 검색 대상 문서 (위 기록이 자동으로 모임) |
| `document_embeddings` | 임베딩 (text-embedding-3-large, 1024차원) |
| `embedding_jobs` | 임베딩 작업 상태 |
| `processing_queue` | 범용 작업 큐 |
| `evaluation_pairs` | 검색 품질 평가용 질문-정답 |
| `evaluation_workflows` | 평가 실행 기록 |
| `worker_state` | 워커 동작 확인(heartbeat) |

자동 흐름: `runs`(완료)·`feedback`·`decisions`·`run_insights`가 생기면 트리거가 `retrieval_documents`에 등록하고 `embedding_jobs`·`processing_queue`에 작업을 만든다 → `embed-worker`가 1분마다 임베딩 → `match_documents()`로 비슷한 과거 기록 검색.

## 설치 순서
1. **SQL Editor** → New query → `db/agent_learning_schema.sql` 전체 붙여 넣고 Run (한 번만). 마지막에 테이블 13개 이름이 나오면 성공.
2. **OpenAI 키 등록**: Edge Functions → **Secrets** → `OPENAI_API_KEY` 추가 (채팅·코드에 쓰지 않는다).
3. **워커 배포**: Edge Functions → **Deploy a new function** → 이름 `embed-worker` → `supabase/functions/embed-worker/index.ts` 내용 붙여 넣기 → Deploy.
4. **1분마다 자동 실행**: Database → Extensions에서 `pg_cron`, `pg_net` 켜기 → SQL Editor에서 아래 실행 (`<프로젝트ref>`와 Vault에 넣을 키는 대시보드 Settings → API에서 확인):
   ```sql
   -- 키는 Vault에 저장 (Settings → Vault 화면에서 넣어도 된다)
   select vault.create_secret('<service_role 키>', 'embed_worker_key');
   select cron.schedule('agent-learning-embed', '* * * * *', $$
     select net.http_post(
       url := 'https://<프로젝트ref>.supabase.co/functions/v1/<함수 이름: 트윈루지는 clever-task>',
       headers := jsonb_build_object('Authorization', 'Bearer ' ||
         (select decrypted_secret from vault.decrypted_secrets where name = 'embed_worker_key')),
       body := '{}'::jsonb);
   $$);
   select cron.schedule('agent-learning-daily', '17 18 * * *', 'select agent_learning.improve_policies()');
   ```
5. **확인**: Table Editor에서 schema `agent_learning` 선택 → 테이블 13개. 작업 기록을 하나 넣고 1~2분 뒤 `document_embeddings`에 행이 생기면 24시간 학습이 동작하는 것.
   ```sql
   insert into agent_learning.runs (source, task_type, goal, output, status, score)
   values ('manual', 'shorts_script', '설치 확인', '첫 기록', 'done', 80);
   select * from agent_learning.worker_state;
   select source_kind, excerpt, dimensions from agent_learning.document_embeddings;
   ```

## 기록하는 법 (Claude Code·Codex 공통)
```sql
insert into agent_learning.runs (source, session_ref, task_type, goal, output, status, score, metrics)
values ('codex', '<커밋 해시>', 'image_prompt', '야구 시안 수정', '…결과 요약…', 'done', 85, '{"retention_3s":61}');
insert into agent_learning.feedback (run_id, rating, comment, tags) values ('<run id>', 5, '글자 없는 유니폼이 훨씬 깔끔', '{thumbnail}');
insert into agent_learning.run_insights (run_id, kind, insight, confidence) values ('<run id>', 'success', '…', 0.7);
```

## 비용
- 임베딩: text-embedding-3-large 사용량만큼 OpenAI 요금 (작업 기록 수준의 짧은 글은 매우 적음)
- Supabase: 무료 플랜에서도 동작하지만, 무료 프로젝트는 일정 기간 활동이 없으면 일시정지된다(이번 twinroozi_hompage처럼). 24시간 운영이 중요하면 유료 플랜 고려.
