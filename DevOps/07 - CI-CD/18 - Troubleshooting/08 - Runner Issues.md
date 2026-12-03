# Runner Issues

*CI/CD › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-runner-issues

Zara was the only platform engineer at a logistics SaaS company in Pune. The team of 35 developers pushed code to GitHub, and every pull request ran on six self hosted GitHub Actions runners on EC2 in the Mumbai region. The setup had been quiet for months. Then on a Thursday release day, the Slack channel filled up with the same screenshot: a job sitting on *Waiting for a runner to pick up this job...* for 40 minutes.

By 11 AM there were 52 queued jobs and the release was already an hour late. Zara looked at the runners page in GitHub and saw a confusing mix. One runner showed *Offline*. Two were *Idle* but every job they took failed within a minute with `No space left on device`. And a new workflow asked for a label called `linux-large` that no runner had, so its jobs would wait forever without a single error. Three different problems, all looking like "CI is slow".

![Map of this topic. A black header node reads Runner Issues and points to six parts. What a runner is, the machine that runs jobs. Jobs that fail on the box, disk, memory and tools. Stuck in queue, labels, offline and capacity. Healthy runner fleet, services, hooks and ephemeral runners. Reading the evidence, gh api, systemctl and the _diag folder. And interview questions, what they really ask.](../images/ci-cd-runner-issues/1796023180722-155793006.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Runner Is and How It Breaks

> 💡 **In one line**
> 
> A runner is the machine or container that picks up CI jobs and runs their steps, and a runner issue is any problem with that machine that stops a job from starting, slows it down, or makes it fail for reasons that have nothing to do with your code.

Every CI system has the same split. The **server** (GitHub, GitLab, Jenkins controller, Azure DevOps) stores the pipeline and decides what should run. The **runner** (GitHub Actions runner, GitLab Runner, Jenkins agent, Azure Pipelines agent) actually runs it. Runners come in two flavours: *hosted* runners that the vendor creates fresh for each job, and *self hosted* runners that you install on your own VMs, bare metal or Kubernetes.

Runner problems fall into three buckets. Name the bucket first.

| Bucket | What you see | Usual causes |
|---|---|---|
| Job never starts | Waiting for a runner to pick up this job | Label mismatch, runner offline, all runners busy, runner group not allowed for the repo |
| Job starts, then fails on the machine | No space left on device, command not found, permission denied | Full disk, leftover files from old jobs, missing tools, wrong user |
| Job dies in the middle | Exit code 137, lost communication with the server | Out of memory, spot instance reclaimed, runner service restarted |

---

## 2. How a Job Finds a Runner

In GitHub Actions, `runs-on` lists labels. A job goes only to a runner that has **every** label in that list, is online, is idle, and belongs to a runner group the repository is allowed to use. If no such runner exists, GitHub does not fail the job. It waits. Jobs can sit in the queue for up to 24 hours before GitHub gives up, which is why a typo in a label feels like a slow CI rather than a broken one.

![Decision flow for a queued job. A black node says the job is queued with runs-on self-hosted and large. A yellow decision asks whether an online runner has every label. If no, a grey node says it waits with no error, so fix labels or start a runner. If yes, a second yellow decision asks whether one runner is idle. If no, the job waits in the queue, so add runners or autoscale. If yes, the runner takes the job and steps start running. A final node notes that it can still fail on the box because of disk, memory or missing tools.](../images/ci-cd-runner-issues/1796023181440-843301685.png)

*A queued job is usually a matching problem or a capacity problem. The runner only matters for failures once it starts.*

GitLab works the same way with `tags`: a job runs only on a runner registered with all its tags, and GitLab marks it as stuck when no active runner has them.

```yaml
build:
  stage: build
  tags:
    - docker
    - large
  timeout: 30m
  script:
    - make build
```

*A GitLab job that needs a runner tagged both docker and large, with its own 30 minute timeout.*

---

## 3. Jobs Stuck in the Queue

Start from the server side. The GitHub CLI lists every runner with its status, busy flag and labels. Use `orgs/ORG/actions/runners` for organisation level runners.

```bash
gh api repos/acme/payments/actions/runners \
  --jq '.runners[] | [.name, .status, .busy, ([.labels[].name] | join(","))] | @tsv'
```

*Name, online or offline, busy or not, and every label of each runner, one per line.*

This is what Zara saw for the six runners that morning:

```plaintext
ci-runner-01	online	true	self-hosted,Linux,X64,large
ci-runner-02	offline	false	self-hosted,Linux,X64,large
ci-runner-03	online	false	self-hosted,Linux,X64,large
ci-runner-04	online	false	self-hosted,Linux,X64,large
ci-runner-05	online	true	self-hosted,Linux,X64,large
ci-runner-06	online	true	self-hosted,Linux,X64,large
```

Nobody has a `linux-large` label, so the new workflow can never be scheduled, and `ci-runner-02` is offline. `self-hosted`, `Linux` and `X64` are default labels the runner adds itself, and matching is not case sensitive.

- **Label mismatch:** use labels that exist, or add the label to the runner.
- **Runner offline:** the service is stopped, the VM is down, or it cannot reach GitHub over outbound HTTPS on 443.
- **All runners busy:** a real capacity problem. Add runners or autoscale.
- **Runner group rules:** an organisation runner group can be limited to certain repositories, so an idle runner can still be invisible to your repo.

---

## 4. Looking at the Runner Machine Itself

Once the server side looks right, SSH into the runner. The GitHub runner installed as a service shows up in systemd with a long name built from the org, repo and runner name.

```bash
sudo systemctl status 'actions.runner.*' --no-pager
ls ~/actions-runner/_diag | tail -3
```

*A glob works with systemctl status. The _diag folder holds the Runner and Worker logs.*

On `ci-runner-02`, an Ubuntu 24.04 VM, the output looked like this. Your names and dates will differ.

```plaintext
Unit actions.runner.*.service could not be found.
Runner_20261121-063012-utc.log
Runner_20261124-090514-utc.log
Worker_20261124-091102-utc.log
```

No service at all. Someone had started this runner by hand with `./run.sh` months ago, so when the VM rebooted for a kernel patch on Monday, the runner never came back. Install it as a proper service:

```bash
cd ~/actions-runner || exit 1
./config.sh --url https://github.com/acme/payments --token "$RUNNER_TOKEN" \
  --name ci-runner-02 --labels large --unattended
sudo ./svc.sh install
sudo ./svc.sh start
sudo ./svc.sh status
```

*Register with a fresh token, then install, start and check the systemd service. Registration tokens expire after one hour.*

For GitLab Runner, the checks are built into the binary itself.

```bash
sudo gitlab-runner status
sudo gitlab-runner list
sudo gitlab-runner verify
sudo journalctl -u gitlab-runner --since "30 min ago" --no-pager
```

*status checks the service, list reads config.toml, verify asks GitLab whether each registered runner is still valid.*

> **Note**
> 
> GitHub removes a self hosted runner automatically if it has not connected for 14 days, and an ephemeral runner after one day. Runners also need to stay on a recent version; if you turn off automatic updates, you have about 30 days after a new release to update before the runner stops getting jobs.

---

## 5. Jobs That Fail Because of the Machine

Runners `ci-runner-03` and `ci-runner-04` were idle, yet every Docker build on them failed in under a minute. A long lived runner keeps everything past jobs left behind: images, build cache, volumes and temp files.

```bash
df -h /
docker system df
```

*First check the disk, then see how much of it Docker is holding.*

```plaintext
Filesystem      Size  Used Avail Use% Mounted on
/dev/root        97G   97G     0 100% /
TYPE            TOTAL     ACTIVE    SIZE      RECLAIMABLE
Images          187       2         61.4GB    60.1GB (97%)
Containers      6         0         1.2GB     1.2GB (100%)
Local Volumes   42        0         8.7GB     8.7GB (100%)
Build Cache     612       0         21.3GB    21.3GB
```

Over 90 GB of a 97 GB disk was old Docker data. Other machine failures come from the same idea, that the runner is not a clean room:

| Error in the job log | What it usually means | Where to look |
|---|---|---|
| No space left on device | Disk full of images, cache or old workspaces | df -h, docker system df, du -sh _work |
| Process completed with exit code 137 | The process got SIGKILL, very often out of memory | dmesg for oom-kill lines, job memory use |
| lost communication with the server | Runner machine died, rebooted, or lost network mid job | Cloud console events, spot interruption notices |
| command not found | Tool installed on one runner but not on others | Use setup actions or a container image for tools |

#### Cleaning up automatically with runner hooks

Pruning by hand only buys a few weeks. The GitHub runner supports job hooks: set `ACTIONS_RUNNER_HOOK_JOB_COMPLETED` in the runner's `.env` file to a script path, and the runner runs that script after every job.

```bash
#!/usr/bin/env bash
set -euo pipefail

THRESHOLD=75
USAGE=$(df --output=pcent / | tail -1 | tr -dc '0-9')

if [ "$USAGE" -ge "$THRESHOLD" ]; then
  echo "Disk at ${USAGE}%, removing Docker data older than 24h"
  docker system prune --all --force --filter "until=24h"
  docker builder prune --all --force --filter "until=24h"
fi

df -h /
```

*/opt/runner-hooks/cleanup.sh: prunes only when the disk crosses 75%, and keeps the last day of images and cache so builds stay fast.*

```bash
echo 'ACTIONS_RUNNER_HOOK_JOB_COMPLETED=/opt/runner-hooks/cleanup.sh' >> ~/actions-runner/.env
sudo ./svc.sh stop && sudo ./svc.sh start
```

*Add the hook to the runner's .env file and restart the service so it is read.*

![Lifecycle of a self hosted runner in two rows. Top row: the runner service started by systemd, then it long polls GitHub over outbound HTTPS on port 443, then a job is assigned and a Worker process starts, highlighted in yellow. Bottom row: the steps run inside the _work folder, highlighted in yellow, then the job completed hook runs the cleanup script, then the runner is idle again, or exits if it is ephemeral, shown in black.](../images/ci-cd-runner-issues/1796023182201-840290326.png)

*The runner only makes outbound connections. The hook runs after every job, before the next one is picked up.*

Also set a sensible `timeout-minutes` on every job. The GitHub default is 360 minutes, so one hung test can lock a runner for six hours and quietly cut your capacity.

```yaml
name: build
on:
  push:
    branches: [main]
jobs:
  build:
    runs-on: [self-hosted, linux, x64, large]
    timeout-minutes: 30
    steps:
      - uses: actions/checkout@v4
      - name: Show free disk
        run: df -h "$GITHUB_WORKSPACE"
      - name: Build image
        run: docker build -t payments:${{ github.sha }} .
```

*Labels that really exist, a 30 minute ceiling, and a disk check that makes the next incident obvious from the log.*

---

## 6. Hosted, Long Lived and Ephemeral Runners Compared

|  | Hosted runner | Long lived self hosted | Ephemeral self hosted |
|---|---|---|---|
| Who manages the machine | The CI vendor | You | You, usually through autoscaling |
| State between jobs | None, fresh VM each job | Everything left behind stays | None, runner exits after one job |
| Typical runner issue | Fixed disk and memory size, queue limits on your plan | Full disk, drift, offline after reboot | Slow start, autoscaler misconfigured |
| Access to private network | No, unless you add networking options | Yes | Yes |
| Example setup | ubuntu-latest | VM with svc.sh install | config.sh --ephemeral, or Actions Runner Controller on Kubernetes |

Register with `./config.sh --ephemeral` and the runner takes exactly one job, then unregisters. Pair it with an autoscaler such as Actions Runner Controller, and drift and full disks mostly disappear.

---

## 7. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Starting runners with ./run.sh in a terminal | Runner vanishes after the first reboot | Install it as a service with svc.sh |
| Inventing labels in runs-on | Jobs wait silently for a runner that does not exist | List runners with gh api and copy labels exactly |
| Never cleaning long lived runners | Disk fills and builds fail with no space left | Job completed hook or ephemeral runners |
| No timeout-minutes | One hung job holds a runner for up to six hours | Set a timeout close to the normal job time |
| Rerunning a failed job without reading the runner | Same failure on the same bad machine | Check which runner ran it and inspect that box |

---

## 8. Common Myths

**✅ Pros**

- Reality: a queued job with no logs is a matching or capacity problem, so check labels and runner status first.
- Reality: a runner that shows Idle can still fail every job if its disk or tools are broken.
- Reality: ephemeral runners trade a little start up time for clean, predictable machines.
- Reality: runners connect out to GitHub, so you do not need to open inbound ports.

**❌ Cons**

- Myth: if CI is slow, GitHub must be having an outage.
- Myth: an idle runner is a healthy runner.
- Myth: reusing the same runner is always faster, so ephemeral runners are a waste.
- Myth: self hosted runners need an inbound firewall rule from GitHub.

---

## 9. Zara's Release Day, Fixed Properly

The same morning, replayed with a calm checklist, took about twelve minutes.

1. **Name the bucket:** no logs at all on the queued jobs, so it is matching or capacity.
2. **List runners:** `gh api .../actions/runners` shows one offline and no `linux-large` label anywhere.
3. **Fix the label:** change the workflow to `runs-on: [self-hosted, linux, large]` and push.
4. **Bring back the offline runner:** install it with `svc.sh` so it survives reboots.
5. **Fix the failing runners:** `docker system df` shows 90 GB reclaimable, prune it, then add the cleanup hook.
6. **Prevent repeats:** add `timeout-minutes`, and alert when fewer than two runners are idle for ten minutes.

The 52 queued jobs drained in 25 minutes. A month later Zara moved to ephemeral runners, and the "CI is slow" screenshots stopped.

> 💡 **What changed**
> 
> The runners were the same EC2 instances. What changed was asking one question first: did the job never start, fail on the machine, or die in the middle? Each answer points to a different place to look.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| A job is stuck on waiting for a runner. What do you check? | Labels in runs-on, runner online status, busy count, runner group access |
| Why use ephemeral runners? | No state between jobs, no drift, safer for secrets, works with autoscaling |
| A build fails only on some runners. Why? | Machine drift: disk, tool versions, leftover files, check which runner ran it |
| What does exit code 137 mean in CI? | SIGKILL, usually the kernel OOM killer; check memory and dmesg |
| Do self hosted runners need inbound ports? | No, they long poll the server over outbound HTTPS |

#### A weak answer and a strong one

> If a job is stuck I would restart the runner and run the pipeline again.

> First I check whether the job ever started. If it has no logs, I compare runs-on labels with the runner list from gh api and look at online and busy status. If it started and failed on the machine, I find which runner ran it and check df, docker system df and dmesg there. On my last team we fixed recurring full disks with a job completed hook and later moved to ephemeral runners.

---

## 11. Try This Today

Use a free GitHub account and any Linux VM, WSL or a cloud free tier instance.

- **Register:** in a test repo go to Settings, Actions, Runners, New self hosted runner, and follow the download and `config.sh` steps with `--labels lab`.
- **Break it:** write a workflow with `runs-on: [self-hosted, labb]` and watch it wait with no error.
- **Diagnose it:** run `gh api repos/OWNER/REPO/actions/runners --jq '.runners[].labels[].name'` and spot the typo.
- **Harden it:** install the runner with `sudo ./svc.sh install`, reboot the VM, and confirm it comes back online by itself.

---

## 12. Key Takeaways

- Runner issues fall into three buckets: never starts, fails on the machine, or dies in the middle.
- A job only runs on an online, idle runner that has every label in runs-on and is allowed by its runner group.
- gh api, systemctl, the _diag folder and gitlab-runner verify are the first tools to reach for.
- Long lived runners drift and fill their disks; job hooks help, ephemeral runners help more.
- Always set timeout-minutes so one hung job cannot hold a runner for six hours.
- Next up is **Docker Build Failures**, which walks through why image builds break in CI and how to read the error before guessing.
