-- agent_learning — 작업 기록·피드백을 쌓아 스스로 개선하는 학습 시스템 (트윈루지용)
-- Supabase 대시보드 → SQL Editor → New query 에 통째로 붙여 넣고 Run.  프로젝트마다 한 번만 실행.
-- 흐름: runs/feedback/decisions/run_insights 가 생기면 → retrieval_documents 로 자동 등록
--       → embedding_jobs·processing_queue 에 작업 생성 → embed-worker(Edge Function)가 24시간 임베딩
--       → match_documents() 로 비슷한 과거 기록 검색 → policies(규칙) 개선 → evaluation 으로 검색 품질 측정

create extension if not exists vector with schema extensions;
create schema if not exists agent_learning;
revoke all on schema agent_learning from public, anon, authenticated;

-- 1) 실행 기록: Claude Code·Codex·텔레그램·수동 작업 1회
create table agent_learning.runs (
  id uuid primary key default gen_random_uuid(),
  source text not null default 'claude' check (source in ('claude','codex','telegram','manual','scheduler')),
  session_ref text,                      -- 세션 ID, 커밋 해시 등
  task_type text not null,               -- shorts_script, ad_plan, image_prompt, lecture, website ...
  goal text,
  input jsonb not null default '{}'::jsonb,
  output text,
  status text not null default 'started' check (status in ('started','done','failed')),
  score numeric check (score between 0 and 100),
  metrics jsonb not null default '{}'::jsonb,
  started_at timestamptz not null default now(),
  finished_at timestamptz
);
create index runs_task_started_idx on agent_learning.runs (task_type, started_at desc);

-- 2) 실행 중 일어난 일 (도구 호출, 오류, 배포 등)
create table agent_learning.events (
  id bigint generated always as identity primary key,
  run_id uuid references agent_learning.runs(id) on delete cascade,
  kind text not null,
  payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);
create index events_run_idx on agent_learning.events (run_id);
create index events_kind_created_idx on agent_learning.events (kind, created_at desc);

-- 3) 피드백 (사용자 평가, 시청자 반응, 플랫폼 지표)
create table agent_learning.feedback (
  id bigint generated always as identity primary key,
  run_id uuid references agent_learning.runs(id) on delete cascade,
  source text not null default 'user' check (source in ('user','audience','platform','self')),
  rating smallint check (rating between 1 and 5),
  comment text,
  tags text[] not null default '{}',
  created_at timestamptz not null default now()
);
create index feedback_run_idx on agent_learning.feedback (run_id);

-- 4) 결정 기록 (무엇을 왜 골랐는지, 결과는 어땠는지)
create table agent_learning.decisions (
  id bigint generated always as identity primary key,
  run_id uuid references agent_learning.runs(id) on delete cascade,
  decision text not null,
  rationale text,
  alternatives jsonb not null default '[]'::jsonb,
  outcome text,
  created_at timestamptz not null default now()
);
create index decisions_run_idx on agent_learning.decisions (run_id);

-- 5) 규칙(정책): 작업 유형별로 지켜야 할 방식. 근거가 쌓이면 confidence 가 오르고, 약하면 retired
create table agent_learning.policies (
  id bigint generated always as identity primary key,
  task_type text not null,
  rule text not null,
  version int not null default 1,
  status text not null default 'active' check (status in ('active','retired','proposed')),
  applied_count int not null default 0 check (applied_count >= 0),
  success_count int not null default 0 check (success_count >= 0),
  evidence jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index policies_task_status_idx on agent_learning.policies (task_type, status);

-- 6) 실행에서 뽑은 인사이트 (규칙으로 승격되면 promoted_policy_id 연결)
create table agent_learning.run_insights (
  id bigint generated always as identity primary key,
  run_id uuid references agent_learning.runs(id) on delete cascade,
  kind text not null default 'pattern' check (kind in ('success','failure','pattern')),
  insight text not null,
  confidence numeric not null default 0.5 check (confidence between 0 and 1),
  promoted_policy_id bigint references agent_learning.policies(id) on delete set null,
  created_at timestamptz not null default now()
);
create index run_insights_run_idx on agent_learning.run_insights (run_id);
create index run_insights_policy_idx on agent_learning.run_insights (promoted_policy_id);

