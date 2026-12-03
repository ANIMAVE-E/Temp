# docker restart

*Docker › Docker Containers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-restart

Vanya was an SRE at an insurance tech company in Gurugram. The claims API ran in a Docker container on two servers, and about 1,800 insurance agents across North India used it to file claims every day. On a Monday at 11 AM the security team rotated the Postgres password for the claims database, as planned, and revoked the old one.

Vanya had the new password ready. Vanya updated `DB_PASSWORD` in the `.env` file on both servers and ran `docker restart claims-api`. The container came back, failed to log in to the database and crashed. Its restart policy kept bringing it back, and it kept crashing. Vanya checked the `.env` file three times, restarted four more times, and even restarted the Docker daemon. Claims were down for 47 minutes. The file was correct. The container simply never read it again.

![Map of this topic. A black header node, docker restart, points to six parts in a dashed box. Stop plus start, one command with two steps. Flags and daily use, the minus t and minus s flags and compose restart. What survives, the ID, files and logs. Restart versus recreate, the env var trap. Restart policies, loops and backoff. And interview questions, what they really ask.](../images/docker-docker-restart/1796022755279-145142767.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What docker restart Actually Does

> 💡 **In one line**
> 
> `docker restart` stops a container exactly like `docker stop` (SIGTERM, a grace period, then SIGKILL if needed) and then starts the same container again exactly like `docker start`, with the same ID, configuration, writable layer and volumes.

Restart is a shortcut, not a new idea. Everything you learnt about stop and start applies. The grace period, the PID 1 signal trap and the exit codes all come from the stop half. The "same config, nothing new" rule comes from the start half. If the container is already stopped, `docker restart` just starts it.

What you get is a brand new *process* inside an old *container*. That is perfect for clearing a stuck app and useless for applying new settings.

---

## 2. Inside a Restart

![Two rows showing a restart. Top row from left to right: docker restart claims-api in black, then SIGTERM to PID 1 with a wait of up to 10 seconds, then SIGKILL only if the process is still alive, in grey. The second row continues: the same container starts with the same ID and config, highlighted in yellow, then a fresh process where memory and connections are reset, in black.](../images/docker-docker-restart/1796022756112-19072528.png)

*A restart replaces the process, never the container.*

There is always a gap between the stop and the start. For a well behaved app it is a second or two. For an app that ignores SIGTERM it is the full 10 seconds plus start time. During that gap, requests to the container fail, so a restart on a single server is a small outage.

```bash
docker restart claims-api
docker ps --filter name=claims-api --format 'table {{.Names}}\t{{.RunningFor}}\t{{.Status}}'
```

*Restart, then compare when the container was created with how long it has been up.*

On an Ubuntu 24.04 server with Docker Engine the output looks like this; your times will differ.

```plaintext
claims-api
NAMES        CREATED       STATUS
claims-api   4 weeks ago   Up 3 seconds
```

*Created 4 weeks ago* and *Up 3 seconds* together are the signature of a restart. The process is new, the container is not.

---

## 3. Flags and Everyday Use

```bash
docker restart -t 30 claims-api worker
docker restart --signal SIGINT claims-api
docker compose restart claims-api
```

*A longer grace period for two containers, a different stop signal, and the Compose version.*

- **-t, --timeout:** seconds to wait before SIGKILL during the stop half. Same meaning as in `docker stop`.
- **-s, --signal:** the signal for the stop half, if the app needs something other than SIGTERM.
- **docker compose restart:** restarts the service's existing containers. The Compose docs say plainly that changes to your compose file are not applied by this command.

Good reasons to restart: a memory leak you are still hunting, a stuck connection pool, a process that stopped answering health checks, or clearing an in memory cache. Restart buys time. It rarely fixes the root cause.

---

## 4. What Survives a Restart

| Thing | After docker restart | Notes |
|---|---|---|
| Container ID and name | Same | docker inspect shows the same Created time |
| Env vars, command, image, ports | Same as at create time | Edits to .env or compose.yaml are ignored |
| Writable layer files | Kept | Files in /tmp inside the container survive too |
| Named volumes and bind mounts | Kept | Database data is safe |
| docker logs history | Kept with the json-file driver | New run appends below the old lines |
| Process memory, sockets, caches | Gone | The app starts cold |
| tmpfs mounts | Emptied | They live in RAM only |
| IP on a bridge network | May change | Talk to containers by name |

---

## 5. Restart vs Recreate vs Reload

This is the trap that cost Vanya 47 minutes. The values from `env_file` or `-e` are copied into the container's config when it is *created*. Restart never reads them again. You can prove it:

```bash
docker inspect --format '{{range .Config.Env}}{{println .}}{{end}}' claims-api | grep '^DB_PASSWORD'
```

```plaintext
DB_PASSWORD=claims_2026_q3
```

The `.env` file said `claims_2026_q4`. The container still held the old value. The fix is to replace the container with a new one built from the current config:

```yaml
services:
  claims-api:
    image: policyhub/claims-api:5.2.0
    env_file: .env
    ports:
      - "8080:8080"
    restart: unless-stopped
    stop_grace_period: 30s
    depends_on:
      postgres:
        condition: service_healthy
  postgres:
    image: postgres:16
    env_file: .env
    volumes:
      - pgdata:/var/lib/postgresql/data
    restart: unless-stopped
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U claims"]
      interval: 5s
      retries: 10
volumes:
  pgdata:
```

*compose.yaml for the claims stack. Compose notices that the resolved config changed and recreates only that service.*

```bash
docker compose up -d claims-api
docker inspect --format '{{range .Config.Env}}{{println .}}{{end}}' claims-api | grep '^DB_PASSWORD'
```

```plaintext
DB_PASSWORD=claims_2026_q4
```

If you ever doubt that Compose saw the change, `docker compose up -d --force-recreate claims-api` recreates it anyway. Volumes are untouched, so the data stays.

The third option is a reload. Some programs can reread their own config files without a new process. nginx is the classic example:

```bash
docker exec nginx nginx -s reload
docker kill --signal HUP nginx
```

*Two ways to ask nginx to reload. No connections are dropped and the container keeps running.*

![Decision diagram. A yellow decision asks what changed. If the image, env vars, ports or volumes changed, recreate the container with docker compose up -d, shown in black. If nothing changed and the app is stuck, use docker restart for a fresh process with the same config. If only a config file changed, reload in place with SIGHUP or nginx minus s reload.](../images/docker-docker-restart/1796022756967-684222168.png)

*Pick the smallest action that actually applies your change.*

> 💡 **Ask one question first**
> 
> Before typing restart, ask: did the *container's* configuration change, or only the *app's* state? New config means recreate. Stuck state means restart. A config file the app can reread means reload.

---

## 6. Restart Policies and the Crash Loop

Docker can also restart containers on its own. That is the restart policy, set with `--restart` on `docker run`, `restart:` in Compose, or changed later with `docker update`.

| Policy | Restarts when the process exits? | After the Docker daemon restarts? |
|---|---|---|
| no (default) | Never | Stays stopped |
| on-failure[:N] | Only on a non zero exit code, up to N times if set | Depends on how it last exited |
| always | Always | Yes, even if you stopped it by hand |
| unless-stopped | Always | Yes, unless you stopped it by hand |

When a container keeps crashing, Docker waits a little longer before each attempt. The delay starts at 100 milliseconds and doubles each time, up to a limit of one minute. If the container stays up for at least 10 seconds, the delay resets. While it waits, `docker ps` shows the loop:

```plaintext
NAMES        CREATED       STATUS
claims-api   4 weeks ago   Restarting (1) 8 seconds ago
```

```bash
docker inspect --format '{{.RestartCount}} {{.HostConfig.RestartPolicy.Name}}' claims-api
docker logs --tail 2 claims-api
```

```plaintext
23 unless-stopped
error: password authentication failed for user "claims"
error: password authentication failed for user "claims"
```

`RestartCount` counts restarts done by the policy. A big number with the same error in the logs means a restart will never fix it. Something in the config or a dependency is wrong.

> **Note**
> 
> A restart policy hides crashes. Pair it with an alert on restart counts or on the container's health, or a crash loop can run quietly for days.

---

## 7. Vanya's Password Rotation, Done Properly

The next rotation, three months later, took 40 seconds of planned work and zero failed claims.

1. **Update the source:** put the new password in `.env` (now pulled from the team's secrets manager by the deploy job).
2. **Check before acting:** `docker compose config` shows the new value in the resolved config.
3. **Recreate, do not restart:** `docker compose up -d claims-api` on one server at a time, behind the load balancer.
4. **Verify the container:** `docker inspect` shows the new `DB_PASSWORD` and a fresh Created time.
5. **Verify the app:** health check green and claims flowing before moving to the second server.
6. **Only then revoke:** the security team removes the old password after both servers are on the new one.

The old 47 minute outage came from one wrong verb. Restart was the right tool for a stuck process and the wrong tool for new config.

---

## 8. Common Myths

**✅ Pros**

- Reality: restart keeps the old container and its old config.
- Reality: a restart has a real gap, up to the full grace period.
- Reality: a crash loop needs a fix in config or code, not more restarts.
- Reality: docker compose restart ignores changes to compose.yaml.

**❌ Cons**

- Myth: docker restart applies changes from my .env file.
- Myth: restarts are instant, so users never notice.
- Myth: restart: always means my app is reliable.
- Myth: compose restart picks up my edited compose file.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Restarting to apply new env vars | The old values stay in the container | docker compose up -d, or remove and run again |
| Restarting the daemon to fix one container | Every container on the host goes down | Act on the one container only |
| Restarting nginx for a config edit | Dropped connections for no reason | nginx -s reload or SIGHUP |
| Ignoring a high RestartCount | A crash loop hides for days | Read docker logs and alert on restarts |
| Restarting on a schedule to mask a leak | The leak grows with traffic | Profile memory and fix the code |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does docker restart do? | Stop with SIGTERM and grace period, then start the same container with the same config |
| Why did my new env var not apply after a restart? | Env is fixed at create time; recreate with docker compose up -d |
| Restart vs recreate vs reload? | Stuck state, changed container config, app config file that can be reread |
| What do the restart policies do? | no, on-failure with retries, always, unless-stopped and how they behave after a daemon restart |
| A container shows Restarting (1). How do you debug it? | docker logs, RestartCount, exit code, then fix config or dependencies |

#### A weak answer and a strong one

> docker restart restarts the container so that changes are applied.

> docker restart is docker stop plus docker start on the same container. The process is new, but the config is the one saved at create time, so it will not pick up new env vars or a new image. For those I recreate with docker compose up -d. I once saw a password rotation fail because of this, and a crash loop with RestartCount 23 made the cause obvious in the logs.

---

## 11. Try This Today

About 15 minutes on any machine with Docker, or free on Play with Docker.

- **Start a test container:** `docker run -d --name demo -e GREETING=hello alpine:3.20 sleep 3600`.
- **Leave a mark:** `docker exec demo touch /tmp/marker`, then `docker restart demo` and `docker exec demo ls /tmp`. The file is still there.
- **Try to change the env:** you cannot pass `-e` to restart. Check `docker exec demo env | grep GREETING` still says hello.
- **Recreate instead:** `docker rm -f demo` and run it again with `-e GREETING=namaste`, then check env again.
- **Watch a crash loop:** `docker run -d --name loop --restart on-failure:3 alpine:3.20 sh -c 'exit 1'`, then after a few seconds run `docker inspect --format '{{.RestartCount}}' loop`. Clean up with `docker rm -f demo loop`.

---

## 12. Key Takeaways

- docker restart is docker stop followed by docker start on the same container.
- The process is fresh, but the env vars, image and ports are the ones saved at create time.
- New config needs a recreate with docker compose up -d; a config file can often be reloaded instead.
- Restart policies retry with a backoff that doubles from 100 ms up to a minute.
- A high RestartCount means the problem is in config or code, not something a restart will fix.
- Next up is **docker rm**, which removes containers for good and is the other half of every recreate.
