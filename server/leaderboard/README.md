# Leaderboard service

A Cloudflare Pages function with a D1 database (free plan). The game calls it from
`scenes/online/leaderboard_client.gd`. It keeps a nickname, time, level, enemies beaten and date per
player, plus a random number so the same phone can improve its own entry. No IP addresses are stored.

| | |
|---|---|
| Rules test | `node --test test/` |
| Run locally | `npx wrangler d1 execute quick-game-scores --local --file schema.sql`, then `npx wrangler pages dev --port 8787` and `node test/api.mjs` |
| Put online | `npx wrangler pages deploy --branch main` |
| See the list | `npx wrangler d1 execute quick-game-scores --remote --command "SELECT name, time, level, kills, at FROM scores ORDER BY time DESC"` |
| Remove someone | `npx wrangler d1 execute quick-game-scores --remote --command "DELETE FROM scores WHERE name = 'NAME'"` |

A game that runs in the browser can always be cheated: the service refuses impossible runs, the rest
is removed by hand.
