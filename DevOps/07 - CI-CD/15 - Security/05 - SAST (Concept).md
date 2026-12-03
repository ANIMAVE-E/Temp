# SAST (Concept)

*CI/CD › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-sast-concept

Ayaan ran the build and deploy pipeline for an online pharmacy startup in Pune. Nine developers maintained a Flask API that served about 1.8 lakh customers, with 31,000 lines of Python behind it. One Tuesday morning an email arrived from a bug bounty researcher. The medicine search box on the website was open to SQL injection. By typing a crafted search term, the researcher had listed every table name in the production database, including `patients` and `prescriptions`.

The culprit was one line of code that built a SQL query with a Python f-string. The team paid a ₹50,000 bounty, rotated the database password and spent four working days reading every query in the codebase by hand. They found six more lines just like it. The CTO asked Ayaan one question in the post incident review: how do we catch the next one before it is merged, not after a stranger finds it? The answer was a scanner that reads code the way a careful reviewer would, on every pull request.

![Map of this topic. A black header node called SAST (Concept) points to six parts. What it is, reading code for flaws. The pipeline gate, block new findings. How it works, sources, sinks and taint. Triage and tuning, fix, suppress or refine. The tools, Semgrep, Bandit and CodeQL. Interview questions, what they really ask.](../images/ci-cd-sast-concept/1796025187554-295294264.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What SAST Is

> 💡 **In one line**
> 
> Static Application Security Testing, or SAST, analyses your own source code without running it and reports patterns that lead to security bugs, such as SQL injection, command injection, hard coded secrets and unsafe deserialisation, together with the file and line where they occur.

The word **static** is the key. The app is never started. The scanner reads files, builds a model of the code and checks that model against rules. That is why SAST can run in seconds on a pull request, long before anything is deployed.

The previous topic, dependency scanning, looked for known vulnerabilities in other people's packages. SAST looks at the code your team writes, where no advisory database will ever have an entry. Ayaan's f-string query was a brand new bug in a private repo. Only a tool that reads that repo could find it.

---

## 2. How a SAST Scanner Finds a Bug

![How a SAST scanner works, in two rows. First row: source code files in the repo, then a parser that builds a syntax tree and data flow model, then rules and taint tracking that follow source to sink paths, highlighted yellow. Second row: a finding with file, line and CWE, highlighted yellow, then a PR comment or SARIF upload, then a build gate that passes or fails, shown in black.](../images/ci-cd-sast-concept/1796025189270-183348901.png)

*The scanner never runs the app. It reasons about how data moves through the code.*

Most modern SAST tools work in three stages.

- **Parse:** the code is turned into an abstract syntax tree, so `cursor.execute(query)` becomes a function call node with an argument, not just text. This is why SAST is smarter than `grep`.
- **Match patterns:** simple rules flag risky calls outright, for example `subprocess.run(..., shell=True)` or `yaml.load` without a safe loader.
- **Track taint:** deeper rules follow data from a **source**, such as `request.args`, to a **sink**, such as `cursor.execute`. If no **sanitiser** sits in between, the path is reported.

Each finding usually carries a **CWE** ID, the common name for that class of weakness. SQL injection is CWE-89, OS command injection is CWE-78 and cross site scripting is CWE-79. Using CWE IDs lets you map findings to the OWASP Top 10 and to audit checklists.

---

## 3. The Bug, Seen Through a Scanner

Here is a trimmed version of the search endpoint that leaked.

```python
import sqlite3
from flask import Flask, request, jsonify

app = Flask(__name__)


@app.get("/api/search")
def search():
    term = request.args.get("q", "")
    conn = sqlite3.connect("pharmacy.db")
    cur = conn.cursor()
    query = f"SELECT id, name, price FROM medicines WHERE name LIKE '%{term}%'"
    cur.execute(query)
    return jsonify(cur.fetchall())
```

*app/search.py before the fix. The user's text goes straight into the SQL string.*

Bandit is a free SAST tool for Python from the PyCQA project. Ayaan ran it on the whole app folder.

```bash
pip install bandit
bandit -r app/ -ll
```

*-r scans the folder recursively. -ll shows only medium and high severity issues.*

On Ayaan's laptop the relevant part of the output looked like this; your version numbers and line counts will differ.

```plaintext
>> Issue: [B608:hardcoded_sql_expressions] Possible SQL injection vector through string-based query construction.
   Severity: Medium   Confidence: Low
   CWE: CWE-89 (https://cwe.mitre.org/data/definitions/89.html)
   Location: app/search.py:12:12
11	    cur = conn.cursor()
12	    query = f"SELECT id, name, price FROM medicines WHERE name LIKE '%{term}%'"
13	    cur.execute(query)

--------------------------------------------------

Code scanned:
	Total lines of code: 31042
	Total lines skipped (#nosec): 0

Run metrics:
	Total issues (by severity):
		Undefined: 0
		Low: 0
		Medium: 7
		High: 2
```

Seven medium findings matched the seven bad queries. The two high findings were `subprocess` calls with `shell=True` in an invoice script. Four days of manual reading, found in under a minute.

The fix is a parameterised query. The database driver sends the value separately from the SQL, so the input can never change the query's structure.

```python
@app.get("/api/search")
def search():
    term = request.args.get("q", "")
    conn = sqlite3.connect("pharmacy.db")
    cur = conn.cursor()
    cur.execute(
        "SELECT id, name, price FROM medicines WHERE name LIKE ?",
        (f"%{term}%",),
    )
    return jsonify(cur.fetchall())
```

*The ? placeholder is filled by the driver. PostgreSQL drivers such as psycopg use %s in the same way.*

---

## 4. The Tools and Their Commands

| Tool | Languages | Cost | Typical command |
|---|---|---|---|
| Semgrep Community Edition | 30 plus languages, custom YAML rules | Free, open source CLI | semgrep scan --config p/python --error |
| Bandit | Python only | Free, open source (PyCQA) | bandit -r app/ -ll |
| CodeQL | Java, C#, Python, JS/TS, Go, C/C++ and more | Free for public GitHub repos; private repos need GitHub Code Security | Runs via github/codeql-action |
| SonarQube | Many languages, plus code quality | Community Build is free; security depth grows in paid editions | sonar-scanner |
| gosec | Go only | Free, open source | gosec ./... |
| SpotBugs with Find Security Bugs | Java and other JVM languages | Free, open source | Maven or Gradle plugin |

Semgrep is a good first choice for a mixed team because one CLI covers Python, JavaScript, Java and Go, and its rules are short YAML files you can read. Ayaan started with the public registry rule packs.

```bash
semgrep scan --config p/python --config p/owasp-top-ten --error app/
```

*--config can be repeated. --error makes the command exit with code 1 when anything is found, which is what fails a CI job.*

```plaintext
┌──────────────────┐
│ 9 Code Findings  │
└──────────────────┘

    app/search.py
   ❯❯❱ python.lang.security.audit.formatted-sql-query.formatted-sql-query
          Detected possible formatted SQL query. Use parameterized queries instead.

           13┆ cur.execute(query)

Ran 412 rules on 186 files: 9 findings.
```

Rule names and counts change as the registry is updated, so treat this output as an example of the shape, not exact text.

#### Writing your own rule

Registry rules know common frameworks. They do not know your team's own helpers. Ayaan's codebase had a wrapper called `db.raw()` that ran any SQL string, and a custom rule caught every f-string passed to it or to `execute`.

```yaml
rules:
  - id: no-fstring-sql
    languages: [python]
    severity: ERROR
    message: SQL built with an f-string. Pass user values as query parameters instead.
    metadata:
      cwe: "CWE-89: SQL Injection"
    pattern-either:
      - pattern: $CUR.execute(f"...", ...)
      - pattern: db.raw(f"...", ...)
```

*.semgrep/no-fstring-sql.yml. f"..." matches any f-string, and the trailing ... matches any further arguments.*

```bash
semgrep scan --config .semgrep/ --error app/
```

A rule written after an incident is one of the most valuable things a team can own. The same mistake cannot quietly come back six months later when a new developer joins.

---

## 5. Putting SAST in the Pipeline

A scanner that only runs on Ayaan's laptop protects nobody. The goal is to run fast checks early and deeper checks later.

![Where SAST runs, in two rows. First row: the editor with a Semgrep or Sonar plugin, then a pre commit hook with fast local rules, then the pull request with a diff aware scan, highlighted yellow. Second row: the main branch with a full scan and SARIF upload, then a nightly deep scan with CodeQL data flow analysis, then a security dashboard of open findings and owners, shown in black.](../images/ci-cd-sast-concept/1796025190526-160321390.png)

*Fast feedback near the developer, deeper analysis on main, one place to track everything.*

```yaml
name: sast

on:
  pull_request:
  push:
    branches: [main]

permissions:
  contents: read
  security-events: write

jobs:
  semgrep:
    runs-on: ubuntu-latest
    container:
      image: semgrep/semgrep
    steps:
      - uses: actions/checkout@v5
        with:
          fetch-depth: 0
      - name: Scan only new code on pull requests
        if: github.event_name == 'pull_request'
        run: semgrep scan --config p/python --config .semgrep/ --baseline-commit "${{ github.event.pull_request.base.sha }}" --error
      - name: Full scan on main
        if: github.event_name == 'push'
        run: semgrep scan --config p/python --config .semgrep/ --sarif --output semgrep.sarif
      - name: Upload results to code scanning
        if: github.event_name == 'push'
        uses: github/codeql-action/upload-sarif@v4
        with:
          sarif_file: semgrep.sarif
```

*.github/workflows/sast.yml*

- **--baseline-commit:** reports only findings introduced since the base commit of the pull request. Old findings do not block new work, but nothing new slips in.
- **fetch-depth: 0:** fetches full history so the base commit exists in the runner.
- **SARIF:** Static Analysis Results Interchange Format, a standard JSON format. GitHub, GitLab, Azure DevOps and SonarQube can all read it.
- **security-events: write:** the permission the SARIF upload step needs to publish results to the repository's code scanning alerts.

> **Note**
> 
> On GitLab, adding `include: - template: Jobs/SAST.gitlab-ci.yml` to `.gitlab-ci.yml` turns on GitLab's built in SAST analyzers, which are based on Semgrep for most languages.

---

## 6. Triage: False Positives and Suppressions

SAST guesses about runtime behaviour from code, so it will be wrong sometimes. A finding on a query built from a fixed list of column names, never from user input, is a **false positive**. A real bug the tool missed is a **false negative**. Both exist, and a healthy team handles them on purpose.

| Situation | What to do | How |
|---|---|---|
| Real bug | Fix it in the same pull request | Parameterise, validate input, use a safe API |
| False positive on one line | Suppress that line with a reason | # nosemgrep: rule-id or # nosec B608 plus a comment in the PR |
| Rule is noisy across the repo | Tune or disable the rule centrally | Exclude it in config and record the decision |
| Test code or generated code | Exclude the folder | .semgrepignore or bandit --exclude tests |
| Real bug, but fix is large | Track it with an owner and date | Open an issue linked to the finding |

> 💡 **Precision beats coverage**
> 
> A scanner with 300 noisy rules that developers learn to ignore is worse than one with 40 rules everyone trusts. Start small, keep the false positive rate low, and add rules when they earn their place.

---

## 7. Ayaan's Rollout and the Payoff

1. **Baseline:** run Bandit and Semgrep locally and record the counts: 9 findings that matter, 2 of them high.
2. **Fix the known bugs:** parameterise the seven queries and replace `shell=True` with an argument list.
3. **Encode the lesson:** add the `no-fstring-sql` rule to `.semgrep/` in the repo.
4. **Gate new code:** add the workflow with `--baseline-commit` so pull requests fail only on new findings.
5. **Report on main:** upload SARIF so open findings show in the repository's Security tab.
6. **Review monthly:** look at every suppression and every disabled rule, and remove the ones that are no longer needed.

The PR scan took about 40 seconds. In the next two months it blocked three new injection bugs, each fixed by the author within the same day. When the startup's yearly penetration test came round, the testers reported zero injection findings in the API. Ayaan forwarded the report to the CTO with one line: the next f-string never got merged.

---

## 8. Common Myths

**✅ Pros**

- Reality: SAST finds code level bugs; logic flaws, broken access control and misconfiguration need review and DAST too.
- Reality: diff aware PR scans run in seconds, so speed is rarely a real reason to skip SAST.
- Reality: a tuned rule set with a low false positive rate is what keeps developers using it.
- Reality: free tools like Semgrep CE, Bandit and gosec give real protection from day one.

**❌ Cons**

- Myth: a clean SAST scan means the app is secure.
- Myth: SAST is too slow to run on every pull request.
- Myth: turning on every available rule gives the best protection.
- Myth: SAST only makes sense with an expensive enterprise product.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Failing the build on every old finding | Day one is all red and the check gets disabled | Use a baseline so only new findings block PRs |
| Blanket nosec or nosemgrep | Real bugs hide behind lazy suppressions | Suppress one rule on one line with a written reason |
| Scanning only on main | Bugs are found after merge, when fixing costs more | Scan every pull request, report fully on main |
| Treating SAST as the only check | Auth and logic bugs pass straight through | Combine SAST with SCA, DAST and code review |
| Never writing custom rules | Team specific mistakes keep returning | Turn each incident into a rule in the repo |

---

## 10. Interview Questions on This Topic

SAST questions come up in DevSecOps, platform and senior DevOps interviews, often next to SCA and DAST.

| Question | What a strong answer includes |
|---|---|
| What is SAST? | Analysing source code without running it, for patterns and tainted data flows |
| SAST vs DAST vs SCA? | Own code at rest, running app from outside, third party packages |
| What are source, sink and sanitiser? | Where untrusted data enters, where it becomes dangerous, what makes it safe |
| How do you handle false positives? | Line level suppression with reason, rule tuning, regular review of exceptions |
| How do you add SAST to a legacy repo? | Baseline existing findings, block only new ones, fix old ones over time |

#### A weak answer and a strong one

> SAST is a tool like SonarQube that scans code for vulnerabilities. We run it in Jenkins.

> SAST analyses our own source code without executing it. It builds a syntax tree and tracks tainted data from sources like request parameters to sinks like SQL execution. We run Semgrep on every pull request in diff aware mode so only new findings fail the build, and upload SARIF from main to GitHub code scanning. After a SQL injection incident I wrote a custom rule that bans f-strings in queries, and it blocked three new cases in two months. We pair it with SCA and DAST because SAST cannot see runtime config or access control logic.

The strong answer explains the mechanism, how the gate works without blocking everyone, and where SAST stops, with a real result.

---

## 11. Try This Today

This takes about 30 minutes and needs only Python 3 on your machine.

- **Install the tools:** `python3 -m venv sast-lab && . sast-lab/bin/activate && pip install bandit semgrep flask`
- **Write a vulnerable file:** copy the first search endpoint above into `app/search.py`.
- **Scan it twice:** run `bandit -r app/ -ll` and `semgrep scan --config p/python app/`, and compare what each one reports.
- **Add your own rule:** save the `no-fstring-sql` rule and run `semgrep scan --config .semgrep/ app/`.
- **Fix and rescan:** switch to the parameterised query and rescan until both tools are quiet. Then push to a free public GitHub repo with the workflow above.

---

## 12. Key Takeaways

- SAST reads your own source code without running it and points to the exact file and line of risky patterns.
- Taint tracking follows untrusted data from sources to sinks, which is how injection bugs are found.
- Semgrep, Bandit, CodeQL, SonarQube and gosec cover most stacks, and several are free.
- Scan every pull request in diff aware mode, upload SARIF from main, and tune rules to keep noise low.
- SAST cannot see runtime behaviour, so it works alongside SCA, DAST and human review.
- Next up is **DAST (Concept)**, which tests the running application from the outside the way an attacker would.
