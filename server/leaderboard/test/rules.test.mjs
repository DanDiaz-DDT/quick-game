import assert from "node:assert/strict";
import { test } from "node:test";
import { cleanName, cleanRun, isId, isRude } from "../src/rules.js";

test("names are tidied up", () => {
  assert.equal(cleanName("  gary   the 1st!! "), "GARY THE 1");
  assert.equal(cleanName("<b>"), "B");
  assert.equal(cleanName("???"), "");
  assert.equal(cleanName(12), "");
});

test("rude names are refused, silly ones are fine", () => {
  for (const name of ["FUCK YOU", "F U C K", "FUUUCK", "H1TLER", "PUTTANA"]) assert.ok(isRude(name), name);
  for (const name of ["LEO", "SEGHE MAN", "GRAPE", "CASSANDRA", "FILIPPO", "MATI", "SHUVRO", "KRATHING", "FART FART"]) assert.ok(!isRude(name), name);
});

test("impossible runs are refused", () => {
  assert.deepEqual(cleanRun({ time: 571.239, level: 41, kills: 12000 }), { time: 571.24, level: 41, kills: 12000 });
  assert.equal(cleanRun({ time: 999999, level: 5, kills: 5 }), null);
  assert.equal(cleanRun({ time: 60, level: 5, kills: 900000 }), null);
  assert.equal(cleanRun({ time: 60, level: 500, kills: 9 }), null);
  assert.equal(cleanRun({ time: "60", level: 5, kills: 9 }), null);
});

test("ids", () => {
  assert.ok(isId("0123456789abcdef0123456789abcdef"));
  assert.ok(!isId("x"));
});
