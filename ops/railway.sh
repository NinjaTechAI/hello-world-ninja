#!/usr/bin/env bash
# Deploy / rollback helper for the Railway `web` service.
#
#   ./ops/railway.sh deploy     # build+release current main
#   ./ops/railway.sh rollback   # return prod to the previous successful deploy
#   ./ops/railway.sh list       # recent deployments (newest first)
#   ./ops/railway.sh status     # what prod is serving right now
#
# Auth goes through the Pipedream `railway` connection (`pdx http railway ...`),
# so no Railway token lives in this repo.
set -euo pipefail

PROJECT_ID=ea2be69d-2103-4183-ae2d-1cfb857d318c
SERVICE_ID=385a1022-81df-4cb0-b0ba-392734f74dd4
ENVIRONMENT_ID=ed6e8600-ec6f-4229-ae48-f07fcaf33905
PUBLIC_URL=https://web-production-caff82.up.railway.app

gql() {
  # Railway's proxy rate-limits bursts; retry a few times before giving up.
  local out
  for _ in 1 2 3 4 5 6; do
    out=$(pdx http railway POST https://backboard.railway.com/graphql/v2 --json "$1" 2>&1)
    if grep -q '"ok": true' <<<"$out"; then
      python3 -c "import sys,json;print(json.dumps(json.load(sys.stdin)['response']['body']))" <<<"$out"
      return 0
    fi
    sleep 10
  done
  echo "$out" >&2
  return 1
}

deployments() {
  gql "{\"query\":\"query{deployments(first:${1:-10},input:{projectId:\\\"$PROJECT_ID\\\",serviceId:\\\"$SERVICE_ID\\\",environmentId:\\\"$ENVIRONMENT_ID\\\"}){edges{node{id status createdAt canRollback}}}}\"}"
}

case "${1:-}" in
  deploy)
    gql "{\"query\":\"mutation{serviceInstanceRedeploy(serviceId:\\\"$SERVICE_ID\\\",environmentId:\\\"$ENVIRONMENT_ID\\\")}\"}"
    echo "deploy triggered — watch: $0 status"
    ;;
  rollback)
    # Newest deployment is what prod serves; roll back to the one before it.
    prev=$(deployments 10 | python3 -c "
import sys, json
nodes = [e['node'] for e in json.load(sys.stdin)['data']['deployments']['edges']]
ok = [n for n in nodes if n['status'] == 'SUCCESS']
if len(ok) < 2:
    sys.exit('no previous successful deployment to roll back to')
print(ok[1]['id'])
")
    echo "rolling back to $prev"
    gql "{\"query\":\"mutation{deploymentRollback(id:\\\"$prev\\\")}\"}"
    ;;
  list)
    deployments 10 | python3 -m json.tool
    ;;
  status)
    curl -fsS "$PUBLIC_URL/version"; echo
    curl -fsS "$PUBLIC_URL/health"; echo
    ;;
  *)
    sed -n '2,9p' "$0"
    exit 1
    ;;
esac
