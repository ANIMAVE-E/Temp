# docker ps

*Docker › Docker Containers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-ps

Kian worked on the platform team of a logistics startup in Pune that handled about 40,000 parcel bookings a day. Every evening at 6 PM a deploy script rolled the new `orders-api` image out to four EC2 hosts. The last step of the script was a health check that Kian had written in a hurry six months earlier: `docker ps | grep orders`. If grep found a line, the script printed a green DEPLOY OK.

One Tuesday the new image had a typo in its database URL. The container started, crashed in two seconds, and Docker's restart policy started it again, over and over. The health check still passed, because `docker ps` showed a line with the word orders in it, with the status `Restarting (1) 3 seconds ago`. For 18 minutes nobody noticed, and around 2,300 bookings failed before the support team called. Kian realised that a command used fifty times a day had never been read properly.

![Map of this topic. A black header node reads docker ps and points to six parts in two rows. What it lists, running versus all containers. Filters, status, name and health. Reading the columns, STATUS, PORTS and NAMES. Format and scripts, --format, -q and json. Container states, from created to exited. Interview questions, what they really ask.](../images/docker-docker-ps/1796022480344-790044806.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What docker ps Actually Does

> 💡 **In one line**
> 
> `docker ps` asks the Docker daemon for its list of containers and prints one line per container, showing only running ones by default, so you can see what is alive, what image it came from, which ports it publishes and what it is called.

The name comes from the classic Linux `ps` command that lists processes. That is a fair hint, because a container is a Linux process with some isolation around it. The same command also exists as `docker container ls`, with identical output.

`docker ps` never touches the containers themselves. It does not start, stop or restart anything. It is a read only question to the daemon, which makes it safe to run on a production host at any time.

---

## 2. How the Command Gets Its Answer

The `docker` binary on your terminal is only a client. When you type `docker ps`, the CLI turns your flags into an HTTP request on the Docker Engine API, usually over the Unix socket `/var/run/docker.sock`. The daemon, `dockerd`, answers from its own records and the CLI formats the reply.

![Request flow in two rows. Top row, left to right: you run docker ps -a. The Docker CLI builds a request. The Engine API receives GET /containers/json, highlighted in yellow. An arrow leads down to the second row: dockerd reads its records, also yellow. A JSON list is returned, one object per container. Finally, shown in black, the CLI prints a table or your template.](../images/docker-docker-ps/1796022481017-198137537.png)

*docker ps is a thin client. The daemon does the filtering and the CLI does the printing.*

This explains two things beginners find confusing. First, if the daemon is down you get `Cannot connect to the Docker daemon at unix:///var/run/docker.sock`, not an empty list. Second, if your user is not in the `docker` group you get a permission denied error on that socket, even though the command itself is harmless.

```bash
docker ps
sudo usermod -aG docker "$USER"
```

*The second line adds your user to the docker group. Log out and back in for it to take effect. Membership in this group is effectively root access, so give it only to people who need it.*

```plaintext
permission denied while trying to connect to the Docker daemon socket at unix:///var/run/docker.sock: Get "http://%2Fvar%2Frun%2Fdocker.sock/v1.47/containers/json": dial unix /var/run/docker.sock: connect: permission denied
```

---

## 3. Reading Every Column

Here is plain `docker ps` on an Ubuntu 24.04 server running a recent Docker Engine. Your IDs and times will differ.

```bash
docker ps
```

```plaintext
CONTAINER ID   IMAGE                 COMMAND                  CREATED          STATUS                          PORTS                                     NAMES
3f9c1a7b2d44   orders-api:2.14.0     "node server.js"         6 minutes ago    Restarting (1) 3 seconds ago                                              orders-api
8a21e0c5f6b9   nginx:1.27            "/docker-entrypoint.…"   3 days ago       Up 3 days                       0.0.0.0:80->80/tcp, [::]:80->80/tcp       edge-proxy
c47d93e1a0f2   redis:7.4             "docker-entrypoint.s…"   3 days ago       Up 3 days (healthy)             6379/tcp                                  cache
```

| Column | What it means | What to look for |
|---|---|---|
| CONTAINER ID | First 12 characters of the 64 character ID | Any unique prefix works in other commands |
| IMAGE | The image and tag the container was created from | A wrong tag after a deploy |
| COMMAND | The main process, cut short by default | Use --no-trunc to see all of it |
| CREATED | When the container was created, not started | An old date on a container you thought was new |
| STATUS | Current state, uptime or exit code, and health | Restarting, Exited (137), (unhealthy) |
| PORTS | Published ports as host:port->container/protocol | A port shown without an arrow is exposed only, not published |
| NAMES | The container name, given with --name or generated | Generated names like quirky_turing mean nobody named it |

The `STATUS` column is where Kian's story hides. `Up 3 days` means healthy uptime. `Restarting (1) 3 seconds ago` means the main process exited with code 1 and the restart policy is bringing it back. `Up 3 days (healthy)` means the image has a HEALTHCHECK and the last checks passed. In the `cache` row, `6379/tcp` has no arrow, so Redis is reachable only from other containers on the same network, not from outside the host.

---

## 4. Running vs All: Container States

Every container is in exactly one state. Plain `docker ps` hides the ones that are not active, which is why a crashed container seems to vanish.

![Container states in two rows, then what each command shows. Top row: created, made but never started. Running, main process alive, highlighted in yellow. Paused, processes frozen. An arrow shows running can move to restarting. Bottom row: restarting, restart policy kicked in, in yellow. Exited, main process ended. Dead, removal failed, in grey. Below them two black boxes: docker ps shows running, paused and restarting containers, and docker ps -a shows every state above.](../images/docker-docker-ps/1796022481783-187531684.png)

*Plain docker ps is a view of live containers. Add -a for the full history on the host.*

```bash
docker ps -a
docker ps -a --filter status=exited
```

*`-a` or `--all` includes stopped containers. The filter narrows it to exited ones only.*

```plaintext
CONTAINER ID   IMAGE               COMMAND            CREATED        STATUS                        PORTS   NAMES
91be44d07c3a   orders-api:2.13.2   "node server.js"   26 hours ago   Exited (0) 6 minutes ago              orders-api-old
5d0a6e2f8c11   busybox:1.37        "sh -c 'exit 3'"   2 days ago     Exited (3) 2 days ago                 test-exit
```

The number in brackets after `Exited` is the exit code of the main process. These four come up again and again on call:

- **0:** the process finished normally, often a one off job or a clean stop.
- **1:** the application failed with a generic error. Read the logs.
- **137:** the process got SIGKILL, from `docker kill`, a stop that timed out, or the kernel OOM killer.
- **143:** the process got SIGTERM and exited on it, usually from a normal `docker stop`.

---

## 5. Filters That Save You From grep

Filtering with `--filter` (or `-f`) happens inside the daemon, so it is exact. grep only matches text in a printed line, which is how Kian's health check matched a restarting container.

```bash
docker ps --filter "name=^orders-api$"
docker ps --filter status=restarting
docker ps --filter health=unhealthy
docker ps --filter ancestor=nginx:1.27
docker ps --filter publish=80
docker ps --filter label=team=payments
```

*Common filters. The name filter is a pattern match, so anchor it with ^ and $ when you want one exact container.*

| Filter | Example | Matches |
|---|---|---|
| status | status=exited | created, restarting, running, removing, paused, exited, dead |
| name | name=^orders-api$ | Container names; without anchors it matches any part of the name |
| health | health=unhealthy | starting, healthy, unhealthy or none |
| ancestor | ancestor=nginx:1.27 | Containers created from that image or one built on it |
| label | label=team=payments | A label key, or a key with a value |
| exited | exited=137 | Exit code, used together with -a |
| publish | publish=80 | Containers publishing that port |
| network | network=backend | Containers attached to that network |

The rule for combining filters is worth remembering. Two filters with **different keys** are joined with AND. Two filters with the **same key** are joined with OR. So `--filter status=running --filter health=healthy` means running and healthy, while `--filter status=exited --filter status=dead` means exited or dead.

> **Note**
> 
> Without anchors, `--filter name=orders` matches orders-api, orders-api-old and old-orders-worker. Kian's grep had the same problem. Anchoring with ^ and $ removes the guesswork.

---

## 6. Shaping the Output for Humans and Scripts

The default table is wide. For quick looks and for scripts you usually want fewer columns, or none at all.

#### IDs only

```bash
docker ps -q
docker ps -aq --filter status=exited
```

*`-q` or `--quiet` prints only container IDs, one per line, ready to feed into another command.*

#### Your own columns

```bash
docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}"
```

*`--format` takes a Go template. The word `table` adds headers and lines the columns up.*

```plaintext
NAMES        IMAGE               STATUS
orders-api   orders-api:2.14.0   Restarting (1) 3 seconds ago
edge-proxy   nginx:1.27          Up 3 days
cache        redis:7.4           Up 3 days (healthy)
```

The placeholders you will use most are `.ID`, `.Names`, `.Image`, `.Status`, `.State`, `.Ports`, `.RunningFor`, `.Networks` and `.Labels`. `.State` gives the bare state word such as `running` or `restarting`, which is much easier for a script to compare than the human friendly `.Status`.

#### JSON for jq

```bash
docker ps --format json | jq -r '.Names + " " + .State'
```

*`--format json` prints one JSON object per line, which jq reads directly.*

```plaintext
orders-api restarting
edge-proxy running
cache running
```

#### Other handy flags

- **-l or --latest:** only the most recently created container, in any state.
- **-n 3 or --last 3:** the three most recently created containers, in any state.
- **-s or --size:** adds a SIZE column: the writable layer, plus the virtual size including the image. It is slower on busy hosts.
- **--no-trunc:** shows full IDs and full commands instead of cutting them short.

If your team always wants the same columns, the Docker CLI reads a `psFormat` key from `~/.docker/config.json`, so plain `docker ps` uses your template every time.

```json
{
  "psFormat": "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"
}
```

*A per user default format in ~/.docker/config.json. Merge it with any keys already in that file.*

---

## 7. Kian's Health Check, Fixed Properly

After the incident Kian rewrote the last step of the deploy. The new check asks the daemon a precise question, waits for the HEALTHCHECK to settle, and fails loudly.

```bash
#!/usr/bin/env bash
set -euo pipefail

name="orders-api"
for attempt in $(seq 1 12); do
  id=$(docker ps -q --filter "name=^${name}$" --filter status=running --filter health=healthy)
  if [ -n "$id" ]; then
    echo "DEPLOY OK: ${name} is running and healthy"
    exit 0
  fi
  echo "attempt ${attempt}: ${name} not healthy yet"
  sleep 5
done

docker ps -a --filter "name=^${name}$" --format "table {{.Names}}\t{{.Status}}"
echo "DEPLOY FAILED: ${name} never became healthy" >&2
exit 1
```

*check-deploy.sh, which passes shellcheck. Different filter keys are joined with AND, so all three must match.*

```plaintext
attempt 1: orders-api not healthy yet
attempt 2: orders-api not healthy yet
...
attempt 12: orders-api not healthy yet
NAMES        STATUS
orders-api   Restarting (1) 2 seconds ago
DEPLOY FAILED: orders-api never became healthy
```

That is the output from the broken Tuesday image when Kian replayed it on a staging host. The script waits a minute, prints the real status, and exits with code 1, so the pipeline stops before the other three hosts get the bad image. With a good image the first or second attempt prints DEPLOY OK.

> 💡 **Why this works**
> 
> grep asks whether some text appears somewhere on the screen. The filters ask the daemon whether a container with exactly this name is in the running state and passing its health check. Only the second question tells you a deploy worked.

---

## 8. Common Myths

**✅ Pros**

- Reality: plain docker ps shows only running, paused and restarting containers; -a shows everything.
- Reality: a line in docker ps can be a container stuck in a restart loop.
- Reality: Up means the process is alive; only a HEALTHCHECK shows whether the app actually works.
- Reality: docker ps is read only and safe to run on production hosts.

**❌ Cons**

- Myth: if a container is not in docker ps, it was deleted.
- Myth: if a container appears in docker ps, it is working.
- Myth: Up 3 days means the service is healthy.
- Myth: running docker ps on a busy server can disturb the containers.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using docker ps \| grep in scripts | Matches restarting containers and similar names | Use --filter with anchored names and status |
| Forgetting -a when debugging | The crashed container seems to have vanished | Run docker ps -a to see exited containers |
| Parsing the STATUS text | Wording like Up 2 hours breaks string checks | Use {{.State}} or --format json |
| Running -s on every check | Size calculation is slow on hosts with many containers | Use --size only when you need disk usage |
| Reading CREATED as start time | You think a container restarted when it did not | Check STATUS, or docker inspect for StartedAt |
| Removing exited containers with a loop | Long one liners that are easy to get wrong | Use docker container prune and confirm the prompt |

---

## 10. Interview Questions on This Topic

docker ps questions usually come early in a Docker round, often with a small debugging twist.

| Question | What a strong answer includes |
|---|---|
| What is the difference between docker ps and docker ps -a? | Running, paused and restarting only versus every state including exited and created |
| A container is missing from docker ps. What next? | docker ps -a, read the exit code in STATUS, then docker logs |
| What does Exited (137) mean? | SIGKILL: docker kill, a stop timeout, or the OOM killer |
| How do you list only container IDs? | docker ps -q, often combined with filters |
| How do filters combine? | Different keys AND, same key OR, filtering happens in the daemon |
| How would you check a deploy in a script? | Anchored name filter plus status and health filters, not grep |

#### A weak answer and a strong one

> docker ps shows the containers and docker ps -a shows all of them. I use grep to find the one I want.

> docker ps calls the Engine API and lists running, paused and restarting containers; -a adds created, exited and dead ones. I read STATUS first, because Restarting (1) or Exited (137) tells me where to look next. In scripts I never grep the table. I use filters like name=^orders-api$ with status=running and health=healthy, and --format with .State, because once a grep based check passed a container that was in a restart loop.

The strong answer explains the mechanism, reads the output like an engineer and ends with real work. Be ready for follow ups on exit codes 137 and 143.

---

## 11. Try This Today

You need only Docker Desktop, or Docker Engine on a free tier Linux VM. It takes about 15 minutes.

1. Start three containers: `docker run -d --name web -p 8080:80 nginx:1.27`, `docker run -d --name cache redis:7.4` and `docker run -d --name crashy --restart always busybox:1.37 sh -c 'sleep 2; exit 1'`.
2. Run `docker ps` a few times and watch the STATUS of `crashy` flip between Up and Restarting.
3. Run `docker run --name done busybox:1.37 echo hi`, then compare `docker ps` with `docker ps -a`.
4. Try `docker ps --filter status=restarting` and `docker ps -a --filter exited=0`.
5. Build your own view with `--format "table {{.Names}}\t{{.State}}\t{{.Ports}}"`.
6. Clean up with `docker rm -f web cache crashy done`.

---

## 12. Key Takeaways

- docker ps asks the daemon over the Engine API and prints running, paused and restarting containers; -a shows every state.
- STATUS carries the real story: uptime, exit codes like 137 and 143, restart loops and health.
- Use --filter instead of grep; anchor names with ^ and $, and remember different keys AND while the same key ORs.
- -q, --format with .State, and --format json make the output safe for scripts and jq.
- Kian's deploy check became reliable only when it asked for an exact name that was running and healthy.
- Next up is **docker logs**, which shows what a container's main process printed, so you can find out why it exited or keeps restarting.
