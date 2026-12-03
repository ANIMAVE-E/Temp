# OWASP Top 10 (Overview)

*Security (DevSecOps) › Compliance & Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-owasp-top-10-overview

Atharv was the only DevOps engineer at a grocery delivery startup in Pune with about 1.2 lakh active users. On a Tuesday morning an email arrived from a bug bounty hunter. It had a short screen recording. The hunter logged in as a normal customer, opened an order page at `/api/orders/48213`, changed the number to `48212`, and saw a stranger's name, phone number, flat number and the last order of mangoes and atta.

By lunch the team had confirmed that every one of roughly 9 lakh past orders could be read this way. The fix in code took 20 minutes. The harder question came from the CTO: "How many other holes like this do we have, and how would we even know?" The team had a firewall, HTTPS and a WAF, and none of them had helped. Atharv realised the team had no shared list of what to look for. That list exists, it is free, and it is called the **OWASP Top 10**.

![Map of this topic. A black header node reads OWASP Top 10 (Overview) and points to six parts. The ten risks, what each one means. Catching them in CI with Semgrep, Trivy and ZAP. Why it exists, a shared risk language. Atharv's order leak, one ID and 1.2 lakh users. 2021 vs 2025, what moved and why. And interview questions, what they really ask.](../images/security-devsecops-owasp-top-10-overview/1796026492700-812214531.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the OWASP Top 10 Is

> 💡 **In one line**
> 
> The OWASP Top 10 is a free, community built awareness document that ranks the ten most important categories of security risk in web applications, based on real vulnerability data and a community survey, so that developers, testers and DevOps teams share one language for what to prevent.

**OWASP** is the Open Worldwide Application Security Project, a non profit foundation that runs open projects like Juice Shop, Dependency-Check, the Application Security Verification Standard (ASVS) and the Cheat Sheet Series. The Top 10 is its best known project. It was first published in 2003 and is refreshed every few years. The editions you will hear about most are **2017**, **2021** and the newest, **2025**.

Each entry is a *category*, not a single bug. "Injection" covers SQL injection, OS command injection and cross site scripting. Each category is mapped to many CWE (Common Weakness Enumeration) IDs, which is how scanners and reports link a finding back to the list.

> The Top 10 is not a complete standard. It is the minimum list every team should be able to say they have handled.

---

## 2. Why DevOps Engineers Care

Security used to be a review at the end of a project. In DevSecOps the checks run inside the pipeline on every commit, and the DevOps engineer usually owns that pipeline. The Top 10 gives you three practical things.

- **A checklist for coverage:** you can ask, for each category, which tool or review catches it today.
- **A common vocabulary:** a finding labelled A01 means the same thing to the developer, the auditor and the bug bounty hunter.
- **A link to compliance:** PCI DSS asks for secure coding against common vulnerabilities, and auditors and customer security questionnaires often name OWASP directly.

Atharv's bug was a textbook **Broken Access Control** issue, ranked number one in both 2021 and 2025. Knowing that ranking would have told the team where to look first.

---

## 3. The Ten Risks in the 2025 Edition

Here is the 2025 list with a plain meaning and one example of each. If your company still references the 2021 edition, the next section shows how they line up.

| ID | Category | In plain words | Typical example |
|---|---|---|---|
| A01 | Broken Access Control | Users can do or see things they should not | Changing an order ID in the URL shows someone else's order; SSRF now sits here too |
| A02 | Security Misconfiguration | Unsafe defaults or settings left open | Debug mode on in production, public S3 bucket, default admin password |
| A03 | Software Supply Chain Failures | Risk from what you build with and ship | A vulnerable or malicious npm package, a tampered build step |
| A04 | Cryptographic Failures | Weak or missing protection of data | Passwords stored with MD5, HTTP instead of HTTPS |
| A05 | Injection | Untrusted input is run as code or a query | SQL injection, OS command injection, cross site scripting |
| A06 | Insecure Design | The flaw is in the plan, not the code | No rate limit on OTP checks, so 6 digit codes can be brute forced |
| A07 | Authentication Failures | Weak login and session handling | No lockout, credential stuffing, sessions that never expire |
| A08 | Software or Data Integrity Failures | Trusting code or data without checking it | Auto update without signature checks, unsafe deserialisation |
| A09 | Security Logging and Alerting Failures | Attacks happen and nobody notices | No log of failed logins, no alert on 5,000 403 errors |
| A10 | Mishandling of Exceptional Conditions | Errors handled in unsafe ways | Stack traces shown to users, a failed check that lets the request through |

> **Note**
> 
> The order inside the list reflects how often a category appears in tested apps and how much damage it causes. It is not a strict priority list for your app. Your own threat model decides that.

---

## 4. What Changed From 2021 to 2025

| 2021 entry | Where it went in 2025 | Why it matters for DevOps |
|---|---|---|
| A01 Broken Access Control | Still A01, now also absorbs SSRF | Cloud metadata endpoints make SSRF very dangerous |
| A05 Security Misconfiguration | Up to A02 | Infrastructure as code and cloud settings are now a top source of bugs |
| A06 Vulnerable and Outdated Components | Widened into A03 Software Supply Chain Failures | Covers dependencies, build systems and distribution, not just old libraries |
| A02 Cryptographic Failures | Moved to A04 | Still about TLS, key handling and password hashing |
| A03 Injection | Moved to A05 | Frameworks with safe defaults reduced it, but it is far from gone |
| A10 Server Side Request Forgery | Merged into A01 | Treat it as an access control problem |
| Not in 2021 | New A10 Mishandling of Exceptional Conditions | Fail open logic and leaky errors get their own category |

The big message for a DevOps engineer is that two of the top three now sit squarely in your area: misconfiguration and the supply chain.

---

## 5. Seeing Two Risks in Real Code

#### Injection, and the fix

This small Python function builds a query by joining strings. Any input like `' OR '1'='1` changes the meaning of the query.

```python
import sqlite3


def find_user_unsafe(conn: sqlite3.Connection, email: str):
    query = "SELECT id, name FROM users WHERE email = '" + email + "'"
    return conn.execute(query).fetchall()


def find_user_safe(conn: sqlite3.Connection, email: str):
    query = "SELECT id, name FROM users WHERE email = ?"
    return conn.execute(query, (email,)).fetchall()
```

*The safe version passes the value as a parameter, so the database never treats it as SQL.*

#### Broken access control, and the fix

Atharv's bug looked like this in the Flask API. The handler checked that a user was logged in but never checked whose order it was.

```python
from flask import Flask, abort, g, jsonify

app = Flask(__name__)


def load_order(order_id: int) -> dict:
    return {"id": order_id, "user_id": 7, "items": ["mangoes", "atta"]}


@app.get("/api/orders/<int:order_id>")
def get_order(order_id: int):
    if getattr(g, "user", None) is None:
        abort(401)
    order = load_order(order_id)
    if order["user_id"] != g.user["id"]:
        abort(403)
    return jsonify(order)
```

*The fixed handler. The second check, ownership, is the line that was missing.*

![Request flow for an order lookup from top to bottom. A request arrives for GET /api/orders/48213. A check node asks whether the caller is logged in with a valid session token. If no, the reply is 401 Unauthorized, shown in grey. If yes, a yellow check node asks whether the user owns this order by comparing order.userId with user.id. If no, the reply is 403 Forbidden with a log entry, in grey. If yes, the final black node returns 200 OK with the order details.](../images/security-devsecops-owasp-top-10-overview/1796026494106-239576300.png)

*Authentication answers who you are. Access control answers what you are allowed to touch. Atharv's API had only the first check.*

---

## 6. Catching Top 10 Issues in the Pipeline

No single tool covers all ten. You combine a few, each at the stage where it works best.

![Pipeline stages in two rows. Top row from left to right: Design with a threat model, covering A06. Code with SAST, covering A01 and A05, in yellow. Build with SCA and an SBOM, covering A03, in yellow. Build leads down to the second row: Deploy with a configuration scan, covering A02. Run with DAST and logs, covering A07 and A09, in yellow. Then the final black node, release with evidence.](../images/security-devsecops-owasp-top-10-overview/1796026493497-370025044.png)

*Each stage of the pipeline catches a different slice of the Top 10.*

| Stage | Tool type | Free examples | Top 10 categories it helps with |
|---|---|---|---|
| Code | SAST | Semgrep Community Edition, CodeQL for public repos | A01, A04, A05, A10 |
| Build | SCA and image scanning | Trivy, Grype, OWASP Dependency-Check | A03, A08 |
| Deploy | IaC and config scanning | Checkov, Trivy config, kube-bench | A02 |
| Run | DAST | ZAP baseline and full scans | A02, A05, A07 |
| Run | Logging and alerting | CloudWatch alarms, Loki and Grafana alerts | A09 |
| Design | Threat modelling | OWASP Threat Dragon | A06 |

#### SAST with Semgrep

```bash
semgrep scan --config p/owasp-top-ten --error src/
```

*Runs the community OWASP Top 10 rule pack against the source folder. `--error` makes the command exit non zero when it finds something, which fails the CI job.*

On Atharv's repository the output looked roughly like this, with the first of 3 findings shown; the exact rule names and layout change between Semgrep versions.

```plaintext
src/reports/daily.py
  python.lang.security.audit.formatted-sql-query.formatted-sql-query
    Detected possible formatted SQL query. Use parameterized queries instead.

     14┆ query = "SELECT * FROM orders WHERE day = " + day

Ran 241 rules on 86 files: 3 findings.
```

#### DAST with a ZAP baseline scan

```bash
docker run --rm -t ghcr.io/zaproxy/zaproxy:stable zap-baseline.py -t https://staging.example.in -I
```

*The baseline scan spiders the site for about a minute and reports passive findings only, so it is safe for staging. `-I` stops warnings alone from failing the job.*

```plaintext
WARN-NEW: Content Security Policy (CSP) Header Not Set [10038] x 6
WARN-NEW: Missing Anti-clickjacking Header [10020] x 3
WARN-NEW: Cookie without SameSite Attribute [10054] x 2
WARN-NEW: Server Leaks Version Information via "Server" HTTP Response Header Field [10036] x 8
FAIL-NEW: 0	FAIL-INPROG: 0	WARN-NEW: 4	WARN-INPROG: 0	INFO: 0	IGNORE: 0	PASS: 62
```

Every one of those warnings is a small A02 Security Misconfiguration item: missing headers and a chatty server banner. None is dramatic, but together they make an attacker's job easier.

#### Putting both in GitHub Actions

```yaml
name: security
on:
  pull_request:
  push:
    branches: [main]
jobs:
  sast:
    runs-on: ubuntu-latest
    container:
      image: semgrep/semgrep
    steps:
      - uses: actions/checkout@v4
      - run: semgrep scan --config p/owasp-top-ten --error src/
  dast:
    runs-on: ubuntu-latest
    needs: sast
    if: github.ref == 'refs/heads/main'
    steps:
      - run: >
          docker run --rm -t ghcr.io/zaproxy/zaproxy:stable
          zap-baseline.py -t https://staging.example.in -I
```

*SAST runs on every pull request. The ZAP baseline runs after merges to main, against staging.*

---

## 7. Atharv Fixes More Than One Bug

After the hotfix, Atharv used the Top 10 as a checklist for the whole platform. In two weeks the team worked through it like this.

1. **Listed every API route** and marked which ones read or change user owned data. There were 64 such routes.
2. **Added an ownership check helper** used by all 64 routes, plus a test that calls each route with a second user's token and expects 403.
3. **Turned on Semgrep** with the OWASP rule pack in pull requests. It found 3 string built SQL queries in an old reports module.
4. **Scanned dependencies and images with Trivy** and upgraded 2 critical packages in the Node.js storefront.
5. **Ran a ZAP baseline** against staging and added CSP, X-Frame-Options and SameSite cookies at the nginx layer.
6. **Added alerting**: more than 200 responses with status 403 from one user in 5 minutes now pages the on call engineer.

> 💡 **What changed**
> 
> The tools were all free and most were already known to the team. What changed was having one list to check against, so the question "are we covered for this?" had a clear yes or no for each category instead of a guess.

A month later the same bug bounty hunter tried again with a fresh account. Every ID swap returned 403, and within four minutes the new alert fired in the team's Slack channel. The CTO got the answer they had asked for: a table with ten rows, each with a tool, an owner and a date.

---

## 8. Common Myths

**✅ Pros**

- Reality: it is an awareness list; standards like OWASP ASVS give the detailed requirements.
- Reality: a WAF can block some injection payloads but cannot know who owns order 48213.
- Reality: scanners find many issues, but access control and design flaws need tests and review.
- Reality: misconfiguration and supply chain risks sit inside DevOps work every day.

**❌ Cons**

- Myth: if we pass the Top 10 we are fully secure.
- Myth: a WAF in front of the app takes care of the Top 10.
- Myth: one scanner in CI covers all ten categories.
- Myth: the Top 10 is only a developer problem, not a DevOps one.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Treating the list as a full checklist | Risks outside the ten are ignored | Use ASVS or your threat model for full requirements |
| Running DAST only once before launch | New routes ship untested for months | Run a baseline scan on every deploy to staging |
| Failing the build on every warning on day one | Developers lose trust and bypass the job | Start in report mode, then fail on high severity |
| Checking login but not ownership | IDOR bugs like Atharv's leak user data | Test every route with a second user's token |
| Quoting the old 2021 numbering in new reports | Teams and auditors talk past each other | State the edition, for example A02:2025 |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the OWASP Top 10? | An awareness list of risk categories, data driven, refreshed every few years, latest edition 2025 |
| What is number one and why? | Broken Access Control; common in tested apps and leads to data exposure |
| How do you cover the Top 10 in CI/CD? | SAST, SCA, IaC scanning, DAST and alerting, each mapped to categories |
| Difference between authentication and access control? | Who you are versus what you can do; IDOR example |
| What changed in 2025? | Misconfiguration up to A02, supply chain failures at A03, SSRF folded into A01, new exceptional conditions entry |

#### A weak answer and a strong one

> OWASP Top 10 is a list of the top ten vulnerabilities like SQL injection and XSS that hackers use.

> It is OWASP's awareness list of the ten most important web risk categories, built from real test data and a community survey. In the 2025 edition Broken Access Control is first, then Security Misconfiguration and Software Supply Chain Failures. In our pipeline I mapped each category to a control: Semgrep for injection, Trivy for dependencies, Checkov for config, a ZAP baseline on staging, and an alert on spikes of 403 responses. Access control still needs tests, so we call every route with a second user's token.

The strong answer names the edition, shows the categories are categories, and proves it was used in real work, including the part tools cannot catch.

---

## 11. Try This Today

Practise on an app that is meant to be broken. It runs locally and costs nothing.

- **Start Juice Shop:** `docker run --rm -p 3000:3000 bkimminich/juice-shop`, then open `http://localhost:3000`.
- **Find an access control bug:** log in as a new user, open your basket, and look at the basket ID in the browser's network tab. Try another number.
- **Run a baseline scan:** `docker run --rm -t ghcr.io/zaproxy/zaproxy:stable zap-baseline.py -t http://host.docker.internal:3000` on Mac or Windows Docker Desktop.
- **Map the results:** write a ten row table with each Top 10 category and which finding, if any, belongs to it.

---

## 12. Key Takeaways

- The OWASP Top 10 is an awareness list of risk categories, not a full security standard.
- In the 2025 edition Broken Access Control is first, followed by Security Misconfiguration and Software Supply Chain Failures.
- Scanners cover injection, components and config well; access control and design need tests and reviews.
- Map each category to a tool, a pipeline stage and an owner so coverage is a fact, not a feeling.
- Always state the edition when you quote an ID, for example A01:2025.
- Next up is **CIS Benchmarks (Concept)**, which shows how to harden the servers, containers and cloud accounts underneath your app against a published, testable baseline.
