-- One row per player: their best run.
CREATE TABLE IF NOT EXISTS scores (
  id TEXT PRIMARY KEY,      -- random number made by the game; never sent to anyone else
  name TEXT NOT NULL,
  time REAL NOT NULL,       -- seconds survived
  level INTEGER NOT NULL,
  kills INTEGER NOT NULL,
  at TEXT NOT NULL DEFAULT (datetime('now'))
);
CREATE INDEX IF NOT EXISTS scores_order ON scores (time DESC, kills DESC, at ASC);
