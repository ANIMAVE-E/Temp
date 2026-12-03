# Runners

*CI/CD › GitHub Actions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-runners

Rohan was the only DevOps engineer at an edtech startup in Hyderabad that sold test prep courses to about 3 lakh students. The team had moved its Kotlin backend and Android app into one monorepo with GitHub Actions in front of it. Every pull request ran a Gradle build, unit tests and integration tests on `ubuntu-latest`. Each run took about 34 minutes, and the team opened around 60 pull requests a week.

By the 11th of the month the organisation had burnt through its included Actions minutes and the finance team started asking about a growing bill in rupees. Worse, the integration tests needed the staging PostgreSQL database inside a private AWS VPC. To make them pass, someone had opened port 5432 on the staging database to the whole internet "just for now". That was three months ago.

Rohan's first fix was quick: an old EC2 instance registered as a self hosted runner. Builds got faster, then a week later the disk filled up and a build picked up leftover files from a previous job and shipped a broken APK to internal testers. Rohan had learnt the hard way that runners are not just "where the YAML runs". This lesson covers what Rohan should have known on day one.

![Map of this topic. A black header node reads Runners and points to six parts. What a runner is, the machine behind a job. GitHub hosted runners, a fresh VM for every job. Self hosted runners, your server and your rules. Labels and groups, sending jobs to the right box. Ephemeral runners and ARC, one job and then gone. Interview questions, what they really ask.](../images/ci-cd-runners/1796024817436-343846184.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Runner Is

> 💡 **In one line**
> 
> A runner is a machine running the GitHub Actions runner application, which picks up one job at a time from GitHub, executes its steps and reports the result back.

When a workflow is triggered, GitHub does not run your steps itself. It puts each job in a queue, and a runner takes it. The runner is an open source program from the `actions/runner` repository, written in C# on .NET, and it runs on Linux, Windows and macOS on x64 and ARM64.

There are two families. **GitHub hosted runners** are virtual machines that GitHub creates for a job and throws away after it. **Self hosted runners** are machines you own, anywhere: an EC2 instance, a VM in your data centre, a Mac mini under a desk or a pod in Kubernetes. The YAML key that chooses between them is `runs-on`.

> **Note**
> 
> A single runner runs one job at a time. If you need ten jobs in parallel on self hosted machines, you need ten runners, not one big server with one runner on it.

---

## 2. How a Job Finds a Runner

The connection always starts from the runner. A self hosted runner opens an outbound HTTPS connection to GitHub on port 443 and long polls for work. GitHub never connects into your network, which is why a runner inside a private subnet with only outbound internet access works fine.

![Flow in two rows. Top row: an event fires, such as a push or pull request. The job is queued with its runs-on labels, highlighted in yellow. A runner long polls GitHub over outbound HTTPS on port 443. Bottom row: the labels match and the runner takes the job, highlighted in yellow. The steps run and logs stream to GitHub. The result is reported and a hosted VM is destroyed, shown as the black final node.](../images/ci-cd-runners/1796024818370-966999403.png)

*The runner pulls work from GitHub. GitHub never pushes into your network.*

If no online runner has every label the job asks for, the job sits in *Queued* with a message like "Waiting for a runner to pick up this job". A job waiting for a self hosted runner is cancelled if nothing picks it up within 24 hours. On GitHub hosted runners a job can run for up to 6 hours; on self hosted runners the job limit is 5 days.

---

## 3. GitHub Hosted Runners

You pick a hosted runner with a label. Each job gets a brand new VM with tools like Git, Docker, Node.js, Python, Java, the AWS CLI and the Azure CLI already installed. The full software list for each image lives in the `actions/runner-images` repository.

| Label | What you get | Good for |
|---|---|---|
| ubuntu-latest, ubuntu-24.04 | Ubuntu 24.04 on x64 | Most builds, Docker, tests |
| ubuntu-24.04-arm | Ubuntu 24.04 on ARM64 | ARM images, Graviton targets |
| windows-latest, windows-2025 | Windows Server with PowerShell | .NET Framework, Windows installers |
| macos-latest, macos-15 | macOS on Apple silicon | iOS and macOS builds |

The `-latest` labels move to a newer OS image every so often, which can break a build overnight. Pin a version like `ubuntu-24.04` when stability matters more than freshness. Billing also differs: public repositories use standard hosted runners for free, while private repositories spend plan minutes, and Windows and macOS minutes cost several times more than Linux minutes.

```yaml
name: runner-info
on: workflow_dispatch
jobs:
  info:
    runs-on: ubuntu-24.04
    steps:
      - name: Show runner details
        run: |
          echo "OS: $RUNNER_OS / $RUNNER_ARCH"
          echo "Name: $RUNNER_NAME"
          nproc
          free -h | head -2
          df -h / | tail -1
```

*A small workflow you can run by hand from the Actions tab to see what a hosted runner looks like.*

In a private repository the job log looks like this; names and sizes vary from run to run:

```plaintext
OS: Linux / X64
Name: GitHub Actions 1000123457
2
               total        used        free      shared  buff/cache   available
Mem:           7.8Gi       1.0Gi       5.4Gi        39Mi       1.7Gi       6.7Gi
/dev/root        72G   51G   22G  71% /
```

Two CPUs and about 7 GB of memory is the standard Linux runner for private repositories, while public repositories get a 4 vCPU machine. If that is not enough, GitHub Team and Enterprise Cloud plans offer **larger runners** with more cores, GPU options and static IP addresses, billed per minute.

---

## 4. Setting Up a Self Hosted Runner

Go to the repository (or organisation) settings, open *Actions*, then *Runners*, and click *New self-hosted runner*. GitHub shows the exact download link and a registration token that expires after one hour. On an Ubuntu EC2 instance in a private subnet the steps look like this:

```bash
mkdir -p ~/actions-runner && cd ~/actions-runner || exit 1
RUNNER_VERSION="2.329.0"
curl -fsSL -o runner.tar.gz "https://github.com/actions/runner/releases/download/v${RUNNER_VERSION}/actions-runner-linux-x64-${RUNNER_VERSION}.tar.gz"
tar xzf runner.tar.gz
./config.sh --url https://github.com/learnly/platform --token "$RUNNER_TOKEN" --name vpc-runner-01 --labels vpc,integration --unattended
sudo ./svc.sh install
sudo ./svc.sh start
```

*Copy the real version and token from the New self-hosted runner page; the version here is only an example. svc.sh installs the runner as a systemd service so it survives reboots.*

```plaintext
# Authentication

√ Connected to GitHub

# Runner Registration

√ Runner successfully added
√ Runner connection is good

# Runner settings

√ Settings Saved.
```

The runner gets three default labels, `self-hosted`, `linux` and `x64`, plus the custom ones you passed. Check the service with `sudo ./svc.sh status`:

```plaintext
● actions.runner.learnly-platform.vpc-runner-01.service - GitHub Actions Runner (learnly-platform.vpc-runner-01)
     Loaded: loaded (/etc/systemd/system/actions.runner.learnly-platform.vpc-runner-01.service; enabled; preset: enabled)
     Active: active (running) since Sat 2026-11-28 10:14:03 UTC; 2min ago
```

- **_work folder:** every job checks out code under `~/actions-runner/_work`. On a persistent runner this folder keeps growing and leftover files survive between jobs, exactly what bit Rohan.
- **Updates:** the runner updates itself when GitHub releases a new version. A runner that is too old is refused, so do not block those updates.
- **Removal:** a runner that has not connected for 14 days is removed automatically. Remove one on purpose with `./config.sh remove --token ...`.

---

## 5. Choosing Runners With Labels and Groups

`runs-on` accepts a single label, a list of labels, or a runner group. With a list, the runner must have *every* label in it.

```yaml
name: ci
on: [pull_request]
jobs:
  unit:
    runs-on: ubuntu-24.04
    steps:
      - run: echo "hosted runner"
  integration:
    runs-on: [self-hosted, linux, vpc]
    steps:
      - run: echo "self hosted runner inside the VPC"
  release:
    runs-on:
      group: prod-deployers
      labels: [linux, x64]
    steps:
      - run: echo "runner from the prod-deployers group"
```

*Three ways to target a runner: a hosted label, a set of self hosted labels, and an organisation runner group.*

**Runner groups** are set at the organisation or enterprise level. They decide which repositories, and even which workflows, are allowed to use a set of runners. That way a runner with production credentials is only reachable from the deploy repository, not from every hobby repo in the organisation.

---

## 6. Ephemeral Runners and ARC on Kubernetes

A persistent self hosted runner keeps its disk, its caches and anything a previous job left behind. An **ephemeral runner** takes exactly one job and then unregisters itself. Register one by adding `--ephemeral` to `config.sh`, and use automation to create a fresh one each time.

Doing that by hand is painful, so most teams use **Actions Runner Controller (ARC)**, the Kubernetes operator that GitHub maintains. It installs as two Helm charts: a controller and one or more runner scale sets.

```bash
helm install arc \
  --namespace arc-systems --create-namespace \
  oci://ghcr.io/actions/actions-runner-controller-charts/gha-runner-scale-set-controller

helm install arc-runner-set \
  --namespace arc-runners --create-namespace \
  --set githubConfigUrl="https://github.com/learnly" \
  --set githubConfigSecret=arc-github-app \
  --set minRunners=0 --set maxRunners=20 \
  oci://ghcr.io/actions/actions-runner-controller-charts/gha-runner-scale-set
```

*arc-github-app is a Kubernetes secret holding GitHub App credentials, created beforehand. The release name arc-runner-set becomes the value of runs-on.*

```bash
kubectl get pods -n arc-systems
```

```plaintext
NAME                                     READY   STATUS    RESTARTS   AGE
arc-gha-rs-controller-6f9c8d7b5-x2kqp    1/1     Running   0          4m
arc-runner-set-754b578d-listener         1/1     Running   0          2m
```

![Flow of ARC scaling in two rows. Top row: a black node shows a job queued with runs-on arc-runner-set. The listener pod watches the scale set. The controller, in yellow, scales runner pods up. Bottom row: a runner pod picks exactly one job. When the job finishes, in yellow, the pod is deleted. The final black node shows a clean slate, back to minRunners.](../images/ci-cd-runners/1796024819152-499732472.png)

*With ARC every job gets a new pod, and idle capacity can scale down to zero.*

In the workflow you write `runs-on: arc-runner-set`. With `minRunners=0` nothing runs when nobody is pushing, so the cluster only pays for build pods while jobs exist.

---

## 7. Hosted or Self Hosted: A Quick Comparison

|  | GitHub hosted | Self hosted |
|---|---|---|
| Setup | None, just a label | Install, register, patch, monitor |
| Clean environment | New VM every job | Only if ephemeral |
| Private network access | No, unless you add networking | Yes, it lives in your network |
| Hardware | Standard sizes, larger runners on paid plans | Anything: GPUs, big disks, ARM boards |
| Cost model | Per minute after included minutes | Your server or cluster bill |
| Safe for public repos | Yes | No, fork PRs can run code on it |

---

## 8. Rohan's Pipeline, Done Properly

After the broken APK, Rohan stepped back and split the work by what each job actually needed.

1. **Lint and unit tests** stayed on `ubuntu-24.04` hosted runners. They need nothing private.
2. **Integration tests** moved to ARC on the existing EKS cluster inside the VPC, with `minRunners=0` and `maxRunners=20`.
3. **The staging database** security group was changed to allow 5432 only from the cluster's subnets. The internet rule was deleted.
4. **The old EC2 runner** was removed from GitHub and terminated, so no persistent runner remained.
5. **A runner group** called `vpc-runners` was limited to the platform repository.

Gradle caches were kept with the cache action instead of on a shared disk. Pull request time dropped from 34 minutes to 11, the monthly Actions bill fell by about ₹38,000, and no job could see what the previous one left behind.

> 💡 **What changed**
> 
> Rohan stopped treating runners as one decision. Each job asked a simple question: does it need private network access, special hardware or a clean machine? The answer picked the runner, not habit.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: hosted runners are a fresh VM per job, so nothing leaks between jobs.
- Reality: self hosted runners only need outbound HTTPS, no inbound ports.
- Reality: self hosted saves minutes but you now pay for servers, patching and your time.
- Reality: a persistent runner keeps files between jobs unless you clean or make it ephemeral.

**❌ Cons**

- Myth: hosted runners might share state with other customers' jobs.
- Myth: you must open a firewall port for GitHub to reach your runner.
- Myth: self hosted runners are free.
- Myth: every job on a self hosted runner starts from a clean machine.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Self hosted runner on a public repo | A fork PR runs attacker code inside your network | Use hosted runners for public repos |
| One long lived runner for everything | Disk fills, old files break builds | Ephemeral runners or ARC |
| Only the self-hosted label in runs-on | Jobs land on the wrong OS or a prod runner | Add specific labels or a runner group |
| Using ubuntu-latest for release builds | An image upgrade changes tool versions overnight | Pin ubuntu-24.04 and upgrade on purpose |
| Running the runner as root | Any workflow step owns the whole box | A dedicated user with limited sudo |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a runner? | Runner application, one job at a time, hosted versus self hosted |
| How does a self hosted runner talk to GitHub? | Outbound HTTPS 443 long polling, no inbound ports |
| When would you choose self hosted? | Private network access, special hardware, cost at high volume |
| Why avoid self hosted runners on public repos? | Fork pull requests can run untrusted code on your machine |
| A job is stuck in Queued. What do you check? | Label match, runner online, runner group access, capacity |

#### A weak answer and a strong one

> A runner is the server where GitHub Actions runs. We used self hosted runners because they are cheaper.

> A runner is the agent that takes one job at a time from GitHub. Hosted runners give a fresh VM per job with no upkeep. I use self hosted runners only when a job needs private network access or special hardware, and I run them ephemeral through ARC with minRunners at zero, so every job gets a clean pod. They connect out on 443, so the database stays private. That cut our PR time from 34 to 11 minutes.

The strong answer explains the mechanism, gives a reason for each choice and names a real security and cost result.

---

## 11. Try This Today

This costs nothing in a public repository and takes about 30 minutes.

- **Step 1:** create a public repository and add the `runner-info` workflow from section 3. Run it from the Actions tab on `ubuntu-24.04`, then on `ubuntu-24.04-arm`, and compare `RUNNER_ARCH`.
- **Step 2:** create a **private** test repository, add a self hosted runner on your own laptop or a free tier VM, and run `./run.sh` in the foreground so you can watch it say *Listening for Jobs*.
- **Step 3:** point a job at `[self-hosted, linux]`, run it twice and look inside `_work` to see what stayed behind.
- **Step 4:** remove the runner with `./config.sh remove` and check it disappears from the settings page.

---

## 12. Key Takeaways

- A runner runs the GitHub Actions runner application and executes one job at a time.
- Hosted runners give a fresh VM per job; self hosted runners live in your own network and are yours to maintain.
- Runners pull work over outbound HTTPS on 443, so no inbound ports are needed.
- runs-on matches every label in a list; runner groups control which repositories can use which runners.
- Ephemeral runners and ARC give each job a clean machine and let capacity scale to zero.
- Next up is **Actions**, which explains the reusable building blocks your steps call with `uses:`, and how to write your own.
