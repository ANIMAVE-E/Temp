# Pipeline Timeout

*CI/CD › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-pipeline-timeout

Rehan had moved from backend lead to the only DevOps role at a payroll SaaS company in Noida. The team of 22 developers used GitHub Actions on a private organisation with 3,000 included minutes a month. On the 11th of the month, GitHub sent an email: the included minutes were used up, and the account was now paying for every extra minute. Nobody had changed anything big.

Rehan opened the usage report and found the reason in five minutes. Nine pull request runs from the previous week had each run for exactly 6 hours before GitHub cancelled them. Each job started the API in the background and then waited for it with a loop that had no limit. The API crashed on startup because of a missing variable, so the loop waited until GitHub's 360 minute ceiling. Nine runs at 360 minutes is 3,240 minutes, more than the whole month's allowance, burned on jobs that were broken in the first minute. Developers had just assumed CI was slow that week.

![Map of this topic. A black header node reads Pipeline Timeout and points to six parts. Hung or slow, two different problems. Common hangs, prompts, waits and open handles. Platform limits, 6 hours and 60 minutes. Right sized limits, at job, step and command level. Reading the log, the last line and timestamps. And interview questions, what they really ask.](../images/ci-cd-pipeline-timeout/1796025773423-635079337.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Pipeline Timeout Really Is

> 💡 **In one line**
> 
> A pipeline timeout is the CI system stopping a job or step because it ran longer than its allowed time, and it is either a safety net doing its job or a sign that something is hung or too slow.

A timeout is not a bug by itself. It is a symptom. Behind every timeout there is one of two problems. A **hung** job is stuck waiting for something that will never happen: a prompt nobody answers, a service that never starts, a test process that never exits. A **slow** job is doing real work, just more of it than the limit allows.

The fixes are completely different. Raising the limit helps a slow job but turns a hung job into a longer, more expensive hung job. So the first question is always: was it stuck, or was it working?

---

## 2. Timeout Limits on Each Platform

Every CI system has a ceiling, and most teams never set their own limit below it.

| Platform | Default or maximum | How you set your own |
|---|---|---|
| GitHub Actions, GitHub hosted runner | Job stops at 360 minutes (6 hours) | timeout-minutes on the job or on a step |
| GitHub Actions, self hosted runner | Job can run for days | timeout-minutes on the job or on a step |
| GitLab CI/CD | Project setting, 60 minutes by default | timeout: keyword per job, capped by the runner's limit |
| Jenkins | No limit unless you add one | timeout step or options block in the Jenkinsfile |
| Any shell step | No limit | The timeout command from coreutils |

Notice the problem. The GitHub default is 6 hours. If your tests normally take 7 minutes, a hang costs you 50 times the normal run before anything stops it. That is exactly what happened to Rehan.

---

## 3. Layers of Timeouts

Good pipelines set limits at several levels, each one tighter than the one above it. The innermost limit should catch a problem first, because it gives the clearest error.

![Layers of timeouts from outer to inner. At the top in grey, the platform limit, 6 hours on hosted runners. Then the job timeout-minutes, for the whole job, for example 20. Then the step timeout-minutes, for one step, for example 10. Then, highlighted in yellow, the command timeout, such as timeout 60s, which exits with code 124. At the bottom in black, tool flags such as curl --max-time and kubectl --timeout.](../images/ci-cd-pipeline-timeout/1796025774317-956828420.png)

*Each layer catches what the one inside it missed. The inner ones fail fastest with the clearest message.*

```yaml
name: ci

on:
  pull_request:

permissions:
  contents: read

concurrency:
  group: ci-${{ github.ref }}
  cancel-in-progress: true

jobs:
  test:
    runs-on: ubuntu-latest
    timeout-minutes: 20
    env:
      CI: true
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm
      - name: Install dependencies
        timeout-minutes: 5
        run: npm ci
      - name: Start API in the background
        run: npm run start:test > api.log 2>&1 &
      - name: Wait for API
        timeout-minutes: 2
        run: ./scripts/wait-for.sh localhost 3000 60
      - name: Integration tests
        timeout-minutes: 10
        run: npx jest --ci
      - name: Show API log on failure
        if: failure()
        run: tail -n 50 api.log
```

*A 20 minute job limit, tighter step limits, a bounded wait and old runs cancelled when a new commit arrives.*

- **timeout-minutes: 20 on the job:** the whole job can never run more than 20 minutes, instead of 360.
- **timeout-minutes on steps:** a hung install or wait fails in its own step, so the log points straight at it.
- **concurrency with cancel-in-progress:** when a developer pushes again, the older run for that branch is cancelled instead of finishing for nothing.
- **CI: true:** many tools, including Jest and npm, read this and avoid interactive or watch modes.
- **Show API log on failure:** if anything times out, the job prints what the background API said, which is usually the real cause.

---

## 4. Reading a Timed Out Job

When GitHub stops a job at its limit, the log ends with lines like these:

```plaintext
Error: The job running on runner GitHub Actions 7 has exceeded the maximum execution time of 360 minutes.
Error: The operation was canceled.
```

That message tells you nothing about the cause. The cause is in the lines just before it. Turn on timestamps in the log view, or download the raw log, and look for two things: the **last line printed** and the **gap** between it and the cancellation.

![A diagnosis flow. A black node, job hit its limit, open the raw log. It leads to a yellow node, read the last line and timestamps and decide whether it is hung or slow. That splits into two branches. Hung, no output for minutes. Slow, output keeps moving. Both lead to a black node: fix the cause, then set a tight limit.](../images/ci-cd-pipeline-timeout/1796025775299-191200900.png)

*A long silent gap means hung. Steady output until the end means slow.*

In Rehan's case the raw log made it obvious. The wait step printed nothing for almost six hours:

```plaintext
2026-11-04T09:12:41.2210Z ##[group]Run until curl -sf http://localhost:3000/health; do sleep 2; done
2026-11-04T09:12:41.2214Z ##[endgroup]
2026-11-04T15:12:07.9031Z ##[error]The job running on runner GitHub Actions 7 has exceeded the maximum execution time of 360 minutes.
```

> **Note**
> 
> If the last line is not enough, re-run the job with debug logging. In GitHub Actions, choose Re-run jobs and tick Enable debug logging, or set the repository secret ACTIONS_STEP_DEBUG to true. Add set -x to shell steps to print each command before it runs.

---

## 5. The Usual Hangs: Prompts, Waits and Open Handles

#### Waits with no limit

A loop like `until curl -sf localhost:3000/health; do sleep 2; done` is fine when the service starts. When it crashes, the loop runs forever. Always give a wait a deadline and a clear error.

```bash
#!/usr/bin/env bash
set -euo pipefail

host="$1"
port="$2"
limit="${3:-60}"
deadline=$((SECONDS + limit))

until (echo > "/dev/tcp/${host}/${port}") 2>/dev/null; do
  if (( SECONDS >= deadline )); then
    echo "Timed out after ${limit}s waiting for ${host}:${port}" >&2
    exit 1
  fi
  sleep 2
done

echo "${host}:${port} is accepting connections after ${SECONDS}s"
```

*scripts/wait-for.sh: waits for a TCP port, but never longer than the limit you pass. It uses bash's built in /dev/tcp, so no extra tools are needed.*

With the API crashing, the job now fails in one minute instead of six hours:

```plaintext
Run ./scripts/wait-for.sh localhost 3000 60
Timed out after 60s waiting for localhost:3000
Error: Process completed with exit code 1.
```

#### Commands waiting for input

CI has no keyboard, so a command waiting for an answer waits until the timeout. Common culprits and their non interactive forms:

| Hangs on | Non interactive form |
|---|---|
| apt-get install asking to continue, or tzdata asking for a region | DEBIAN_FRONTEND=noninteractive apt-get install -y |
| git asking for a username and password | GIT_TERMINAL_PROMPT=0, so it fails fast instead |
| ssh asking to trust a new host or for a password | ssh -o BatchMode=yes with known_hosts prepared |
| A test runner starting in watch mode | CI=true, or jest --ci |

#### Processes that never exit

The second problem in Rehan's repo appeared once the API was fixed. Jest finished all tests, then sat there, because a test opened a Redis connection and never closed it:

```plaintext
Tests:       148 passed, 148 total
Time:        94.312 s
Jest did not exit one second after the test run has completed.

This usually means that there are asynchronous operations that weren't stopped in your tests. Consider running Jest with `--detectOpenHandles` to troubleshoot this issue.
```

The right fix is closing the connection in an `afterAll` hook. Run `npx jest --detectOpenHandles` locally to find it. Jest's `--forceExit` flag makes the job pass, but it hides the leak, so use it only as a temporary measure.

---

## 6. Slow Jobs: Finding Where the Minutes Go

If the log shows steady progress right up to the limit, the job is slow, not stuck. Look at each step's duration in the run summary and attack the biggest one.

| Where the time goes | Typical fix |
|---|---|
| Downloading dependencies every run | Cache them, for example cache: npm in setup-node |
| One huge test job | Split tests into parallel shards with a matrix |
| Docker builds from scratch | Layer caching and a better Dockerfile order |
| Old runs finishing after a new push | concurrency with cancel-in-progress |
| Small runner for heavy work | A larger runner only for that job |

Only after the slow part is fixed should you look at the limit again. A slow job with a bigger timeout is still a slow job that every developer waits for.

---

## 7. Choosing the Right Timeout Value

A useful rule: look at how long successful runs take, and set the limit at about two to three times the slow end. If integration tests usually take 6 to 8 minutes, 20 minutes leaves room for a busy day but stops a hang quickly.

Inside a step, wrap a single risky command with `timeout`. It sends SIGTERM when time runs out and returns exit code 124, which you can tell apart from a normal failure. You can try it in any Linux shell:

```bash
timeout 5s sleep 30; echo "exit code: $?"
```

```plaintext
exit code: 124
```

On GitLab the same layered idea looks like this. The job limit cannot go past the runner's own maximum.

```yaml
integration-tests:
  stage: test
  image: node:22
  timeout: 20m
  script:
    - npm ci
    - timeout 10m npx jest --ci
```

*A 20 minute job limit, with the test command itself capped at 10 minutes.*

```plaintext
ERROR: Job failed: execution took longer than 20m0s seconds
```

---

## 8. Rehan's Month, Fixed Properly

1. **Found the pattern:** the usage report showed nine runs at exactly 360 minutes, all on the same workflow.
2. **Read the raw log:** the last line was the unbounded `until curl` loop, followed by six silent hours.
3. **Fixed the real cause:** added the missing variable for the test API and printed `api.log` on failure so startup errors show up.
4. **Bounded every wait:** replaced the loop with `wait-for.sh` and a 60 second limit.
5. **Fixed the second hang:** closed the Redis client in `afterAll` so Jest exits on its own.
6. **Set limits everywhere:** a 20 minute job limit, step limits and `cancel-in-progress` on every workflow through a shared template.

The next month, the team used about 1,900 minutes. The longest failed run took 4 minutes, and its log said exactly why.

> 💡 **What changed**
> 
> The limits did not make anything faster. They made failures cheap and honest. A broken job now fails in about a minute with a clear message, instead of quietly eating six hours and the month's budget.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: raising the limit only helps jobs that are slow, not jobs that are hung.
- Reality: the hosted runner default is 6 hours, far longer than most jobs need.
- Reality: a silent gap in the log almost always means a hang.
- Reality: tight limits make failures cheaper and faster to debug.

**❌ Cons**

- Myth: when a job times out, just double the timeout.
- Myth: the CI platform already has sensible timeouts.
- Myth: a timeout tells you nothing, so you have to guess.
- Myth: strict timeouts cause more failures and annoy developers.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No timeout-minutes on jobs | A hang runs for 6 hours and burns minutes | Set a job limit of 2 to 3 times a normal run |
| Wait loops with no deadline | A crashed service means an endless loop | Use a wait script with a limit and an error |
| Commands that can prompt | The job waits for input that never comes | Use -y, BatchMode, CI=true and similar flags |
| Using --forceExit as the fix | Leaked connections stay hidden | Find open handles and close them |
| Not printing background logs | The real error is never seen | Tail the service log on failure |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| A CI job times out. How do you debug it? | Raw log, last line, timestamps, hung versus slow, debug logging |
| What is the default job timeout in GitHub Actions? | 360 minutes on hosted runners; set timeout-minutes per job and step |
| How do you stop a job waiting for a service forever? | Bounded wait with a deadline, health checks, print service logs |
| What does exit code 124 mean? | The coreutils timeout command stopped the process |
| How do you choose a timeout value? | About 2 to 3 times a normal successful run, tighter at step level |

#### A weak answer and a strong one

> If the pipeline times out I increase the timeout so it has enough time to finish.

> First I check whether the job was hung or slow by reading the last log line and the timestamps. A long silent gap means it was waiting on something, like a prompt, a service that never started or a process that never exits, so I fix that and add a bounded wait. If it was slow, I find the longest step and cache, shard or cancel old runs. Then I set job and step limits at about two to three times a normal run.

The strong answer separates hung from slow, names real causes and ends with limits that make the next failure cheap.

---

## 11. Try This Today

Make a job hang and catch it, in a free public GitHub repository, in about 15 minutes.

- **Create a hang:** add a workflow step that runs `until curl -sf http://localhost:9999; do sleep 2; done` with `timeout-minutes: 2` on the step.
- **Watch it stop:** push, wait two minutes and read how the log shows the timeout and the silent gap.
- **Fix it:** replace the loop with a bounded wait like `wait-for.sh` using a 20 second limit, and see it fail in 20 seconds with a clear message.
- **Bonus:** run `timeout 3s sleep 10; echo $?` in any Linux shell and confirm the 124 exit code.

---

## 12. Key Takeaways

- A timeout is a symptom. First decide if the job was hung or just slow.
- GitHub hosted jobs run up to 6 hours by default, so always set timeout-minutes on jobs and risky steps.
- The last log line and the timestamp gap before the cancel point to the cause.
- Most hangs are unbounded waits, interactive prompts or processes that never exit.
- Set limits at about 2 to 3 times a normal run, tighter on the inside, using timeout and tool flags.
- Next up is **Runner Issues**, which covers jobs stuck in the queue, offline runners and runners that run out of disk or memory.
