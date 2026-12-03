# Container Not Starting

*Docker › Docker Debugging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-container-not-starting

Advik worked on the platform team of a logistics startup in Hyderabad. The company's order tracker service showed live rider locations to about 40,000 delivery riders and their customers, and it ran as a Docker container on six Linux hosts behind a load balancer. On a Friday evening release, version 3.8.0 went out. Within a minute the dashboards turned red. Every container was stuck in *Restarting*, starting and dying every few seconds.

Nobody read the logs at first. People restarted Docker, rebooted one host, and pulled the image again. Live tracking was frozen for 25 minutes before someone rolled back to 3.7.2. Customer support took more than 1,800 "where is my order" calls that evening. On Monday, Advik sat down to find the real cause, and it took four minutes once the right commands were run in the right order.

![Map of this topic. At the top is Container Not Starting. Below it are six parts: what it really means, PID 1 exits or never runs. The usual suspects, CRLF line endings, ports, environment variables and CPU architecture. First four commands, docker ps -a, docker logs and docker inspect. Shell into the image, using --entrypoint sh. Exit codes, 0, 1, 126, 127 and 137. And interview questions, what they really ask.](../images/docker-container-not-starting/1796028347363-117500322.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What "Not Starting" Really Means

> 💡 **In one line**
> 
> A container lives exactly as long as its main process, PID 1, so a container that is not starting is one whose main process either could not be launched at all or launched and exited almost immediately.

This one idea removes most of the mystery. Docker does not keep a container "up" on its own. It starts one process from the image's `ENTRYPOINT` and `CMD`. When that process ends, for any reason, the container stops. If a restart policy like `unless-stopped` is set, Docker starts it again, and you see the endless *Restarting* loop Advik saw.

So the question is never "why is Docker broken?" It is "why did my process exit?" The answer is nearly always written down already, in the CLI output, the logs or the container state.

---

## 2. Two Places a Start Can Fail

A container goes through a create step and a start step. Where it fails decides where the error shows up.

![Lifecycle of a container start from top to bottom. docker run or compose up, in black, leads to Create, which sets up the image, mounts and ports. If create fails, the error appears in the CLI output with exit code 125, 126 or 127, shown in grey. Otherwise Docker moves to Start PID 1, in yellow, which execs ENTRYPOINT plus CMD. From there either the process stays in the foreground and the container shows Up, or the process exits, its code is saved and you read the logs. An exited process then hits the restart policy, in black, which gives a Restarting loop or an Exited status.](../images/docker-container-not-starting/1796028348042-227370882.png)

*Create errors appear in your terminal. Errors after start live in docker logs and docker inspect.*

| Where it failed | What you see | Where to look |
|---|---|---|
| Before create | Unable to find image, pull access denied | The docker run or compose output |
| During create or exec setup | port is already allocated, executable file not found | The docker run output and its exit code |
| After the process started | Exited (1), Restarting (255) | docker logs, then docker inspect |

---

## 3. The First Four Commands

Run these in order before changing anything. The outputs below are from one of Advik's Ubuntu 24.04 hosts running Docker Engine 28; your IDs and times will differ.

#### 1. Is it there, and how did it exit?

```bash
docker ps -a --filter name=order-tracker
```

*`-a` includes stopped containers. Without it, a container that keeps dying may not appear at all.*

```plaintext
CONTAINER ID   IMAGE                          COMMAND                  CREATED         STATUS                           PORTS     NAMES
9f3c2a1b7d4e   fleetops/order-tracker:3.8.0   "/app/entrypoint.sh …"   3 minutes ago   Restarting (255) 6 seconds ago             order-tracker
```

#### 2. What did the process say before it died?

```bash
docker logs --tail 3 order-tracker
```

*Logs survive restarts and exits, so this works on a dead container too.*

```plaintext
exec /app/entrypoint.sh: no such file or directory
exec /app/entrypoint.sh: no such file or directory
exec /app/entrypoint.sh: no such file or directory
```

#### 3. What does Docker record about the state?

```bash
docker inspect -f 'status={{.State.Status}} exit={{.State.ExitCode}} oom={{.State.OOMKilled}} restarts={{.RestartCount}}' order-tracker
```

```plaintext
status=restarting exit=255 oom=false restarts=41
```

#### 4. What is the image trying to run?

```bash
docker image inspect -f '{{json .Config.Entrypoint}} {{json .Config.Cmd}} {{.Os}}/{{.Architecture}}' fleetops/order-tracker:3.8.0
```

```plaintext
["/app/entrypoint.sh"] ["uvicorn","app.main:app","--host","0.0.0.0","--port","8000"] linux/amd64
```

Now the puzzle was clear. The image was the right architecture, the entrypoint was set, and yet the kernel said the file did not exist. That message has a well known second meaning, which section 6 uncovers.

---

## 4. Reading the Exit Code

The exit code narrows the cause before you read a single log line. Codes above 128 mean the process was killed by a signal: subtract 128 to get the signal number.

| Exit code | Usual meaning | First thing to check |
|---|---|---|
| 0 | The process finished normally | Is CMD a one off script, or a server that went to the background? |
| 1 | The application raised an error | docker logs for the stack trace or message |
| 125 | docker run itself failed | Flags, the daemon error in your terminal |
| 126 | Command found but cannot run | Execute permission on the entrypoint |
| 127 | Command not found | Path and spelling of ENTRYPOINT or CMD |
| 137 | Killed with SIGKILL (128 + 9) | OOMKilled in docker inspect, memory limits |
| 143 | Stopped with SIGTERM (128 + 15) | Usually a normal docker stop |
| 255 | Often the runtime could not exec the entrypoint | exec errors in docker logs |

> **Note**
> 
> Exit code 0 surprises beginners the most. A container running `service nginx start` or a plain `bash` with no terminal exits with 0 straight away, because the main process finished. Servers must run in the foreground, for example `nginx -g 'daemon off;'`.

---

## 5. The Usual Suspects

Most failed starts on real teams come from this short list. Match the message, then confirm before fixing.

| Message or symptom | Likely cause | Fix |
|---|---|---|
| exec ...: no such file or directory, but the file exists | Windows CRLF line endings in the shebang line | Convert to LF, add .gitattributes |
| exec format error | Image built for arm64 running on amd64, or the reverse | docker buildx build --platform linux/amd64 |
| executable file not found in $PATH | Wrong ENTRYPOINT or CMD path, file not copied | Fix the path, check COPY in the Dockerfile |
| permission denied on the entrypoint | Script is not executable | COPY --chmod=755 or chmod +x before build |
| port is already allocated | Another container or process holds the host port | Free it or pick another host port |
| Missing variable message, exit 1 or 2 | Required environment variable not set | Pass -e or --env-file, check names |
| Connection refused to the database, then exit | App starts before its database is ready | Healthcheck plus depends_on condition |
| Exit 137 and OOMKilled true | Memory limit too low for startup | Raise --memory or tune the app heap |

```bash
sudo ss -ltnp 'sport = :8000'
docker ps --filter publish=8000
```

*For a port clash: the first command shows any host process on port 8000, the second shows any container publishing it.*

---

## 6. Getting a Shell Inside a Broken Image

You cannot `docker exec` into a container that is not running. Instead, start a fresh throwaway container from the same image and replace the entrypoint with a shell. This is the single most useful trick for startup failures.

```bash
docker run --rm --entrypoint sh fleetops/order-tracker:3.8.0 -c 'ls -l /app/entrypoint.sh; head -1 /app/entrypoint.sh | od -c'
```

*`--entrypoint sh` skips the broken script. `od -c` prints every byte of the first line, including invisible ones.*

```plaintext
-rwxr-xr-x 1 root root 312 Nov 28 11:20 /app/entrypoint.sh
0000000   #   !   /   b   i   n   /   s   h  \r  \n
0000013
```

There it was: `\r` after `/bin/sh`. A developer had edited the script on Windows and the editor saved it with CRLF line endings. The kernel read the shebang as a request for an interpreter called `/bin/sh\r`, which does not exist, so it returned "no such file or directory". The message was about the interpreter, not the script.

- **Image has no shell:** distroless and scratch images have no `sh`. Use `docker cp` to copy files out of the stopped container, or use a debug variant of the base image.
- **Copy files out:** `docker cp order-tracker:/app/entrypoint.sh .` works even on an exited container.
- **Check what changed:** `docker history` on the old and new tags shows which layers differ.

---

## 7. Advik's Fix, Done Properly

The same five steps work for every startup failure. Each step either finds the cause or tells you where to look next.

![Debugging flow in two rows. First row, left to right: docker ps -a shows status and exit code, then docker logs shows the last error lines, highlighted in yellow, then docker inspect shows the State and OOMKilled. Second row: shell into the image with --entrypoint sh, highlighted in yellow, then fix and redeploy with a new tag and verify the container is Up, shown in black.](../images/docker-container-not-starting/1796028348702-661294883.png)

*Read what Docker already recorded before you restart, reboot or repull anything.*

1. **Status:** `docker ps -a` showed *Restarting (255)*.
2. **Logs:** `docker logs` showed the exec error on every restart.
3. **State:** `docker inspect` ruled out memory, and the image was linux/amd64.
4. **Shell:** `od -c` exposed the `\r` in the shebang line.
5. **Fix:** converted the file to LF, made Git enforce it, and shipped 3.8.1.

```plaintext
*.sh text eol=lf
```

*.gitattributes in the repository root. Git now checks out shell scripts with LF endings on every machine, Windows included.*

```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY --chmod=755 entrypoint.sh /app/entrypoint.sh
COPY app/ /app/app/
USER 1000:1000
ENTRYPOINT ["/app/entrypoint.sh"]
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
```

*COPY --chmod sets the execute bit at build time, so permission denied cannot return. It needs BuildKit, the default builder since Docker 23.*

```bash
#!/bin/sh
set -eu
: "${DATABASE_URL:?DATABASE_URL is required}"
exec "$@"
```

*entrypoint.sh fails fast with a clear message when a required variable is missing, then exec hands PID 1 to uvicorn.*

```bash
if grep -rlI $'\r' --include='*.sh' .; then echo 'CRLF found in shell scripts'; exit 1; fi
```

*A CI step that fails the build if any shell script still has CRLF endings.*

> 💡 **What changed**
> 
> The second time, Advik read before acting. docker ps, docker logs and one throwaway shell found the cause in four minutes, while restarts and reboots had burned 25. A two line Git rule and a CI check now stop the same bug from reaching any host.

---

## 8. Common Myths

**✅ Pros**

- Reality: docker logs works on exited and restarting containers too.
- Reality: a container stops when its main process ends, even with exit code 0.
- Reality: "no such file or directory" can mean the interpreter in the shebang is missing.
- Reality: a restart policy hides the crash; it never fixes the cause.

**❌ Cons**

- Myth: you cannot see logs once a container has stopped.
- Myth: a container keeps running until someone stops it.
- Myth: that error always means the script was not copied into the image.
- Myth: restart: always makes a service reliable.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Restarting Docker or rebooting first | Minutes lost, the evidence is unchanged | Read docker ps -a and docker logs first |
| Using docker ps without -a | The dead container seems to have vanished | Always add -a when debugging |
| Running the server in the background | Exit 0 the moment the start script ends | Keep the main process in the foreground |
| Shell form ENTRYPOINT with no exec | Signals go to sh, not to the app | Use exec form, and exec "$@" in scripts |
| Building on an Apple Silicon Mac only | exec format error on amd64 servers | Build with --platform linux/amd64 or multi platform |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| A container exits right after docker run. What do you do? | ps -a, logs, inspect State, then a shell with --entrypoint |
| Why would a container exit with code 0? | Main process finished, server daemonised, no TTY for bash |
| What does exit code 137 mean? | SIGKILL, 128 + 9, check OOMKilled and memory limits |
| How do you debug an image whose entrypoint fails? | docker run --rm -it --entrypoint sh, docker cp, docker history |
| The file exists but exec says no such file. Why? | CRLF shebang or missing interpreter, wrong architecture variants |

#### A weak answer and a strong one

> I would restart the container and if that does not work I would rebuild the image.

> A container lives as long as PID 1, so I find out why that process exited. I check docker ps -a for the exit code, docker logs for the last message and docker inspect for OOMKilled. If the entrypoint itself fails, I run the image with --entrypoint sh and look inside. In one outage the message was exec no such file or directory, and od -c showed a CRLF shebang from a Windows editor. We fixed it with a .gitattributes rule and a CI check.

---

## 11. Try This Today

Break a container on purpose and diagnose it. It takes about 15 minutes on Docker Desktop or any Linux machine with Docker.

- **Create:** an `entrypoint.sh` with `#!/bin/sh` and `exec "$@"`, then convert it to CRLF with `unix2dos`, or with `sed -i 's/$/\r/' entrypoint.sh` on Linux.
- **Build:** a short Dockerfile from `alpine:3.20` that copies it with `--chmod=755` and uses it as ENTRYPOINT with `CMD ["sleep", "300"]`.
- **Diagnose:** run it, then use `docker ps -a`, `docker logs` and `--entrypoint sh` with `od -c` to find the `\r`.
- **Bonus:** run `docker run alpine:3.20 sh` without `-it` and explain why it exits with code 0.

---

## 12. Key Takeaways

- A container lives as long as its main process; not starting means PID 1 never ran or exited early.
- docker ps -a, docker logs and docker inspect answer most cases before you change anything.
- Exit codes narrow the cause: 0 finished, 1 app error, 126 not executable, 127 not found, 137 killed.
- "no such file or directory" on an existing script usually means a CRLF shebang or a missing interpreter.
- docker run --entrypoint sh gives you a shell inside an image whose entrypoint is broken.
- Next up is **Disk Space Issues**, which shows how to find and safely clean what Docker quietly fills your disk with.
