# hello-world-ninja

Minimal Node HTTP server deployed to Railway. First deployable artifact of the
project — it exists to prove the repo → build → deploy → public URL path.

**Production:** https://web-production-caff82.up.railway.app

| Route      | Response                          |
| ---------- | --------------------------------- |
| `GET /`    | landing page                      |
| `GET /health`  | `{"status":"ok"}`             |
| `GET /version` | `{"version":"<package.json>"}` |

## Local

```bash
npm start   # port 3000, honors $PORT
```

## Deploy

Railway builds this repo (Railpack) into the `web` service of project
`hello-world-ninja`, environment `production`.

```bash
git push origin main          # 1. land the change
./ops/railway.sh deploy       # 2. release it (deploys the checked-out sha)
./ops/railway.sh status       # 3. verify /version + /health
```

`deploy` sends the sha of your current `HEAD` to Railway. Pass one explicitly to
ship something else: `./ops/railway.sh deploy <sha>`.

> **Why two steps:** Railway's GitHub App is not installed on the `NinjaTechAI`
> org, so push-to-deploy triggers can't be created (`deploymentTriggerCreate`
> fails with *"no one in the project has access to it"*). Once an org admin
> installs it, add the trigger and step 2 goes away.

## Rollback

```bash
./ops/railway.sh list         # see recent deployments, newest first
./ops/railway.sh rollback     # promote the previous SUCCESS deployment
./ops/railway.sh status       # confirm /version went back
```

`rollback` re-promotes an already-built image, so it takes seconds and cannot
fail on a build error. To roll *forward* again, run `deploy`.

`rollback` targets the most recent deployment that is not the one currently
serving traffic. Superseded deployments report status `REMOVED` but stay
rollback-able, so the script keys off `canRollback` rather than `SUCCESS`.

**Tested:** exercised end-to-end on 2026-08-17 — `v1.1.0` live → `rollback` →
previous build served (`/version` returned the landing page, i.e. the endpoint
did not yet exist) → `deploy` → `v1.1.0` restored. Each switch took <15s.

## Ops

- Auth: the Pipedream `railway` connection (`pdx http railway ...`). No Railway
  token is stored in this repo.
- IDs used by `ops/railway.sh` are at the top of the script.