-- 7) 검색 대상 문서 (실행 결과·피드백·인사이트·문서가 자동으로 모임)
create table agent_learning.retrieval_documents (
  id uuid primary key default gen_random_uuid(),
  source_kind text not null,             -- run, feedback, decision, insight, doc ...
  source_id text not null,
  title text,
  content text not null,
  content_hash text generated always as (md5(content)) stored,
  meta jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (source_kind, source_id)
);

-- 8) 임베딩 (OpenAI text-embedding-3-large, 1024차원)
create table agent_learning.document_embeddings (
  id uuid primary key default gen_random_uuid(),
  document_id uuid not null references agent_learning.retrieval_documents(id) on delete cascade,
  source_kind text not null,
  source_id text not null,
  chunk_index int not null default 0,
  model text not null default 'text-embedding-3-large',
  dimensions int not null default 1024,
  embedding extensions.vector(1024) not null,
  excerpt text not null,
  content_hash text not null,
  created_at timestamptz not null default now(),
  unique (document_id, chunk_index, model)
);
create index document_embeddings_hnsw on agent_learning.document_embeddings
  using hnsw (embedding extensions.vector_cosine_ops);
create index document_embeddings_source_idx on agent_learning.document_embeddings (source_kind, source_id);

-- 9) 임베딩 작업 상태
create table agent_learning.embedding_jobs (
  id bigint generated always as identity primary key,
  document_id uuid not null references agent_learning.retrieval_documents(id) on delete cascade,
  content_hash text not null,
  status text not null default 'queued' check (status in ('queued','running','done','failed')),
  attempts int not null default 0,
  last_error text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (document_id, content_hash)
);
create index embedding_jobs_status_idx on agent_learning.embedding_jobs (status, created_at);

-- 10) 범용 작업 큐 (워커가 잠그고 처리)
create table agent_learning.processing_queue (
  id bigint generated always as identity primary key,
  kind text not null,                    -- embed, insight, evaluate ...
  payload jsonb not null default '{}'::jsonb,
  status text not null default 'queued' check (status in ('queued','running','done','failed')),
  priority int not null default 0,
  run_after timestamptz not null default now(),
  attempts int not null default 0,
  locked_at timestamptz,
  locked_by text,
  last_error text,
  created_at timestamptz not null default now()
);
create index processing_queue_ready_idx on agent_learning.processing_queue (status, priority desc, run_after)
  where status = 'queued';

-- 11) 평가용 질문-정답 쌍 (검색 품질 측정)
create table agent_learning.evaluation_pairs (
  id bigint generated always as identity primary key,
  task_type text,
  query text not null,
  expected_source_kind text,
  expected_source_id text,
  expected_answer text,
  created_at timestamptz not null default now()
);

-- 12) 평가 실행 기록
create table agent_learning.evaluation_workflows (
  id bigint generated always as identity primary key,
  name text not null,
  config jsonb not null default '{}'::jsonb,
  last_run_at timestamptz,
  last_score numeric,
  results jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now()
);

-- 13) 워커 상태 (24시간 동작 확인용 heartbeat)
create table agent_learning.worker_state (
  worker text primary key,
  status text not null default 'idle',
  last_heartbeat timestamptz,
  last_cursor jsonb not null default '{}'::jsonb,
  processed_total bigint not null default 0,
  meta jsonb not null default '{}'::jsonb
);

-- RLS: 켜고 정책은 두지 않음 → API(anon/authenticated)로는 접근 불가, 서버·SQL Editor·Edge Function 만 사용
do $$ declare t text; begin
  for t in select tablename from pg_tables where schemaname = 'agent_learning' loop
    execute format('alter table agent_learning.%I enable row level security', t);
  end loop;
