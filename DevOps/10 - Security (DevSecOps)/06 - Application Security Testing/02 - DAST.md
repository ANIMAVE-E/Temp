# DAST

*Security (DevSecOps) › Application Security Testing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-dast

Anaya moved from QA to the platform team at an edtech company in Pune that serves about 1.2 lakh students. The team was proud of its pipeline. Every pull request ran unit tests, a SAST scan and a linter, and for six months the SAST dashboard had shown zero high findings. Then an email arrived from a bug bounty researcher. The course search page reflected whatever was typed into the `q` parameter straight back into the HTML, and a crafted link could run JavaScript in any logged in student's browser.

The fix took 40 minutes. The questions took much longer. Why had SAST missed it? The answer was uncomfortable: the search page was rendered by a template helper that the SAST rules treated as safe, and an old nginx config on staging and production also dropped the `Secure` flag on the session cookie. Neither problem was obvious in the source code. Both were obvious the moment someone actually sent a request to the running site. The company paid a ₹25,000 bounty and the CTO asked Anaya one question: "How do we find these ourselves, before a stranger does?"

![Map of this topic. A black header node labelled DAST points to six parts. Outside in testing, attack the running app. Your first scan, ZAP baseline in Docker. DAST next to SAST, what each one catches. DAST in the pipeline, PR baseline and nightly full scan. Rules, APIs and login, tune noise and scan OpenAPI. Interview questions, what they really ask.](../images/security-devsecops-dast/1796024348681-700492197.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What DAST Actually Is

> 💡 **In one line**
> 
> DAST, Dynamic Application Security Testing, tests a running application from the outside by sending real HTTP requests, including attack payloads, and judging the responses, exactly the way an attacker would, without looking at the source code.

DAST is black box testing. The scanner knows only a URL, maybe an API spec and a login. It crawls the app, records every page and parameter, and then tries things: a `<script>` tag in a search box, a single quote in an ID, a path like `../../etc/passwd`. If the response shows the payload worked, that is a finding.

Because it sees the app as deployed, DAST also catches problems that live outside your code: missing security headers added or removed by a proxy, cookies without the right flags, verbose error pages, TLS and server banner leaks. The most common open source DAST tool is **ZAP** (formerly OWASP ZAP, now maintained under Checkmarx). Others you will hear about are Burp Suite from PortSwigger, Nuclei from ProjectDiscovery, and commercial platforms like Invicti and StackHawk.

---

## 2. DAST Next to SAST and Other Testing

DAST does not replace SAST. They look at the same app from opposite sides, and each one is blind where the other sees well.

|  | SAST | DAST | IAST |
|---|---|---|---|
| What it looks at | Source code or bytecode | The running app over HTTP | The running app from inside, through an agent |
| Needs a deployed app | No | Yes, usually staging or a preview | Yes, with an agent installed |
| When it runs | On every commit, in minutes | After deploy, minutes to hours | While tests or QA traffic run |
| Points to a code line | Yes | No, it points to a URL and parameter | Yes |
| Catches config and header issues | Rarely | Yes | Partly |
| Typical false positives | Many, code paths that never run | Fewer, it saw the behaviour | Few |
| Example tools | Semgrep, CodeQL, SonarQube | ZAP, Burp Suite, Nuclei | Contrast Security |

SAST asks "could this code be dangerous?" DAST asks "is this running app exploitable right now?" Anaya's XSS sat in that gap.

---

## 3. How a DAST Scan Works

Almost every DAST tool follows the same four stages.

![Stages of a DAST scan from top to bottom. A black node, Target URL, the staging or preview app. Then Spider, which crawls links, forms and API specs. Then Passive scan, highlighted in yellow, which reads every response quietly. Then Active scan, also yellow, which sends real attack payloads. At the bottom a black node, Report and exit code, with PASS, WARN or FAIL per rule.](../images/security-devsecops-dast/1796024349395-469427567.png)

*Passive scanning only watches. Active scanning attacks, so it belongs on environments you own and can reset.*

- **Spider:** follows links and submits forms to build a list of URLs and parameters. ZAP's AJAX spider drives a headless browser for single page apps.
- **Passive scan:** inspects every request and response the spider produced, without sending anything new. It finds missing headers, insecure cookies and information leaks. It is safe and fast.
- **Active scan:** replays requests with attack payloads for SQL injection, XSS, command injection, path traversal and more. It can create junk records, send emails or delete data if the app lets it.

---

## 4. Your First Scan: ZAP Baseline in Docker

The ZAP project ships ready made scan scripts inside its Docker image. The **baseline** scan runs the spider for one minute by default and then only the passive scan, so it is safe to point at any environment you are allowed to test.

```bash
mkdir -p zap && chmod 777 zap
docker run --rm -v "$PWD/zap:/zap/wrk:rw" \
  ghcr.io/zaproxy/zaproxy:stable zap-baseline.py \
  -t https://staging.example.com -r baseline.html -J baseline.json
```

*`-t` is the target, `-r` writes an HTML report and `-J` a JSON report into the mounted `/zap/wrk` folder. The folder must be writable by the zap user inside the container.*

This is the kind of output Anaya saw against the old staging build, trimmed for space. Your rule list and counts will differ.

```plaintext
Total of 38 URLs
PASS: Vulnerable JS Library (Powered by Retire.js) [10003]
PASS: Cookie without SameSite Attribute [10054]
PASS: Absence of Anti-CSRF Tokens [10202]
WARN-NEW: Cookie Without Secure Flag [10011] x 2
	https://staging.example.com/ (200 OK)
	https://staging.example.com/login (200 OK)
WARN-NEW: Content Security Policy (CSP) Header Not Set [10038] x 6
	https://staging.example.com/ (200 OK)
	https://staging.example.com/courses (200 OK)
WARN-NEW: Server Leaks Version Information via "Server" HTTP Response Header Field [10036] x 38
	https://staging.example.com/ (200 OK)
FAIL-NEW: 0	FAIL-INPROG: 0	WARN-NEW: 3	WARN-INPROG: 0	INFO: 0	IGNORE: 0	PASS: 62
```

Read it like this. Each line is one rule with its ID in brackets. `x 2` means two URLs triggered it, and a few sample URLs follow. The last line is the summary. The script's exit code is `0` when everything passes, `1` when any rule is FAIL, `2` when there are only warnings, and `3` when the scan itself broke. Out of the box every rule is a WARN, which is why the next section matters.

---

## 5. Rules, APIs and Logged In Scans

#### Decide what fails the build

Generate a starting rules file with `-g gen.conf`, then keep a trimmed version in the repo. Each line is a rule ID, an action (IGNORE, INFO, WARN, FAIL or OUTOFSCOPE) and a name, separated by tabs.

```plaintext
10011	FAIL	(Cookie Without Secure Flag)
10010	FAIL	(Cookie No HttpOnly Flag)
10038	WARN	(Content Security Policy (CSP) Header Not Set)
10096	IGNORE	(Timestamp Disclosure)
40012	FAIL	(Cross Site Scripting (Reflected))
40018	FAIL	(SQL Injection)
```

*security/zap-rules.tsv. Pass it with `-c rules.tsv`. Add `-I` so warnings alone do not fail the job and only FAIL rules block.*

#### Scan an API, not just pages

A JSON API has no links to crawl, so the spider finds almost nothing. Give ZAP the OpenAPI spec instead and it will call every documented endpoint.

```bash
docker run --rm -v "$PWD/zap:/zap/wrk:rw" \
  ghcr.io/zaproxy/zaproxy:stable zap-api-scan.py \
  -t https://staging.example.com/v3/api-docs -f openapi -r api.html
```

*`-f` accepts `openapi`, `soap` or `graphql`. The API scan runs active rules, so use staging.*

#### Scan as a logged in user

Most real bugs sit behind the login page. The simplest way in is a test account token passed through the environment variables the ZAP scripts read: `ZAP_AUTH_HEADER_VALUE` for the value, `ZAP_AUTH_HEADER` if the header is not `Authorization`, and `ZAP_AUTH_HEADER_SITE` to send it only to your own host. For login forms and multi step flows, ZAP's Automation Framework supports full authentication setups.

> **Note**
> 
> Use a dedicated test account with fake data and the lowest role that still reaches the features you want covered. Never scan with a real admin account; an active scan will happily click every delete button it finds.

---

## 6. Full Scans with the Automation Framework

For the nightly scan, Anaya wanted more control than command line flags give: which paths to skip, how long each stage may run, which report to write. ZAP's **Automation Framework** reads all of that from one YAML plan.

```yaml
env:
  contexts:
    - name: staging
      urls:
        - https://staging.example.com
      includePaths:
        - "https://staging.example.com.*"
      excludePaths:
        - "https://staging.example.com/logout.*"
        - "https://staging.example.com/admin/delete.*"
  parameters:
    failOnError: true
    progressToStdout: true
jobs:
  - type: spider
    parameters:
      context: staging
      maxDuration: 10
  - type: passiveScan-wait
    parameters:
      maxDuration: 10
  - type: activeScan
    parameters:
      context: staging
      maxRuleDurationInMins: 3
      maxScanDurationInMins: 45
  - type: report
    parameters:
      template: traditional-html
      reportDir: /zap/wrk
      reportFile: staging-full
```

*plan.yaml. Excluding logout keeps the session alive, and excluding admin delete paths keeps the active scan from wiping test data.*

```bash
docker run --rm -v "$PWD/zap:/zap/wrk:rw" \
  ghcr.io/zaproxy/zaproxy:stable zap.sh -cmd -autorun /zap/wrk/plan.yaml
```

*`-cmd` runs ZAP without a UI, and `-autorun` executes the plan and exits.*

---

## 7. DAST in the Pipeline

Anaya split DAST into two speeds: a quick passive check on every pull request and a deep active scan every night.

![Two row pipeline. First row: Pull request, code pushed. Then Preview deploy, its own URL per PR. Then ZAP baseline in yellow, passive, about 3 minutes. Second row: Rules decide in yellow, FAIL blocks the merge. Then Nightly full scan, active, on staging. Then a black node, Release, clean builds ship.](../images/security-devsecops-dast/1796024350076-766750342.png)

*Fast passive checks on every change, slow active checks on a schedule.*

```yaml
name: dast

on:
  pull_request:
  schedule:
    - cron: "30 20 * * *"

permissions:
  contents: read

jobs:
  baseline:
    if: github.event_name == 'pull_request'
    runs-on: ubuntu-latest
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v4
      - name: Prepare ZAP work folder
        run: mkdir -p zap && cp security/zap-rules.tsv zap/rules.tsv && chmod 777 zap
      - name: ZAP baseline scan on the PR preview
        run: |
          docker run --rm -v "$PWD/zap:/zap/wrk:rw" \
            ghcr.io/zaproxy/zaproxy:stable zap-baseline.py \
            -t "https://pr-${{ github.event.number }}.preview.example.com" \
            -c rules.tsv -I -r baseline.html -J baseline.json
      - uses: actions/upload-artifact@v4
        if: always()
        with:
          name: zap-baseline
          path: zap/

  full:
    if: github.event_name == 'schedule'
    runs-on: ubuntu-latest
    timeout-minutes: 90
    steps:
      - uses: actions/checkout@v4
      - name: Prepare ZAP work folder
        run: mkdir -p zap && cp security/zap-rules.tsv zap/rules.tsv && chmod 777 zap
      - name: ZAP full scan on staging as a test user
        env:
          DAST_TOKEN: ${{ secrets.STAGING_DAST_TOKEN }}
        run: |
          docker run --rm -v "$PWD/zap:/zap/wrk:rw" \
            -e ZAP_AUTH_HEADER_VALUE="Bearer $DAST_TOKEN" \
            -e ZAP_AUTH_HEADER_SITE="staging.example.com" \
            ghcr.io/zaproxy/zaproxy:stable zap-full-scan.py \
            -t https://staging.example.com \
            -c rules.tsv -m 10 -I -r full.html -J full.json
      - uses: actions/upload-artifact@v4
        if: always()
        with:
          name: zap-full
          path: zap/
```

*.github/workflows/dast.yml. The cron `30 20 * * *` is 20:30 UTC, which is 2:00 AM IST.*

A few details in that file save real pain. `chmod 777 zap` fixes the classic permission error, because the runner user and the zap user inside the container have different user IDs. `if: always()` uploads the report even when the scan fails, which is exactly when you need it. The token comes from a GitHub secret through `env`, never pasted into the YAML.

1. **Start passive only:** run the baseline on every PR with every rule as WARN for two weeks and read the reports.
2. **Fix the cheap wins:** security headers and cookie flags usually take one nginx or framework change.
3. **Promote rules to FAIL:** once a rule is clean, set it to FAIL so it can never come back silently.
4. **Add the nightly full scan:** run it on staging with a test user and a time limit.
5. **Route findings:** post high risk alerts to the team channel and open a ticket with the evidence attached.

> 💡 **How Anaya's story ended**
> 
> Three weeks later the nightly full scan ran against a new feature branch on staging and reported Cross Site Scripting (Reflected) [40012] on a new filter parameter. Because 40012 was set to FAIL, the release was held, the fix shipped the same afternoon, and no researcher ever saw it. The PR baseline now takes about 3 minutes, the full scan about 35, and the cookie and header warnings went from 3 to 0.

---

## 8. Common Myths

**✅ Pros**

- Reality: DAST finds runtime and deployment problems that SAST cannot see, so mature teams run both.
- Reality: a passive baseline scan only reads responses and is safe on most environments you own.
- Reality: a clean DAST report means the scanned paths passed the rules you ran, not that the app is secure.
- Reality: with a test user token or an auth plan, DAST covers logged in pages too.

**❌ Cons**

- Myth: if SAST is green, DAST is a waste of time.
- Myth: any DAST scan will break the application.
- Myth: zero DAST findings means there are no vulnerabilities.
- Myth: DAST can only test the public login page.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running an active scan on production | Junk orders, spam emails, deleted records, angry users | Active scans on staging or preview environments only |
| Scanning a site you do not own | It can be illegal and gets your IP blocked | Scan only systems you have written permission to test |
| Scanning only as a logged out user | Most pages and APIs are never tested | Use a test account token or an auth plan |
| Failing the build on every warning | Developers learn to ignore or disable the job | Start with WARN, promote clean rules to FAIL |
| Pointing the spider at a JSON API | It finds two URLs and reports a clean scan | Use zap-api-scan.py with the OpenAPI spec |
| No time limits on full scans | The nightly job runs into the morning deploy | Set maxScanDurationInMins and job timeouts |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is DAST and how is it different from SAST? | Black box testing of the running app over HTTP versus reading source; both are needed |
| Passive versus active scanning? | Passive only reads responses and is safe; active sends payloads and can change data |
| Where should DAST run in a pipeline? | Baseline on PR previews, full active scans on staging on a schedule, not on production |
| How do you scan authenticated pages? | Test user, auth header or auth plan, exclude logout, lowest needed role |
| How do you keep DAST from blocking every build? | Rules file, WARN first, FAIL for clean high risk rules, time limits |

#### A weak answer and a strong one

> DAST is a security tool that scans the website for vulnerabilities. We run it sometimes before releases.

> DAST tests the running app from outside, like an attacker, so it catches things SAST misses, such as missing headers, cookie flags and reflected XSS through template helpers. In our pipeline a ZAP baseline runs on every PR preview in about 3 minutes, and a full active scan runs nightly on staging as a test user with a 45 minute cap. A rules file decides which alerts fail the build. That setup caught a reflected XSS on staging before it ever reached production.

The strong answer explains the difference from SAST, separates passive from active, names where each runs and ends with a real result.

---

## 11. Try This Today

Run your first DAST scan in about 15 minutes on your own laptop, against OWASP Juice Shop, a deliberately vulnerable app built for practice. Everything here is free and stays on your machine.

```bash
docker network create lab
docker run -d --name juice --network lab bkimminich/juice-shop
sleep 20
mkdir -p zap && chmod 777 zap
docker run --rm --network lab -v "$PWD/zap:/zap/wrk:rw" \
  ghcr.io/zaproxy/zaproxy:stable zap-baseline.py \
  -t http://juice:3000 -r juice.html
```

*Both containers share the `lab` network, so ZAP reaches Juice Shop by its container name.*

- **Read:** open `zap/juice.html` and pick three alerts. For each, write down the rule ID, the risk and one way to fix it.
- **Tune:** run again with `-g gen.conf`, set one rule to FAIL, pass it with `-c gen.conf` and check the exit code with `echo $?`.
- **Clean up:** `docker rm -f juice` and `docker network rm lab`.

---

## 12. Key Takeaways

- DAST tests a running application from the outside with real requests, so it sees what an attacker sees.
- It catches runtime and deployment issues SAST misses, like headers, cookie flags and reflected XSS.
- Passive scans only read responses; active scans attack and belong on staging, never production.
- A rules file turns noisy warnings into a clear pass or fail that the pipeline can trust.
- Run a quick baseline on every PR and a time boxed full scan with a test user every night.
- Next up is **SCA (Software Composition Analysis)**, which finds the known vulnerabilities hiding in the open source libraries your app depends on.
