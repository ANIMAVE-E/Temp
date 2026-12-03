# Common Compose Commands

*Docker › Docker Compose*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-common-compose-commands

Esha was the DevOps engineer at a cloud kitchen startup in Indore that delivered about 3,000 tiffin orders a day. The whole backend lived on one EC2 machine and ran with Docker Compose: nginx in front, a Node.js API, a background worker, Postgres and Redis. Five services, one `compose.yaml`, and a small team that mostly knew two commands: `up` and `restart`.

One Friday the team shipped a fix for a GST rounding bug. CI pushed a fresh `tiffinbox/api:latest` to the registry, and a developer SSHed in and ran `docker compose restart api`. The logs looked fine, everyone went home, and for the next 3 hours the old code kept running. About 1,800 invoices went out with the wrong tax amount. The following Monday an intern tried to "clean up" staging with `docker compose down -v` and wiped 4 GB of test data that QA had spent two weeks building.

Nobody had been careless on purpose. Each person ran a real Compose command that did exactly what it promises. The trouble was that nobody knew precisely what each command promises. This topic fixes that.

![Map of this topic. A black header node reads Common Compose Commands and points to six parts. Up and down, the lifecycle pair. Fresh images, pull, build and the pull flag. Seeing what runs, ps, logs and top. A safe deploy, Esha's release script. Getting inside, exec versus run. Interview questions, what they really ask.](../images/docker-common-compose-commands/1796028300241-675399973.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Compose CLI Really Is

> 💡 **In one line**
> 
> The `docker compose` commands manage a whole project at once: they read your compose file, work out what the containers, networks and volumes should look like, and then create, update, inspect or remove them to match.

Every command works on a **project**. The project name comes from the `-p` flag, the `COMPOSE_PROJECT_NAME` variable, the `name:` key in the file, or the folder name, in that order of priority. Containers get names like `tiffinbox-api-1`, which is project, service and index. That naming is how Compose knows which containers belong to which project, and it is why running a command from the wrong folder can act on the wrong stack.

Compose now ships as a Docker CLI plugin, so you type `docker compose` with a space. The old Python tool `docker-compose` with a hyphen is retired. If a blog post shows the hyphen, the commands mostly carry over, but the output and some flags differ.

---

## 2. The Stack Used in This Lesson

Here is a trimmed version of Esha's file. The image tag comes from a variable instead of `latest`, which matters later.

```yaml
name: tiffinbox
services:
  proxy:
    image: nginx:1.27-alpine
    ports:
      - "80:80"
    depends_on:
      - api
  api:
    image: tiffinbox/api:${API_TAG}
    env_file: api.env
    depends_on:
      db:
        condition: service_healthy
      redis:
        condition: service_started
    healthcheck:
      test: ["CMD", "wget", "-qO-", "http://localhost:3000/health"]
      interval: 10s
      timeout: 3s
      retries: 5
  worker:
    image: tiffinbox/api:${API_TAG}
    command: ["node", "worker.js"]
    env_file: api.env
    depends_on:
      - redis
  db:
    image: postgres:16
    env_file: db.env
    volumes:
      - pgdata:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres"]
      interval: 5s
      timeout: 3s
      retries: 10
  redis:
    image: redis:7.4-alpine
volumes:
  pgdata:
```

*compose.yaml. The file named .env next to it holds one line, API_TAG=2.5.0, which Compose reads for variable substitution.*

Before running anything, check that the file says what you think it says.

```bash
docker compose config --quiet
docker compose config --services
```

*`config --quiet` only validates and prints nothing on success. `--services` lists the service names.*

```plaintext
db
redis
api
proxy
worker
```

Plain `docker compose config` prints the full rendered file with every variable filled in and every `env_file` merged. When a value looks wrong at runtime, run this first.

---

## 3. Up and Down: The Lifecycle Pair

`docker compose up -d` is the command you will run most. It creates the network and volumes if missing, then makes every container match the file. The `-d` runs everything in the background.

![How docker compose up decides what to do. From top to bottom: read files, compose.yaml and .env. Render the model, the same output as compose config. Compare each service, the model versus the running container, highlighted in yellow. It then branches into two nodes: if nothing changed, the container is left running. If the image or config changed, highlighted in yellow, the container is recreated. Both branches lead to a final black node: the project matches the file and the new code is live.](../images/docker-common-compose-commands/1796028301499-835197352.png)

*up is not start. It compares and only recreates what changed.*

This comparison is the key idea. `up` looks at each service and recreates the container only if its image or configuration changed. That makes it safe to run again and again. Useful flags:

- **--build:** build images for services that have a `build:` section before starting.
- **--pull always:** pull every image first, even if a copy exists locally. Other values are `missing` and `never`.
- **--no-deps:** start only the named service, not its dependencies, as in `up -d --no-deps api`.
- **--force-recreate:** recreate containers even if nothing changed. Handy when an external file the container reads has changed.
- **--remove-orphans:** remove containers for services you deleted from the file.
- **--wait:** block until services are running or healthy, and fail if they are not. Pair it with `--wait-timeout 120`.

`docker compose down` stops and removes the containers and the networks Compose created. It does not touch named volumes or images unless you ask.

```bash
docker compose down
docker compose down --rmi local
docker compose down -v
```

*The second also removes images built locally by Compose. The third deletes named volumes, which means your database files.*

![What each stop command removes, from top to bottom. docker compose stop: containers stopped, everything kept. docker compose down: containers and networks removed. docker compose down -v, highlighted in yellow: named volumes deleted too. Final black node: database data is gone and only a backup brings it back.](../images/docker-common-compose-commands/1796028302949-46692782.png)

*Each step down this ladder removes more. The last step cannot be undone.*

---

## 4. Stop, Start and Restart Are Not Deploys

These three commands work on existing containers. They never read changes from your compose file and never pull a new image. This is exactly what bit Esha's team.

| Command | What it does | Picks up a new image or file change? |
|---|---|---|
| docker compose stop | Stops containers, keeps them | No |
| docker compose start | Starts stopped containers again | No |
| docker compose restart api | Stops and starts the same container | No |
| docker compose up -d | Recreates only what changed | Yes, if the image is already local |
| docker compose pull then up -d | Fetches new images, then recreates | Yes, the normal deploy |
| docker compose up -d --force-recreate | Recreates everything | Yes, and restarts unchanged services too |

There was a second trap. The image was tagged `latest` and the server already had an old `latest` locally. By default Compose pulls an image only when it is missing, so even `up -d` alone would have kept the old code. A moving tag plus a local cache equals a deploy that silently does nothing.

> **Note**
> 
> `restart` is for a process that is stuck, not for shipping code. If you changed the image or the file, the command you want is `up -d`.

---

## 5. Seeing What Is Running

#### ps: the state of every service

```bash
docker compose ps
docker compose ps -a
```

*`-a` also shows stopped containers, such as one that crashed and exited.*

On the Indore server, a few minutes after a deploy, the output looks like this. Your names and ports will differ.

```plaintext
NAME                 IMAGE                 COMMAND                  SERVICE   CREATED          STATUS                    PORTS
tiffinbox-api-1      tiffinbox/api:2.5.0   "docker-entrypoint.s…"   api       2 minutes ago    Up 2 minutes (healthy)    3000/tcp
tiffinbox-db-1       postgres:16           "docker-entrypoint.s…"   db        6 days ago       Up 6 days (healthy)       5432/tcp
tiffinbox-proxy-1    nginx:1.27-alpine     "/docker-entrypoint.…"   proxy     6 days ago       Up 6 days                 0.0.0.0:80->80/tcp
tiffinbox-redis-1    redis:7.4-alpine      "docker-entrypoint.s…"   redis     6 days ago       Up 6 days                 6379/tcp
tiffinbox-worker-1   tiffinbox/api:2.5.0   "docker-entrypoint.s…"   worker    2 minutes ago    Up 2 minutes
```

Read the **IMAGE** and **CREATED** columns after every deploy. If api still says 6 days ago, nothing was recreated, which is exactly what Esha's team would have spotted on that Friday.

#### logs: what the services are saying

```bash
docker compose logs -f --tail 50 api
docker compose logs --since 10m -t api worker
```

*`-f` follows, `--tail` limits old lines, `--since` takes a duration or timestamp and `-t` adds timestamps.*

```plaintext
api-1     | 2026-11-27T04:12:09.114Z info  connected to postgres db:5432
api-1     | 2026-11-27T04:12:09.162Z info  listening on :3000 (version 2.5.0)
worker-1  | 2026-11-27T04:12:10.031Z info  consuming queue invoice-jobs
```

Two more read only helpers are worth knowing. `docker compose top` lists processes inside each container, and `docker compose ls` lists every Compose project on the machine, which saves you when you forget which folder a stack lives in.

---

## 6. Getting Inside: exec Versus run

Both run a command in a service's environment, but they are very different.

```bash
docker compose exec db psql -U postgres -d tiffinbox
docker compose exec api sh
docker compose run --rm api npm run migrate
```

*exec enters a container that is already running. run starts a brand new one off container from the service definition.*

- **exec:** uses the running container, so you see its live state. It allocates a terminal by default; add `-T` in scripts and CI where there is no terminal.
- **run:** creates a new container with the same image, environment and volumes. It starts dependencies unless you add `--no-deps`, and it does not publish the service's ports unless you add `--service-ports`.
- **--rm:** removes the one off container when the command ends. Without it, every migration leaves a stopped container behind.

Use `exec` to debug what is happening now. Use `run --rm` for jobs like migrations and seed scripts that should start, finish and disappear.

---

## 7. Getting Fresh Images

```bash
docker compose pull
docker compose pull api worker
docker compose build --pull api
docker compose push api
```

*pull fetches images for services, build builds services with a build section, and push uploads built images to their registry.*

```plaintext
[+] Pulling 2/2
 ✔ worker Pulled    4.9s
 ✔ api Pulled       4.9s
```

`build --pull` also refreshes the base image named in `FROM`, so you do not keep building on a months old base. `build --no-cache` ignores every cached layer, which is slow but useful when a cached step hides a problem.

Two global flags round this out. `-f` picks the compose file, and you can repeat it to layer an override such as `-f compose.yaml -f compose.prod.yaml`. `--dry-run` prints what a command would do without doing it, which is a calm way to check a risky `down`.

---

## 8. Esha's Release, Done Properly

After that week, Esha replaced the habit of typing commands by hand with one small script. CI now pushes a version tag like `2.5.0` instead of `latest`, and the server runs this.

```bash
#!/usr/bin/env bash
set -euo pipefail

TAG="${1:?usage: deploy.sh <tag>}"
cd /opt/tiffinbox

sed -i "s/^API_TAG=.*/API_TAG=${TAG}/" .env
docker compose config --quiet
docker compose pull api worker
docker compose up -d --wait --wait-timeout 120 --remove-orphans
docker compose ps
docker compose logs --since 2m --tail 20 api
```

*deploy.sh. The tag is written into .env so any later manual up uses the same version instead of falling back.*

1. **Pin the version:** write the new tag into `.env`, so the file on disk always says what is running.
2. **Validate:** `config --quiet` stops the script if a typo broke the file.
3. **Pull:** fetch only the images that changed.
4. **Apply:** `up -d --wait` recreates api and worker, leaves db and redis alone, and fails if api never becomes healthy.
5. **Verify:** `ps` shows the new image and a fresh CREATED time, and the last log lines show the version.
6. **Roll back:** run the same script with the previous tag, for example `./deploy.sh 2.4.3`.

For staging, Esha added a rule to the team runbook: `down` is fine, `down -v` needs a second person and a fresh `pg_dump`. The next release took 90 seconds, and the GST fix was live and visible in `ps` before anyone left the office.

> 💡 **What changed**
> 
> The tools did not change. The team stopped treating restart as a deploy, stopped using a moving tag, and started reading ps after every change. Knowing what each command promises turned a 3 hour silent failure into a 90 second checked release.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: restart reuses the same container, so new images and file changes are ignored.
- Reality: up -d is safe to repeat; it only recreates services whose image or config changed.
- Reality: down keeps named volumes; only down -v deletes them.
- Reality: up pulls only missing images by default, so a new latest on the registry is not fetched.

**❌ Cons**

- Myth: docker compose restart deploys my latest code.
- Myth: running up -d again restarts every container.
- Myth: docker compose down deletes my database.
- Myth: up always pulls the newest image.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using restart to ship code | Old code keeps running with no error | pull, then up -d, then check ps |
| Deploying a latest tag | A cached latest hides the new image | Use version tags set through .env |
| down -v as a cleanup habit | Named volumes and data are deleted | Plain down, and back up before -v |
| run without --rm | Stopped one off containers pile up | Always docker compose run --rm |
| exec in CI without -T | The job fails because there is no terminal | Use docker compose exec -T |
| Running commands in the wrong folder | You act on a different project | Check docker compose ls or use -p |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| restart versus up -d? | restart reuses containers; up recreates what changed in image or config |
| down versus down -v? | down removes containers and networks; -v also deletes named volumes |
| exec versus run? | exec enters a running container; run creates a new one off container, use --rm |
| How do you deploy a new image with Compose? | Versioned tag, pull, up -d --wait, verify with ps and logs |
| How do you debug a variable that looks wrong? | docker compose config to see the rendered values |

#### A weak answer and a strong one

> To update a service I run docker compose restart, or down and up if that does not work.

> I push a version tag, write it into .env, run docker compose pull and then up -d --wait, so only changed services are recreated and the command fails if the health check does not pass. Then I check ps for the new image and created time. restart never picks up a new image, and I keep down -v away from anything with real data. We once lost a release for 3 hours because someone used restart.

The strong answer shows the order of commands, explains why each one is there, and names the trap from real experience.

---

## 11. Try This Today

Use Docker Desktop on your laptop or the free Play with Docker lab in a browser. It takes about 20 minutes.

- **Create:** a compose.yaml with two services, `nginx:1.27-alpine` on port 8080 and `redis:7.4-alpine` with a named volume.
- **Run:** `docker compose up -d`, then `ps`, `logs -f` and `exec redis redis-cli set hello world`.
- **Compare:** change the nginx port, then try `restart` and check ps. Now try `up -d` and watch the container get recreated.
- **Prove the volume rule:** run `down`, then `up -d` and `exec redis redis-cli get hello`. Then try `down -v` and see the difference.

---

## 12. Key Takeaways

- Every docker compose command acts on a whole project, named by the name key, -p or the folder.
- up -d compares the file with running containers and recreates only what changed.
- restart, stop and start never pick up new images or file changes.
- down keeps named volumes; down -v deletes them, so treat it with care.
- exec enters a running container; run --rm starts a one off container for jobs.
- A safe deploy is versioned tag, config check, pull, up -d --wait, then ps and logs.
- Next up is **Root vs Non-root Containers**, which starts the Docker Security module by asking which user your container process really runs as.
