# Detached vs Interactive Mode

*Docker › Docker Containers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-detached-vs-interactive-mode

Kashvi was a backend engineer at a logistics software company in Hyderabad. The staging setup ran on one shared VM: an API, 14 queue workers and a Redis container holding the job queue. One afternoon Redis needed a version bump, so Kashvi removed the old container and typed `docker run --name staging-redis --network jobs redis:7`. Redis started, and its log lines filled the terminal. The prompt did not come back.

Kashvi wanted the prompt back to check the workers, so Kashvi pressed Ctrl+C. Redis printed *Received SIGINT scheduling shutdown* and exited. For the next 25 minutes all 14 workers failed to connect, 3,200 delivery jobs piled up, and eight QA testers sat waiting while everyone blamed the new Redis version. The version was fine. The missing piece was one letter: `-d`. A week later a different one letter mistake, an extra `-t`, broke a release pipeline. This lesson covers both.

![Map of this topic. At the top is Detached vs Interactive Mode. Below it are six parts: the three run modes, foreground, -d and -it. Attach, exec and detach, moving between modes. What -i and -t do, stdin and a terminal. Kashvi's staging outage, one Ctrl+C and 25 minutes. Modes in CI and Compose, and the TTY error. And interview questions, what they really ask.](../images/docker-detached-vs-interactive-mode/1796022599607-20056365.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Three Ways to Run a Container

> 💡 **In one line**
> 
> Detached mode (`-d`) runs a container in the background and gives your prompt back, while interactive mode (`-it`) connects your keyboard and a terminal to the process inside so you can type into it.

Every `docker run` answers one question: how is my terminal connected to this container? There are three common answers.

![How docker run connects your terminal. At the top, in black, is docker run, asking how the terminal is connected. Three choices sit in one row. Foreground with no flag, which leads to output streaming into your terminal, where Ctrl+C stops the app. Detached with -d, highlighted in yellow, which leads to the prompt coming back, and you read output with docker logs. Interactive with -it, highlighted in yellow, which leads to you typing inside, with keyboard and prompt attached.](../images/docker-detached-vs-interactive-mode/1796022600259-393213630.png)

*Same image, three very different experiences, decided by the flags.*

- **Foreground (no flag):** Docker attaches the container's stdout and stderr to your terminal. Your terminal is busy until the container exits. This is what Kashvi did by accident.
- **Detached (-d):** Docker starts the container, prints its ID and returns your prompt. Nothing is attached. This is how you run services.
- **Interactive (-it):** Docker keeps stdin open and gives the process a terminal, so shells and prompts behave like they do on your laptop.

---

## 2. What -i and -t Really Do

`-it` is two separate flags, and knowing them separately explains most of the strange behaviour people hit.

| Flags | stdin attached? | Terminal (TTY)? | What you see with bash |
|---|---|---|---|
| none | No | No | bash reads end of input and exits at once |
| -t only | No | Yes | A prompt appears, but nothing you type reaches it |
| -i only | Yes | No | Commands run, but no prompt and no line editing |
| -it | Yes | Yes | A normal shell with prompt, colours and Ctrl+C |
| -d | No | No | Container runs in the background |
| -dit | Yes, kept open | Yes | A shell waits in the background for you to attach |

- **-i, --interactive:** keeps the container's stdin open so input can flow in, from your keyboard or from a pipe.
- **-t, --tty:** allocates a pseudo terminal. Programs see a real terminal, so they print prompts, colours and progress bars.
- **-d, --detach:** runs the container in the background and prints the container ID.

```bash
docker run ubuntu:24.04 bash
echo $?
```

*Without -i, bash gets no input, reads end of file and exits with code 0. It looks like nothing happened.*

```plaintext
0
```

That silent exit confuses many beginners. The container did run. It simply had nothing to do.

---

## 3. Detached Mode for Services

Anything that should keep running, such as Redis, nginx, Postgres or your API, belongs in detached mode. The outputs below are from an Ubuntu 24.04 VM with Docker 27; your IDs will differ.

```bash
docker run -d --name staging-redis --network jobs --restart unless-stopped redis:7
```

*-d returns the prompt. --restart unless-stopped brings Redis back after a reboot.*

```plaintext
8f4c2a9e1b7d3c5f0a6e2d8b4c1f7a3e9d5b0c6a2f8e4d1b7c3a9e5f0d6b2c8a
```

To see what a detached container is doing, read its logs. `-f` follows new lines, and Ctrl+C here stops only the `docker logs` command, never the container.

```bash
docker logs -f --tail 3 staging-redis
```

```plaintext
1:M 30 Nov 2026 14:02:11.482 * Server initialized
1:M 30 Nov 2026 14:02:11.482 * Ready to accept connections tcp
1:M 30 Nov 2026 14:07:12.004 * 100 changes in 300 seconds. Saving...
```

> **Note**
> 
> Ctrl+C means different things in different places. In a foreground docker run it is sent to the container and usually stops the app. In docker logs -f it only stops you watching.

---

## 4. Interactive Mode for Shells and Tools

Use `-it` when a human needs to type: a shell to look around an image, a Python or Node REPL, or a tool that asks questions. Add `--rm` so the container disappears when you exit.

```bash
docker run -it --rm ubuntu:24.04 bash
```

*Opens a throwaway Ubuntu shell. Typing exit ends bash, which ends the container, and --rm deletes it.*

```plaintext
root@4b9e2c7a1f3d:/# cat /etc/os-release | head -1
PRETTY_NAME="Ubuntu 24.04.1 LTS"
root@4b9e2c7a1f3d:/# exit
exit
```

`-i` alone is useful when input comes from a pipe instead of a keyboard, for example loading a SQL dump into a running Postgres container.

```bash
docker exec -i staging-db psql -U postgres -d orders < orders-dump.sql
```

*No -t here: the input is a file, not a terminal.*

---

## 5. Moving Between Modes: attach, exec and detach

| Command | What it connects to | What exit or Ctrl+C does |
|---|---|---|
| docker attach name | The main process (PID 1) of the container | Can stop the whole container |
| docker exec -it name sh | A brand new process inside the container | Ends only that shell |
| Ctrl+P then Ctrl+Q | Detach key sequence while attached | Leaves; container keeps running |
| docker logs -f name | Read only view of output | Stops watching only |

The detach sequence Ctrl+P, Ctrl+Q works only when the container was started with `-i` and `-t`. You can change it with `--detach-keys` if Ctrl+P clashes with your shell history.

```bash
docker run -dit --name toolbox ubuntu:24.04 bash
docker attach toolbox
```

*Start a shell in the background, then attach to it later. Press Ctrl+P, Ctrl+Q to leave it running.*

For debugging a running service, `docker exec -it` is almost always the right choice. It starts a second process, so closing it cannot hurt the service. Many slim images have only `sh`, not `bash`.

```bash
docker exec -it staging-redis sh
docker inspect -f '{{.Config.Tty}} {{.Config.OpenStdin}}' staging-redis
```

*Open a debug shell, then check which mode a container was started in.*

```plaintext
false false
```

*Output of the inspect command for the detached Redis container: no TTY and no open stdin.*

---

## 6. Choosing the Right Mode

![Decision flow for picking a mode. A yellow decision at the top asks what the process needs. If it runs for days, use docker run -d and watch it with docker logs. If it needs your keyboard, use docker run -it for shells, REPLs and prompts. If it gets piped input in CI, use docker run -i, with no -t when there is no terminal. The detached path leads to a black box: debug it later with docker exec -it name sh.](../images/docker-detached-vs-interactive-mode/1796022601040-829301561.png)

*Pick the mode from what the process needs, not from habit.*

#### The TTY error in CI

A week after the Redis outage, Kashvi copied `docker run -it --rm migrate-tool:1.4.2 ./migrate up` from the README into a Jenkins stage. Jenkins has no terminal, so the step failed in one second:

```plaintext
the input device is not a TTY
```

Docker refuses `-t` when its own stdin is not a terminal. CI runners such as Jenkins, GitHub Actions and GitLab CI almost never give you one. The fix is to drop `-t`, or to choose the flags at runtime so the same script works on a laptop and in CI:

```bash
#!/usr/bin/env bash
set -euo pipefail

if [ -t 0 ]; then
  tty_flags=(-it)
else
  tty_flags=(-i)
fi

docker run --rm "${tty_flags[@]}" migrate-tool:1.4.2 ./migrate up
```

*`[ -t 0 ]` is true only when stdin is a terminal, so a human gets -it and a CI runner gets -i.*

#### The same ideas in Docker Compose

```yaml
services:
  redis:
    image: redis:7
    restart: unless-stopped
  toolbox:
    image: ubuntu:24.04
    command: bash
    stdin_open: true
    tty: true
```

*`stdin_open` is Compose for -i and `tty` is Compose for -t.*

`docker compose up -d` starts every service detached. `docker compose exec toolbox bash` then gives you an interactive shell, just like `docker exec -it`.

---

## 7. Kashvi's Fix, Step by Step

1. **Restart Redis detached:** `docker run -d --name staging-redis --network jobs --restart unless-stopped redis:7`.
2. **Watch safely:** `docker logs -f staging-redis`, where Ctrl+C only stops the view.
3. **Debug without risk:** `docker exec -it staging-redis redis-cli ping` answers PONG and leaves Redis untouched.
4. **Fix the pipeline:** replace -it with the runtime check script, so Jenkins gets -i only.
5. **Move staging to Compose:** every service starts with `docker compose up -d`, so nobody types a long run command by hand.
6. **Write it down:** the team README now says services use -d, humans use exec -it, and CI never uses -t.

The next Redis upgrade took four minutes. The workers reconnected on their own, the queue drained 3,200 jobs in under two minutes, and nobody in QA noticed anything.

> 💡 **Why this keeps happening**
> 
> Foreground mode is the default, so a service started without -d is quietly tied to one person's terminal. Closing that terminal or pressing Ctrl+C becomes a production change. Making -d a habit for services removes the trap completely.

---

## 8. Common Myths

**✅ Pros**

- Reality: -i and -t are separate; -i passes input, -t gives a terminal.
- Reality: a container that exits at once often just had no input or no long running command.
- Reality: docker exec starts a new process, so exiting it leaves the service running.
- Reality: -d only changes how your terminal connects; the container itself behaves the same.

**❌ Cons**

- Myth: -it is one flag that means interactive.
- Myth: a container that exits with code 0 straight away is broken.
- Myth: leaving a docker exec shell will stop the container.
- Myth: detached containers run with fewer resources or lower priority.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Starting a service without -d | Ctrl+C or a closed SSH session stops it | Run services with -d and a restart policy |
| Using -it in CI scripts | the input device is not a TTY | Use -i only, or check [ -t 0 ] first |
| Using docker attach to debug | Ctrl+C in the attached session stops PID 1 | Use docker exec -it name sh |
| Running bash without -i | Container exits instantly, looks broken | Use -it for any shell |
| Expecting bash in every image | exec fails on Alpine and slim images | Try sh when bash is missing |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the difference between -d and -it? | Background with prompt back versus stdin plus a TTY for typing |
| What do -i and -t do separately? | -i keeps stdin open, -t allocates a pseudo terminal |
| Why does docker run ubuntu exit at once? | bash gets no stdin, reads end of file and exits with code 0 |
| attach versus exec? | attach joins PID 1 and can stop it; exec starts a separate process |
| Why does -it fail in CI? | No terminal on stdin, so Docker refuses -t; use -i |

#### A weak answer and a strong one

> -d runs it in the background and -it is interactive mode for when you want to go inside.

> -d detaches, so Docker prints the ID and gives the prompt back, and I read output with docker logs. -i keeps stdin open and -t allocates a terminal, so -it is right for shells. In CI there is no terminal, so I use only -i or the run fails with the input device is not a TTY. To debug a running service I use docker exec -it, not attach, because attach joins PID 1 and Ctrl+C can stop it. We lost staging Redis for 25 minutes once because someone ran it in the foreground.

---

## 11. Try This Today

Any machine with Docker works, including a free tier Ubuntu instance on AWS. Plan for 15 minutes.

- **Feel the four combinations:** run `docker run --rm ubuntu:24.04 bash`, then the same with `-i`, `-t` and `-it`. Note what each one does. Press Ctrl+D or Ctrl+C to get out.
- **Detach and reattach:** run `docker run -dit --name lab ubuntu:24.04 bash`, then `docker attach lab`, then Ctrl+P, Ctrl+Q. Check `docker ps`.
- **Compare exec and attach:** type `exit` inside `docker exec -it lab bash` and inside `docker attach lab`. Only one of them stops the container.
- **Reproduce the CI error:** run `echo hi | docker run -it --rm alpine cat`, read the error, then remove `-t`.

---

## 12. Key Takeaways

- Foreground is the default and ties the container to your terminal; Ctrl+C there usually stops the app.
- -d runs services in the background; read them with docker logs.
- -i keeps stdin open and -t gives a terminal; -it is for humans typing.
- Use docker exec -it to debug, not docker attach, and leave an attached session with Ctrl+P, Ctrl+Q.
- Never use -t in CI; use -i or detect a terminal with [ -t 0 ].
- Next up is **Port Mapping**, which shows how -p connects a port on your host to a port inside the container so users can reach your detached services.
