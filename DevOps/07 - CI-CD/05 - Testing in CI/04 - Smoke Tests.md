# Smoke Tests

*CI/CD › Testing in CI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-smoke-tests

Advik was the only DevOps engineer at an online test prep company in Pune. In exam season about 1.2 lakh students used the platform every evening to take timed mock tests. Deployments ran through GitHub Actions to an Amazon EKS cluster, and the pipeline had a good reputation: unit tests, integration tests, an image scan, then a rolling update. If the pipeline was green, everyone assumed production was fine.

One Friday at 7:05 PM a release went out with a small refactor. The environment variable `REDIS_URL` had been renamed to `CACHE_URL` in the code, but nobody changed the Kubernetes Secret. The pods started, the `/health` endpoint returned 200 because it only checked that the process was alive, and `kubectl rollout status` said the rollout was complete. The pipeline turned green. Every login request, which stored a session in Redis, returned HTTP 500.

Nobody in the team noticed for 47 minutes. About 9,000 students could not start their evening mock test, support received over 600 tickets, and the first alert came from an angry post on social media. A 30 second check that tried to log in to the real site after the deploy would have caught it before most students even opened the app. That check has a name: a **smoke test**.

![Map of this topic. A black header node reads Smoke Tests and points to six parts in a dashed box. What a smoke test is, a 60 second sanity pass. A real smoke script, using curl, jq and exit codes. Where it runs, right after every deploy. Pipeline with rollback, GitHub Actions and EKS. What to check, version, health and login. And interview questions, what they really ask.](../images/ci-cd-smoke-tests/1796033744065-51761858.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Smoke Test Is

> 💡 **In one line**
> 
> A smoke test is a small, fast set of checks that runs against a freshly deployed environment to answer one question: is the most important path of this application working at all, or should we roll back right now?

The name comes from hardware. An engineer would power on a new circuit board and watch for smoke. No smoke did not mean the board was perfect. It only meant deeper testing was worth starting. Software smoke tests work the same way. They do not prove the release is correct. They prove it is not obviously broken.

You will also hear the term **build verification test**. A good smoke suite is short (5 to 15 checks), fast (under two minutes) and hits the *real* deployed system through the same URL, load balancer and TLS certificate that users hit.

> Unit and integration tests ask whether the code is right. A smoke test asks whether the deployment is alive.

---

## 2. Where Smoke Tests Run in a Pipeline

Most tests in this module run before code merges. Smoke tests are different: they run *after* a deploy, because the thing they test is the environment itself. Config, secrets, DNS, network policies, database migrations and the container image all come together only at that moment.

![Pipeline from top to bottom. Build and test runs unit tests, integration tests and builds the image. Deploy runs until rollout status is green. In yellow, smoke tests run against the real URL with a real login. If they pass, a black node says release done, users get the new version. If they fail, a grey node says automatic rollback with kubectl rollout undo.](../images/ci-cd-smoke-tests/1796033758658-646854489.png)

*The smoke test is the gate between a deploy that finished and a release that works.*

- **After deploy to staging:** the first place to catch broken config before production ever sees the release.
- **After deploy to production:** the check that matters most, because staging and production secrets and infrastructure always differ a little.
- **After infrastructure changes:** a new ingress controller, a certificate renewal or a database failover deserves the same quick check.

---

## 3. What to Check, and What to Leave Out

The art is picking the few checks that would catch a disaster. Ask: if this one thing broke, would users notice within five minutes? Advik's list for the test prep platform looked like this.

| Check | What it catches | How |
|---|---|---|
| Live version matches the commit | Old pods still serving, wrong image tag, cached CDN | GET /version returns the git SHA |
| Deep health endpoint | Missing or wrong DB, Redis or queue settings | GET /health/ready checks each dependency |
| Login with a smoke account | Broken secrets, auth service, session store | POST /api/auth/login, expect a token |
| One key read API | Bad migrations, empty data, wrong permissions | GET /api/tests?limit=1, expect one item |
| Home page over HTTPS | Expired certificate, broken ingress or DNS | curl the public URL, expect 200 |

Leave out anything slow, anything that needs lots of setup data and anything that changes real business data. Placing a real order or charging a card does not belong in a production smoke test. Use a dedicated **smoke account** that is marked as test data, so its logins do not pollute analytics.

> **Note**
> 
> A shallow health check that only returns 200 when the process is up is the reason Advik's broken release looked healthy. Kubernetes liveness probes should stay shallow, but your smoke test needs an endpoint that actually touches each dependency.

---

## 4. A Real Smoke Test Script

Advik wrote the smoke test as a plain bash script in `scripts/smoke-test.sh`. It needs only `curl` and `jq`, which are already on GitHub hosted Ubuntu runners, and it takes the base URL and the expected commit SHA as arguments.

```bash
#!/usr/bin/env bash
set -uo pipefail

BASE_URL="${1:?usage: smoke-test.sh BASE_URL EXPECTED_SHA}"
EXPECTED_SHA="${2:?usage: smoke-test.sh BASE_URL EXPECTED_SHA}"
: "${SMOKE_EMAIL:?set SMOKE_EMAIL}" "${SMOKE_PASSWORD:?set SMOKE_PASSWORD}"
CURL=(curl -fsS --max-time 5 --retry 3 --retry-delay 2 --retry-all-errors)
failures=0

pass() { echo "PASS  $1"; }
fail() { echo "FAIL  $1"; failures=$((failures + 1)); }

live_sha=""
for _ in $(seq 1 20); do
  live_sha=$(curl -fsS --max-time 5 "$BASE_URL/version" | jq -r '.commit')
  [ "$live_sha" = "$EXPECTED_SHA" ] && break
  sleep 6
done
if [ "$live_sha" = "$EXPECTED_SHA" ]; then
  pass "version is ${EXPECTED_SHA:0:7}"
else
  fail "version is ${live_sha:0:7}, expected ${EXPECTED_SHA:0:7}"
fi

if "${CURL[@]}" "$BASE_URL/health/ready" | jq -e '.db == "ok" and .redis == "ok"' >/dev/null; then
  pass "database and redis reachable"
else
  fail "database and redis reachable"
fi

payload=$(jq -n --arg e "$SMOKE_EMAIL" --arg p "$SMOKE_PASSWORD" '{email: $e, password: $p}')
token=$("${CURL[@]}" -X POST -H "Content-Type: application/json" -d "$payload" "$BASE_URL/api/auth/login" | jq -r '.token // empty')
if [ -n "$token" ]; then
  pass "login with smoke account"
else
  fail "login with smoke account"
fi

if "${CURL[@]}" -H "Authorization: Bearer $token" "$BASE_URL/api/tests?limit=1" | jq -e '.items | length == 1' >/dev/null; then
  pass "mock test list returns data"
else
  fail "mock test list returns data"
fi

echo "$failures check(s) failed"
[ "$failures" -eq 0 ]
```

*Each check prints PASS or FAIL, failures are counted, and the last line sets the exit code: 0 when everything passed, 1 otherwise.*

- **curl -fsS:** `-f` makes curl exit non zero on HTTP 400 and above, `-s` hides the progress bar and `-S` still prints errors.
- **--max-time 5:** no single request may hang the pipeline for more than 5 seconds.
- **--retry 3 --retry-all-errors:** retries any failure up to three times, two seconds apart, which absorbs a pod that is still warming up.
- **The version loop:** waits up to two minutes for the new commit to be live, so you never smoke test the old release by accident.
- **jq -e:** sets the exit code from the JSON check, so `.redis == "ok"` can decide PASS or FAIL.

Advik ran it locally against a small mock of the API, once healthy and once with Redis broken. These are the real outputs from that run on a Mac with curl 8.7.

```plaintext
$ ./scripts/smoke-test.sh http://127.0.0.1:18081 4f9c2ab81d3e5f6071a2b3c4d5e6f708192a3b4c
PASS  version is 4f9c2ab
PASS  database and redis reachable
PASS  login with smoke account
PASS  mock test list returns data
0 check(s) failed
$ echo $?
0
```

```plaintext
$ ./scripts/smoke-test.sh http://127.0.0.1:18082 4f9c2ab81d3e5f6071a2b3c4d5e6f708192a3b4c
PASS  version is 4f9c2ab
curl: (22) The requested URL returned error: 503
curl: (22) The requested URL returned error: 503
curl: (22) The requested URL returned error: 503
curl: (22) The requested URL returned error: 503
FAIL  database and redis reachable
curl: (22) The requested URL returned error: 500
curl: (22) The requested URL returned error: 500
curl: (22) The requested URL returned error: 500
curl: (22) The requested URL returned error: 500
FAIL  login with smoke account
curl: (22) The requested URL returned error: 401
curl: (22) The requested URL returned error: 401
curl: (22) The requested URL returned error: 401
curl: (22) The requested URL returned error: 401
FAIL  mock test list returns data
3 check(s) failed
$ echo $?
1
```

Each failed check shows four curl errors: the first try plus three retries. The whole broken run took about 18 seconds. The version check passed: the right code was live but could not reach Redis, exactly the Friday incident.

![Order of checks in the smoke script, in two rows. Top row, left to right: version, the live SHA matches the commit. Deep health, database and Redis. In yellow, login with the smoke account. Bottom row: key API, the mock test list has data. Then a black final node, exit code, 0 means pass and 1 means roll back.](../images/ci-cd-smoke-tests/1796033763342-646082050.png)

*Cheap checks first, the most valuable user path in the middle, and a single exit code that the pipeline acts on.*

---

## 5. Smoke Tests With Automatic Rollback in GitHub Actions

The script is only useful if the pipeline acts on it. Here is the production deploy workflow Advik ended up with. It deploys a new image to EKS, waits for the rollout, runs the smoke test and rolls back on any failure.

```yaml
name: deploy-production
on:
  push:
    branches: [main]

permissions:
  id-token: write
  contents: read

concurrency:
  group: deploy-production
  cancel-in-progress: false

jobs:
  deploy:
    runs-on: ubuntu-24.04
    environment: production
    timeout-minutes: 20
    steps:
      - uses: actions/checkout@v5
      - uses: aws-actions/configure-aws-credentials@v5
        with:
          role-to-assume: arn:aws:iam::111122223333:role/github-deploy
          aws-region: ap-south-1
      - run: aws eks update-kubeconfig --name prod-cluster --region ap-south-1
      - name: Deploy new image
        id: deploy
        run: |
          kubectl set image deployment/web web=111122223333.dkr.ecr.ap-south-1.amazonaws.com/web:${{ github.sha }}
          kubectl rollout status deployment/web --timeout=180s
      - name: Smoke tests
        env:
          SMOKE_EMAIL: ${{ secrets.SMOKE_EMAIL }}
          SMOKE_PASSWORD: ${{ secrets.SMOKE_PASSWORD }}
        run: ./scripts/smoke-test.sh https://app.example.in "${{ github.sha }}"
      - name: Roll back on failure
        if: failure() && steps.deploy.outcome != 'skipped'
        run: |
          kubectl rollout undo deployment/web
          kubectl rollout status deployment/web --timeout=180s
```

*.github/workflows/deploy.yml. The rollback step runs only when something failed after the deploy step actually started.*

- **permissions: id-token: write:** lets the job get short lived AWS credentials through OIDC instead of storing access keys.
- **concurrency:** stops two production deploys from running at the same time and fighting over the rollout.
- **kubectl rollout status --timeout=180s:** waits until every new pod is ready. This proves the pods started, not that the app works.
- **secrets.SMOKE_EMAIL and SMOKE_PASSWORD:** the smoke account lives in the production environment secrets, never in the repository.
- **if: failure() && steps.deploy.outcome != 'skipped':** rolls back when the rollout or the smoke test fails, but not when the job died before touching the cluster.

GitLab CI does the same with a `smoke` job after `deploy` and a rollback job marked `when: on_failure`.

---

## 6. Smoke Tests Compared With Similar Checks

| Check | When it runs | What it covers | Typical time |
|---|---|---|---|
| Liveness and readiness probes | Constantly, per pod | One container is up and can take traffic | Milliseconds |
| Smoke test | Right after each deploy | The few critical paths through the real URL | 10 to 90 seconds |
| Sanity test | After a small fix, often manual | The area that was just changed | Minutes |
| End to end suite | Before merge or nightly | Full user journeys in a browser | 10 to 40 minutes |
| Regression suite | Before a big release or nightly | Everything that broke before stays fixed | Minutes to hours |

Probes look at one pod from inside the cluster. A smoke test looks at the whole service from outside, through DNS, TLS, the load balancer, the ingress and every dependency. Both are needed, and neither replaces the other.

---

## 7. Advik's Friday, Replayed Properly

Three weeks later the same kind of mistake happened again: a new release expected a `PAYMENTS_WEBHOOK_KEY` secret that existed in staging but not in production. This time the pipeline handled it.

1. **Deploy:** at 6:40 PM `kubectl rollout status` reports all 6 pods ready.
2. **Version check:** `/version` returns the new SHA within 12 seconds.
3. **Deep health:** `/health/ready` returns 503 because the payments client failed to start.
4. **Rollback:** the failure step runs `kubectl rollout undo`, and the previous ReplicaSet is serving again 70 seconds after the deploy began.
5. **Alert:** the failed workflow posts to the team Slack channel with the smoke output attached.
6. **Fix forward:** Advik adds the missing secret, re runs the workflow, and the smoke test passes in 9 seconds.

> 💡 **What changed**
> 
> The bug was just as real as the Friday one. The difference was where it was found: by a script in 70 seconds instead of by students in 47 minutes. No ticket was raised, and nobody outside the team ever knew.

---

## 8. Common Myths

**✅ Pros**

- Reality: a green rollout only means pods started; a smoke test shows the app actually works.
- Reality: five well chosen checks catch most broken deploys in under a minute.
- Reality: a smoke account and read only checks make production smoke tests safe.
- Reality: smoke tests are a gate, so they must fail the pipeline and trigger rollback.

**❌ Cons**

- Myth: if Kubernetes says the rollout succeeded, the release is fine.
- Myth: a smoke test needs to cover every feature to be useful.
- Myth: you should never test against production.
- Myth: smoke test results are just information for someone to read later.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Checking only a shallow /health | Broken DB or Redis config still passes | Hit a deep health endpoint and a real login |
| Testing before the new version is live | Old pods answer and the check passes falsely | Wait until /version returns the new commit SHA |
| Letting the suite grow to 15 minutes | Slow gates get skipped or disabled | Keep it under two minutes and move the rest to E2E |
| Using a real customer account | Real data changes and passwords leak | Use a dedicated smoke account in secrets |
| Only printing results | Broken releases stay live | Fail the job and roll back automatically |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a smoke test? | A few fast checks after deploy on the critical path, deciding go or roll back |
| How is it different from a readiness probe? | Probe checks one pod internally; smoke test checks the whole service through the real URL |
| What would you put in a smoke suite? | Version check, deep health, login, one key API, HTTPS home page |
| How do you smoke test production safely? | Read only checks, a marked smoke account, secrets in the environment |
| What happens when it fails? | The pipeline fails, rolls back automatically and alerts the team |

#### A weak answer and a strong one

> A smoke test is a quick test we run to check that the application is working after deployment.

> A smoke test is a short gate after every deploy. My script first waits until /version returns the new commit SHA, then checks a deep health endpoint, logs in with a dedicated smoke account and calls one key API, all through the public URL. It finishes in under 30 seconds and exits non zero on any failure, which triggers kubectl rollout undo in the pipeline. It once caught a missing production secret that staging did not have, and the rollback happened in about a minute.

---

## 11. Try This Today

You need a free GitHub account and any small web app with a public URL, for example a free tier Render or Vercel deploy. It takes about 30 minutes.

- **Add endpoints:** a `/version` route that returns the commit SHA and a `/health/ready` route that checks your database.
- **Write the script:** copy `smoke-test.sh` from section 4, change the paths to your app and run `shellcheck` on it.
- **Run it twice:** once against your live app and once against a wrong URL, and compare the exit codes with `echo $?`.
- **Wire it in:** add a smoke step after your deploy step in GitHub Actions and watch it in the job log.
- **Break it on purpose:** change an environment variable so the database is unreachable, deploy, and confirm the job fails.

---

## 12. Key Takeaways

- A smoke test is a short, fast check after each deploy that decides whether to keep the release or roll back.
- It tests the real environment through the real URL, which catches config, secret and network problems earlier tests cannot see.
- Check the live version first, then deep health, login and one key API, and keep the whole run under two minutes.
- Wire the exit code into the pipeline so a failure rolls back automatically and alerts the team.
- Probes, smoke tests and full end to end suites each answer a different question, so use all three.
- Next up is **Regression Tests**, which make sure a bug you fixed once never quietly comes back.
