# docker start

*Docker › Docker Containers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-start

Arjun ran the only production server at an edtech startup in Pune. One EC2 instance held six containers: Postgres, Redis, the API, a background worker, Metabase for the sales team and nginx in front of it all. Live classes started at 7 AM, and on a normal morning about 4,000 students logged in within ten minutes.

A kernel security patch had been waiting for a week, so Arjun applied it at 6:30 AM and rebooted. The server was back in two minutes. The website was not. Every container showed `Exited`. In a panic Arjun typed the `docker run` command from the wiki and got *"The container name /api is already in use"*. Arjun deleted the old container, ran it again, forgot two environment variables, and watched it crash. The portal was down for 32 minutes, and the support team handled 600 messages from parents. The containers had been there the whole time. They only needed `docker start`.

![Map of this topic. A black header node, docker start, points to six parts in a dashed box. Where start fits, the container lifecycle. Attach and interactive, the minus a and minus i flags and detach keys. What start keeps, config, files and logs. When start fails, names, ports and crashes. After a reboot, start order and restart policies. And interview questions, what they really ask.](../images/docker-docker-start/1796022632853-40115056.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What docker start Actually Does

> 💡 **In one line**
> 
> `docker start` runs the main process of a container that already exists, one that is in the Created or Exited state, using exactly the configuration, writable layer and volumes it was created with.

It does not create anything new. It does not pull an image, does not read your Dockerfile again and does not accept new ports or environment variables. It takes the container Docker already has on disk and starts its process again. The full form `docker container start` is the same command.

That is the key difference from `docker run`. `docker run` is `docker create` plus `docker start` in one go, so every `docker run` makes a brand new container. `docker start` reuses an old one.

---

## 2. Where Start Fits in the Container Lifecycle

A container moves through a few states. `docker start` is the arrow that takes it to Running, from either Created or Exited.

![Container lifecycle diagram. An image, postgres:16, becomes a Created container through docker create, with config saved but nothing running. docker start moves it to Running, where the main process is alive, highlighted in yellow. docker stop or a crash moves it to Exited, where the writable layer is kept. docker start moves it from Exited back to Running. A dashed arrow from the image straight to Running shows that docker run does create and start in one step.](../images/docker-docker-start/1796022633680-820374510.png)

*docker start is the only way back to Running for a container that already exists.*

```bash
docker ps -a --filter status=exited --format 'table {{.Names}}\t{{.Status}}'
```

*List every stopped container with its exit status.*

This is what Arjun saw after the reboot, on Ubuntu 22.04 with Docker Engine. Your times will differ.

```plaintext
NAMES      STATUS
nginx      Exited (0) 3 minutes ago
metabase   Exited (143) 3 minutes ago
worker     Exited (0) 3 minutes ago
api        Exited (0) 3 minutes ago
redis      Exited (0) 3 minutes ago
postgres   Exited (0) 3 minutes ago
```

Every container was there with its data and config. Docker stopped them during shutdown and, because none had a restart policy, left them stopped after boot.

---

## 3. Starting Containers: Basic Use, Attach and Interactive

```bash
docker start api
docker start postgres redis api
docker ps -aq --filter status=exited | xargs -r docker start
```

*Start one container, several in one command, or every exited container.*

```plaintext
api
postgres
redis
api
```

By default `docker start` runs detached. It prints each name once the process has started and gives your prompt back. Starting a container that is already running is not an error; it just prints the name again.

- **-a, --attach:** stream the container's output to your terminal and wait until it exits. `docker start -a backup-job` is handy for one off jobs, because the command returns the job's exit code.
- **-i, --interactive:** connect your keyboard to the container's input. It only makes sense for containers created with `-it`.
- **--detach-keys:** change the key sequence that detaches you from an attached session. The default is Ctrl+P then Ctrl+Q.

The common pair is `-ai` for a shell container you created earlier:

```bash
docker create -it --name scratch ubuntu:24.04 bash
docker start -ai scratch
```

```plaintext
root@5d0e7c1b9a42:/#
```

Typing `exit` ends bash, so the container goes back to Exited. Pressing Ctrl+P then Ctrl+Q leaves it running in the background. Next time, `docker start -ai scratch` drops you into the same filesystem, with any files you created still there.

---

## 4. What docker start Keeps and What It Does Not

| Thing | After docker start | Why it matters |
|---|---|---|
| Container ID and name | Same | Scripts and logs keep pointing at it |
| Command, env vars, mounts, fixed -p ports | Same as at create time | You cannot change them with start |
| Files in the writable layer | Kept | Anything written inside survives a stop and start |
| Named volumes | Kept and mounted again | Database data is safe |
| Old logs (json-file driver) | Kept, new lines appended | docker logs shows both runs |
| Memory, open connections, tmpfs mounts | Gone, the process is new | Caches start cold |
| IP address on a bridge network | May change | Use container names, not IPs |
| Random host ports from -P | May change | Use fixed -p mappings for anything users reach |

> **Note**
> 
> To change environment variables, ports or the image, start will not help. You have to remove the container and create it again, which is what `docker compose up -d` does for you. `docker update` can change only resource limits and the restart policy on an existing container.

---

## 5. When docker start Fails

Most start failures fall into three groups, and the message tells you which one.

#### The container does not exist

```bash
docker start apii
```

```plaintext
Error response from daemon: No such container: apii
Error: failed to start containers: apii
```

Check the exact name with `docker ps -a`. If the container was removed, you need `docker run` with the original flags, which is why those flags belong in a Compose file and not on a wiki page.

#### The host port is taken

```plaintext
Error response from daemon: driver failed programming external connectivity on endpoint api (6b1e3f0c9a7d): Bind for 0.0.0.0:8080 failed: port is already allocated
Error: failed to start containers: api
```

Another container or process already holds port 8080. Find it with `docker ps --filter publish=8080` or `sudo ss -ltnp | grep 8080`.

#### It starts, then exits straight away

`docker start` only reports that the process started. If the app crashes a second later, the command still prints the name. Always check the state and logs:

```bash
docker ps -a --filter name=api
docker logs --tail 5 api
```

```plaintext
CONTAINER ID   IMAGE              COMMAND                  CREATED      STATUS                     PORTS     NAMES
8d1f6a2c4b90   learnhub/api:3.7   "docker-entrypoint.s…"   5 days ago   Exited (1) 2 seconds ago             api
Error: connect ECONNREFUSED 172.18.0.2:5432
    at TCPConnectWrap.afterConnect [as oncomplete] (node:net:1611:16)
```

Here the API started before Postgres was ready to accept connections. Order matters.

---

## 6. After a Reboot: Start Order and Restart Policies

When a server boots, systemd starts the Docker daemon, and the daemon looks at each container's restart policy. Containers with the default policy, `no`, stay stopped. That is exactly what happened to Arjun.

![Flow after a server reboot. A black node says the server reboots for a kernel patch at 6:30 AM. systemd starts dockerd, but only if the service is enabled. A yellow decision checks the restart policy of each container. With no, the default, the container stays Exited and you must docker start it, shown in grey. With always or unless-stopped, Docker starts it with no human needed, and the stack is back up in about 90 seconds.](../images/docker-docker-start/1796022634455-643499551.png)

*Restart policies decide whether Docker runs docker start for you at boot.*

```bash
systemctl is-enabled docker
docker inspect --format '{{.HostConfig.RestartPolicy.Name}}' api
docker update --restart unless-stopped postgres redis api worker metabase nginx
```

*Check the daemon starts at boot, read a container's policy, and set a policy on existing containers without recreating them.*

```plaintext
enabled
no
postgres
redis
api
worker
metabase
nginx
```

On Ubuntu the Docker packages enable the service for you. On Amazon Linux 2023 they do not, so run `sudo systemctl enable --now docker` once after installing.

Restart policies start containers but do not wait for dependencies. When you start things by hand, start the data stores first and wait until they are ready:

```bash
#!/usr/bin/env bash
set -euo pipefail

docker start postgres redis

until docker exec postgres pg_isready -U app -q; do
  sleep 2
done

docker start api worker metabase nginx
docker ps --format 'table {{.Names}}\t{{.Status}}'
```

*start-stack.sh: data stores first, wait for Postgres, then everything else.*

> 💡 **Start versus run**
> 
> If `docker ps -a` shows the container, reach for `docker start`. Use `docker run` only when you truly want a new container, and then write the flags in a Compose file so you never type them from memory at 7 AM.

---

## 7. Arjun's Morning, Replayed Properly

1. **Look before acting:** `docker ps -a` shows all six containers in the Exited state, data intact.
2. **Start the data stores:** `docker start postgres redis`.
3. **Wait for Postgres:** `pg_isready` inside the container until it accepts connections.
4. **Start the rest:** `docker start api worker metabase nginx`, then check `docker ps` and the API logs.
5. **Fix the root cause:** `docker update --restart unless-stopped` on all six containers.
6. **Test it:** reboot during a quiet hour and confirm everything comes back without anyone touching it.

The next month's patch reboot took about 90 seconds from `sudo reboot` to the first student login, and Arjun did not type a single Docker command. The API now also retries its database connection for 30 seconds on boot, so start order no longer matters.

---

## 8. Common Myths

**✅ Pros**

- Reality: docker start reuses the existing container; docker run always makes a new one.
- Reality: start uses the config saved at create time, so new env vars need a new container.
- Reality: start returns once the process is launched, so check docker ps and logs.
- Reality: Docker starts containers at boot only if their restart policy says so.

**❌ Cons**

- Myth: docker start and docker run are the same command.
- Myth: docker start picks up changes from my .env file.
- Myth: if docker start printed the name, the app is healthy.
- Myth: containers always come back after a reboot.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running docker run again for a stopped container | Name conflict, or a duplicate container without its old flags | docker start the existing one |
| Starting the app before its database | The app crashes on its first connection | Start data stores first, or add retries |
| Trusting the printed name | A crashed container looks started | Check docker ps -a and docker logs |
| Hard coding container IPs | IPs can change after a start | Use a user defined network and container names |
| No restart policy on servers | Everything stays down after a reboot | Set unless-stopped and enable the docker service |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| docker start vs docker run? | run is create plus start and makes a new container; start reuses an existing one |
| Can docker start change ports or env vars? | No, config is fixed at create time; recreate the container or use docker compose up -d |
| Why did containers not come back after a reboot? | Restart policy no, or the docker service not enabled in systemd |
| What survives a stop and start? | ID, config, writable layer, volumes and logs; memory and tmpfs do not; IPs may change |
| How do you get a shell back into a stopped -it container? | docker start -ai, and Ctrl+P Ctrl+Q to detach |

#### A weak answer and a strong one

> docker start starts a container. It is like docker run.

> docker start runs an existing container in the Created or Exited state with the same config, writable layer and volumes. docker run creates a new container every time. After a reboot I found six containers Exited because their restart policy was no, so I started the database first, then the app, and set unless-stopped with docker update so it would not happen again.

---

## 11. Try This Today

About 15 minutes on any machine with Docker, or free on Play with Docker.

- **Create without starting:** `docker create --name web -p 8080:80 nginx:1.27`, then `docker ps -a` shows it as Created.
- **Start it:** `docker start web` and open `http://localhost:8080`.
- **Leave a mark:** `docker exec web sh -c 'echo hello > /usr/share/nginx/html/hi.txt'`, then `docker stop web` and `docker start web`. The file is still served at `/hi.txt`.
- **Try a name conflict:** run `docker run -d --name web nginx:1.27` and read the error.
- **Set a policy:** `docker update --restart unless-stopped web`, restart Docker Desktop or the daemon, and watch it come back. Clean up with `docker rm -f web`.

---

## 12. Key Takeaways

- docker start runs an existing Created or Exited container; docker run always makes a new one.
- Config, writable layer, volumes and logs are kept; memory, tmpfs and sometimes IPs are not.
- Changing env vars, ports or the image needs a new container, not a start.
- A printed name only means the process launched, so check docker ps -a and logs.
- Restart policies and an enabled docker service decide whether containers return after a reboot.
- Next up is **docker restart**, which stops and starts a container in one step and has its own traps.
