# Docker Daemon

*Docker › Docker Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-daemon

Laksh was a backend engineer at a logistics startup in Pune. The team of 25 developers shared one big build server, a 16 core machine where Jenkins ran every pipeline inside Docker containers. One Tuesday at 6:40 PM the server sent a disk alert: 94% used. Someone on the team found that container log files under `/var/lib/docker` had grown to 61 GB, because one chatty test container had been printing debug lines for three weeks.

A senior engineer added log limits to `/etc/docker/daemon.json` and restarted Docker. Then nothing worked. Every pipeline failed with *Cannot connect to the Docker daemon*, 14 builds sat in the queue, and the release planned for 8 PM was stuck. Laksh was asked to look. Laksh knew `docker run` and `docker ps`, but had never thought about what sits behind them. The fix turned out to be one missing quote mark, and finding it took 50 minutes. This topic is about the program that was down that evening.

![Map of this topic. At the top is a black header node, Docker Daemon. Below it, inside a dashed box, are six parts. What dockerd is, the server side of Docker. Where it lives, the systemd unit, the socket and the data root. The request path, from client to containerd to runc. daemon.json, log limits and live restore. When it will not start, journalctl and validate. Interview questions, what they really ask.](../images/docker-docker-daemon/1796022475184-621972318.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Docker Daemon Actually Is

> 💡 **In one line**
> 
> The Docker daemon, a program called `dockerd`, is the long running background service that receives requests from the Docker client over an API and does the real work: pulling and building images, creating containers, and managing networks and volumes.

When you type `docker run`, the `docker` command does very little by itself. It is only a client. It turns your command into an HTTP request and sends it to `dockerd`. The daemon decides what to do, talks to lower level tools, and sends the answer back.

This split matters in real work. The client can be on your laptop while the daemon runs on a server in Mumbai. Many clients can share one daemon, which is exactly how Laksh's 25 developers and Jenkins all used one build server. And when the daemon is down, every Docker command fails, no matter how correct it is.

> If docker commands fail with a connection error, the problem is almost never your command. It is the daemon or your access to it.

---

## 2. Where the Daemon Lives on a Linux Server

On a normal Linux install, the daemon is a systemd service. These are the places you will look at again and again.

| Thing | Default location or value | Why you care |
|---|---|---|
| Service unit | docker.service, plus docker.socket | Start, stop and check the daemon with systemctl |
| Binary | /usr/bin/dockerd | The program itself; it also has a --validate flag |
| Config file | /etc/docker/daemon.json | All daemon settings in one JSON file |
| API socket | /var/run/docker.sock | Where the client sends requests by default |
| Data root | /var/lib/docker | Images, containers, volumes and container logs |
| Logs | journalctl -u docker | The real error when the daemon will not start |
| Remote TCP ports | 2375 plain, 2376 with TLS | Off by default; never open 2375 to a network |

Two quick commands confirm the daemon is running and show who owns the socket. The output below is from an Ubuntu 24.04 server; your PIDs and dates will differ.

```bash
systemctl is-active docker
ps -C dockerd -o pid,user,cmd
ls -l /var/run/docker.sock
```

```plaintext
active
    PID USER     CMD
    912 root     /usr/bin/dockerd -H fd:// --containerd=/run/containerd/containerd.sock
srw-rw---- 1 root docker 0 Nov 30 09:12 /var/run/docker.sock
```

Notice three things. The daemon runs as **root**. It gets its socket from systemd (`-H fd://`) and talks to containerd through its own socket. And the Docker socket is owned by the `docker` group, which is why adding a user to that group lets them run Docker without sudo.

---

## 3. How One Request Travels Through the Daemon

The daemon is a coordinator. It does not create container processes by hand. It hands that job down the stack.

![Request path in two rows. Top row from left to right: the docker CLI running docker run nginx, then the Unix socket at /var/run/docker.sock, then dockerd in yellow, which checks the request, pulls the image and sets up the network. An arrow goes down to the second row: containerd, which manages the container lifecycle, then the shim and runc, which create the process, then the running container, the nginx process, shown in black.](../images/docker-docker-daemon/1796022476101-396077020.png)

*The client talks to dockerd, dockerd talks to containerd, and runc finally creates the container process.*

- **Client to daemon:** the CLI sends a REST call such as `POST /containers/create` over the Unix socket.
- **Inside dockerd:** the daemon checks the request, pulls the image if it is missing, creates the network and volumes, and prepares the container config.
- **containerd:** receives the container from dockerd over gRPC and manages its lifecycle.
- **Shim and runc:** a small `containerd-shim-runc-v2` process calls `runc`, which uses kernel namespaces and cgroups to start the actual process, then exits.

You can call the same API yourself with curl. This is a handy check when you suspect the client, not the daemon.

```bash
curl --unix-socket /var/run/docker.sock http://localhost/_ping
echo
curl -s --unix-socket /var/run/docker.sock http://localhost/info | jq '.ServerVersion, .Containers, .LoggingDriver'
```

```plaintext
OK
"29.1.2"
9
"json-file"
```

---

## 4. Checking Daemon Health

`docker info` is the best single health check because it needs a working daemon to answer. Here is a trimmed output from the same Ubuntu 24.04 server; your values will differ.

```bash
docker info
```

```plaintext
Client: Docker Engine - Community
 Version:    29.1.2
 Context:    default

Server:
 Containers: 9
  Running: 6
  Paused: 0
  Stopped: 3
 Images: 41
 Server Version: 29.1.2
 Logging Driver: json-file
 Cgroup Driver: systemd
 Cgroup Version: 2
 Docker Root Dir: /var/lib/docker
 Debug Mode: false
 Live Restore Enabled: false
```

When the daemon is down, the same command prints the client half and then fails:

```plaintext
Server:
ERROR: Cannot connect to the Docker daemon at unix:///var/run/docker.sock. Is the docker daemon running?
```

For disk, which is what started Laksh's trouble, `docker system df` shows image, container, volume and build cache usage. Container logs are not in that report, so check them separately.

```bash
docker system df
sudo sh -c 'du -sh /var/lib/docker/containers/*/*-json.log' | sort -h | tail -2
```

```plaintext
TYPE            TOTAL     ACTIVE    SIZE      RECLAIMABLE
Images          41        6         18.2GB    15.9GB (87%)
Containers      9         6         412MB     0B (0%)
Local Volumes   12        5         3.1GB     1.4GB (45%)
Build Cache     310       0         22.6GB    22.6GB
1.2G	/var/lib/docker/containers/4c1e9a07b2d85f3e6a1d0c9b7e4f2a8d3c6b1e0f9a7d5c3b2e1f0a9c8d7e6b5a/4c1e9a07b2d85f3e6a1d0c9b7e4f2a8d3c6b1e0f9a7d5c3b2e1f0a9c8d7e6b5a-json.log
58G	/var/lib/docker/containers/9f3b6d21c0aa4e7b8d2f5c1a9e6b3d0f7c4a2e8b5d1f9c6a3e0b7d4f2a8c5e1b/9f3b6d21c0aa4e7b8d2f5c1a9e6b3d0f7c4a2e8b5d1f9c6a3e0b7d4f2a8c5e1b-json.log
```

---

## 5. Configuring the Daemon with daemon.json

Every daemon setting can go in `/etc/docker/daemon.json`. This is a sensible starting file for a shared build server.

```json
{
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "50m",
    "max-file": "3"
  },
  "live-restore": true,
  "default-address-pools": [
    { "base": "172.20.0.0/16", "size": 24 }
  ],
  "metrics-addr": "127.0.0.1:9323"
}
```

*Log limits, live restore, a private address range for networks and a local Prometheus metrics endpoint.*

- **log-opts:** caps every container log at 3 files of 50 MB. Values are strings, so `"3"`, not `3`. The limit applies only to containers created after the change.
- **live-restore:** keeps running containers alive while the daemon restarts or upgrades. It does not work with Swarm mode.
- **default-address-pools:** picks the range Docker uses for new networks, so it does not clash with your office VPN or VPC ranges.
- **metrics-addr:** exposes daemon metrics for Prometheus on localhost only.

Always validate before restarting. `dockerd --validate` checks the file without starting anything.

```bash
sudo dockerd --validate --config-file=/etc/docker/daemon.json
sudo systemctl restart docker
```

```plaintext
configuration OK
```

> **Note**
> 
> Do not set the same option in two places. If the systemd unit passes `-H fd://` and daemon.json also has a `hosts` key, the daemon refuses to start with an error saying the directive is specified both as a flag and in the configuration file.

---

## 6. When the Daemon Will Not Start

This is the flow Laksh should have followed from the first minute.

![Troubleshooting flow from top to bottom. It starts with a black node: cannot connect to the daemon, docker ps fails. Next is systemctl status docker, is the service active. If active, go to check access: the docker group and the DOCKER_HOST variable. If failed, go to journalctl -u docker, read the real error, in yellow, then dockerd --validate, fix daemon.json and restart, also in yellow. Both paths end at a black node: docker info works and builds run again.](../images/docker-docker-daemon/1796022476827-112620580.png)

*First ask whether the daemon is running at all. The answer decides where you look next.*

```bash
systemctl status docker --no-pager
sudo journalctl -u docker --since "15 min ago" --no-pager | tail -5
```

```plaintext
× docker.service - Docker Application Container Engine
     Loaded: loaded (/usr/lib/systemd/system/docker.service; enabled; preset: enabled)
     Active: failed (Result: exit-code) since Tue 2026-11-24 18:52:07 IST; 3min ago

Nov 24 18:52:05 build-01 dockerd[48211]: unable to configure the Docker daemon with file /etc/docker/daemon.json: invalid character 'm' looking for beginning of object key string
Nov 24 18:52:05 build-01 systemd[1]: docker.service: Main process exited, code=exited, status=1/FAILURE
Nov 24 18:52:05 build-01 systemd[1]: docker.service: Failed with result 'exit-code'.
Nov 24 18:52:07 build-01 systemd[1]: docker.service: Start request repeated too quickly.
```

The journal names the exact file and the exact problem. In Laksh's case the line was `max-size": "50m"`, with the opening quote missing before `max-size`. JSON keys must be in double quotes, so the parser stopped at the letter `m`.

If the service is *active* but you still cannot connect, the daemon is fine and the problem is access: your user is not in the `docker` group (you get *permission denied* on the socket), or a `DOCKER_HOST` variable or a Docker context points the client somewhere else. `docker context ls` shows which one is in use.

---

## 7. Who Can Talk to the Daemon

The daemon runs as root and will start any container it is asked to, including one that mounts the host's root file system. So anyone who can reach the API effectively has root on that machine.

| Way to reach the daemon | Safe when | Risk |
|---|---|---|
| Local socket with sudo | Default setup | Low; access is audited through sudo |
| docker group membership | Only trusted admins are in it | Group members are root equivalent |
| SSH: DOCKER_HOST=ssh://user@host | You already trust that SSH user | Low; uses your normal SSH keys |
| TCP 2376 with TLS client certs | Certificates are managed properly | Medium; certificates must be rotated |
| TCP 2375 without TLS | Never on a network | Anyone who finds the port owns the host |
| Rootless mode | You want a daemon per user without root | Some features like low ports need extra setup |

For remote work, SSH is the simplest safe option. `docker context create build01 --docker "host=ssh://ubuntu@10.0.4.18"` followed by `docker context use build01` sends every command to that server's daemon over SSH, with no open Docker port at all.

---

## 8. Laksh's Evening, Replayed Properly

Here is the same incident handled with what you now know. It takes under ten minutes.

1. **Confirm the scope:** `systemctl status docker` shows *failed*, so it is the daemon, not Jenkins.
2. **Read the real error:** `journalctl -u docker` points at daemon.json and the bad character.
3. **Fix and validate:** correct the quote, then `sudo dockerd --validate --config-file=/etc/docker/daemon.json` prints *configuration OK*.
4. **Start and check:** `sudo systemctl restart docker`, then `docker info` answers and the 14 queued builds start.
5. **Clean the disk:** remove the old test container so its 58 GB log goes with it, and prune old build cache with `docker builder prune --filter until=168h`.
6. **Prevent a repeat:** keep the log limits, add `live-restore` so the next restart does not kill running jobs, and alert on disk use above 80%.

> 💡 **What changed**
> 
> The tools were the same: systemctl, journalctl and one validate flag. What changed was the order of questions. Is the daemon running? If not, what does its own log say? Was the config valid before the restart? The release went out at 8:15 PM instead of being pushed to the next day.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: the docker command is only a client; dockerd does the work.
- Reality: with live-restore enabled, containers keep running while the daemon restarts.
- Reality: dockerd hands container creation to containerd and runc.
- Reality: docker group access is root access, so treat it that way.

**❌ Cons**

- Myth: Docker is one program, so the client and daemon cannot be separated.
- Myth: restarting Docker always stops every container on the host.
- Myth: the daemon itself forks every container process directly.
- Myth: adding a developer to the docker group is a harmless convenience.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing daemon.json and restarting blind | One typo stops the daemon and every build | Run dockerd --validate before every restart |
| No log limits | json-file logs grow until the disk is full | Set max-size and max-file in log-opts |
| Expecting log limits on old containers | Existing containers keep unlimited logs | Recreate containers after changing log options |
| Opening port 2375 for remote access | Anyone on the network gets root on the host | Use SSH contexts or TLS on 2376 |
| Setting hosts in both unit and daemon.json | Daemon refuses to start | Keep each option in one place only |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the Docker daemon? | dockerd, a background service that serves the Engine API and manages images, containers, networks and volumes |
| How does the client talk to it? | REST API over /var/run/docker.sock by default, or SSH and TLS for remote hosts |
| Does dockerd create containers itself? | No; it calls containerd, which uses a shim and runc |
| Docker will not start. What do you do? | systemctl status, journalctl -u docker, dockerd --validate, then restart |
| Why is the docker group risky? | The daemon runs as root, so API access means root on the host |
| What is live-restore? | A daemon option that keeps containers running during daemon restarts and upgrades |

#### A weak answer and a strong one

> The Docker daemon is the thing that runs containers. If it stops, I restart it.

> dockerd is the server side of Docker. The CLI sends REST calls over /var/run/docker.sock, and dockerd pulls images, sets up networks and volumes, then hands the container to containerd and runc. It is configured in /etc/docker/daemon.json. When it would not start on our build server, I used journalctl -u docker to find a JSON error, checked the fix with dockerd --validate, and added log limits and live-restore so it would not happen again.

The strong answer shows the full path of a request, names the config file and ends with a real fix, which gives the interviewer good follow up questions to ask.

---

## 11. Try This Today

Use a free tier Ubuntu instance, a local VM or WSL with Docker Engine installed. It takes about 20 minutes.

- **Look at the service:** run `systemctl status docker` and `ps -C dockerd -o pid,user,cmd`.
- **Call the API directly:** run `curl --unix-socket /var/run/docker.sock http://localhost/_ping` and then `/version`.
- **Break it on purpose:** copy daemon.json to a test file, remove one quote, and run `sudo dockerd --validate --config-file=` with that test file to see the error.
- **Add log limits:** put the sample daemon.json above in place, validate it, restart Docker, start a new container and confirm with `docker inspect --format '{{.HostConfig.LogConfig}}' NAME`.

---

## 12. Key Takeaways

- The Docker daemon, dockerd, is a root service that does the real work behind every docker command.
- The client talks to it over /var/run/docker.sock by default, or over SSH or TLS for remote hosts.
- dockerd prepares images, networks and volumes, then hands containers to containerd and runc.
- All settings live in /etc/docker/daemon.json; validate with dockerd --validate before every restart.
- When it will not start, systemctl status and journalctl -u docker tell you exactly why.
- Access to the daemon is root access, so guard the docker group and never expose port 2375.
- Next up is **Docker Engine**, which puts the client, daemon, containerd and runc together as one system and shows how to install it properly.
