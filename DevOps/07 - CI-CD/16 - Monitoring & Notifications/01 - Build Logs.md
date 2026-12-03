# Build Logs

*CI/CD › Monitoring & Notifications*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-build-logs

Krishna was a backend engineer at a quick commerce startup in Hyderabad. The team merged about 140 pull requests a week, and every one ran a GitHub Actions workflow with unit tests, integration tests and a Docker build. For a month, roughly one build in four failed for no clear reason. The habit became "just rerun it". Some pull requests needed three or four reruns before they turned green.

Nobody read the logs properly because nobody wanted to. A failed integration job produced about 6,800 lines. Developers scrolled to the bottom, saw `Error: Process completed with exit code 1`, shrugged and clicked rerun. Krishna added up the wasted time one Friday: around 25 minutes per failure, more than 40 failures a week, close to 17 developer hours lost to waiting.

The answer was sitting in the logs the whole time, at line 2,141. This lesson shows how Krishna found it, and how to make build logs that tell you the problem in under a minute.

![Map of this topic. A black header node reads Build Logs and points to six parts. What a log holds, steps, output and exit codes. Readable logs, groups, annotations and summaries. Where logs live, in GitHub Actions, GitLab and Jenkins. Secrets and debug, masking and debug reruns. Reading a failure, the first error and not the last line. Krishna's flaky build, plus interview questions.](../images/ci-cd-build-logs/1796023370225-968383615.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Build Log Really Is

> 💡 **In one line**
> 
> A build log is the timestamped record of everything a pipeline job printed while it ran: each step's commands, their standard output and errors, and the exit code that decided whether the job passed or failed.

The pipeline itself does not understand your tests or your compiler. It runs a command and watches the exit code. Zero means success, anything else means failure. The log is the only place where the *reason* for that exit code is written down.

That makes the build log your first debugging tool in CI/CD, just like application logs are in production. A team that reads build logs well fixes failures in minutes. A team that does not ends up rerunning and hoping.

---

## 2. How a Log Line Is Made

![Path of one log line from top to bottom. A step runs a command such as npm test or docker build. The tool writes raw text to stdout and stderr. The runner processes each line, adding timestamps and masking secrets, highlighted in yellow. The lines are streamed to the server for a live view in the browser. Finally the log is stored with the run, shown in black, and stays searchable until retention ends.](../images/ci-cd-build-logs/1796023371068-581952070.png)

*The runner sits between your tool and the log you read, which is why masking and timestamps happen there.*

On GitHub Actions, the raw log for a step looks like this when you download it. Every line gets a UTC timestamp, and lines starting with `##[` are runner markers.

```plaintext
2026-11-28T09:14:01.2031455Z ##[group]Run ./scripts/ci-test.sh
2026-11-28T09:14:01.2033012Z env:
2026-11-28T09:14:01.2033870Z   DATABASE_URL: ***
2026-11-28T09:14:01.2101994Z ##[endgroup]
2026-11-28T09:14:09.8840211Z FAIL tests/cart.int.test.ts
2026-11-28T09:14:09.8851100Z   connect ECONNREFUSED 127.0.0.1:5432
2026-11-28T09:14:31.6620417Z ##[error]Process completed with exit code 1.
```

Notice `DATABASE_URL: ***`. The runner replaced a secret value with stars before the line ever reached the server.

---

## 3. Where Logs Live in Each Tool

|  | GitHub Actions | GitLab CI | Jenkins |
|---|---|---|---|
| Where you read it | Actions tab, per job and step | Job page in the pipeline view | Console Output of a build |
| From the terminal | gh run view --log | glab ci trace | curl the consoleText URL |
| Debug switch | ACTIONS_STEP_DEBUG set to true | CI_DEBUG_TRACE set to "true" | set -x in sh steps, pipeline log level |
| Collapsible sections | ::group:: and ::endgroup:: | section_start and section_end markers | stage view and the Timestamper plugin |
| Retention | 90 days by default, configurable | Set by instance and project settings | buildDiscarder with logRotator |

For GitHub Actions, the retention for logs and artifacts is set in repository or organisation settings. Public repositories can keep them from 1 to 90 days and private ones up to 400 days. If you need logs for longer, for audits for example, ship them somewhere else, which section 8 covers.

---

## 4. Reading a Failed Log the Smart Way

The bottom of a failed log almost always says the same useless thing: exit code 1. The real cause is usually the **first** error, because everything after it is fallout. Start from the terminal instead of the browser.

```bash
gh run list --workflow ci.yml --status failure --limit 3
```

*Lists the last three failed runs of the ci workflow. Run it inside the repository folder.*

```plaintext
STATUS  TITLE                    WORKFLOW  BRANCH         EVENT         ID           ELAPSED  AGE
X       Add cart expiry job      ci        feat/cart-ttl  pull_request  19845831977  6m12s    about 14 minutes ago
X       Fix coupon rounding      ci        fix/coupon     pull_request  19845102466  5m58s    about 2 hours ago
X       Bump axios               ci        deps/axios     pull_request  19843977015  6m03s    about 5 hours ago
```

```bash
gh run view 19845831977 --log-failed > failed.log
grep -n -m1 -E "ECONNREFUSED|Error:|FAIL" failed.log
```

*`--log-failed` prints only the steps that failed. `grep -m1` stops at the first match.*

```plaintext
2141:test	Integration tests	2026-11-28T09:14:09.8851100Z   connect ECONNREFUSED 127.0.0.1:5432
```

Each line from `--log-failed` starts with the job name and step name, separated by tabs, then the timestamp. Line 2,141 said the tests could not reach Postgres on port 5432. That was Krishna's flaky build in one line.

- **ECONNREFUSED:** nothing was listening on that port yet. Think startup order, a missing service or a wrong host.
- **ETIMEDOUT or 403 from a registry:** network or rate limiting, not your code.
- **Killed or exit code 137:** the process ran out of memory and the kernel killed it.
- **No space left on device:** the runner disk is full, often from large Docker layers.

---

## 5. Making Logs Easy to Read

Good logs are designed, just like good code. GitHub Actions understands a few workflow commands printed to standard output, and Krishna used three of them in the test script.

```bash
#!/usr/bin/env bash
set -euo pipefail

mkdir -p reports

echo "::group::Tool versions"
node --version
npm --version
echo "::endgroup::"

echo "::group::Integration tests"
start=$(date +%s)
status=0
npx jest --ci --reporters=default --reporters=jest-junit 2>&1 | tee reports/test-output.log || status=$?
echo "::endgroup::"
duration=$(( $(date +%s) - start ))

result="Passed"
if [ "$status" -ne 0 ]; then
  result="Failed"
  first_error=$(grep -m1 -E "ECONNREFUSED|Error:" reports/test-output.log || true)
  echo "::error title=Integration tests failed::${first_error:-open the Integration tests group}"
fi

{
  echo "### Integration tests"
  echo ""
  echo "| Result | Duration |"
  echo "| --- | --- |"
  echo "| ${result} | ${duration}s |"
} >> "$GITHUB_STEP_SUMMARY"

exit "$status"
```

*scripts/ci-test.sh, checked with shellcheck.*

- **set -euo pipefail:** stops on the first failing command, treats unset variables as errors and makes a pipe fail if any part fails. Without `pipefail`, `jest | tee` would report success because `tee` succeeded.
- **::group:: and ::endgroup:::** fold noisy output into a collapsible section, so the log opens on what matters.
- **::error title=...:::** creates an annotation. It appears on the run summary page and the pull request checks, so nobody has to open the log to see the first error.
- **$GITHUB_STEP_SUMMARY:** is a file the runner gives each step. Markdown written to it shows up as a neat report on the run page.
- **tee reports/test-output.log:** keeps a copy of the output as a file that can be uploaded as an artifact.

> **Note**
> 
> Annotations also accept a file and line, for example `::error file=src/cart.ts,line=42::Total is negative`. GitHub then marks that exact line in the pull request diff.

---

## 6. Debug Logging and Secrets

Sometimes the normal log is not enough. On GitHub Actions you can rerun only the failed jobs with extra runner and step detail.

```bash
gh run rerun 19845831977 --failed --debug
```

*Reruns the failed jobs with debug logging. The same option exists in the browser as Enable debug logging on the rerun dialog.*

For permanent debug output, create a repository variable or secret called `ACTIONS_STEP_DEBUG` with the value `true`, and `ACTIONS_RUNNER_DEBUG` for runner diagnostics. Turn them off afterwards, because debug logs are long.

Debug mode and secrets need care. Masking works by replacing known secret values with `***`, so it has limits:

- **Transformed secrets:** a secret that is base64 encoded or split across lines no longer matches, so it prints in clear text.
- **Values created at run time:** a token you fetch during the job is not a known secret. Mask it yourself with `echo "::add-mask::$TOKEN"` before anything prints it.
- **set -x:** prints every command with its expanded arguments. Never leave it on around commands that use credentials.
- **GitLab CI_DEBUG_TRACE:** prints the content of every variable available to the job. GitLab's own docs warn about this, so use it only in protected, private projects and switch it off quickly.

---

## 7. Krishna's Flaky Build, Fixed Properly

The first error pointed at Postgres. The workflow started a Postgres service container, but tests began the moment the container existed, not when the database was ready. On a busy runner Postgres took a few extra seconds to start, and about one build in four lost the race.

![Troubleshooting flow in two rows. Top row from left to right: the build fails with a red check on the PR, then look at failed steps only with log-failed, then find the first error and not the last line, highlighted in yellow. Bottom row: if still unclear, a debug rerun, then fix the cause with no blind rerun, in yellow, and finally improve the log by grouping and annotating, shown in black.](../images/ci-cd-build-logs/1796023372026-831825222.png)

*A repeatable way to go from a red check to a real fix.*

```yaml
name: ci

on:
  pull_request:
  push:
    branches: [main]

permissions:
  contents: read

jobs:
  test:
    runs-on: ubuntu-24.04
    timeout-minutes: 20
    services:
      postgres:
        image: postgres:17
        env:
          POSTGRES_PASSWORD: postgres
        ports:
          - 5432:5432
        options: >-
          --health-cmd "pg_isready -U postgres"
          --health-interval 5s
          --health-timeout 5s
          --health-retries 10
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1
        with:
          persist-credentials: false
      - uses: actions/setup-node@949feb2413d6458794dcd2491c4babbbce0c15c1
        with:
          node-version: 24
          cache: npm
      - run: npm ci
      - name: Integration tests
        env:
          DATABASE_URL: postgres://postgres:postgres@localhost:5432/postgres
          JEST_JUNIT_OUTPUT_DIR: reports
        run: ./scripts/ci-test.sh
      - name: Upload test report
        if: failure()
        uses: actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9
        with:
          name: test-report
          path: reports/
          retention-days: 14
```

*.github/workflows/ci.yml, checked with actionlint and yamllint. Actions are pinned to commit SHAs as covered in Secure Pipelines.*

1. **Health check on the service:** the `--health-cmd` options make the runner wait until `pg_isready` succeeds before any step starts.
2. **A time limit:** `timeout-minutes: 20` stops a hung job from burning runner minutes for hours. The default is 360 minutes.
3. **Grouped and annotated output:** the script folds noise away and raises the first error as an annotation.
4. **Evidence on failure only:** `if: failure()` uploads the full output and JUnit report for 14 days, without storing reports for every green build.

The week after the change, the failure rate on the integration job fell from about 25% to under 1%. The few failures left were real test failures, and the annotation showed the reason on the pull request itself. Reruns stopped being a habit.

> 💡 **The mindset**
> 
> A rerun that turns green has not fixed anything. It has only hidden the evidence. Every flaky failure is a real bug, in the test, the pipeline or the environment, and the log is where it confesses.

---

## 8. Keeping Logs Beyond the Retention Window

Build logs are deleted when retention ends. For audits, compliance or long term failure trends, copy what you need somewhere permanent.

- **Save a full run log:** `gh run view 19845831977 --log > run-19845831977.log` writes every job's log to a file.
- **Upload reports as artifacts:** JUnit XML and coverage files are smaller and more useful than raw logs, and tools can parse them.
- **Send to central logging:** teams forward CI logs to the same stack as their applications, such as Loki, Elasticsearch or CloudWatch Logs, using a final step or a webhook consumer.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: the first error explains the failure; the last line only reports it.
- Reality: masking only hides values it knows, in the exact form it knows.
- Reality: a few groups and one annotation make a 6,000 line log usable.
- Reality: a flaky build is a bug with evidence in the log.

**❌ Cons**

- Myth: the answer is at the bottom of the log.
- Myth: GitHub masks secrets, so printing them is harmless.
- Myth: long logs are unreadable, so nobody can fix that.
- Myth: if a rerun passes, the problem is gone.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rerunning without reading | The real cause keeps costing time every week | Read the first error, then decide |
| Piping into tee without pipefail | A failing test step shows as passed | Start scripts with set -euo pipefail |
| Leaving debug logging on | Huge logs and a higher chance of leaking values | Use a one time debug rerun |
| Printing env to debug | Secrets in transformed form appear in clear text | Print only the variable names you need |
| No job timeout | A hung step burns up to six hours of runner time | Set timeout-minutes on every job |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| A build fails. How do you debug it? | Failed steps only, first error, classify it, debug rerun if needed, fix the cause |
| How are secrets kept out of logs? | Masking of known values, add-mask for run time values, limits with encoding, avoid set -x |
| How do you handle a flaky build? | Find the pattern in logs, fix readiness or test isolation, never normalise reruns |
| How long are CI logs kept? | Retention settings per tool, and shipping logs elsewhere for audits |
| What does exit code 137 mean? | The process was killed, usually out of memory |

#### A weak answer and a strong one

> I open the log, look at the error at the bottom and rerun the job if it looks random.

> I pull only the failed steps with gh run view --log-failed and search for the first error, because the last line is just the exit code. Once I saw ECONNREFUSED on port 5432 in one in four runs, so I added a pg_isready health check to the service container and the flakiness went away. I also annotate the first error so it shows on the pull request.

---

## 11. Try This Today

Use any public repository of your own with GitHub Actions on the free plan. About 30 minutes.

- **Install the CLI:** `brew install gh` or your package manager, then `gh auth login`.
- **Find failures:** run `gh run list --status failure --limit 5` and open one with `--log-failed`.
- **Design the log:** add one `::group::`, one `::notice::` and a line to `$GITHUB_STEP_SUMMARY` in a workflow step, push, and look at the run page.
- **Check your scripts:** run `shellcheck` on every script your pipeline calls, and add `set -euo pipefail` where it is missing.

---

## 12. Key Takeaways

- A build log records every step's output and the exit code that decided pass or fail.
- Look for the first error, not the last line, and pull only failed steps from the terminal.
- Groups, annotations and step summaries turn thousands of lines into a short story.
- Masking has limits; mask run time values and keep debug logging short lived.
- A passing rerun hides a bug; fix the cause the log points to.
- Next up is **Pipeline Status**, which covers run states, required checks and badges so everyone knows when main is red.
