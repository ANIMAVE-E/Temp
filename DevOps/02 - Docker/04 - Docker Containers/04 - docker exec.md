# docker exec

*Docker › Docker Containers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-exec

Ahana was an SRE at an insurance tech company in Gurugram. On a Friday evening a new version of the claims API went out, and within 20 minutes 3,400 requests had failed with 502 errors. Every call from the claims API to the internal quotes service was timing out, but the quotes service itself looked perfectly healthy.

The team lead wanted to roll back, which meant a 25 minute pipeline run. A senior developer suggested rebuilding the image with curl and debugging tools added, which was another 25 minutes, and would replace the very container that was misbehaving. Ahana asked for five minutes first. The container was still running, and the answer was almost certainly inside it.

Four commands later Ahana had the cause, and the fix was live in under a minute. Every one of those commands started with `docker exec`.

![Map of this topic. A black header node reads docker exec and points to six parts. What it is, a new process inside a container. How it works, joining the namespaces. Everyday flags, -it, -u, -w and -e. Live debugging, Ahana's 502 incident. No shell in the image, using debug containers. Interview questions on exec versus run versus attach.](../images/docker-docker-exec/1796022852201-516656530.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What docker exec Is

> 💡 **In one line**
> 
> docker exec starts an extra process inside a container that is already running, sharing its filesystem, network and process view, without restarting the container or touching its main process.

It is the closest thing Docker has to SSH into a server, but there is no SSH involved. Nothing new is created: no new container, no new image, no new network. You get one more process in the same box, and when that process ends, the container carries on exactly as before.

```bash
docker exec [OPTIONS] CONTAINER COMMAND [ARG...]
```

*You can name the container or use enough of its ID to be unique.*

---

## 2. How It Works Under the Hood

A container is a normal Linux process isolated by namespaces and limited by a cgroup. `docker exec` asks the runtime to start a new process and place it into the *same* namespaces and cgroup as the container's PID 1.

![Flow of docker exec from top to bottom. You type docker exec -it api sh and the CLI calls dockerd. A decision asks whether the container is running. If no, a grey error node says it is not running or is paused. If yes, runc joins the net, pid and mnt namespaces of PID 1, shown in yellow. Then a new process, sh, starts in the same cgroup but is not PID 1, also yellow. Finally the black node shows your terminal connected to sh.](../images/docker-docker-exec/1796022852962-903877590.png)

*exec needs a live PID 1 to join. A stopped container has no namespaces left.*

- **Same view:** the new process sees the container's files, network interfaces, host name and processes.
- **Same limits:** it counts against the container's memory and CPU limits.
- **Same defaults:** it runs as the image's USER, in its WORKDIR, with the container's environment variables, unless you override them.
- **Not PID 1:** if the main process exits, the container stops and your exec session is killed with it.

On an Ubuntu 24.04 host the errors look like this when the container is not in the running state; your IDs will differ.

```plaintext
Error response from daemon: container 9c1e4b7a2f3d is not running
Error response from daemon: container 4d2a9f0c7e11 is paused, unpause the container before exec
```

---

## 3. Everyday Commands and Flags

```bash
docker exec api cat /etc/os-release
docker exec -it api sh
docker exec -u 0 -it api sh
docker exec -w /app/config api ls -l
docker exec -e LOG_LEVEL=debug api node scripts/check-queue.js
docker exec -d api touch /tmp/drain
```

*A one off command, an interactive shell, a root shell, a different working directory, an extra variable for one process and a background command.*

| Flag | What it does | Typical use |
|---|---|---|
| -i | Keeps stdin open | Piping input in, or any interactive session |
| -t | Allocates a terminal | Shells and tools like top that need a TTY |
| -u, --user | Runs as a user or UID, such as -u 0 | Reading root owned files in a non root image |
| -w, --workdir | Starts in a given directory | Running scripts relative to a project path |
| -e, --env-file | Adds variables for this process only | Turning on debug output for one run |
| -d, --detach | Runs in the background | Triggering a task without waiting |
| --privileged | Gives this process extended privileges | Rare kernel level debugging; avoid in production |

`docker exec` returns the exit code of the command it ran, so it works inside scripts and health checks.

```bash
docker exec db pg_isready -U claims
echo $?
```

```plaintext
/var/run/postgresql:5432 - accepting connections
0
```

---

## 4. Quoting: Whose Shell Expands What

This trips up almost everyone once. Your *host* shell expands variables, wildcards and pipes before Docker ever sees the command.

```bash
docker exec api echo "$HOSTNAME"
docker exec api sh -c 'echo "$HOSTNAME"'
docker exec api sh -c 'ls /var/log/app/*.log | wc -l'
```

*The first prints the host's name. The second and third run inside a shell in the container, so the variable, the wildcard and the pipe all belong to the container.*

```plaintext
ip-10-0-4-17
7b1d2e9f4c3a
12
```

The rule: when a command needs a pipe, a redirect, a wildcard or a variable from inside the container, wrap it in `sh -c '...'` with single quotes.

---

## 5. Ahana's Five Minutes: Debugging a Live Container

Here is what Ahana actually ran, in order. The outputs are from the Ubuntu 24.04 EC2 host that night; your values will differ.

1. **Get a shell:** `docker exec -it api bash` failed because the slim image had no bash, so Ahana used `sh`.
2. **Check config:** confirm what the app thinks it should call.
3. **Check name resolution:** see whether that name resolves at all inside the container.
4. **Check the network:** compare the API's networks with the quotes service's networks.
5. **Fix and verify:** correct the deploy script, redeploy, and test from inside again.

```plaintext
OCI runtime exec failed: exec failed: unable to start container process: exec: "bash": executable file not found in $PATH: unknown
```

```bash
docker exec api sh -c 'env | grep QUOTES'
docker exec api getent hosts quotes
echo $?
docker exec api cat /etc/resolv.conf
```

*`getent hosts` asks the system resolver, the same way the app would, and exits with 2 when a name is not found.*

```plaintext
QUOTES_URL=http://quotes:8000
2
nameserver 10.0.0.2
search ap-south-1.compute.internal
```

Two clues in one go. The name `quotes` did not resolve, and the resolver was the VPC's DNS server instead of `127.0.0.11`, Docker's embedded DNS on user defined networks. Container names only resolve on those networks.

```bash
docker inspect -f '{{range $k, $v := .NetworkSettings.Networks}}{{$k}} {{end}}' api quotes
```

```plaintext
bridge
claimsnet
```

The new deploy script had dropped the `--network claimsnet` flag, so the API landed on the default bridge network. Ahana put the flag back, redeployed the API container in about 40 seconds, and checked from inside again.

```bash
docker exec api getent hosts quotes
docker exec api wget -qO- http://quotes:8000/health
```

```plaintext
172.20.0.5      quotes
{"status":"ok"}
```

> 💡 **Why exec won**
> 
> The rollback and the rebuild would both have replaced the broken container before anyone understood it, and the same bug would have shipped again on Monday. docker exec looked at the real container, with its real network and real config, and turned a 50 minute plan into a five minute diagnosis.

---

## 6. When the Image Has No Shell

Production images are often slim or distroless, with no shell, no curl and no package manager. That is good for security, but `docker exec -it app sh` simply fails. The answer is a separate debug container that **joins the target's namespaces**.

![Decision flow for looking inside a container. The black start node says you need to look inside a live container. First decision: is it running? If no, use docker logs and docker inspect. If yes, a second decision asks whether the image has a shell. If yes, run docker exec -it api sh and look around directly, shown in yellow. If no, start a debug container such as netshoot that shares its network, also yellow.](../images/docker-docker-exec/1796022853648-695709921.png)

*Pick the tool by the container's state and what its image contains.*

```bash
docker run --rm -it --network container:api --pid container:api nicolaka/netshoot:v0.13
docker cp api:/app/config/settings.json ./settings.json
```

*`--network container:api` shares the API's network stack, so `dig`, `curl` and `ss` see exactly what the API sees. `--pid container:api` shares its process list. `docker cp` copies files out without any shell at all.*

> **Note**
> 
> Kubernetes has the same two tools: `kubectl exec -it pod-name -- sh` for images with a shell, and `kubectl debug` to attach an ephemeral debug container when there is none.

---

## 7. exec vs run vs attach

| Command | Starts from | What you get | Exiting does what |
|---|---|---|---|
| docker exec | A running container | A new extra process inside it | Ends only that extra process |
| docker run | An image | A brand new container | Stops that new container when PID 1 ends |
| docker attach | A running container | Your terminal joined to PID 1 itself | Ctrl+C can stop the main process |
| docker logs | Any container, even exited | Its stdout and stderr history | Nothing, it only reads |

That last column is why `attach` is dangerous on a production service: pressing Ctrl+C sends the signal to the app itself. With `exec`, the worst you can do is close your own shell.

---

## 8. Common Myths

**✅ Pros**

- Reality: exec adds a process; the container and its main process keep running.
- Reality: fixes made through exec live in the writable layer and vanish on the next deploy.
- Reality: exec needs a running container; for an exited one use logs, inspect or cp.
- Reality: no SSH server is needed; exec goes through the Docker API.

**❌ Cons**

- Myth: docker exec restarts or replaces the container.
- Myth: editing a config file through exec is a proper fix.
- Myth: you can exec into a crashed container to see what happened.
- Myth: containers need an SSH server so you can get inside.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hot fixing files inside a production container | The fix disappears on the next deploy and nobody knows it existed | Fix the image or config in Git and redeploy |
| Using -t when redirecting output, as in pg_dump > file | The TTY adds carriage returns and mixes in stderr, corrupting the dump | Drop -t for anything you redirect or pipe |
| Expecting $VAR to come from the container | The host shell expands it first | Use sh -c with single quotes |
| Running every exec as root with -u 0 | Files you create end up owned by root and the app cannot write them | Use the image's user and switch to root only when needed |
| Using docker attach to look around | Ctrl+C stops the production process | Use docker exec -it for a separate shell |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does docker exec do? | Starts an extra process in a running container's namespaces and cgroup |
| exec vs attach? | exec makes a new process; attach joins PID 1, so Ctrl+C can stop the app |
| Why does exec fail with executable not found? | The image has no bash or sh; use sh, or a debug container |
| How do you debug a distroless container? | A netshoot style container with --network and --pid container:NAME, or kubectl debug |
| Are changes made via exec permanent? | They live in the writable layer and are lost when the container is replaced |

#### A weak answer and a strong one

> docker exec lets you go inside a container and run commands, like docker exec -it container bash.

> docker exec starts a new process in the namespaces and cgroup of a running container, so it sees the same files and network as the app without restarting it. I use it for quick checks like env, getent hosts and wget to a dependency, wrapping anything with pipes or variables in sh -c. For images with no shell I start netshoot with --network container:name. I once found a 502 incident in five minutes that way: getent showed the API had been deployed onto the default bridge network.

---

## 11. Try This Today

This takes about 15 minutes on Docker Desktop, a Linux VM or the free Play with Docker lab.

- **Set up:** run `docker network create lab`, then `docker run -d --name web --network lab nginx:1.27` and `docker run -d --name loner nginx:1.27`.
- **Explore:** run `docker exec -it web sh`, then `cat /etc/resolv.conf` and `getent hosts loner`. Exit and compare with `docker exec loner getent hosts web`.
- **See the quoting rule:** compare `docker exec web echo "$HOSTNAME"` with `docker exec web sh -c 'echo "$HOSTNAME"'`.
- **Try a debug container:** run `docker run --rm -it --network container:web nicolaka/netshoot:v0.13` and then `ss -tlnp` to see nginx listening on port 80.

---

## 12. Key Takeaways

- docker exec runs an extra process inside a running container without restarting it.
- The process shares the container's namespaces, cgroup, user, working directory and environment unless you override them.
- Wrap pipes, wildcards and container variables in sh -c with single quotes.
- For images without a shell, use a debug container that joins the target's network and process namespaces.
- Changes made through exec are temporary; real fixes go into the image or config and get redeployed.
- Next up is **docker ps**, which shows how to list, filter and format containers so you can find the right one to inspect or exec into.
