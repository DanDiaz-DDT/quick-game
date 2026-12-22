// POST /board  {id}                            -> the list
// POST /scores {id, name, time, level, kills}  -> saves the run if it is this player's best, then the list
// Everything is a POST so a player's id never ends up in an address or a log.
import { cleanName, cleanRun, isId, isRude } from "./rules.js";

const TOP = 50;
const MAX_BODY = 1000;
const HEADERS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Accept",
  "Access-Control-Max-Age": "86400",
  "Cache-Control": "no-store",
};

const BETTER = "(excluded.time, excluded.kills) > (scores.time, scores.kills)";
const SAVE = `INSERT INTO scores (id, name, time, level, kills) VALUES (?1, ?2, ?3, ?4, ?5)
  ON CONFLICT (id) DO UPDATE SET name = excluded.name,
    time = CASE WHEN ${BETTER} THEN excluded.time ELSE scores.time END,
    level = CASE WHEN ${BETTER} THEN excluded.level ELSE scores.level END,
    kills = CASE WHEN ${BETTER} THEN excluded.kills ELSE scores.kills END,
    at = CASE WHEN ${BETTER} THEN excluded.at ELSE scores.at END`;
// The top of the list, plus the player and whoever is right above them.
const LIST = `WITH ranked AS (
    SELECT *, ROW_NUMBER() OVER (ORDER BY time DESC, kills DESC, at ASC) AS rank, COUNT(*) OVER () AS total FROM scores)
  SELECT rank, name, time, level, kills, total, id = ?1 AS me FROM ranked
  WHERE rank <= ${TOP} OR rank BETWEEN (SELECT rank FROM ranked WHERE id = ?1) - 1 AND (SELECT rank FROM ranked WHERE id = ?1)
  ORDER BY rank`;

export default {
  async fetch(request, env) {
    if (request.method === "OPTIONS") return new Response(null, { status: 204, headers: HEADERS });
    const path = new URL(request.url).pathname;
    if (request.method !== "POST" || !["/board", "/scores"].includes(path)) return answer({ error: "not_found" }, 404);

    const text = await request.text();
    if (text.length > MAX_BODY) return answer({ error: "bad_request" }, 400);
    let body;
    try {
      body = JSON.parse(text);
    } catch {
      return answer({ error: "bad_request" }, 400);
    }
    if (!isId(body?.id)) return answer({ error: "bad_request" }, 400);

    if (path === "/scores") {
      const name = cleanName(body.name);
      if (name === "" || isRude(name)) return answer({ error: "bad_name" }, 422);
      const run = cleanRun(body);
      if (run === null) return answer({ error: "bad_run" }, 422);
      await env.DB.prepare(SAVE).bind(body.id, name, run.time, run.level, run.kills).run();
    }
    const { results } = await env.DB.prepare(LIST).bind(body.id).all();
    const rows = results.map(({ total, me, ...row }) => ({ ...row, me: me === 1 }));
    return answer({ total: results[0]?.total ?? 0, rows });
  },
};

function answer(data, status = 200) {
  return Response.json(data, { status, headers: HEADERS });
}
