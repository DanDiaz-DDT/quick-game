# Custom subdomain (Phase 8: run only when Daniel says "set the subdomain to X")

The game is live at `https://dandiaz-ddt.github.io/quick-game/`. This moves it to a subdomain
of Daniel's domain, e.g. `play.example.com`. DNS is on Cloudflare; hosting stays on GitHub
Pages (Godot's 30 MB `index.wasm` is over Cloudflare Pages' 25 MiB per-file limit).

Below, `X` is the full subdomain (`play.example.com`), `SUB` its first label (`play`) and
`ZONE` the domain (`example.com`). Repo: `DanDiaz-DDT/quick-game`.

**Before you start, tell Daniel:** browser saves (`user://`, IndexedDB) are per origin. Settings
and saves made on the old URL do not carry over to the new one, and a later rename resets
them again.

## Manual steps (one list, at the start)
Ask for both at once:
1. **Cloudflare API token:** dash.cloudflare.com → My Profile → API Tokens → Create Token →
   Custom token. Permissions: **Zone · DNS · Edit** and **Zone · Zone · Read**. Zone
   Resources: Include · Specific zone · `ZONE`. Create, copy it. Either paste it in the chat
   (Claude uses it only as an environment variable in the commands, never in a file), or set it
   as Windows user environment variable `CLOUDFLARE_API_TOKEN` and restart the app.
2. **GitHub domain verification** (no API for this): github.com → Settings → Pages →
   Verified domains → **Add a domain** → `ZONE` → Add. Leave the page open and send Claude the
   TXT record name and value GitHub shows. After Claude creates it: **Verify**.

(`wrangler login` is not a substitute: wrangler has no DNS-record commands and its login
is meant for Workers/Pages. Check again if that changes.)

## Steps (Claude)
```bash
# 1. The single source of truth, then the Pages setting (Actions deployments ignore CNAME files).
gh variable set CUSTOM_DOMAIN --body "X" --repo DanDiaz-DDT/quick-game
gh api -X PUT repos/DanDiaz-DDT/quick-game/pages -f cname="X"

# 2. Cloudflare DNS (token only from the environment).
ZONE_ID=$(curl -fsS -H "Authorization: Bearer $CLOUDFLARE_API_TOKEN" \
  "https://api.cloudflare.com/client/v4/zones?name=ZONE" | python -c "import json,sys; print(json.load(sys.stdin)['result'][0]['id'])")
# CNAME SUB -> dandiaz-ddt.github.io (no repo name), proxy OFF so GitHub can issue the certificate.
curl -fsS -X POST -H "Authorization: Bearer $CLOUDFLARE_API_TOKEN" -H "Content-Type: application/json" \
  "https://api.cloudflare.com/client/v4/zones/$ZONE_ID/dns_records" \
  --data '{"type":"CNAME","name":"SUB","content":"dandiaz-ddt.github.io","proxied":false,"ttl":1}'
# Verification TXT from manual step 2 (keep it forever, or the domain becomes claimable again).
curl -fsS -X POST -H "Authorization: Bearer $CLOUDFLARE_API_TOKEN" -H "Content-Type: application/json" \
  "https://api.cloudflare.com/client/v4/zones/$ZONE_ID/dns_records" \
  --data '{"type":"TXT","name":"_github-pages-challenge-DanDiaz-DDT","content":"<value from GitHub>","ttl":1}'

# 3. Redeploy so the build carries the variable, then wait for the certificate.
gh workflow run deploy.yml --ref main --repo DanDiaz-DDT/quick-game
gh api repos/DanDiaz-DDT/quick-game/pages --jq '{cname, https_certificate}'   # repeat until state is "approved"
gh api -X PUT repos/DanDiaz-DDT/quick-game/pages -F https_enforced=true
```

4. **Confirm:** `curl -sI https://X/` returns 200, `https://X/index.wasm` is
   `application/wasm`, and the game loads in the browser with a clean console. The old
   github.io URL now redirects to `https://X/`. Update the live link in `CLAUDE.md`.
5. **Tell Daniel** the token can be deleted now (dash.cloudflare.com → API Tokens) unless more
   DNS work is planned.

## Cloudflare proxy (optional, later)
Safe to turn the orange cloud on **only after** the certificate is approved and HTTPS is
enforced. Then set SSL/TLS mode to **Full** (not Flexible: redirect loop; not Full (strict):
GitHub can't renew its certificate behind the proxy, and strict would then fail). Gains:
Brotli compression and Cloudflare's cache (`.wasm` needs a Cache Rule to be cached). If
certificate renewal problems appear, turn the proxy off again.

## Rename or remove
- **Rename:** run this file again with the new name, then delete the old CNAME record in
  Cloudflare. Saves reset for players (new origin).
- **Back to github.io:** `gh variable delete CUSTOM_DOMAIN --repo DanDiaz-DDT/quick-game`,
  remove the Pages custom domain
  (`echo '{"cname":null}' | gh api -X PUT repos/DanDiaz-DDT/quick-game/pages --input -`),
  delete the CNAME record, redeploy.

Sources: [GitHub: managing a custom domain](https://docs.github.com/en/pages/configuring-a-custom-domain-for-your-github-pages-site/managing-a-custom-domain-for-your-github-pages-site),
[verifying a domain](https://docs.github.com/en/pages/configuring-a-custom-domain-for-your-github-pages-site/verifying-your-custom-domain-for-github-pages),
[Cloudflare: create DNS record](https://developers.cloudflare.com/api/resources/dns/subresources/records/methods/create/).
