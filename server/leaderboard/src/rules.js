// What the leaderboard accepts. A browser game can always be cheated, so this only stops
// nonsense and rude names; wrong entries are deleted by hand (see README.md).

export const NAME_LENGTH = 10;
const MAX_TIME = 6 * 3600;
const MAX_KILLS_PER_SECOND = 80;
const SPARE_KILLS = 200;

// Only clearly insulting words; silly ones are welcome.
const BLOCKED = ["nigg", "faggot", "fagot", "hitler", "nazi", "cunt", "rape", "rapist", "kike", "whore", "slut", "puttana",
  "troia", "frocio", "negro", "stupro", "fuck", "fick", "hure", "nutte", "putain", "salope", "fitta", "retard"];
// Names that contain a blocked word by accident.
const INNOCENT = ["grape", "drape", "trape"];
const LOOKALIKES = { 0: "o", 1: "i", 3: "e", 4: "a", 5: "s", 7: "t" };

export function isId(id) {
  return typeof id === "string" && /^[0-9a-f]{32}$/.test(id);
}

/** Upper case, single spaces. Empty when nothing usable is left. */
export function cleanName(name) {
  if (typeof name !== "string") return "";
  return name.toUpperCase().replace(/[^A-Z0-9 ]/g, "").replace(/ +/g, " ").trim().slice(0, NAME_LENGTH).trim();
}

export function isRude(name) {
  const lower = name.toLowerCase();
  if (INNOCENT.some((word) => lower.includes(word))) return false;
  const plain = lower.replace(/[013457]/g, (c) => LOOKALIKES[c]).replace(/ /g, "");
  // "FUUUCK": repeated letters count once. Words that have a double letter themselves are only looked for as they are.
  const squeezed = plain.replace(/(.)\1+/g, "$1");
  return BLOCKED.some((word) => plain.includes(word) || (!/(.)\1/.test(word) && squeezed.includes(word)));
}

/** The run as it is stored, or null when it can't be real. */
export function cleanRun({ time, level, kills }) {
  if (![time, level, kills].every(Number.isFinite)) return null;
  const run = { time: Math.round(time * 100) / 100, level: Math.round(level), kills: Math.round(kills) };
  if (run.time < 1 || run.time > MAX_TIME) return null;
  if (run.level < 1 || run.level > run.time + 1) return null;
  if (run.kills < 0 || run.kills > run.time * MAX_KILLS_PER_SECOND + SPARE_KILLS) return null;
  return run;
}
