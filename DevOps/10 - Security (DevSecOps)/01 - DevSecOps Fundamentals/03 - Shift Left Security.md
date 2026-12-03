# Shift Left Security

*Security (DevSecOps) › DevSecOps Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-shift-left-security

Veer was a DevOps engineer at a quick commerce startup in Hyderabad that delivered groceries in 15 minutes across four cities. Every year the Diwali sale brought about six times the normal traffic, so the company froze big changes two weeks before it. Twenty three days before the sale, an outside firm finished its yearly penetration test. The report had 31 findings, and two were critical: a SQL injection in the order search API, and an old JSON Web Token library with a known flaw.

The SQL injection sat in code written seven months earlier by a developer who had since left. Nobody remembered why the query was built by hand. The same pattern had been copied into three more services. Fixing, testing and redeploying four services took nine days, and the last fix went out one day before the freeze. Veer spent most of those nights on calls. The CTO estimated the effort at about ₹14 lakh of engineering time, plus a lot of stress.

The painful part was that the bug was simple. A one line check could have flagged it the day it was written, in the editor, in about two seconds. That gap between when a problem is created and when it is found is exactly what shift left security closes.

![Map of this topic. A black header node reads Shift Left Security and points to six parts. The core idea, find it where it is cheap. A Semgrep rule, catching SQL injection. Why late fixes hurt, context, people and deadlines. Veer's sale freeze, 9 days before Diwali. Layers of checks, editor to production. Interview questions, what they really ask.](../images/security-devsecops-shift-left-security/1796026168715-865262425.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Shift Left Means

> 💡 **In one line**
> 
> Shift left security means moving security checks to the earliest possible point in the delivery process, into the editor, the commit and the pull request, so that problems are found by the person who wrote them, minutes after they were written.

Draw the delivery process as a line from left to right: plan, code, build, test, release, operate. Traditionally security checks lived on the right, near release or after it. Shifting left means moving them towards the start of that line.

- **Earlier:** the check runs as close as possible to the moment the problem is created.
- **Faster:** feedback comes in seconds or minutes, while the developer still remembers the code.
- **Automated:** checks run on every change by default, not when someone remembers to ask.
- **Owned by the author:** the person who wrote the code gets the finding and fixes it.

Shift left does not mean throwing away later checks. Penetration tests, staging scans and production monitoring still matter. It means those later checks should find fewer, harder problems, because the simple ones were already caught on the left.

---

## 2. Why Late Fixes Cost So Much

The same SQL injection costs very different amounts depending on when it is found. The code fix is identical. Everything around it changes.

| Where it is found | Who finds it | What the fix involves | Typical time |
|---|---|---|---|
| In the editor | The author, from a plugin | Change one line before saving | Seconds |
| In the pull request | CI scan, seen by the author | One more commit on the same branch | Minutes |
| In staging | DAST or QA | New ticket, context switch, retest | Hours to days |
| In a pen test | Outside testers | Find the owner, relearn the code, fix copies | Days to weeks |
| In production | Attackers or researchers | Incident, forensics, customer notices | Weeks, plus damage |

Three things grow as you move right. **Context** fades, so someone has to relearn the code. **People** move on, as Veer found. **Copies** multiply, because a bad pattern that is never flagged gets reused. That is why a bug that would have taken two seconds in the editor took nine days.

> Every week a bug lives, it collects more copies, more dependants and fewer people who remember it.

---

## 3. Layers of Checks, From Editor to Production

Shift left is not one tool. It is a set of small checks placed at each step, each one fast enough that developers do not try to avoid it.

![Six places where checks run, in two rows. First row, left to right, all yellow: the editor with a plugin, in seconds. The pre-commit hook on the laptop, in seconds. The pull request with CI scans, in minutes. Second row, left to right: build and image scans, in minutes. Staging with DAST, in hours. And a black final node, production, where problems are found by others, after weeks.](../images/security-devsecops-shift-left-security/1796026169580-963298224.png)

*The yellow layers on the left are where shift left puts most of its effort.*

| Layer | What runs there | Example tools | Can it be skipped? |
|---|---|---|---|
| Editor | SAST hints while typing | Semgrep extension, SonarQube for IDE | Yes, it only advises |
| Pre-commit hook | Secrets and fast SAST on changed files | pre-commit with gitleaks and Semgrep | Yes, with --no-verify |
| Pull request | SAST, dependency and IaC scans | Semgrep, Trivy, Dependabot, CodeQL | No, if marked as a required check |
| Build | Container image scans | Trivy, Grype | No, it is in the pipeline |
| Staging | DAST on a running app | ZAP | No, if it gates promotion |

The first two layers give the fastest feedback but can be bypassed. The pull request layer is the one you can enforce. A good setup runs the same rules in all three, so the editor and hook warn early and the pull request makes sure nothing slips past.

---

## 4. Writing a Rule for Veer's Bug

Here is the kind of code the pen test found, simplified. It builds SQL with an f-string, so a phone number like `' OR '1'='1` changes the query itself.

```python
import psycopg


def find_orders(conn: psycopg.Connection, phone: str):
    with conn.cursor() as cur:
        cur.execute(f"SELECT id, total FROM orders WHERE phone = '{phone}'")
        return cur.fetchall()
```

*app/orders.py, the vulnerable version*

Semgrep is a free, open source static analysis tool. Its rules look like the code they match, which makes them easy for developers to read and write. Veer wrote this rule and saved it in the repository.

```yaml
rules:
  - id: python-sql-built-from-string
    languages: [python]
    severity: ERROR
    message: SQL is built from a string. Pass values as query parameters instead.
    pattern-either:
      - pattern: $CUR.execute(f"...")
      - pattern: $CUR.execute("..." % ...)
      - pattern: $CUR.execute("..." + ...)
      - pattern: $CUR.execute("...".format(...))
```

*rules/sql.yml*

- **$CUR:** a metavariable that matches any object, so `cur`, `cursor` or `db` all match.
- **f"...":** matches any f-string, whatever is inside it.
- **pattern-either:** matches if any one of the patterns matches, covering f-strings, % formatting, + and .format().
- **severity: ERROR:** marks this as a blocking finding in the team's policy.

```bash
semgrep scan --config rules/ --error app/
```

*Run the custom rules on the app folder. --error makes the command exit with code 1 when anything is found.*

```plaintext
┌────────────────┐
│ 1 Code Finding │
└────────────────┘

    app/orders.py
    ❯❯❱ rules.python-sql-built-from-string
          SQL is built from a string. Pass values as query parameters instead.

            6┆ cur.execute(f"SELECT id, total FROM orders WHERE phone = '{phone}'")

Ran 1 rule on 18 files: 1 finding.
```

*Trimmed output from Semgrep 1.x on a laptop. Your file counts will differ.*

The fix is to let the database driver handle the value. With psycopg, the placeholder is `%s` and the values go in a separate tuple.

```python
import psycopg


def find_orders(conn: psycopg.Connection, phone: str):
    with conn.cursor() as cur:
        cur.execute("SELECT id, total FROM orders WHERE phone = %s", (phone,))
        return cur.fetchall()
```

*app/orders.py, fixed. The rule no longer matches because the first argument is a plain string.*

---

## 5. Pre-commit: Checks Before the Commit Exists

The `pre-commit` framework runs hooks on the files you are about to commit. Veer added two: gitleaks for secrets and Semgrep with the team's rules.

```yaml
repos:
  - repo: https://github.com/gitleaks/gitleaks
    rev: v8.21.2
    hooks:
      - id: gitleaks
  - repo: https://github.com/semgrep/pre-commit
    rev: v1.97.0
    hooks:
      - id: semgrep
        args: ["--config", "rules/", "--error", "--skip-unknown-extensions"]
```

*.pre-commit-config.yaml in the repository root*

```bash
pip install pre-commit
pre-commit install
git commit -m "Add order search"
```

*pre-commit install adds a git hook once per clone. After that, every git commit runs the hooks on staged files.*

```plaintext
Detect hardcoded secrets.................................................Passed
semgrep..................................................................Failed
- hook id: semgrep
- exit code: 1

    app/orders.py
    ❯❯❱ rules.python-sql-built-from-string
```

*Trimmed terminal output. The commit is not created until the hook passes.*

> **Note**
> 
> Pin hook versions with rev and update them on purpose with pre-commit autoupdate. Unpinned or very old hooks either break suddenly or miss new problems.

---

## 6. The Pull Request Gate: Only New Findings

Hooks can be skipped, so the same rules run in CI. The trick that makes developers accept this gate is **diff aware scanning**: the pull request fails only for problems it introduces, not for the hundreds of old ones already in the code base.

![Pull request flow from top to bottom. A developer pushes a branch and opens a PR. A Semgrep scan runs, compared with main. A yellow decision asks: new HIGH finding in this PR? If yes, the check fails and shows the file, line and fix, and an arrow labelled fix and push goes back to the developer. If no, a black node says merge allowed, with old issues tracked apart.](../images/security-devsecops-shift-left-security/1796026170313-821307298.png)

*Old findings go to a backlog. New ones block the merge.*

```yaml
name: sast
on:
  pull_request:
permissions:
  contents: read
jobs:
  semgrep:
    runs-on: ubuntu-24.04
    container:
      image: semgrep/semgrep:1.97.0
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0
      - run: git config --global --add safe.directory "$GITHUB_WORKSPACE"
      - name: Scan only what this PR changes
        run: >-
          semgrep scan --config rules/ --config p/python --error
          --baseline-commit "origin/${{ github.base_ref }}"
```

*.github/workflows/sast.yml*

- **fetch-depth: 0:** fetches full history so the base branch exists for comparison.
- **--baseline-commit:** reports only findings that are new compared with that commit.
- **p/python:** adds a maintained public rule pack on top of the team's own rules.
- **Required check:** in branch protection, mark `semgrep` as required so the merge button stays locked until it passes.

Dependencies need the same treatment. Dependabot opens pull requests when a library has a known vulnerability or a newer version, which would have caught Veer's old JWT library months earlier.

```yaml
version: 2
updates:
  - package-ecosystem: pip
    directory: "/"
    schedule:
      interval: weekly
    open-pull-requests-limit: 5
```

*.github/dependabot.yml*

Keep the left side pleasant to use, or people will route around it. Aim for scans under two minutes on a pull request, block only on HIGH and CRITICAL at first, and allow a suppression only with a reason, for example `# nosemgrep: python-sql-built-from-string` plus a comment in the pull request explaining why.

---

## 7. Veer's Sale Freeze, Replayed Properly

After Diwali, Veer rolled out shift left in steps over five weeks, one service at a time.

1. **Write rules for real bugs first:** the SQL rule above, plus a rule for disabled JWT signature checks.
2. **Scan everything once:** 214 existing findings went into a backlog with owners and due dates instead of blocking anyone.
3. **Turn on the pull request gate:** diff aware Semgrep and Trivy, marked as required checks on `main`.
4. **Add the early layers:** pre-commit hooks in every repository and the Semgrep extension in the team's editor setup guide.
5. **Turn on Dependabot:** weekly updates, limited to five open pull requests per repository.
6. **Review monthly:** look at false positives, slow scans and the backlog trend with the squad champions.

> 💡 **What changed**
> 
> In March a new developer wrote an order export query with an f-string. The editor underlined it, the developer ignored it, and the pre-commit hook stopped the commit four seconds later. The fix took one line. The next yearly pen test found no SQL injection at all, and the Diwali freeze that year passed without a single security fire drill.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Failing PRs on every old finding | Nobody can merge, the gate gets switched off | Use diff aware scans and a separate backlog |
| Relying only on editor plugins and hooks | They are optional and easy to skip | Repeat the same rules as a required PR check |
| Turning on every rule pack at once | Floods of false positives, trust is lost | Start small with rules for real bugs, then grow |
| Slow scans in the PR | Developers wait, then complain, then bypass | Keep PR scans to a couple of minutes |
| Silent suppressions | Real issues hidden with no record | Require a rule id and a written reason |
| Dropping later checks | Runtime and logic flaws go unseen | Keep DAST, pen tests and monitoring on the right |

---

## 9. Common Myths

**✅ Pros**

- Reality: shift left adds later checks to earlier ones; pen tests and monitoring still run.
- Reality: fast, diff aware checks save developer time compared with late rework.
- Reality: tools find common patterns; design reviews and threat models still need people.
- Reality: shift right, meaning runtime monitoring and testing in production, complements shift left.

**❌ Cons**

- Myth: shift left means removing security checks near release.
- Myth: shift left just pushes the security team's work onto developers.
- Myth: a SAST tool in the pipeline finds every security bug.
- Myth: once you shift left, watching production for attacks is unnecessary.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does shift left security mean? | Checks moved earlier, into editor, commit and PR, fast feedback to the author |
| Why is it cheaper to fix bugs early? | Context is fresh, the author is available, no copies or dependants yet |
| How do you add SAST to an old code base? | Baseline existing findings, block only new ones with diff aware scans |
| Pre-commit hooks or CI checks? | Both; hooks give fast feedback, required CI checks enforce |
| What is shift right? | Runtime monitoring, DAST and testing in production that complement early checks |

#### A weak answer and a strong one

> Shift left means doing security testing earlier in the SDLC.

> Shift left means moving checks to where problems are created, so the author gets feedback in seconds or minutes. I use the same Semgrep and gitleaks rules in three places: the editor, a pre-commit hook and a required pull request check, because the first two can be skipped. On an old code base I baseline existing findings and block only new ones with --baseline-commit. In my last team that caught an f-string SQL query at commit time instead of in the yearly pen test.

The strong answer explains why, names layers and tools, handles the old code problem and ends with a real result.

---

## 11. Try This Today

Everything here is free and runs locally with Python 3 and pipx in about 20 minutes.

```bash
pipx install semgrep
pipx install pre-commit
mkdir -p shift-lab/rules shift-lab/app && cd shift-lab || exit
git init -q
```

*Then copy the rule from section 4 into rules/sql.yml and the vulnerable function into app/orders.py.*

- **Step 1:** run `semgrep scan --config rules/ --error app/` and confirm it finds the f-string query.
- **Step 2:** change the query to use `%s` with a parameter tuple and run the scan again until it passes.
- **Step 3:** add the pre-commit config from section 5, run `pre-commit install`, put the bad line back and try to commit it.
- **Step 4:** write one new rule of your own, for example one that flags `subprocess.run(..., shell=True)`, and test it on a sample file.

---

## 12. Key Takeaways

- Shift left means checking for security problems where they are created, with feedback to the author in seconds or minutes.
- Late fixes cost more because context fades, people move on and bad patterns get copied.
- Run the same rules in the editor, a pre-commit hook and a required pull request check.
- On existing code, baseline old findings and block only new ones with diff aware scanning.
- Shift left adds to later checks like DAST, pen tests and monitoring; it does not replace them.
- Next up is **Secure SDLC**, which places these checks inside every phase of the software development life cycle, from requirements to operations.
