# DAST (Concept)

*CI/CD › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-dast-concept

Saanvi was the DevOps engineer at an edtech startup in Hyderabad. The platform, a Django backend with a React frontend, served about 2.4 lakh school students. The pipeline was something the team was proud of: unit tests, Bandit for SAST, pip-audit for dependencies, all green on every merge. Then a state school board asked for a security audit before signing a ₹40 lakh contract.

The auditors spent one afternoon on the live site and found five problems. Error pages showed full Django stack traces with settings and file paths, because a Helm values file copied from staging had set `DJANGO_DEBUG=1` in production. The session cookie had no `Secure` flag. There was no HSTS header. None of this lived in the Python source the scanners read. It lived in how the app was deployed and how it behaved over HTTP. The contract slipped by three weeks, and Saanvi wanted a check that looked at the app the way the auditors had: from the outside, while it was running.

![Map of this topic. A black header node called DAST (Concept) points to six parts. What it is, testing the running app. The pipeline stage, after deploy, not before. How it works, crawl, passive and active scans. Safe targets, staging versus production. ZAP in practice, baseline and full scans. Interview questions, what they really ask.](../images/ci-cd-dast-concept/1796025453015-788267701.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What DAST Is

> 💡 **In one line**
> 
> Dynamic Application Security Testing, or DAST, tests a running application from the outside by sending HTTP requests, including deliberately malicious ones, and reading the responses to find vulnerabilities such as injection, cross site scripting, insecure cookies, missing security headers and information leaks.

DAST is **black box** testing. The scanner never sees your source code. It sees exactly what an attacker on the internet sees: URLs, forms, cookies, headers and responses. That is its strength and its limit.

Because it tests the deployed result, DAST catches problems that come from configuration, infrastructure and the way components fit together. A missing header added by nobody, a debug flag set by an environment variable, a reverse proxy that strips the `Secure` flag. SAST reads code; DAST watches behaviour.

---

## 2. How a DAST Scan Works

![How a DAST scan works, in two rows. First row: crawl, where the spider maps pages. Then the passive scan, which reads responses. Then the active scan, which sends payloads, highlighted yellow. Second row: evidence, the URL and parameter. Then the rule action, WARN or FAIL, highlighted yellow. Then the result, an exit code and a report, shown in black.](../images/ci-cd-dast-concept/1796025453697-712111460.png)

*Find the pages, watch the responses, then attack the inputs.*

- **Crawl:** a spider follows links and submits forms to build a map of URLs and parameters. Single page apps need an AJAX spider that drives a headless browser.
- **Passive scan:** inspects every response the crawl produced without sending anything new. It finds missing headers, weak cookie flags and error pages that leak details. It is fast and safe.
- **Active scan:** replays requests with payloads for SQL injection, XSS, path traversal, command injection and more, then studies the responses. It can create junk records or trigger emails, so it belongs on staging.

Each alert carries a rule ID, a risk level, the URL and parameter, and the evidence in the response. Your rules file then decides which alerts only warn and which ones fail the pipeline.

---

## 3. DAST Next to the Other Security Tests

| Test | What it looks at | When it runs | Finds well | Misses |
|---|---|---|---|---|
| SAST | Your source code, not running | Every pull request | Injection patterns, unsafe APIs in code | Config, headers, runtime behaviour |
| SCA | Third party packages | Every PR and on a schedule | Known CVEs in libraries | Bugs in your own code |
| DAST | The running app over HTTP | After deploy to staging | Headers, cookies, injection, error leaks | Code paths the crawler never reaches |
| IAST | The running app from inside, via an agent | During tests on staging | Exact line behind a runtime finding | Needs an agent for your language |

No single test covers everything. Saanvi's code was fine and the packages were up to date, yet the deployed app still leaked a stack trace. Only a test against the running system could have seen that.

---

## 4. ZAP in Practice: The Baseline Scan

ZAP, the free and open source scanner originally started under OWASP and now maintained as ZAP by Checkmarx, is the most common DAST tool in pipelines. Its Docker image ships ready made scripts. The **baseline** script spiders for one minute by default and runs only passive rules.

```bash
mkdir -p zap && chmod 777 zap
docker run --rm -v "$PWD/zap:/zap/wrk:rw" \
  ghcr.io/zaproxy/zaproxy:stable zap-baseline.py \
  -t https://staging.example.com -r baseline.html
```

*-t is the target. -r writes an HTML report into the mounted /zap/wrk folder, which must be writable by the zap user inside the container.*

Against Saanvi's staging site with the bad values file, the trimmed output looked like this. Your URLs, rules and counts will differ.

```plaintext
Total of 41 URLs
PASS: Vulnerable JS Library (Powered by Retire.js) [10003]
PASS: Cookie No HttpOnly Flag [10010]
PASS: Absence of Anti-CSRF Tokens [10202]
WARN-NEW: Cookie Without Secure Flag [10011] x 2
	https://staging.example.com/accounts/login/ (200 OK)
	https://staging.example.com/dashboard/ (200 OK)
WARN-NEW: Strict-Transport-Security Header Not Set [10035] x 41
	https://staging.example.com/ (200 OK)
WARN-NEW: Application Error Disclosure [90022] x 1
	https://staging.example.com/courses/9999/ (500 Internal Server Error)
WARN-NEW: Content Security Policy (CSP) Header Not Set [10038] x 18
	https://staging.example.com/ (200 OK)
FAIL-NEW: 0	FAIL-INPROG: 0	WARN-NEW: 4	WARN-INPROG: 0	INFO: 0	IGNORE: 0	PASS: 60
```

Each line is one rule with its ID in brackets, and `x 2` means two URLs triggered it. The exit code is 0 when everything passes, 1 when any rule is FAIL, 2 when there are only warnings and 3 when the scan itself broke. Out of the box every rule is WARN, so on its own this run would not stop anything.

---

## 5. Deciding What Fails the Pipeline

Run the baseline once with `-g gen.conf` to generate a file listing every rule. Keep a trimmed copy in the repo. Each line is a rule ID, an action and the rule name, separated by tabs.

```plaintext
10010	FAIL	(Cookie No HttpOnly Flag)
10011	FAIL	(Cookie Without Secure Flag)
10035	FAIL	(Strict-Transport-Security Header Not Set)
90022	FAIL	(Application Error Disclosure)
40012	FAIL	(Cross Site Scripting (Reflected))
40018	FAIL	(SQL Injection)
10038	WARN	(Content Security Policy (CSP) Header Not Set)
10096	IGNORE	(Timestamp Disclosure - Unix)
```

*.zap/rules.tsv. Pass it with -c rules.tsv and add -I, so warnings alone do not fail the job and only FAIL rules block.*

Saanvi set the four issues the auditors had found to FAIL, plus reflected XSS and SQL injection for the nightly active scan. CSP stayed at WARN while the frontend team built a policy that would not break the React app. Unix timestamp disclosure was ignored, because the API returns timestamps on purpose.

#### Scanning behind the login page

Most real features sit behind a login. The ZAP scripts read a few environment variables for this: `ZAP_AUTH_HEADER_VALUE` holds a token, `ZAP_AUTH_HEADER` changes the header name if it is not `Authorization`, and `ZAP_AUTH_HEADER_SITE` limits the header to your own host. For login forms and multi step flows, ZAP's Automation Framework describes the whole sign in in a YAML plan.

> **Note**
> 
> Always scan as a dedicated test user with fake data and the lowest role that reaches the features you care about. An active scan presses every button it finds, including delete.

---

## 6. Putting DAST in the Pipeline

DAST needs a running app, so it cannot sit next to unit tests. It runs after a deploy. Saanvi split it into two speeds: a passive baseline after every staging deploy and an authenticated full scan every night.

```yaml
name: dast

on:
  workflow_run:
    workflows: [deploy-staging]
    types: [completed]
  schedule:
    - cron: "30 20 * * *"

permissions:
  contents: read

env:
  TARGET: https://staging.example.com

jobs:
  baseline:
    if: github.event_name == 'workflow_run' && github.event.workflow_run.conclusion == 'success'
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
      - name: ZAP baseline scan
        run: |
          mkdir -p zap && cp .zap/rules.tsv zap/ && chmod -R 777 zap
          docker run --rm -v "$PWD/zap:/zap/wrk:rw" \
            ghcr.io/zaproxy/zaproxy:stable zap-baseline.py \
            -t "$TARGET" -c rules.tsv -r baseline.html -I
      - uses: actions/upload-artifact@v4
        if: always()
        with:
          name: zap-baseline
          path: zap/baseline.html

  full:
    if: github.event_name == 'schedule'
    runs-on: ubuntu-latest
    timeout-minutes: 60
    steps:
      - uses: actions/checkout@v5
      - name: ZAP full scan
        env:
          ZAP_AUTH_HEADER_VALUE: ${{ secrets.ZAP_TEST_TOKEN }}
          ZAP_AUTH_HEADER_SITE: staging.example.com
        run: |
          mkdir -p zap && cp .zap/rules.tsv zap/ && chmod -R 777 zap
          docker run --rm -e ZAP_AUTH_HEADER_VALUE -e ZAP_AUTH_HEADER_SITE \
            -v "$PWD/zap:/zap/wrk:rw" ghcr.io/zaproxy/zaproxy:stable \
            zap-full-scan.py -t "$TARGET" -m 10 -c rules.tsv -r full.html -I
      - uses: actions/upload-artifact@v4
        if: always()
        with:
          name: zap-full
          path: zap/full.html
```

*.github/workflows/dast.yml. The cron 30 20 * * * is 20:30 UTC, which is 2:00 AM IST.*

- **workflow_run:** starts the baseline only after the deploy-staging workflow finishes successfully, so ZAP always scans the build that was just deployed.
- **zap-full-scan.py:** runs the spider for up to 10 minutes with -m 10 and then the active scan. timeout-minutes keeps a stuck scan from holding a runner for hours.
- **chmod -R 777 zap:** fixes the classic permission error, because the runner user and the zap user inside the container have different user IDs.
- **if: always():** uploads the report even when the scan fails, which is exactly when someone needs to read it.

Where may each scan run? This decision matters more than any flag.

![Decision tree for choosing a DAST target, top to bottom. First question, highlighted yellow: which environment are you scanning? If production, run the baseline only, passive, with no attacks. If staging, a second yellow question: does it hold only test data and test accounts? If yes, run the full active scan nightly with a time limit, shown in black. If no, mask the data first and then scan, shown in grey.](../images/ci-cd-dast-concept/1796025454401-276158836.png)

*Passive checks are safe almost anywhere. Active attacks belong only where nothing real can break.*

> 💡 **Scan production too, gently**
> 
> Saanvi's original bug lived in the production values file, not staging. A passive baseline after each production deploy sends only ordinary GET requests, so it is safe, and it would have flagged the stack trace within minutes. Get written approval from whoever owns production before scanning it, even passively.

---

## 7. Saanvi's Fix and the Payoff

The fixes themselves were small once DAST had pointed at them. Most were Django settings.

```python
import os

DEBUG = os.environ.get("DJANGO_DEBUG", "0") == "1"

SESSION_COOKIE_SECURE = True
SESSION_COOKIE_HTTPONLY = True
CSRF_COOKIE_SECURE = True

SECURE_PROXY_SSL_HEADER = ("HTTP_X_FORWARDED_PROTO", "https")
SECURE_HSTS_SECONDS = 31536000
SECURE_HSTS_INCLUDE_SUBDOMAINS = True
SECURE_CONTENT_TYPE_NOSNIFF = True
X_FRAME_OPTIONS = "DENY"
```

*settings/production.py. Debug defaults to off, cookies are only sent over HTTPS, and browsers are told to use HTTPS for one year.*

1. **Fix the config:** remove `DJANGO_DEBUG=1` from the production values file and make debug default to off.
2. **Harden settings:** secure cookies and HSTS in Django, as above.
3. **Start in report mode:** run the baseline after every staging deploy for a week with every rule at WARN.
4. **Promote rules:** set the four audit findings to FAIL once they were clean, so they can never return quietly.
5. **Go deeper at night:** add the authenticated full scan on staging with a test student account.
6. **Watch production:** add a passive baseline after each production deploy, with the platform owner's approval.

Five weeks later a developer copied an old values file again while adding a new service. The baseline after the staging deploy failed on rule 90022 in under three minutes, and the change never reached production. The board's auditors returned for a recheck, found nothing from their original list and signed the contract.

---

## 8. Common Myths

**✅ Pros**

- Reality: DAST finds what SAST cannot see, such as config, headers and how components behave together.
- Reality: a passive baseline only reads normal responses and is safe with the owner's approval.
- Reality: DAST finds only what the crawler reaches, so API specs and authenticated scans matter.
- Reality: ZAP is free and open source, and its Docker scripts fit any CI system.

**❌ Cons**

- Myth: if SAST and SCA are green, DAST adds nothing.
- Myth: any scanner pointed at production will break it.
- Myth: a clean DAST report means every page was tested.
- Myth: DAST needs an expensive commercial product.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Active scan on production | Junk records, emails to users, possible outage | Active scans on staging; passive only in production |
| Scanning only the login page | Everything behind login stays untested | Use a test user token or an authenticated plan |
| No rules file | Every alert is WARN and nothing ever fails | Commit a rules file with clear FAIL rules |
| Using a real admin account | The scanner presses delete buttons | Dedicated low privilege test account with fake data |
| No time limit on full scans | A runner is stuck for hours | Use -m and timeout-minutes |

---

## 10. Interview Questions on This Topic

DAST questions often come as a pair with SAST, so be ready to compare them.

| Question | What a strong answer includes |
|---|---|
| What is DAST? | Black box testing of the running app over HTTP, with crawl, passive and active phases |
| SAST vs DAST? | Code at rest vs running behaviour; DAST catches config and runtime issues |
| Where does DAST sit in a pipeline? | After deploy to staging, passive on each deploy, active on a schedule |
| Is it safe to scan production? | Passive baseline yes with approval; active attacks only on staging |
| How do you scan authenticated pages? | Test user token through ZAP auth variables or an Automation Framework plan |

#### A weak answer and a strong one

> DAST is like SAST but for running apps. We use ZAP to find vulnerabilities.

> DAST tests the running app from outside, the way an attacker would. ZAP crawls the site, passively checks every response for things like cookie flags and missing headers, and on staging actively sends injection and XSS payloads. In our pipeline a baseline runs after every staging deploy and fails on rules we set to FAIL, and an authenticated full scan runs nightly. It caught a debug flag in a Helm values file that SAST could never see, because the bug was in deployment config, not code.

The strong answer explains the phases, where each scan runs and why, and gives a concrete catch that only DAST could make.

---

## 11. Try This Today

This takes about 30 minutes and needs only Docker. OWASP Juice Shop is a deliberately vulnerable app made for practice.

- **Create a network:** `docker network create dast-lab`
- **Start the target:** `docker run -d --name juice --network dast-lab bkimminich/juice-shop`
- **Run a baseline:** `mkdir -p zap && chmod 777 zap`, then run the baseline command above with `--network dast-lab` and `-t http://juice:3000`.
- **Read the report:** open `zap/baseline.html` and pick two alerts. Write down the rule ID, the URL and the evidence.
- **Make it fail:** generate a rules file with `-g gen.conf`, set one rule to FAIL, rerun with `-c gen.conf -I` and check that the exit code is now 1.

---

## 12. Key Takeaways

- DAST tests the running app from outside and finds configuration and runtime issues that code scanners cannot see.
- A scan crawls the app, passively reads responses, then actively attacks inputs on safe targets.
- ZAP's baseline script is passive and fast; the full scan adds active attacks and belongs on staging.
- A committed rules file with FAIL rules and -I turns DAST from a report into a real pipeline gate.
- Run a baseline after each deploy, a full authenticated scan nightly, and pair DAST with SAST and SCA.
- Next up is **Container Image Scanning**, which checks the OS packages and libraries baked into your Docker images before they ever run.
