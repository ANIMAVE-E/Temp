# CMD vs ENTRYPOINT

*Docker › Dockerfile*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-cmd-vs-entrypoint

Amaira was a backend engineer at a B2B invoicing company in Hyderabad. Every night a container called `reports-worker` built GST invoice PDFs for about 4,000 customers. In October the finance team asked for a backfill of September. Amaira ran `docker run reports-worker:2.2 --month 2026-09`, waited 25 minutes, and found that the job had built October again. The extra argument had simply vanished.

A second problem showed up on deploy day. The team rolled out a new version across 24 containers, and every `docker stop` hung for exactly 10 seconds before the container died. About 300 PDFs were left half written and customers got corrupt files by email. Both bugs came from one line in the Dockerfile: `ENTRYPOINT cd /app && python generate.py`. To fix it, Amaira had to understand what CMD and ENTRYPOINT really do.

![Map of this topic. A black header node reads CMD vs ENTRYPOINT and points to six parts. Two different jobs, program versus defaults. How they combine into the final command. Shell versus exec form, signals and PID 1. Entrypoint scripts, setup then exec. Kubernetes and Compose, command and args. Interview questions, what they really ask.](../images/docker-cmd-vs-entrypoint/1796022647504-837252245.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Two Instructions, Two Jobs

> 💡 **In one line**
> 
> ENTRYPOINT sets the program a container always runs, and CMD sets the default arguments or default command, which anyone can replace by typing arguments after the image name in docker run.

Both instructions decide what process starts when the container starts. The difference is how easy they are to override.

- **CMD:** a default. If you pass anything after the image name in `docker run`, CMD is replaced completely.
- **ENTRYPOINT:** the fixed part. Arguments after the image name are added to it, not swapped in. To replace it you need the explicit `--entrypoint` flag.

A good way to remember it: ENTRYPOINT is the verb, CMD is the default object. In `python generate.py --month current`, the program is the verb and the month is the part people should be able to change.

> If people should be able to swap the whole command, use CMD. If the image is a single tool and people should only change its arguments, use ENTRYPOINT with CMD as defaults.

---

## 2. How Docker Builds the Final Command

Docker takes the ENTRYPOINT, then appends either CMD or the arguments you typed. The result becomes process ID 1 inside the container.

![Flow of the final command. A white CMD node holds the default, --month current, and points to a yellow node: run args, if given, replace CMD entirely. A yellow ENTRYPOINT node, python generate.py, and the arguments both go into a white node where Docker joins them, entrypoint then arguments. The final black node is PID 1 in the container, python generate.py plus the arguments.](../images/docker-cmd-vs-entrypoint/1796022648707-245674651.png)

*Run arguments never replace ENTRYPOINT. They only replace CMD.*

Here is Amaira's fixed Dockerfile. Both instructions use the exec form, a JSON array of strings.

```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
ENTRYPOINT ["python", "generate.py"]
CMD ["--month", "current"]
```

*The program is fixed; the month is a default that can be overridden.*

```bash
docker run --rm reports-worker:2.3
docker run --rm reports-worker:2.3 --month 2026-09
docker run --rm -it --entrypoint bash reports-worker:2.3
```

*Default run, run with a new month, and a debug shell that replaces the entrypoint.*

The three commands start these processes:

```plaintext
python generate.py --month current
python generate.py --month 2026-09
bash
```

Notice the last one. Passing `--entrypoint` also clears the image's CMD, so the debug shell does not receive `--month current` as arguments.

#### Checking what an image will run

```bash
docker image inspect --format '{{json .Config.Entrypoint}} {{json .Config.Cmd}}' reports-worker:2.3
docker image inspect --format '{{json .Config.Entrypoint}} {{json .Config.Cmd}}' nginx:1.27
```

*Run this before guessing. It works for any image you have pulled.*

```plaintext
["python","generate.py"] ["--month","current"]
["/docker-entrypoint.sh"] ["nginx","-g","daemon off;"]
```

---

## 3. The Full Combination Table

Docker's documentation describes how the two instructions interact. This table is worth keeping open the first few times you write a Dockerfile.

| Dockerfile has | No run args | docker run image --month 2026-09 |
|---|---|---|
| Only CMD ["python", "generate.py"] | python generate.py | --month 2026-09 (fails, not a program) |
| Only ENTRYPOINT ["python", "generate.py"] | python generate.py | python generate.py --month 2026-09 |
| ENTRYPOINT exec form plus CMD exec form | python generate.py --month current | python generate.py --month 2026-09 |
| ENTRYPOINT in shell form | /bin/sh -c 'python generate.py' | Same; CMD and run args are ignored |
| Neither instruction | Inherited from the base image, or an error if there is none | Run args become the command |

Two more rules catch people out. Only the last CMD and the last ENTRYPOINT in a Dockerfile count. And if a base image defines CMD and your Dockerfile sets a new ENTRYPOINT, the inherited CMD is reset to empty, so set CMD again if you need defaults.

---

## 4. Shell Form, Exec Form and PID 1

Both instructions have two forms. The exec form `["python", "generate.py"]` runs the program directly. The shell form `python generate.py` wraps it as `/bin/sh -c "python generate.py"`.

That wrapper matters. Docker's documentation warns that in shell form the shell, not your app, can end up as PID 1. When you run `docker stop`, Docker sends SIGTERM to PID 1 and waits 10 seconds by default. A shell running as PID 1 does not pass the signal to its child, so the app never hears it. After 10 seconds Docker sends SIGKILL and the app dies mid task.

![Signal flow in two rows. Top row: docker stop sends SIGTERM to PID 1. In shell form PID 1 is /bin/sh. The signal is not passed on, so python keeps running, highlighted in yellow. Bottom row: after 10 seconds comes SIGKILL and half written files, highlighted in yellow. The black final node is the exec form fix, where python is PID 1 and exits cleanly.](../images/docker-cmd-vs-entrypoint/1796022649441-867621804.png)

*Amaira's 300 corrupt PDFs came from this exact path.*

Some shells replace themselves with the command when the line is a single simple command, but you cannot count on it, and a line with `&&` or a pipe always keeps the shell around. Amaira's `cd /app && python generate.py` was the worst case. The difference is easy to measure on an Ubuntu 24.04 host; your timings will be close.

```bash
time docker stop reports
```

*Before and after switching to exec form.*

```plaintext
reports

real	0m10.412s
user	0m0.021s
sys	0m0.014s

reports

real	0m0.684s
user	0m0.019s
sys	0m0.012s
```

> **Note**
> 
> If your app spawns child processes and does not reap them, add a tiny init. `docker run --init` starts tini as PID 1, which forwards signals and cleans up zombie processes.

---

## 5. Entrypoint Scripts: Setup, Then exec

Many official images, such as postgres and nginx, use a small shell script as ENTRYPOINT. It does setup work, then hands over to the real program. The key line is `exec "$@"`, which replaces the script with the command so the app becomes PID 1.

```bash
#!/bin/sh
set -e

case "$1" in
  -*) set -- python generate.py "$@" ;;
esac

if [ -n "${REPORTS_DB_URL_FILE:-}" ]; then
  REPORTS_DB_URL="$(cat "$REPORTS_DB_URL_FILE")"
  export REPORTS_DB_URL
fi

exec "$@"
```

*docker-entrypoint.sh: if the first argument is a flag like --month, the default program is put in front of it.*

```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
COPY --chmod=755 docker-entrypoint.sh /usr/local/bin/
ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["python", "generate.py", "--month", "current"]
```

*With this pattern, run args can be flags or a whole new command like bash.*

Now `docker run reports-worker:2.4 --month 2026-09` still works, and `docker run -it reports-worker:2.4 bash` gives a shell after the same setup, without needing `--entrypoint`.

---

## 6. The Same Idea in Compose and Kubernetes

Every tool that runs containers lets you override both parts, but the names differ. Kubernetes is the one that confuses people most.

| Tool | Replaces ENTRYPOINT | Replaces CMD |
|---|---|---|
| docker run | --entrypoint | Arguments after the image name |
| Docker Compose | entrypoint: | command: |
| Kubernetes pod spec | command: | args: |
| Amazon ECS task definition | entryPoint | command |

Yes, in Kubernetes `command` replaces ENTRYPOINT, not CMD. Here is the Job Amaira used for the September backfill on the company's EKS cluster. Only `args` is set, so the image's entrypoint stays.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: reports-backfill-2026-09
spec:
  backoffLimit: 2
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: reports
          image: registry.example.com/reports-worker:2.4
          args: ["--month", "2026-09"]
```

*If command were set too, it would replace docker-entrypoint.sh and skip the setup.*

```yaml
services:
  reports:
    image: reports-worker:2.4
    command: ["--month", "2026-09"]
  debug:
    image: reports-worker:2.4
    entrypoint: ["bash"]
    stdin_open: true
    tty: true
```

*compose.yaml: one service overrides the defaults, one swaps the program for a shell.*

---

## 7. Amaira's Fix, Step by Step

1. **Inspect the image:** `docker image inspect` showed a shell form ENTRYPOINT and an empty CMD.
2. **Switch to exec form:** `ENTRYPOINT ["docker-entrypoint.sh"]` with defaults in CMD, and `WORKDIR /app` instead of `cd`.
3. **Add the entrypoint script** with `exec "$@"` so Python becomes PID 1.
4. **Handle SIGTERM in the app:** finish the current PDF, then exit.
5. **Test both bugs:** run with `--month 2026-09` and time a `docker stop`.

The September backfill ran correctly in 23 minutes. The next deploy stopped all 24 containers in under a second each, with zero corrupt PDFs, and the rollout went from about 5 minutes to under one.

> 💡 **Pick by intent**
> 
> Ask one question: should someone running this image be able to replace the whole command? If yes, CMD alone is fine, as in a general base image. If the image is one tool, like a report generator or a CLI, use ENTRYPOINT for the tool and CMD for its default flags.

---

## 8. Common Myths

**✅ Pros**

- Reality: run args replace CMD and are appended to ENTRYPOINT; --entrypoint replaces ENTRYPOINT.
- Reality: they work best together, ENTRYPOINT as the program and CMD as defaults.
- Reality: shell form can leave /bin/sh as PID 1, so signals may never reach the app.
- Reality: in Kubernetes, command replaces ENTRYPOINT and args replaces CMD.

**❌ Cons**

- Myth: ENTRYPOINT can never be overridden.
- Myth: you must choose either CMD or ENTRYPOINT, never both.
- Myth: shell form and exec form behave the same, only the syntax differs.
- Myth: Kubernetes command maps to Docker CMD because the names match.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Shell form ENTRYPOINT | Run args are ignored and docker stop waits 10 seconds | Use the exec form JSON array |
| Entrypoint script without exec | The script stays PID 1 and the app misses SIGTERM | End the script with exec "$@" |
| Single quotes in the JSON array | Docker treats it as shell form because it is not valid JSON | Always use double quotes in exec form |
| Setting command: in a Kubernetes pod to pass flags | The image entrypoint and its setup are skipped | Use args: for flags, command: only to replace the program |
| Setting ENTRYPOINT on top of a base image's CMD | The inherited CMD is reset to empty | Set CMD again in your own Dockerfile |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the difference between CMD and ENTRYPOINT? | ENTRYPOINT is the program, CMD is default args; run args replace CMD only |
| How do you override ENTRYPOINT? | docker run --entrypoint, Compose entrypoint:, Kubernetes command: |
| Shell form vs exec form? | Shell form wraps in /bin/sh -c, can break signal handling and ignores args |
| Why does docker stop take 10 seconds? | PID 1 ignores SIGTERM, Docker waits the grace period then sends SIGKILL |
| What does exec "$@" do in an entrypoint script? | Replaces the script with the real command so it becomes PID 1 |

#### A weak answer and a strong one

> CMD and ENTRYPOINT both run commands. ENTRYPOINT cannot be changed and CMD can.

> ENTRYPOINT sets the executable and CMD sets default arguments. Docker appends CMD to ENTRYPOINT, and anything after the image name in docker run replaces CMD only; --entrypoint replaces the other part. I always use exec form, because shell form wraps the app in /bin/sh, which ignores run args and can swallow SIGTERM. We had 10 second stops and corrupt files from that until we switched to an entrypoint script ending in exec "$@".

The strong answer explains how they combine, names the override flag, raises the signal problem and ties it to a real fix.

---

## 11. Try This Today

About 15 minutes with Docker Desktop or on a free tier Linux instance. Create a folder with this Dockerfile, then build it with `docker build -t pingtest .`.

```dockerfile
FROM alpine:3.20
ENTRYPOINT ["ping", "-c", "3"]
CMD ["localhost"]
```

- **Default:** `docker run --rm pingtest` pings localhost three times.
- **Replace CMD:** `docker run --rm pingtest 1.1.1.1` pings 1.1.1.1 instead.
- **Replace ENTRYPOINT:** `docker run --rm --entrypoint echo pingtest hello` prints hello.
- **Inspect:** `docker image inspect --format '{{json .Config.Entrypoint}} {{json .Config.Cmd}}' pingtest`
- **Break it:** change ENTRYPOINT to shell form `ENTRYPOINT ping -c 3`, rebuild and see that both the default run and `pingtest 1.1.1.1` now fail, because shell form ignores CMD and run args.

---

## 12. Key Takeaways

- ENTRYPOINT is the program; CMD is the default command or default arguments.
- Arguments after the image name replace CMD and are appended to ENTRYPOINT.
- Use exec form so your app is PID 1, receives SIGTERM and stops cleanly.
- Entrypoint scripts should end with exec "$@".
- In Kubernetes, command replaces ENTRYPOINT and args replaces CMD.
- Next up is **COPY vs ADD**, which explains how files get into an image and why COPY is the safe default.
