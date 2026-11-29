// agent_learning 임베딩 워커 (Supabase Edge Function).
// 1분마다 pg_cron 이 호출 → 대기 중인 문서를 잘라(청크) OpenAI 임베딩을 만들어 document_embeddings 에 저장.
// 필요한 비밀값(Edge Functions → Secrets): OPENAI_API_KEY.  SUPABASE_DB_URL 은 Supabase 가 자동으로 넣어 준다.
import postgres from "npm:postgres@3.4.5";

const MODEL = "text-embedding-3-large";
const DIMENSIONS = 1024;
const CHUNK = 1500;   // 글자 수
const OVERLAP = 200;
const BATCH = 10;     // 한 번 호출에 처리할 문서 수

function chunks(text: string): string[] {
  const out: string[] = [];
  for (let i = 0; i < text.length; i += CHUNK - OVERLAP) {
    out.push(text.slice(i, i + CHUNK));
    if (i + CHUNK >= text.length) break;
  }
  return out.length ? out : [text];
}

async function embed(inputs: string[]): Promise<number[][]> {
  const res = await fetch("https://api.openai.com/v1/embeddings", {
    method: "POST",
    headers: { "Authorization": `Bearer ${Deno.env.get("OPENAI_API_KEY")}`, "Content-Type": "application/json" },
    body: JSON.stringify({ model: MODEL, dimensions: DIMENSIONS, input: inputs }),
  });
  if (!res.ok) throw new Error(`OpenAI ${res.status}: ${(await res.text()).slice(0, 300)}`);
  const data = await res.json();
  return data.data.map((d: { embedding: number[] }) => d.embedding);
}

Deno.serve(async () => {
  const sql = postgres(Deno.env.get("SUPABASE_DB_URL")!, { prepare: false, max: 1 });
  let done = 0, failed = 0;
  try {
    const jobs = await sql`select * from agent_learning.claim_embedding_jobs(${BATCH}, 'embed-worker')`;
    for (const job of jobs) {
      try {
        const parts = chunks(job.content);
        const vectors = await embed(parts);
        await sql.begin(async (tx) => {
          await tx`delete from agent_learning.document_embeddings where document_id = ${job.document_id} and model = ${MODEL}`;
          for (let i = 0; i < parts.length; i++) {
            await tx`insert into agent_learning.document_embeddings
                       (document_id, source_kind, source_id, chunk_index, model, dimensions, embedding, excerpt, content_hash)
                     values (${job.document_id}, ${job.source_kind}, ${job.source_id}, ${i}, ${MODEL}, ${DIMENSIONS},
                             ${JSON.stringify(vectors[i])}::extensions.vector, ${parts[i].slice(0, 300)}, ${job.content_hash})`;
          }
          await tx`update agent_learning.embedding_jobs set status = 'done', last_error = null, updated_at = now() where id = ${job.job_id}`;
          await tx`update agent_learning.processing_queue set status = 'done'
                    where kind = 'embed' and status = 'queued' and payload->>'document_id' = ${job.document_id}`;
        });
        done++;
      } catch (e) {
        failed++;
        await sql`update agent_learning.embedding_jobs set status = 'failed', last_error = ${String(e).slice(0, 500)}, updated_at = now()
                  where id = ${job.job_id}`;
      }
    }
    await sql`update agent_learning.worker_state
                 set status = 'idle', last_heartbeat = now(), processed_total = processed_total + ${done}::int,
                     meta = jsonb_build_object('last_done', ${done}::int, 'last_failed', ${failed}::int)
               where worker = 'embed-worker'`;
    return Response.json({ ok: true, done, failed });
  } catch (e) {
    return Response.json({ ok: false, error: String(e) }, { status: 500 });
  } finally {
    await sql.end();
  }
});