end $$;

-- ── 자동화 함수 ──────────────────────────────────────────────

-- 문서 등록(있으면 갱신) → 내용이 바뀌면 임베딩 작업 생성
create or replace function agent_learning.upsert_document(p_kind text, p_source_id text, p_title text, p_content text, p_meta jsonb default '{}'::jsonb)
returns uuid language plpgsql set search_path = '' as $$
declare v_id uuid;
begin
  if p_content is null or length(trim(p_content)) = 0 then return null; end if;
  insert into agent_learning.retrieval_documents (source_kind, source_id, title, content, meta)
  values (p_kind, p_source_id, p_title, p_content, coalesce(p_meta, '{}'::jsonb))
  on conflict (source_kind, source_id) do update
     set title = excluded.title, content = excluded.content, meta = excluded.meta, updated_at = now()
  returning id into v_id;
  insert into agent_learning.embedding_jobs (document_id, content_hash)
  values (v_id, md5(p_content)) on conflict (document_id, content_hash) do nothing;
  insert into agent_learning.processing_queue (kind, payload) values ('embed', jsonb_build_object('document_id', v_id));
  return v_id;
end $$;

-- 실행·피드백·결정·인사이트가 생기면 자동으로 검색 문서로 등록
create or replace function agent_learning.tg_to_document()
returns trigger language plpgsql set search_path = '' as $$
begin
  -- 테이블마다 칼럼이 달라서 tg_table_name 으로 먼저 나눈 뒤 칼럼을 읽는다
  if tg_table_name = 'runs' then
    if new.status = 'done' then
      perform agent_learning.upsert_document('run', new.id::text, new.task_type || ' · ' || coalesce(new.goal, ''),
        concat_ws(E'\n', '목표: ' || new.goal, '입력: ' || new.input::text, '결과: ' || new.output, '점수: ' || new.score, '지표: ' || new.metrics::text),
        jsonb_build_object('task_type', new.task_type, 'score', new.score, 'source', new.source));
    end if;
  elsif tg_table_name = 'feedback' then
    perform agent_learning.upsert_document('feedback', new.id::text, '피드백 ★' || coalesce(new.rating::text, '-'),
      concat_ws(E'\n', new.comment, '태그: ' || array_to_string(new.tags, ', ')),
      jsonb_build_object('run_id', new.run_id, 'rating', new.rating));
  elsif tg_table_name = 'decisions' then
    perform agent_learning.upsert_document('decision', new.id::text, '결정',
      concat_ws(E'\n', '결정: ' || new.decision, '이유: ' || new.rationale, '결과: ' || new.outcome),
      jsonb_build_object('run_id', new.run_id));
  elsif tg_table_name = 'run_insights' then
    perform agent_learning.upsert_document('insight', new.id::text, '인사이트(' || new.kind || ')', new.insight,
      jsonb_build_object('run_id', new.run_id, 'confidence', new.confidence));
  end if;
  return new;
end $$;

create trigger runs_to_document after insert or update of status, output, score on agent_learning.runs
  for each row execute function agent_learning.tg_to_document();
create trigger feedback_to_document after insert on agent_learning.feedback
  for each row execute function agent_learning.tg_to_document();
create trigger decisions_to_document after insert or update on agent_learning.decisions
  for each row execute function agent_learning.tg_to_document();
create trigger insights_to_document after insert or update on agent_learning.run_insights
  for each row execute function agent_learning.tg_to_document();

