// Tries the whole service. Local: node test/api.mjs http://127.0.0.1:8787 (never against the real one).
import assert from "node:assert/strict";
import { randomBytes } from "node:crypto";

const base = process.argv[2] ?? "http://127.0.0.1:8787";
assert.ok(base.includes("127.0.0.1"), "this test writes fake players, so it only runs locally");
const post = async (path, body) => {
  const response = await fetch(base + path, { method: "POST", body: typeof body === "string" ? body : JSON.stringify(body) });
  return { status: response.status, cors: response.headers.get("access-control-allow-origin"), data: await response.json() };
};
const id = () => randomBytes(16).toString("hex");
const [leo, gary, mati] = [id(), id(), id()];

let r = await post("/scores", { id: leo, name: "leo", time: 100, level: 5, kills: 50 });
assert.equal(r.status, 200);
assert.equal(r.cors, "*");
await post("/scores", { id: gary, name: "GARY", time: 100, level: 5, kills: 60 });
r = await post("/scores", { id: mati, name: "MATI", time: 300, level: 9, kills: 500 });
assert.deepEqual(r.data.rows.map((row) => [row.rank, row.name, row.me]), [[1, "MATI", true], [2, "GARY", false], [3, "LEO", false]]);
assert.ok(!JSON.stringify(r.data).includes(leo), "ids stay secret");

// A worse run only changes the name; a better one counts.
r = await post("/scores", { id: mati, name: "BOSS MATI", time: 20, level: 2, kills: 3 });
assert.deepEqual([r.data.rows[0].name, r.data.rows[0].time], ["BOSS MATI", 300]);
r = await post("/scores", { id: leo, name: "LEO", time: 400, level: 20, kills: 900 });
assert.deepEqual([r.data.rows[0].name, r.data.rows[0].kills, r.data.total], ["LEO", 900, 3]);

// Someone who never played sees the list too.
r = await post("/board", { id: id() });
assert.equal(r.data.rows.some((row) => row.me), false);

assert.equal((await post("/scores", { id: leo, name: "FUCK", time: 9, level: 1, kills: 1 })).data.error, "bad_name");
assert.equal((await post("/scores", { id: leo, name: "LEO", time: 1e9, level: 1, kills: 1 })).data.error, "bad_run");
assert.equal((await post("/scores", "nonsense")).status, 400);
assert.equal((await fetch(base + "/scores")).status, 404);
assert.equal((await fetch(base + "/scores", { method: "OPTIONS" })).status, 204);
console.log("service test passed");
