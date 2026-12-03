# Scripts in CI/CD

*Scripting › DevOps Scripting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-scripts-in-cicd

Saanvi was the DevOps engineer at a payroll software company in Pune with about 1,200 business customers. Their GitHub Actions workflow had grown to 180 lines, most of it shell commands pasted straight into `run:` blocks. Nobody could run those commands on a laptop, and every change meant pushing a commit and waiting 14 minutes to see whether it worked.

On a Thursday evening the pipeline went fully green, and Slack said the release was live. It was not. The deploy step ran `kubectl rollout status deployment/api | tee rollout.log`. The rollout timed out because the new image could not reach the database, but `tee` exited with 0, and the step had no `pipefail`. For 35 minutes, customers saw half the pods failing their salary slip downloads while the dashboard said everything was fine. The fix that night was manual. The real fix took Saanvi a week, and it is what this lesson teaches.

![Map of this topic. A black header node, Scripts in CI/CD, points to six parts. How runners run it, covering shell flags and exit codes. A safe script header, set -euo pipefail. Scripts out of YAML, moved into a scripts folder. Talk to the pipeline, with outputs and summaries. Secrets and retries, with masking and timeouts. And interview questions, what they really ask.](../images/scripting-scripts-in-cicd/1796034202757-67051352.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Scripts in CI/CD Really Means

> 💡 **In one line**
> 
> Scripts in CI/CD are the shell files your pipeline calls to build, test, deploy and check software, where each script's exit code tells the pipeline whether to move on or stop.

A pipeline tool like GitHub Actions, GitLab CI or Jenkins is mostly a scheduler. It decides *when* things run and on which machine. The real work, building an image, running a migration, waiting for a rollout, is done by commands. Those commands live either inline in YAML or in script files in your repository.

The pipeline understands exactly one thing about your commands: the **exit code**. Zero means success, anything else means failure. Every good habit in this lesson comes back to making that one number honest.

---

## 2. How a CI Runner Executes Your Script

When a job starts, the runner checks out your code, reads the workflow file and runs each step in a fresh shell process. The flags that shell starts with decide how errors are handled, and they differ between tools.

![Flow from top to bottom. A git push to main triggers the workflow. The runner reads the YAML and picks the next step. The shell starts with flags such as bash -eo pipefail, highlighted in yellow. Your script runs, for example ./scripts/deploy.sh. Then two outcomes: exit code 0, shown in black, means the step is green and the next step runs. Exit code not 0, shown in yellow, means the job is red and later steps are skipped.](../images/scripting-scripts-in-cicd/1796034203410-513240408.png)

*The runner only looks at the exit code of the last process in the step.*

| CI setup | How your lines run | Stops on first error | pipefail by default |
|---|---|---|---|
| GitHub Actions, Linux, no shell key | bash -e {0} | Yes | No |
| GitHub Actions, shell: bash | bash --noprofile --norc -eo pipefail {0} | Yes | Yes |
| Jenkins sh step | /bin/sh -xe, which is dash on Ubuntu | Yes | No |
| GitLab CI script lines | Each line is checked by the runner | Yes, per line | Depends on the shell |

This table explains Saanvi's green failure. Without an explicit `shell: bash`, GitHub Actions does not turn on `pipefail`, so a pipe returns the exit code of its last command. `tee` succeeded, so the step succeeded. Rather than memorising every default, put the safety flags inside the script itself. Then it behaves the same on every runner and on your laptop.

---

## 3. Move Logic Out of YAML Into a scripts Folder

Inline `run:` blocks are fine for one or two commands. Once a step needs conditions, loops or cleanup, move it into a file. A common layout looks like this:

```plaintext
api/
├── .github/workflows/deploy.yml
├── Dockerfile
├── scripts/
│   ├── build.sh
│   ├── deploy.sh
│   └── smoke.sh
└── src/
```

*The workflow stays short. Each script does one job and can be run locally.*

Here is Saanvi's new workflow. It is 50 lines instead of 180, and every step calls a script.

```yaml
name: deploy-api

on:
  push:
    branches: [main]

permissions:
  contents: read
  packages: write

jobs:
  deploy:
    runs-on: ubuntu-24.04
    timeout-minutes: 20
    defaults:
      run:
        shell: bash
    steps:
      - uses: actions/checkout@v4

      - name: Lint scripts
        run: shellcheck scripts/*.sh

      - name: Log in to GHCR
        run: echo "$GH_TOKEN" | docker login ghcr.io -u "$GITHUB_ACTOR" --password-stdin
        env:
          GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}

      - name: Build and push image
        id: build
        run: ./scripts/build.sh
        env:
          REGISTRY: ghcr.io/example-org

      - name: Deploy to staging
        run: ./scripts/deploy.sh
        env:
          APP_ENV: staging
          IMAGE: ${{ steps.build.outputs.image }}
          KUBECONFIG_DATA: ${{ secrets.STAGING_KUBECONFIG }}

      - name: Smoke test
        timeout-minutes: 3
        run: ./scripts/smoke.sh https://staging.example.com/healthz
```

*`defaults.run.shell: bash` turns on pipefail for every step. `timeout-minutes` stops a hung job from burning runner minutes. The image name flows from the build step to the deploy step through `steps.build.outputs.image`.*

- **permissions:** gives the built in `GITHUB_TOKEN` only what the job needs: read the code and push packages.
- **Lint scripts first:** ShellCheck catches unquoted variables and typos in seconds, before any build minutes are spent.
- **env per step:** each script gets its inputs as environment variables, so the same script works in staging and prod with different values.

> **Note**
> 
> Scripts need the executable bit in Git. If someone commits from Windows and the bit is lost, the step fails with exit code 126 and *Permission denied*. Fix it once with `git update-index --chmod=+x scripts/deploy.sh` and commit.

---

## 4. A Pipeline Ready Script Header

Every script that runs in CI should start the same way. Here is the deploy script that replaced Saanvi's broken inline step.

```bash
#!/usr/bin/env bash
set -euo pipefail

: "${APP_ENV:?APP_ENV must be set}"
: "${IMAGE:?IMAGE must be set}"
: "${KUBECONFIG_DATA:?KUBECONFIG_DATA must be set}"

workdir="$(mktemp -d)"
trap 'rm -rf "$workdir"' EXIT

log() { printf '%s [%s] %s\n' "$(date -u +%H:%M:%S)" "$APP_ENV" "$*"; }

printf '%s' "$KUBECONFIG_DATA" | base64 -d > "$workdir/kubeconfig"
export KUBECONFIG="$workdir/kubeconfig"

log "rolling out $IMAGE"
kubectl -n "$APP_ENV" set image deployment/api api="$IMAGE"

if ! kubectl -n "$APP_ENV" rollout status deployment/api --timeout=180s 2>&1 | tee rollout.log; then
  echo "::error title=Rollout failed::deployment/api in $APP_ENV did not become ready"
  kubectl -n "$APP_ENV" rollout undo deployment/api
  exit 1
fi

log "rollout complete"
```

*scripts/deploy.sh: required inputs are checked up front, the temporary kubeconfig is always deleted, and a failed rollout is undone and reported.*

| Line | Why it matters in CI |
|---|---|
| set -e | Stop at the first failing command instead of carrying on |
| set -u | Treat a missing variable as an error, such as a secret that was never added |
| set -o pipefail | A pipe fails if any part fails, so tee cannot hide an error |
| : "${APP_ENV:?...}" | Fail in the first second with a clear message if an input is missing |
| trap '...' EXIT | Clean up temp files and credentials even when the script fails |
| if ! cmd \| tee file | Handle the failure yourself: annotate, roll back, then exit 1 |

Run it on a laptop without inputs and it fails fast with a clear message. This is the output from bash 5 on Ubuntu 24.04:

```bash
./scripts/deploy.sh; echo "exit code: $?"
```

```plaintext
./scripts/deploy.sh: line 4: APP_ENV: APP_ENV must be set
exit code: 1
```

---

## 5. Talking Back to the Pipeline

GitHub Actions reads a few special files and log lines. Scripts can use them to pass values, show summaries and highlight errors. The build script uses most of them.

```bash
#!/usr/bin/env bash
set -euo pipefail

: "${REGISTRY:?REGISTRY must be set}"
sha="${GITHUB_SHA:-$(git rev-parse HEAD)}"
image="$REGISTRY/api:${sha:0:7}"

echo "::group::docker build $image"
docker build --pull -t "$image" .
echo "::endgroup::"

docker push "$image"

echo "image=$image" >> "${GITHUB_OUTPUT:-/dev/null}"
{
  echo "### Build"
  echo "| Image | Commit |"
  echo "|---|---|"
  echo "| $image | ${sha:0:7} |"
} >> "${GITHUB_STEP_SUMMARY:-/dev/null}"
```

*scripts/build.sh: the `${GITHUB_OUTPUT:-/dev/null}` pattern lets the same script run locally, where those variables do not exist.*

| Mechanism | What it does | Example |
|---|---|---|
| $GITHUB_OUTPUT | Sets a step output that later steps can read | echo "image=$image" >> "$GITHUB_OUTPUT" |
| $GITHUB_ENV | Sets an environment variable for all later steps | echo "RELEASE=v42" >> "$GITHUB_ENV" |
| $GITHUB_STEP_SUMMARY | Adds Markdown to the run's summary page | A table of image and commit |
| ::error:: | Shows a red annotation on the run | echo "::error::health check failed" |
| ::group:: and ::endgroup:: | Folds noisy output into a collapsible section | Wrap docker build logs |
| ::add-mask:: | Hides a value in all later log lines | Mask a token fetched at runtime |

GitLab and Jenkins have their own versions, such as dotenv report artifacts in GitLab and `env` or `writeFile` in Jenkins. The idea is the same: scripts print plain text, and the pipeline tool turns some of it into structure.

---

## 6. Secrets, Retries and Timeouts

#### Secrets

Pass secrets as environment variables on the step that needs them, never as command line arguments, because arguments are visible to other processes in `ps`. GitHub masks registered secrets in logs, but it cannot mask a value you derived from one, such as a base64 decoded file. Avoid `set -x` in any script that touches secrets, because it prints every expanded command.

#### Retries with backoff

Networks blip and new pods take a few seconds to become ready. A smoke test should retry a few times with a growing wait, and then fail loudly.

```bash
#!/usr/bin/env bash
set -euo pipefail

url="${1:?usage: smoke.sh URL}"

retry() {
  local attempts=$1
  shift
  local n=1
  until "$@"; do
    if (( n >= attempts )); then
      echo "::error::gave up after $n attempts: $*"
      return 1
    fi
    echo "attempt $n failed, waiting $((n * 5))s"
    sleep "$((n * 5))"
    n=$((n + 1))
  done
}

retry 5 curl -fsS --max-time 5 -o /dev/null "$url"
echo "smoke test passed for $url"
```

*scripts/smoke.sh: up to 5 attempts, waiting 5, 10, 15 and 20 seconds between them.*

When staging takes a moment to warm up, the step log on GitHub looks like this:

```plaintext
Run ./scripts/smoke.sh https://staging.example.com/healthz
curl: (22) The requested URL returned error: 503
attempt 1 failed, waiting 5s
smoke test passed for https://staging.example.com/healthz
```

#### Timeouts

A hung step can sit for hours. Use `timeout-minutes` on jobs and steps, `--max-time` on curl, `--timeout` on `kubectl rollout status`, and the coreutils `timeout 300 ./scripts/migrate.sh` for anything else. `timeout` exits with code 124 when the time runs out, which the pipeline treats as a failure.

---

## 7. Saanvi's Pipeline, Fixed Properly

Here is the order Saanvi followed to rebuild the pipeline in one week, without stopping releases.

1. **Copy each inline block into a script** under `scripts/`, one script per job such as build, deploy and smoke test.
2. **Add the header** `set -euo pipefail` and check every required input with `${VAR:?message}`.
3. **Run each script locally** against a test cluster until it passes and fails at the right moments.
4. **Add ShellCheck as the first step** so bad scripts never reach the build.
5. **Set defaults.run.shell to bash** and add `timeout-minutes` to the job.
6. **Pass values with GITHUB_OUTPUT** instead of rebuilding the image name in every step.
7. **Break it on purpose** in staging with a bad image tag and confirm the job turns red and rolls back.

![Saanvi's final pipeline in two rows. First row from left to right: Lint, ShellCheck on the scripts. Build, build.sh pushes the image. Deploy, deploy.sh waits for the rollout, highlighted in yellow. The deploy step leads to the second row: Smoke test, smoke.sh with retries, highlighted in yellow, then Job summary, showing image, commit and result, in black.](../images/scripting-scripts-in-cicd/1796034204083-810251517.png)

*Each box is one short step that calls one script.*

Two weeks later the same database problem happened again with a new image. This time `rollout status` timed out after 180 seconds, the script ran `rollout undo`, the job turned red, and Slack showed a failed deploy. Customers never noticed. Script typos stopped reaching production too, because ShellCheck now caught them in the first 20 seconds of every run.

> 💡 **What changed**
> 
> The tools stayed the same: GitHub Actions, kubectl and bash. What changed was that every script now tells the truth through its exit code, and the pipeline trusts nothing else.

---

## 8. Common Myths

**✅ Pros**

- Reality: if the pipe has no pipefail, a failure inside it can still pass the step.
- Reality: scripts in the repo are versioned, reviewed and runnable on a laptop.
- Reality: masking only covers values the CI tool knows about.
- Reality: a few well written scripts age better than dozens of third party actions you do not control.

**❌ Cons**

- Myth: a green pipeline always means the deploy worked.
- Myth: logic belongs in YAML because that is where the pipeline lives.
- Myth: secrets can never leak in logs because the CI tool hides them.
- Myth: you should find a marketplace action for every step instead of writing a script.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Piping into tee without pipefail | The step passes even when the command failed | Use set -o pipefail or shell: bash |
| Long inline run blocks | Nothing can be tested locally and diffs are hard to review | Move logic into scripts/ files |
| Using set -x with secrets | Expanded tokens or derived values appear in logs | Log your own messages, never the secret |
| No timeouts | A hung step burns runner minutes for hours | Set timeout-minutes and command timeouts |
| Losing the executable bit | Exit code 126, Permission denied | git update-index --chmod=+x the script |
| Ending a script with echo done | The last echo returns 0 and hides earlier failures without set -e | Use set -e and explicit exit 1 on failure |

---

## 10. Interview Questions on This Topic

CI/CD scripting questions often appear after the basic pipeline questions, usually as a debugging scenario.

| Question | What a strong answer includes |
|---|---|
| How does a pipeline know a step failed? | The exit code of the step's process, zero or non zero |
| The pipeline is green but the deploy failed. Why? | A pipe without pipefail, an ignored error, or a script that ends with a successful command |
| Inline YAML or script files? | Short commands inline, logic in versioned scripts that run locally too |
| How do you pass a value between steps? | Step outputs via GITHUB_OUTPUT, or artifacts between jobs |
| How do you keep secrets out of logs? | Env vars per step, masking, no set -x, never print derived values |

#### A weak answer and a strong one

> I write my commands in the YAML file and if something fails the pipeline turns red.

> Pipelines only trust exit codes, so I keep logic in scripts that start with set -euo pipefail and check required inputs. The YAML just calls them, which lets me run the same script locally. I add timeouts, retries with backoff for health checks, and step outputs to pass values. Once a green pipeline hid a failed rollout because tee swallowed the exit code, and pipefail plus a rollback in the script fixed it.

The second answer explains the mechanism, shows a repeatable structure and ends with a real failure the candidate understood. Interviewers love that kind of story.

---

## 11. Try This Today

This takes about 30 minutes on a free GitHub account with a public repository.

- **Create a repo:** with a `scripts/check.sh` that runs `false | tee out.log` and then echoes a message.
- **Add a workflow:** with one step that runs the script with no `shell` key. Push it and watch the step pass.
- **Add shell: bash:** to the step and push again. The step now fails, because pipefail is on.
- **Improve the script:** with `set -euo pipefail`, an input check using `${NAME:?}` and a line that writes to `$GITHUB_STEP_SUMMARY`.
- **Add ShellCheck:** as the first step and fix every warning it reports.

---

## 12. Key Takeaways

- A pipeline only understands exit codes, so every script must return an honest one.
- GitHub Actions turns on pipefail only when you set shell: bash, so put set -euo pipefail inside your scripts.
- Keep logic in a scripts folder that runs locally, and keep the YAML short.
- Use step outputs, job summaries and error annotations to talk back to the pipeline.
- Pass secrets as environment variables, avoid set -x, and add retries and timeouts to anything that touches the network.
- Next up is **Docker Automation**, which shows how to script image builds, tags, pushes and cleanup so containers behave the same in every pipeline.