-- 워커가 처리할 임베딩 작업을 잠그고 가져오기 (동시 실행 안전)
create or replace function agent_learning.claim_embedding_jobs(p_limit int default 10, p_worker text default 'embed-worker')
returns table (job_id bigint, document_id uuid, source_kind text, source_id text, content text, content_hash text)
language plpgsql set search_path = '' as $$
begin
  insert into agent_learning.worker_state (worker, status, last_heartbeat) values (p_worker, 'running', now())
  on conflict (worker) do update set status = 'running', last_heartbeat = now();
  return query
  with picked as (
    select j.id from agent_learning.embedding_jobs j
     where j.status = 'queued' or (j.status = 'failed' and j.attempts < 3)
     order by j.created_at limit p_limit for update skip locked)
  update agent_learning.embedding_jobs j set status = 'running', attempts = j.attempts + 1, updated_at = now()
    from picked, agent_learning.retrieval_documents d
   where j.id = picked.id and d.id = j.document_id
  returning j.id, d.id, d.source_kind, d.source_id, d.content, j.content_hash;
end $$;

-- 비슷한 과거 기록 찾기 (코사인 유사도)
create or replace function agent_learning.match_documents(p_query extensions.vector(1024), p_count int default 5, p_kind text default null)
returns table (source_kind text, source_id text, excerpt text, similarity double precision)
language sql stable set search_path = '' as $$
  select e.source_kind, e.source_id, e.excerpt, 1 - (e.embedding operator(extensions.<=>) p_query) as similarity
    from agent_learning.document_embeddings e
   where p_kind is null or e.source_kind = p_kind
   order by e.embedding operator(extensions.<=>) p_query
   limit p_count;
$$;

-- 규칙 신뢰도 갱신과 약한 규칙 정리 (매일 실행)
create or replace function agent_learning.improve_policies(p_min_applied int default 5, p_min_conf numeric default 0.3)
returns jsonb language plpgsql set search_path = '' as $$
declare v_retired int;
begin
  with u as (
    update agent_learning.policies set status = 'retired', updated_at = now()
     where status = 'active' and applied_count >= p_min_applied
       and (success_count + 1)::numeric / (applied_count + 2) < p_min_conf
    returning 1)
  select count(*) into v_retired from u;
  insert into agent_learning.worker_state (worker, status, last_heartbeat, meta)
  values ('daily-improve', 'idle', now(), jsonb_build_object('retired', v_retired))
  on conflict (worker) do update set last_heartbeat = now(), meta = excluded.meta;
  return jsonb_build_object('ran_at', now(), 'retired_policies', v_retired,
    'queue', (select jsonb_object_agg(status, n) from (select status, count(*) n from agent_learning.embedding_jobs group by status) s));
end $$;

revoke all on all tables in schema agent_learning from public, anon, authenticated;
revoke all on all functions in schema agent_learning from public, anon, authenticated;

-- 시작 규칙 (트윈루지 작업 지침에서)
insert into agent_learning.policies (task_type, rule, evidence) values
 ('all', '모든 답변은 영상 제작·광고 기획에 바로 쓸 수 있는 산출물(대본 표, 컷 리스트, 프롬프트)로 낸다.', '[{"doc":"docs/작업지침.md"}]'),
 ('all', '칭찬보다 사실·시장성·실행 가능성으로 판단하고, 약점과 리스크를 먼저 말한다.', '[{"doc":"docs/작업지침.md"}]'),
 ('image_prompt', '이미지 안에 글자·로고를 넣지 않고, 글자는 편집 단계에서 합성한다.', '[{"doc":"docs/brand/TWINROOZI.md"}]'),
 ('image_prompt', '썸네일은 글자 없이 또는 영어 3단어 이하, 음식·대상 60~70% + 놀란 얼굴, 좌우 비교 분할.', '[{"doc":"docs/research/유튜브_썸네일_분석_2026-11.md"}]'),
 ('shorts_script', '동남아 시청자에게 한국 배경(서울·편의점·지하철)과 자매·쌍둥이 관계 구도가 클릭 이유가 된다.', '[{"doc":"docs/research/유튜브_썸네일_분석_2026-11.md"}]');

select table_name from information_schema.tables where table_schema = 'agent_learning' order by 1;
