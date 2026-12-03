# SAST

*Security (DevSecOps) › Application Security Testing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-sast

Kartik was the only security minded engineer at an edtech company in Chennai. About 1.2 lakh students used its app for course videos and mock tests, and 14 developers shipped to a Python Flask API several times a day. Code review was quick and friendly, and nobody had ever reported a security bug.

Then an email arrived from a bug bounty researcher. The course search box was vulnerable to SQL injection: by typing a crafted search term, the researcher could read rows from the `students` table, including 38,000 phone numbers. The cause was one line, a query built with a Python f-string, written 14 months earlier and approved in review without a second look.

The fix itself took ten minutes. Everything around it took three days: reading access logs, a report to CERT-In, and an external code audit that cost ₹4.5 lakh. The audit found six more injection points and two hard-coded API keys. Kartik's question to the CTO was simple: why do we pay outsiders to find in a week what a tool could find on every pull request in two minutes?

![Map of this topic. A black header node reads SAST and points to six parts. What it is, scanning the code, not the running app. Where it fits, next to DAST and SCA. How it finds bugs, source, sink and taint. Semgrep and rules, how to run it and write one. SAST in CI, blocking risky pull requests. And interview questions, what they really ask.](../images/security-devsecops-sast/1796026511703-700049727.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What SAST Is

> 💡 **In one line**
> 
> SAST, Static Application Security Testing, analyses source code without running it to find security bugs such as injection, unsafe deserialisation, weak crypto and hard-coded secrets, and points to the exact file and line.

**Static** means the app is never started. The tool reads your code like a very patient reviewer, builds a model of it and follows how data moves through it. That makes SAST cheap to run early: on a laptop, in a pre-commit hook or on every pull request, long before there is a server to attack.

SAST is a *white box* technique. It sees everything the developer sees, so it can say "line 12 of `app/search.py`" instead of "something on the search page looks wrong". The trade off is that it cannot see runtime things such as server config, real HTTP headers or how services are deployed.

---

## 2. Where SAST Fits

SAST is one of several scanners in a DevSecOps pipeline. Each looks at a different thing, and none replaces the others.

| Type | What it looks at | When it runs | Typical finds |
|---|---|---|---|
| SAST | Your own source code | Every PR, very early | SQL injection, XSS sinks, weak crypto |
| SCA | Open source dependencies | Every PR and nightly | Known CVEs in libraries |
| Secret scanning | Code and Git history | Pre-commit and every push | API keys, passwords, tokens |
| DAST | The running app from outside | On staging after deploy | Missing headers, auth flaws, injection |
| IAST | The app from inside while tests run | During integration tests | Confirmed flows with runtime context |

The big advantage of SAST is timing. A bug found while the PR is open costs a developer a few minutes. The same bug found by a researcher in production cost Kartik's company three days and ₹4.5 lakh.

---

## 3. How SAST Tools Find Bugs

Older tools mostly matched text patterns, which produced a lot of noise. Modern tools parse code into an abstract syntax tree and run **taint analysis**, which follows untrusted data from where it enters to where it can do damage.

- **Source:** where untrusted data enters, such as `request.args`, a form field, a header or a message queue.
- **Sink:** where that data becomes dangerous, such as `execute()` for SQL, `subprocess.run(shell=True)` or an HTML template without escaping.
- **Sanitiser:** something that makes the data safe on the way, such as a query parameter, an allow list or proper escaping.

A finding means tainted data reached a sink without passing a sanitiser. Here is the exact pattern from Kartik's search endpoint:

```python
from flask import Flask, jsonify, request
import psycopg

app = Flask(__name__)


@app.get("/courses/search")
def search_courses():
    term = request.args.get("q", "")
    with psycopg.connect("dbname=courses") as conn:
        rows = conn.execute(
            f"SELECT id, title FROM courses WHERE title ILIKE '%{term}%'"
        ).fetchall()
    return jsonify(rows)
```

*`app/search.py` before the fix. The search term from the URL goes straight into the SQL text.*

![Taint analysis on the search endpoint. A yellow source node, request.args.get of q, flows to a tainted variable, term holds user input. From there one path goes to built into SQL text with an f-string, then to a black node, sink reached at conn.execute, which is a finding. The other path goes to passed as a parameter with a percent s placeholder, then to a grey node, no finding, the driver escapes the value.](../images/security-devsecops-sast/1796026515887-567510425.png)

*The same input is a bug or not depending on whether it reaches the SQL text or travels as a parameter.*

---

## 4. Running Semgrep and Writing a Rule

Semgrep Community Edition is open source, fast and supports more than 30 languages. Run it from the repository root with a ready made ruleset from the Semgrep Registry:

```bash
semgrep scan --config p/python --error
```

*`p/python` is a registry ruleset. `--error` sets a non zero exit code when there are findings, which is what fails a CI job.*

On Kartik's repository the result looked roughly like this. The text is trimmed, and rule counts change as the registry grows:

```plaintext
┌─────────────────┐
│ 1 Code Finding  │
└─────────────────┘

    app/search.py
   ❯❯❱ python.flask.security.injection.tainted-sql-string.tainted-sql-string
          Detected user input used to manually construct a SQL string. This is usually
          bad practice because manual construction could accidentally result in a SQL
          injection. ...

           12┆ f"SELECT id, title FROM courses WHERE title ILIKE '%{term}%'"
```

The fix is to send the value as a parameter so the database driver handles it safely:

```python
    with psycopg.connect("dbname=courses") as conn:
        rows = conn.execute(
            "SELECT id, title FROM courses WHERE title ILIKE %s",
            (f"%{term}%",),
        ).fetchall()
```

*psycopg sends the query text and the value separately, so input like `' OR 1=1 --` is treated as a search string, not SQL.*

Registry rules are generic. Teams also write rules for their own frameworks and past mistakes. This taint rule catches the exact pattern that hurt Kartik's team:

```yaml
rules:
  - id: course-sql-from-request
    mode: taint
    languages: [python]
    severity: ERROR
    message: Request data reaches the SQL text. Pass it as a query parameter instead.
    pattern-sources:
      - pattern: flask.request.args.get(...)
    pattern-sinks:
      - patterns:
          - pattern: $CONN.execute($QUERY, ...)
          - focus-metavariable: $QUERY
```

*`rules.yml`. `focus-metavariable` makes only the first argument of `execute` a sink, so the safe parameter tuple does not trigger it.*

---

## 5. Tools You Will Meet

| Tool | Languages | Notes |
|---|---|---|
| Semgrep CE | 30 plus languages | Open source, YAML rules, very fast on PRs |
| CodeQL | C and C++, C#, Go, Java, Kotlin, JavaScript, TypeScript, Python, Ruby, Swift and more | Deep data flow; free for public GitHub repos, paid Code Security for private ones |
| SonarQube | Most mainstream languages | Server or Cloud editions, quality gates in PRs |
| Bandit | Python | Simple, free, good first step for Python teams |
| gosec | Go | Free, checks Go specific issues |
| SpotBugs with Find Security Bugs | Java | Free plugin for Maven and Gradle builds |
| Snyk Code, Checkmarx, Veracode | Many | Commercial platforms with dashboards and support |

> **Note**
> 
> Pick one fast tool for every PR and, if budget allows, one deeper tool. Two well tuned scanners beat five noisy ones that developers learn to ignore.

---

## 6. SAST in the Pipeline

A scanner only helps if it runs automatically and its result matters. This GitHub Actions workflow runs Semgrep on every PR, reporting only findings the PR introduces, and runs CodeQL for deeper analysis.

```yaml
name: sast
on:
  pull_request:
    branches: [main]
  push:
    branches: [main]
permissions:
  contents: read
  security-events: write
jobs:
  semgrep:
    runs-on: ubuntu-24.04
    container:
      image: semgrep/semgrep:latest
    steps:
      - uses: actions/checkout@v5
        with:
          fetch-depth: 0
      - run: git config --global --add safe.directory "$GITHUB_WORKSPACE"
      - if: github.event_name == 'pull_request'
        run: |
          BASE=$(git merge-base "origin/${GITHUB_BASE_REF}" HEAD)
          semgrep scan --config p/python --config rules.yml --baseline-commit "$BASE" --error
      - if: github.event_name == 'push'
        run: semgrep scan --config p/python --config rules.yml --error
  codeql:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - uses: github/codeql-action/init@v4
        with:
          languages: python
          queries: security-extended
      - uses: github/codeql-action/analyze@v4
        with:
          category: "/language:python"
```

*`.github/workflows/sast.yml`. `--baseline-commit` hides findings that already existed on main, so a PR fails only for what it adds. `security-events: write` lets CodeQL upload results to the Security tab.*

Then make the `semgrep` job a required status check in the branch ruleset, so a red result really blocks the merge.

![SAST in the pipeline, in two rows. First row: pull request, a developer pushes. Semgrep scans for new findings only, in yellow. CodeQL runs deeper data flow analysis, in yellow. Second row: results appear in the PR with line, rule and fix hint. A required check where high severity findings block the merge. Clean merge, fixed before production, in black.](../images/security-devsecops-sast/1796026517537-890163631.png)

*Findings appear while the author still remembers the code, and high severity ones stop the merge.*

---

## 7. Kartik's Rollout, Done Properly

Kartik knew that a scanner that blocks every PR on day one gets switched off by day three. So the rollout was gradual.

1. **Baseline:** ran `p/python` once on the whole repository and got 41 findings.
2. **Triage:** fixed the 9 real injection and secret issues first, marked 17 as false positives with a reason, and ticketed the rest.
3. **New code only:** enabled `--baseline-commit` so PRs failed only for findings they introduced.
4. **Custom rule:** added the `course-sql-from-request` rule from the audit report.
5. **Block:** made the Semgrep job a required check, blocking only ERROR severity at first.
6. **Teach:** spent 30 minutes with the developers on sources, sinks and parameterised queries.

Six weeks later a new developer opened a PR for a report export feature that built a SQL filter from a query string. The Semgrep check went red within 90 seconds, pointed at the line and suggested a parameter. The developer fixed it before any reviewer looked. Nobody had to pay a researcher or an auditor to find it.

> 💡 **What changed**
> 
> The developers did not suddenly become security experts. Kartik put the knowledge of a security reviewer into rules that run on every PR, tuned them until people trusted them, and made the important ones block the merge.

---

## 8. Common Myths

**✅ Pros**

- Reality: SAST finds code level bugs; you still need DAST, SCA and reviews.
- Reality: tuned rules and new code only scanning keep noise low enough to trust.
- Reality: fast tools like Semgrep scan a typical service in a minute or two.
- Reality: zero findings may mean the rules do not cover your framework.

**❌ Cons**

- Myth: if SAST passes, the app is secure.
- Myth: SAST is so noisy that developers will always ignore it.
- Myth: SAST is too slow to run on every pull request.
- Myth: zero findings means zero vulnerabilities.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Blocking on every finding from day one | Hundreds of old issues fail every PR | Baseline, then block new high severity findings |
| Running SAST only nightly | Bugs are found after merge, when context is lost | Run on every PR, deep scans nightly |
| Ignoring false positives quietly | Developers stop trusting the tool | Mark them with a reason and tune the rule |
| Using only default rules | Framework specific bugs are missed | Add custom rules from past incidents |
| Treating SAST as a tick box | Reports pile up and nobody fixes them | Make one team own triage with a weekly review |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is SAST? | Static analysis of source code, white box, early in the SDLC |
| SAST versus DAST? | Code at rest versus running app, exact line versus runtime context |
| How does taint analysis work? | Sources, sinks, sanitisers, data flow |
| How do you handle false positives? | Triage, suppress with reason, tune rules, baseline |
| How would you roll out SAST to 20 teams? | Start in report mode, block new high findings, required check |

#### A weak answer and a strong one

> SAST is a tool that scans code for vulnerabilities. We run SonarQube in our pipeline.

> SAST analyses source code without running it, using taint analysis to follow untrusted input from sources like request parameters to sinks like SQL execute. In my last team we ran Semgrep on every PR with a baseline so only new findings failed, added a custom rule after a SQL injection report, and made the job a required check. CodeQL ran deeper scans. It caught a new injection bug within weeks, before review even started.

The strong answer explains how SAST works, how noise was controlled and how results actually blocked risky code.

---

## 11. Try This Today

About 20 minutes, free, on any machine with Python 3.

- **Install:** `pipx install semgrep`, or use the `semgrep/semgrep` Docker image.
- **Vulnerable app:** save the `app/search.py` code from section 3 into a new folder.
- **Scan:** run `semgrep scan --config p/python --error` and read the finding.
- **Fix:** change the query to use a `%s` parameter and scan again until it is clean.
- **Rule:** save the custom rule as `rules.yml` and run `semgrep scan --config rules.yml` against both versions.

---

## 12. Key Takeaways

- SAST analyses source code without running it and points to the exact file and line.
- Taint analysis follows untrusted input from sources to sinks and checks for sanitisers.
- Run a fast scanner on every PR, report only new findings, and make high severity results a required check.
- Tune rules and handle false positives openly, or developers stop trusting the tool.
- SAST is one layer; it works with SCA, secret scanning and DAST, not instead of them.
- Next up is **DAST**, which attacks the running application from the outside to find what code scanning cannot see.
