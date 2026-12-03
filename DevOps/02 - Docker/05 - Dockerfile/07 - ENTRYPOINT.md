# ENTRYPOINT

*Docker › Dockerfile*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-entrypoint

Shanaya was the only DevOps engineer at a quick commerce startup in Pune. The rider dispatch worker ran as Docker containers on six EC2 hosts, and the team shipped eight times a day. Every deploy had the same strange pause. Each container took exactly 10 seconds to stop, never 9 and never 11, so a rolling deploy across 12 containers spent two full minutes just waiting.

The pause was the small problem. The big one showed up in support tickets. After almost every deploy, three to five orders sat on "assigning rider" forever, because the worker was killed in the middle of a job. That added up to around 30 stuck orders a day and a lot of angry calls. On top of that, when the ops team ran `docker run dispatch-worker:1.4 --queue returns` to drain the returns queue, the container happily processed the orders queue instead. One line in the Dockerfile caused both problems: `ENTRYPOINT python worker.py --queue orders`.

![Map of this topic. At the top is a black header node, ENTRYPOINT. Below it, a dashed box holds six parts in two rows. Top row: the fixed command, what always runs. Exec versus shell form, PID 1 and signals. ENTRYPOINT plus CMD, command and default arguments. Bottom row: wrapper scripts, checks then exec. Overriding it in docker run, Compose and Kubernetes. And interview questions, what they really ask.](../images/docker-entrypoint/1796022487443-971033240.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What ENTRYPOINT Actually Does

> 💡 **In one line**
> 
> ENTRYPOINT sets the executable a container always starts with, and anything you pass after the image name in docker run, or anything in CMD, is handed to it as arguments instead of replacing it.

In the previous topic you saw that `CMD` is only a default. Type anything after the image name and CMD is thrown away. `ENTRYPOINT` is the opposite. It is the part that stays fixed. It turns an image into something that behaves like a single command, where the user only supplies options.

Think of a ticket counter at Pune railway station. The counter itself is the ENTRYPOINT: it always sells tickets. What you tell the clerk, the station and the date, is the argument. You can change the destination every time, but you cannot walk up and ask the counter to cook you lunch.

> CMD answers "what should run if nobody says otherwise". ENTRYPOINT answers "what this image is".

---

## 2. Exec Form and Shell Form

Like CMD, ENTRYPOINT can be written in two ways, and the difference is not cosmetic.

```dockerfile
ENTRYPOINT ["python", "worker.py"]

ENTRYPOINT python worker.py --queue orders
```

*The first line is exec form, a JSON array. The second is shell form, a plain string. A real Dockerfile has only one of them.*

|  | Exec form | Shell form |
|---|---|---|
| Syntax | JSON array with double quotes | Plain string |
| What actually runs | Your program directly | /bin/sh -c "your string" |
| Who is PID 1 | Your program | Usually /bin/sh |
| Receives SIGTERM from docker stop | Yes | No, the shell does not pass it on |
| Gets CMD and docker run arguments | Yes, appended at the end | No, they are silently ignored |
| Variable expansion like $HOME | No, there is no shell | Yes |

Shell form has two silent failures. First, Docker wraps your string in `/bin/sh -c`, so in images like this Debian based one the shell becomes PID 1 and your app runs as its child. A shell running as PID 1 neither handles SIGTERM nor passes it on. Second, the docs say plainly that shell form ENTRYPOINT ignores CMD and any arguments given to `docker run`. That is exactly why `--queue returns` did nothing in Shanaya's case.

Tools catch this early. `hadolint` flags it as DL3025, and recent BuildKit versions print a `JSONArgsRecommended` build check warning.

```bash
hadolint Dockerfile
```

```plaintext
Dockerfile:4 DL3025 warning: Use arguments JSON notation for CMD and ENTRYPOINT arguments
```

---

## 3. How ENTRYPOINT and CMD Work Together

The most useful pattern is to put the fixed program in ENTRYPOINT and the default options in CMD. Docker joins the two lists, entrypoint first, to build the final command.

![How the final command is built. A yellow node, ENTRYPOINT, python worker.py, and a white node, CMD or run arguments, --queue orders, both point into a white node, Docker joins them, entrypoint first then arguments. That leads to a black node, the final process, python worker.py --queue orders.](../images/docker-entrypoint/1796022488180-721047443.png)

*ENTRYPOINT is the fixed part. CMD or the docker run arguments fill in the rest.*

```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
ENTRYPOINT ["python", "worker.py"]
CMD ["--queue", "orders"]
```

*Shanaya's fixed Dockerfile. hadolint reports nothing on it.*

Now the behaviour is predictable. Here is how each run turns into a process:

| You run | Process inside the container |
|---|---|
| docker run dispatch-worker:1.5 | python worker.py --queue orders |
| docker run dispatch-worker:1.5 --queue returns | python worker.py --queue returns |
| docker run dispatch-worker:1.5 --help | python worker.py --help |
| docker run --entrypoint sh -it dispatch-worker:1.5 | sh (ENTRYPOINT replaced, CMD dropped) |

You can confirm what an image will run without starting it. The output below is from an Ubuntu 24.04 build host.

```bash
docker inspect --format '{{json .Config.Entrypoint}} {{json .Config.Cmd}}' dispatch-worker:1.5
```

```plaintext
["python","worker.py"] ["--queue","orders"]
```

> **Note**
> 
> Two rules people forget. Only the last ENTRYPOINT in a Dockerfile counts. And if you set ENTRYPOINT in your Dockerfile, any CMD inherited from the base image is reset to empty, so always write your own CMD after it if you need default arguments.

---

## 4. PID 1, Signals and the 10 Second Wait

When you run `docker stop`, Docker sends SIGTERM to PID 1 inside the container and waits. The default wait is 10 seconds. If the container is still alive after that, Docker sends SIGKILL, which cannot be caught. Kubernetes does the same thing with a default grace period of 30 seconds.

![What happens on docker stop. A white node, docker stop worker, sends SIGTERM to PID 1 and splits into two paths. Left path: a yellow node, exec form, python is PID 1, leads to a black node, clean shutdown, finishes the job and exits in 0.4 seconds. Right path: a white node, shell form, /bin/sh is PID 1, leads to a white node, signal not passed on, python keeps running, and then to a grey node, SIGKILL after 10 seconds, job cut off midway.](../images/docker-entrypoint/1796022488920-794937914.png)

*With shell form, the shell swallows SIGTERM and your app only ever sees SIGKILL.*

You can see who PID 1 is without installing anything. `/proc/1/cmdline` holds the command line of PID 1, separated by null bytes.

```bash
docker exec worker sh -c 'tr "\0" " " < /proc/1/cmdline; echo'
time docker stop worker
```

*Run this once on the old image and once on the new one.*

```plaintext
old image 1.4 (shell form)
/bin/sh -c python worker.py --queue orders
worker
real    0m10.31s

new image 1.5 (exec form)
python worker.py --queue orders
worker
real    0m0.42s
```

*Outputs from one of Shanaya's EC2 hosts. Your timings will differ.*

The exact 10 second pause in every deploy was the stop timeout. The stuck orders were jobs cut off by SIGKILL. Python had a SIGTERM handler that finished the current job, but it never got the signal.

---

## 5. The Wrapper Script Pattern

Sometimes you need a few steps before the app starts: check required settings, wait for a dependency, or pick a mode. The standard answer is a small entrypoint script that ends with `exec "$@"`. Official images like postgres and redis use this pattern.

```bash
#!/bin/sh
set -eu

if [ -z "${REDIS_URL:-}" ]; then
  echo "REDIS_URL is not set, refusing to start" >&2
  exit 1
fi

if [ "${1#-}" != "$1" ]; then
  set -- python worker.py "$@"
fi

exec "$@"
```

*docker-entrypoint.sh. It passes shellcheck with no warnings.*

- **set -eu:** stop on the first failed command or unset variable.
- **The REDIS_URL check:** fail fast with a clear message instead of a stack trace five seconds later.
- **The ${1#-} test:** if the first argument starts with a dash, like `--queue`, the user passed options, so the script puts `python worker.py` in front of them.
- **exec "$@":** replaces the shell with the real program, so the app becomes PID 1 and receives signals. Without `exec`, you are back to the shell form problem.

```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
COPY --chmod=0755 docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["python", "worker.py", "--queue", "orders"]
```

*The script is the ENTRYPOINT and the full default command is CMD. COPY --chmod needs BuildKit, which is the default builder today.*

With this image, `docker run dispatch-worker:1.5 --queue returns` still works, and `docker run -it dispatch-worker:1.5 sh` gives you a shell after the checks pass. If the app does not handle signals well, add `--init` to `docker run`, or `init: true` in Compose, and Docker starts a tiny init process that forwards signals and reaps zombie processes.

---

## 6. Overriding ENTRYPOINT in Compose and Kubernetes

Every tool can change both halves, but each names them differently. This mapping is a classic interview question.

| Dockerfile | docker run | Docker Compose | Kubernetes container spec |
|---|---|---|---|
| ENTRYPOINT | --entrypoint | entrypoint: | command: |
| CMD | arguments after the image | command: | args: |

Yes, Kubernetes `command` replaces the Docker ENTRYPOINT, not CMD. Mixing this up is one of the most common Kubernetes debugging sessions.

```yaml
services:
  worker-orders:
    image: dispatch-worker:1.5
    command: ["--queue", "orders"]
    stop_grace_period: 30s
  worker-returns:
    image: dispatch-worker:1.5
    command: ["--queue", "returns"]
  backfill:
    image: dispatch-worker:1.5
    entrypoint: ["python", "backfill.py"]
    command: ["--days", "7"]
```

*compose.yaml. Two workers share one image and only change arguments. The backfill job swaps the entrypoint completely.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: worker-returns
spec:
  replicas: 2
  selector:
    matchLabels:
      app: worker-returns
  template:
    metadata:
      labels:
        app: worker-returns
    spec:
      terminationGracePeriodSeconds: 30
      containers:
        - name: worker
          image: registry.example.in/dispatch-worker:1.5
          args: ["--queue", "returns"]
---
apiVersion: batch/v1
kind: Job
metadata:
  name: dispatch-backfill
spec:
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: backfill
          image: registry.example.in/dispatch-worker:1.5
          command: ["python", "backfill.py"]
          args: ["--days", "7"]
```

*The Deployment keeps the entrypoint script and only sets args. The Job sets command, which skips the script entirely. Both pass kubeconform.*

> 💡 **Watch the skipped wrapper**
> 
> When you override ENTRYPOINT with --entrypoint, Compose entrypoint or Kubernetes command, your wrapper script does not run. Its REDIS_URL check and any setup it does are skipped. That is often fine for a one off job, but know that it happens.

---

## 7. Common Myths

**✅ Pros**

- Reality: ENTRYPOINT is fixed, but --entrypoint, Compose entrypoint and Kubernetes command can all replace it.
- Reality: the two forms behave differently for signals, PID 1 and arguments.
- Reality: most images need both, the program in ENTRYPOINT and the defaults in CMD.
- Reality: an entrypoint script is safe as long as it ends with exec "$@".

**❌ Cons**

- Myth: ENTRYPOINT can never be changed once the image is built.
- Myth: shell form and exec form are just two ways to write the same thing.
- Myth: you should pick either ENTRYPOINT or CMD, never both.
- Myth: wrapper scripts always break signal handling.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Shell form ENTRYPOINT | App misses SIGTERM, every stop waits 10 s, run arguments ignored | Use the JSON exec form |
| Wrapper script without exec | The shell stays PID 1 and swallows signals | End the script with exec "$@" |
| Single quotes in the JSON array | Docker treats the line as shell form | Always use double quotes in exec form |
| Expecting $PORT to expand in exec form | The app receives the literal text $PORT | Expand it in a wrapper script or read the env in code |
| Using Kubernetes command to set flags | The entrypoint is replaced, so the binary is gone | Use args for flags, command only to swap the program |
| Script not executable | Container exits with permission denied | COPY --chmod=0755 or RUN chmod +x |

---

## 9. Interview Questions on This Topic

ENTRYPOINT versus CMD comes up in nearly every Docker round, usually followed by a question about signals.

| Question | What a strong answer includes |
|---|---|
| ENTRYPOINT vs CMD? | ENTRYPOINT is the fixed program, CMD is default arguments, run arguments replace CMD only |
| Exec form vs shell form? | Shell form runs /bin/sh -c, shell is PID 1, signals and arguments are lost |
| Why does docker stop take 10 seconds? | SIGTERM not reaching the app, stop timeout, then SIGKILL |
| How do you override ENTRYPOINT? | --entrypoint, Compose entrypoint, Kubernetes command |
| Why exec in an entrypoint script? | Replaces the shell so the app becomes PID 1 and gets signals |

#### A weak answer and a strong one

> ENTRYPOINT and CMD both run a command when the container starts. ENTRYPOINT is just harder to override.

> ENTRYPOINT is the executable that always runs and CMD supplies its default arguments, so docker run arguments replace CMD but get appended to ENTRYPOINT. I always use exec form, because shell form makes /bin/sh PID 1, which swallows SIGTERM and ignores arguments. We once had every container take exactly 10 seconds to stop and drop jobs because of that. Switching to exec form cut stop time to under a second. In Kubernetes, command maps to ENTRYPOINT and args to CMD.

The strong answer explains how the two combine, names the PID 1 problem, gives a real symptom with a number and finishes with the Kubernetes mapping. Each of those invites a follow up the candidate can handle.

---

## 10. Shanaya's Fix, Step by Step

1. **Confirm the cause:** read `/proc/1/cmdline` in a running container and see `/bin/sh -c` as PID 1.
2. **Switch to exec form:** `ENTRYPOINT ["docker-entrypoint.sh"]` with the full default command in CMD.
3. **Add exec to the script:** so Python becomes PID 1 after the checks.
4. **Lint it:** run hadolint on the Dockerfile and shellcheck on the script in CI.
5. **Test stop time:** `time docker stop worker` drops from 10.3 s to 0.4 s.
6. **Give long jobs room:** set `stop_grace_period: 30s` so a slow job can finish before any SIGKILL.

The next week, a full rolling deploy across 12 containers took 25 seconds instead of more than two minutes. Stuck orders after deploys went from around 30 a day to zero, and the ops team drained the returns queue with one `docker run` command that finally did what it said.

---

## 11. Try This Today

This takes about 15 minutes on Docker Desktop, or on a free tier Ubuntu instance with Docker installed.

- **Build two images:** one with `ENTRYPOINT sleep 300` and one with `ENTRYPOINT ["sleep"]` plus `CMD ["300"]`, both `FROM alpine:3.20`.
- **Run both:** with `docker run -d --name a` and `--name b`, then read `/proc/1/cmdline` in each.
- **Time the stop:** run `time docker stop a` and `time docker stop b` and compare.
- **Pass arguments:** run `docker run --rm image 5` on both and see which one actually sleeps 5 seconds.
- **Inspect:** run the `docker inspect` command from section 3 on both images.

---

## 12. Key Takeaways

- ENTRYPOINT is the fixed program a container runs; CMD and docker run arguments are passed to it.
- Always use exec form, because shell form makes /bin/sh PID 1 and loses both signals and arguments.
- A container that always takes exactly 10 seconds to stop is a strong sign SIGTERM is not reaching the app.
- Entrypoint scripts must end with exec "$@" so the app replaces the shell.
- Kubernetes command replaces ENTRYPOINT and args replaces CMD; Compose uses entrypoint and command.
- Next up is **COPY**, which explains exactly how files move from your build context into the image and how that affects the build cache.
