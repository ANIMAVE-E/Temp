# Docker Client

*Docker › Docker Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-client

Tara was an SRE at an IT services company in Chennai that ran the build platform for a bank's loan app. One Tuesday afternoon Tara's MacBook was down to 9 GB of free disk, mostly old Docker images. The fix looked obvious: `docker system prune -a -f`. It finished in a few seconds and reported *Total reclaimed space: 38.4GB*. Tara smiled, then noticed the laptop still had only 9 GB free.

A week earlier, while debugging a CI issue, Tara had added `export DOCKER_HOST=ssh://ci@build-01.internal` to `~/.zshrc` and forgotten about it. The prune had run on the shared build server, not the laptop. Every cached base image and build layer for 12 teams was gone. For the rest of the afternoon, builds that normally took 4 minutes took 19, and two releases slipped to the next morning.

Nothing was hacked and nothing was broken in Docker. Tara simply did not know which daemon the client was talking to. This lesson is about that client: what it is, how it decides where to send your commands, and how to make sure it never surprises you.

![Map of this topic. A black header box says Docker Client and points to a dashed group of six boxes in two rows. Top row: What the client is, a messenger, not a worker. Commands become API calls, HTTP over a socket. Finding the daemon, flags, environment and config. Bottom row: Contexts, named daemon targets. Client at work, Tara's 38 GB prune. Interview questions, what they really ask.](../images/docker-docker-client/1796022780970-346690072.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Docker Client Actually Is

> 💡 **In one line**
> 
> The Docker client is the docker command line program; it turns what you type into HTTP requests on the Docker Engine API and sends them to a Docker daemon, which does the actual work of building images and running containers.

Docker uses a client and server design. The **client** is the `docker` binary. The **server** is the daemon, `dockerd`, which you will study in the next lesson. The client never starts a container itself. It does not even need to be on the same machine as the daemon.

- **Where it lives:** on Ubuntu with Docker's official packages it is `/usr/bin/docker`; Docker Desktop on a Mac usually links it into `/usr/local/bin`.
- **What it keeps locally:** a config folder at `~/.docker/` with registry logins, contexts and CLI plugins such as `docker compose` and `docker buildx`.
- **What it does not keep:** images, containers, volumes or networks. Those all belong to the daemon it is talking to.

> Every docker command is a question for a daemon. The only real question is: which daemon?

---

## 2. Client and Server Are Separate Programs

The quickest proof is `docker version`, which prints two sections. The output below is from an Ubuntu 24.04 server, trimmed for space; your versions will differ.

```bash
docker version
```

```plaintext
Client: Docker Engine - Community
 Version:           29.1.2
 API version:       1.52
 OS/Arch:           linux/amd64
 Context:           default

Server: Docker Engine - Community
 Engine:
  Version:          29.1.2
  API version:      1.52 (minimum version 1.44)
  OS/Arch:          linux/amd64
 containerd:
  Version:          v2.2.0
 runc:
  Version:          1.3.4
```

- **Client:** the CLI you ran, the API version it speaks, and the **Context** it used. That last line would have saved Tara.
- **Server:** the daemon that answered, plus the containerd and runc versions underneath it.
- **API version:** client and daemon negotiate a version both understand, so an older client can still talk to a newer daemon within the supported range.

If the daemon is stopped, the Client section still prints, followed by a message you will see many times in your career:

```plaintext
Cannot connect to the Docker daemon at unix:///var/run/docker.sock. Is the docker daemon running?
```

That message is the client telling you it is fine; it just has nobody to talk to.

---

## 3. How a Command Becomes an API Call

When you type `docker ps`, the CLI works out which endpoint to use, builds an HTTP request such as `GET /containers/json`, and sends it over a Unix socket, a Windows named pipe, SSH or TCP. The daemon replies with JSON, and the client formats it as the table you see.

![Two rows. Top row from left to right: you type docker ps. The Docker CLI picks the endpoint, in yellow. It builds an HTTP request, GET /containers/json. An arrow goes down to the bottom row: the request travels over a Unix socket or SSH, such as /var/run/docker.sock. dockerd does the real work, in yellow. JSON comes back and the CLI prints a table, in black.](../images/docker-docker-client/1796022781983-953866419.png)

*The CLI is a friendly front end for a REST style API.*

#### Call the API yourself

You can skip the CLI entirely and talk to the same socket with curl. You need to be root or in the `docker` group.

```bash
curl -s --unix-socket /var/run/docker.sock http://localhost/containers/json | jq '.[] | {Names, Image, State}'
```

*The host name localhost is ignored; the socket decides where the request goes.*

```plaintext
{
  "Names": [
    "/loan-api"
  ],
  "Image": "loan-api:3.2.0",
  "State": "running"
}
```

Compare that with the CLI, which asks for the same data and only changes how it is shown:

```bash
docker ps --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}'
```

```plaintext
NAMES      IMAGE            STATUS
loan-api   loan-api:3.2.0   Up 3 hours
```

This is why tools like Portainer, the Docker SDKs for Python and Go, and CI plugins can control Docker without ever calling the `docker` binary. They speak the same API.

---

## 4. How the Client Finds the Daemon

This is the part that bit Tara. The client checks a fixed order of settings and uses the first one it finds.

![A decision chain from top to bottom. First question in yellow: is a --context or -H flag given? If yes, use the flag. If no: is DOCKER_HOST set? If yes, use that host and contexts are ignored. If no: is DOCKER_CONTEXT set? If yes, use that context. If no, the client uses currentContext from config.json, or the default context, shown in black.](../images/docker-docker-client/1796022782668-680766702.png)

*The order the CLI checks, from the most specific setting to the default.*

An exported `DOCKER_HOST` quietly beats the context you selected with `docker context use`. Recent CLI versions print a warning in `docker context ls` when that happens, but only if you look.

| Endpoint | Example | When to use it |
|---|---|---|
| Unix socket | unix:///var/run/docker.sock | Local daemon on Linux, the default |
| Named pipe | npipe:////./pipe/docker_engine | Local daemon on Windows |
| SSH | ssh://ci@build-01.internal | Remote daemon, reusing your SSH keys; the easy safe choice |
| TCP with TLS | tcp://10.0.4.12:2376 | Remote daemon with client certificates |
| Plain TCP | tcp://10.0.4.12:2375 | Never on a network; anyone who reaches it gets root |

> **Note**
> 
> Access to the Docker socket is effectively root access on that host, because anyone who can call the API can start a privileged container that mounts the host's disk. Treat membership of the docker group, and any exposed daemon port, with the same care as sudo.

---

## 5. Docker Contexts: Named Targets

A **context** is a saved, named endpoint plus its TLS settings. Instead of exporting variables you might forget, you give each daemon a name and switch on purpose.

```bash
docker context create build-01 --description "shared CI build server" --docker "host=ssh://ci@build-01.internal"
docker context ls
docker --context build-01 ps
docker context show
```

*Create a context, list them, run one command against it without switching, then print the active one.*

```plaintext
NAME        DESCRIPTION                               DOCKER ENDPOINT               ERROR
build-01    shared CI build server                    ssh://ci@build-01.internal
default *   Current DOCKER_HOST based configuration   unix:///var/run/docker.sock
CONTAINER ID   IMAGE                 COMMAND                  CREATED       STATUS       NAMES
4b1d9e2a7c30   gitlab/gitlab-runner  "/usr/bin/dumb-init …"   3 weeks ago   Up 3 weeks   runner
default
```

- **The star:** marks the active context. `docker context use build-01` would move it and save that choice in `~/.docker/config.json`, so it survives new terminals.
- **--context:** applies to one command only, which is the safer habit for remote servers.
- **Docker Desktop:** creates its own context called `desktop-linux` that points to a socket inside your home folder, which is why `docker context ls` on a Mac usually shows two entries.

---

## 6. The Client Config Folder

Everything the client remembers lives in `~/.docker/`. The main file is `config.json`. Here is a typical one from a laptop that pushes to GitHub Container Registry and Amazon ECR in Mumbai.

```json
{
  "auths": {
    "ghcr.io": {}
  },
  "credsStore": "desktop",
  "credHelpers": {
    "123456789012.dkr.ecr.ap-south-1.amazonaws.com": "ecr-login"
  },
  "currentContext": "default"
}
```

*Logins are recorded under auths; the secrets themselves sit in the credential store.*

- **credsStore:** sends passwords to the OS keychain through a helper such as `desktop`, `osxkeychain`, `pass` or `secretservice`. Without one, `docker login` warns that credentials are stored unencrypted in this file.
- **credHelpers:** picks a helper per registry. `ecr-login` fetches short lived ECR tokens from your AWS credentials, so no password is stored at all.
- **currentContext:** is what `docker context use` writes.

Registry logins belong to the client, not the daemon. That is why a push works from your laptop but fails from a new machine until you log in there too.

---

## 7. Tara's Incident, Replayed Properly

After the incident review, Tara's team changed a few habits. None of them needed new tools.

1. **Remove the export:** delete `DOCKER_HOST` from `~/.zshrc` and run `unset DOCKER_HOST` in open terminals.
2. **Name every remote daemon:** one context per server, such as `build-01` and `staging-01`.
3. **Use --context for remote commands** instead of switching the default.
4. **Check before anything destructive:** run `docker context show` and `docker info --format '{{.Name}}'`, which prints the daemon host's name.
5. **Show the target in the prompt** so a remote daemon is always visible.
6. **Protect shared servers:** clean build-01 with a scheduled job that only removes images older than a week.

```bash
docker_ctx() {
  if [ -n "$DOCKER_HOST" ]; then
    printf '[docker:%s] ' "$DOCKER_HOST"
  else
    printf '[docker:%s] ' "$(docker context show 2>/dev/null)"
  fi
}
PS1="\$(docker_ctx)$PS1"
```

*For bash, in ~/.bashrc. In zsh, put the same function in ~/.zshrc, run setopt PROMPT_SUBST and prefix PROMPT instead. Every prompt now shows the daemon your next command will hit.*

```bash
docker image prune -a -f --filter "until=168h"
```

*The scheduled cleanup on build-01: unused images older than 7 days only, so today's caches stay.*

A month later Tara's laptop prompt read `[docker:default]` while cleaning local images, and `[docker:build-01]` the one time a remote shell was still open. Tara noticed, stopped, and nothing was deleted on the shared server again. Build times stayed at about 4 minutes.

> 💡 **What changed**
> 
> Docker behaved exactly the same before and after. What changed is that the target daemon became visible and named, so the client could no longer quietly send a command somewhere unexpected.

---

## 8. Common Myths

**✅ Pros**

- Reality: the client only sends API requests; the daemon builds and runs everything.
- Reality: the client can control a daemon on another machine over SSH or TLS.
- Reality: the docker group is root equivalent on that host.
- Reality: registry logins are stored by the client, per machine and per user.

**❌ Cons**

- Myth: the docker command runs containers by itself.
- Myth: the client and daemon must be on the same machine.
- Myth: adding a user to the docker group is a harmless convenience.
- Myth: logging in to a registry once logs in every machine.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Exporting DOCKER_HOST in a shell profile | Commands silently hit a remote daemon | Use named contexts and --context |
| Exposing the daemon on TCP 2375 | Anyone on the network gets root on the host | Use SSH, or TLS on 2376 with client certificates |
| Running prune without checking the target | Shared caches or containers are deleted | Run docker context show first |
| Using sudo docker for everything | Root owned files and a different config folder | Join the docker group knowingly, or use rootless Docker |
| Leaving credentials unencrypted in config.json | Anyone who reads the file can push images | Set credsStore or a credHelper |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does the Docker client do? | Turns commands into Docker Engine API calls; the daemon does the work |
| How does the client reach the daemon? | Unix socket by default, or named pipe, SSH or TCP with TLS |
| What is a Docker context? | A named endpoint; switch with docker context use or --context |
| Why is the docker group sensitive? | Socket access lets you start privileged containers, so it equals root |
| Where are registry credentials stored? | In ~/.docker/config.json or a credential helper, on the client side |

#### A weak answer and a strong one

> The Docker client is the command we use to run containers, like docker run and docker ps.

> The client is the docker CLI. It turns commands into HTTP calls on the Docker Engine API and sends them to dockerd, usually over /var/run/docker.sock, but it can also use SSH or TLS to a remote daemon. Which daemon it hits depends on flags, DOCKER_HOST, DOCKER_CONTEXT and the current context. I once saw a stale DOCKER_HOST send a prune to a shared CI server, so I now use named contexts and show the context in my prompt.

The strong answer explains the mechanism, the selection order and a real lesson learned, which gives the interviewer plenty to follow up on.

---

## 11. Try This Today

Free, on any Linux VM, WSL or laptop with Docker installed, in about 20 minutes.

- **Two halves:** run `docker version` and find the Client and Server sections. Stop the daemon with `sudo systemctl stop docker docker.socket`, run it again, then start it with `sudo systemctl start docker`.
- **Raw API:** run the curl command from section 3 and compare it with `docker ps`.
- **Contexts:** create a context pointing to `unix:///var/run/docker.sock` named `local-test`, run `docker --context local-test ps`, then remove it with `docker context rm local-test`.
- **Prompt:** add the `docker_ctx` function to your ~/.bashrc and open a new terminal.

---

## 12. Key Takeaways

- The Docker client is the docker CLI; it sends Docker Engine API requests and the daemon does the work.
- Requests travel over a Unix socket by default, or a named pipe, SSH or TLS protected TCP.
- The target is chosen by flags first, then DOCKER_HOST, then DOCKER_CONTEXT, then the saved current context.
- Use named contexts and --context for remote daemons, and check docker context show before destructive commands.
- Socket access is root access, and registry logins live on the client.
- Next up is **Docker Daemon**, which follows the request to dockerd and shows how it manages images, containers, networks and volumes.
