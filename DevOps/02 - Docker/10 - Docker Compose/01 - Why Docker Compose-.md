# Why Docker Compose?

*Docker › Docker Compose*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-why-docker-compose

Advik was the backend lead at a tiffin subscription startup in Hyderabad. About 12,000 people got lunch every day through the app, and the backend was four containers: Postgres, Redis, a Node.js API and a worker that sent delivery reminders. Production ran on a managed platform, but every developer ran the same four containers on a laptop. The instructions lived in a README with a 30 line shell script full of `docker run` commands.

In one month four new engineers joined. Each of them lost most of a working day getting the stack to run. One mistyped the network name, so the API could not find the database. Another ran the script twice and hit `network with name tiffin-net already exists`. A third forgot the volume flag and lost a morning of test data when the database container was removed. Advik counted roughly 30 engineer hours gone in a month, and the script still broke whenever someone added a new environment variable.

A senior engineer from another team looked at the script and asked one question: "Why are you not using Compose?" This topic answers that question properly.

![Map of this topic. A black header node reads Why Docker Compose? and points to six parts. The docker run pain, long scripts and easy typos. One compose.yaml, the whole stack in a file. What up really does, creating the network, volumes and containers. Daily commands, up, ps, logs and down. Where it fits, laptops, CI and small servers. And interview questions, what they really ask.](../images/docker-why-docker-compose/1796028146903-888658229.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Docker Compose Actually Is

> 💡 **In one line**
> 
> Docker Compose is a tool that reads one YAML file describing all the containers of an application, with their images, ports, networks, volumes and settings, and creates, starts, stops and removes them together with a single command.

Plain Docker thinks in single containers. You run one, then another, then wire them together yourself. Compose thinks in **applications**. You describe the whole stack once in a file called `compose.yaml`, and Compose works out what to create and in which order.

Today Compose is a plugin of the Docker CLI, so the command is `docker compose` with a space. The old standalone `docker-compose` tool written in Python reached end of life in 2023. If a tutorial uses the hyphenated command, the ideas still apply, but type the space version on any current Docker Desktop or Docker Engine install.

```bash
docker compose version
```

*Check that the Compose plugin is installed. It ships with Docker Desktop and with the docker-compose-plugin package on Linux.*

---

## 2. The Pain of Many docker run Commands

This is close to the script from Advik's README. It works, but look at how much has to be typed exactly right.

```bash
#!/usr/bin/env bash
set -euo pipefail

docker network create tiffin-net
docker volume create tiffin-pgdata

docker run -d --name tiffin-db --network tiffin-net \
  -e POSTGRES_USER=tiffin -e POSTGRES_PASSWORD=devpass -e POSTGRES_DB=tiffin \
  -v tiffin-pgdata:/var/lib/postgresql/data postgres:16

docker run -d --name tiffin-cache --network tiffin-net redis:7

docker build -t tiffin-api ./api

docker run -d --name tiffin-api --network tiffin-net -p 8080:8080 \
  -e DATABASE_URL=postgres://tiffin:devpass@tiffin-db:5432/tiffin \
  -e REDIS_URL=redis://tiffin-cache:6379 tiffin-api

docker run -d --name tiffin-worker --network tiffin-net \
  -e DATABASE_URL=postgres://tiffin:devpass@tiffin-db:5432/tiffin \
  -e REDIS_URL=redis://tiffin-cache:6379 tiffin-api node worker.js
```

*setup.sh: six steps, two copies of every connection string, and no way to stop or update the stack.*

Run it a second time and it stops at the first line, because `set -e` exits on the error from Docker:

```plaintext
Error response from daemon: network with name tiffin-net already exists
```

The real problems are bigger than one error message:

- **Order lives in your head:** the network and volume must exist before the containers, and the database should start before the API.
- **Values are copied:** the database URL appears twice. Change the password in one place and the worker breaks.
- **Only half the lifecycle:** the script starts things. Stopping, rebuilding and cleaning up need more scripts, or a lot of manual `docker rm -f`.
- **Not idempotent:** running it twice fails instead of just making sure everything is in place.

---

## 3. The Same Stack in One compose.yaml

Here is the same application written for Compose. Save it as `compose.yaml` in the project root.

```yaml
name: tiffin

services:
  db:
    image: postgres:16
    environment:
      POSTGRES_USER: tiffin
      POSTGRES_PASSWORD: devpass
      POSTGRES_DB: tiffin
    volumes:
      - pgdata:/var/lib/postgresql/data

  cache:
    image: redis:7

  api:
    build: ./api
    ports:
      - "8080:8080"
    environment:
      DATABASE_URL: postgres://tiffin:devpass@db:5432/tiffin
      REDIS_URL: redis://cache:6379
    depends_on:
      - db
      - cache

  worker:
    build: ./api
    command: ["node", "worker.js"]
    environment:
      DATABASE_URL: postgres://tiffin:devpass@db:5432/tiffin
      REDIS_URL: redis://cache:6379
    depends_on:
      - db
      - cache

volumes:
  pgdata:
```

*compose.yaml: the whole stack, readable top to bottom, committed next to the code.*

A few things changed without any extra work:

- **No network commands:** Compose creates a default network for the project and attaches every service to it.
- **Service names are host names:** the API reaches Postgres at `db` and Redis at `cache`, because Compose registers each service name in Docker's built in DNS.
- **Order is declared:** `depends_on` tells Compose to start `db` and `cache` before `api` and `worker`.
- **Builds are part of the file:** `build: ./api` builds the image from the Dockerfile in that folder when needed.

> **Note**
> 
> The old `version: "3.8"` line at the top of many tutorials is obsolete. Current Compose follows the Compose Specification, ignores that field and prints a warning asking you to remove it.

---

## 4. What Happens When You Run docker compose up

One command replaces the whole script. Compose compares the file with what already exists and only creates what is missing.

![Steps of docker compose up in two rows. First row: read compose.yaml for services, volumes and the project name, then create the network tiffin_default, then create the volume tiffin_pgdata. Second row, highlighted in yellow: pull or build images for postgres, redis and the api, then start containers in depends_on order. The final black node says the stack is running with tiffin-api-1 and the other containers.](../images/docker-why-docker-compose/1796028147978-914498931.png)

*Compose turns the file into real Docker objects, in the right order, every time.*

```bash
docker compose up -d --build
```

*`-d` runs everything in the background. `--build` rebuilds the api and worker images first.*

On a Mac with Docker Desktop the end of the output looks like this; build lines are trimmed and your timings will differ.

```plaintext
[+] Running 6/6
 ✔ Network tiffin_default      Created    0.1s
 ✔ Volume "tiffin_pgdata"      Created    0.0s
 ✔ Container tiffin-cache-1    Started    0.6s
 ✔ Container tiffin-db-1       Started    0.6s
 ✔ Container tiffin-api-1      Started    0.9s
 ✔ Container tiffin-worker-1   Started    0.9s
```

Notice the names. Every object is prefixed with the **project name**, here `tiffin` from the `name:` field. Without that field, Compose uses the folder name. Containers are called `project-service-number`, so two projects on the same machine never clash.

![Architecture of the running stack. A browser on the laptop opens localhost:8080 and reaches the api service, highlighted in yellow, which is published on port 8080. An arrow labelled tiffin_default network leads from the api to a dashed group of three services on the same network: db running postgres 16 on port 5432, cache running redis 7 on port 6379, and the worker running node worker.js. The db service stores its files in the black named volume, where db data lives in tiffin_pgdata.](../images/docker-why-docker-compose/1796028148713-608994790.png)

*Only the api is published to the laptop. Everything else talks over the project network by service name.*

Run `docker compose up -d` again without changes and Compose reports each container as *Running* instead of failing. Change one environment variable in the file and only that service is recreated. This is the idempotent behaviour the shell script never had.

---

## 5. The Everyday Commands

Run these from the folder that holds `compose.yaml`. They act on the whole project, or on one service if you name it.

```bash
docker compose ps
docker compose logs -f api
docker compose exec db psql -U tiffin -d tiffin
docker compose restart worker
docker compose down
```

*Status, follow one service's logs, open a shell into Postgres, restart one service, then stop and remove the stack.*

The output of `docker compose ps` on the same Mac looks like this:

```plaintext
NAME              IMAGE           COMMAND                  SERVICE   CREATED          STATUS          PORTS
tiffin-api-1      tiffin-api      "docker-entrypoint.s…"   api       40 seconds ago   Up 38 seconds   0.0.0.0:8080->8080/tcp, [::]:8080->8080/tcp
tiffin-cache-1    redis:7         "docker-entrypoint.s…"   cache     40 seconds ago   Up 39 seconds   6379/tcp
tiffin-db-1       postgres:16     "docker-entrypoint.s…"   db        40 seconds ago   Up 39 seconds   5432/tcp
tiffin-worker-1   tiffin-worker   "docker-entrypoint.s…"   worker    40 seconds ago   Up 38 seconds
```

| Command | What it does | Plain Docker equivalent |
|---|---|---|
| docker compose up -d | Creates network, volumes and containers, starts them | Your whole setup script |
| docker compose ps | Lists only this project's containers | docker ps with name filters |
| docker compose logs -f api | Follows logs of one service | docker logs -f tiffin-api |
| docker compose exec db sh | Runs a command in a running service | docker exec -it tiffin-db sh |
| docker compose down | Stops and removes containers and the network | Several docker rm -f and docker network rm |
| docker compose down -v | Also deletes named volumes, so data is gone | docker volume rm as well |

---

## 6. Where Compose Fits and Where It Does Not

Compose runs containers on **one Docker host**. That single fact decides where it belongs.

| Situation | Good fit? | Why |
|---|---|---|
| Local development stack | Yes, the main use | One command, same setup for every developer |
| Integration tests in CI | Yes | Spin up real Postgres and Redis, run tests, tear down |
| Small internal tool on one VM | Yes, with care | Simple to run, add restart policies and backups |
| Production across many servers | No | No scheduling across nodes, no automatic failover |
| Autoscaling with traffic | No | Kubernetes, Amazon ECS or similar platforms do this |

Kubernetes and Amazon ECS solve a different problem: placing containers across a cluster, replacing failed nodes and rolling out updates without downtime. Many teams use Compose on laptops and in CI, and Kubernetes in production. The compose file still pays off there because it documents what the application needs.

---

## 7. Advik's Onboarding, Fixed Properly

Advik replaced the README script in one afternoon. These were the steps:

1. **Write the file:** translate each `docker run` into a service in `compose.yaml`, keeping the same images and variables.
2. **Use service names:** change `tiffin-db` in the connection strings to `db` and `tiffin-cache` to `cache`.
3. **Name the volume:** declare `pgdata` at the top level so data survives `docker compose down`.
4. **Check the file:** run `docker compose config --quiet`, which prints nothing when the file is valid.
5. **Delete the script:** the README now says clone the repo and run `docker compose up -d --build`.
6. **Reuse it in CI:** the GitHub Actions job runs the same file before integration tests and `docker compose down -v` after them.

The next engineer who joined had the stack running in 12 minutes, most of it spent downloading images. When the team added a payments service two weeks later, it was eight new lines in one file, reviewed in a pull request like any other code.

> 💡 **What changed**
> 
> The containers were the same four images as before. What changed was where the knowledge lived. It moved from a fragile script and people's memory into a declarative file that Compose reads the same way on every machine.

---

## 8. Common Myths

**✅ Pros**

- Reality: Compose is still Docker. It calls the same engine and creates normal containers you can inspect with docker ps.
- Reality: Compose is a fine choice for single host setups such as internal tools, demos and CI.
- Reality: depends_on controls start order only; readiness needs health checks, covered later in this module.
- Reality: docker compose down keeps named volumes unless you add -v.

**❌ Cons**

- Myth: Compose is a different container engine that replaces Docker.
- Myth: Compose is only a toy for laptops and never belongs on a server.
- Myth: depends_on waits until the database is ready to accept connections.
- Myth: docker compose down always wipes your database.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using localhost inside a container to reach the db | The API looks for Postgres inside its own container | Use the service name, such as db |
| Running down -v out of habit | The named volume and all test data are deleted | Use plain down unless you really want a reset |
| Keeping version: "3.8" at the top | A warning on every command and confusion about features | Delete the field; the Compose Specification needs none |
| Publishing every port | Postgres and Redis open on the laptop or server network | Publish only what users or tools must reach |
| Typing docker-compose with a hyphen | Command not found, or an ancient v1 binary | Use docker compose with a space |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why use Docker Compose? | Multi container app in one file, one command, repeatable, versioned with code |
| Compose vs Kubernetes? | Single host vs cluster; scheduling, self healing and scaling belong to Kubernetes |
| How do services talk to each other? | Default project network and DNS by service name |
| What does docker compose down remove? | Containers and the default network; volumes only with -v; images only with --rmi |
| Where have you used Compose? | Local stacks, CI integration tests, a concrete example with numbers |

#### A weak answer and a strong one

> Docker Compose is used to run many containers. It uses a YAML file.

> Compose describes a multi container application in one compose.yaml: images, ports, volumes, environment and start order. One command creates the network, volumes and containers, and running it again only changes what differs. It is meant for a single host, so I use it for local stacks and CI, and Kubernetes for production. On my last team it cut new joiner setup from a full day to about 12 minutes.

The strong answer explains what Compose does, admits where it stops, and ends with a measurable result.

---

## 11. Try This Today

This takes about 20 minutes on any laptop with Docker Desktop, or on a free tier Linux VM with Docker Engine.

- **Create a folder:** make `compose-lab` and add a `compose.yaml` with two services: `web` using `nginx:1.27` published on `"8081:80"`, and `cache` using `redis:7`.
- **Start it:** run `docker compose up -d` and open `http://localhost:8081`.
- **Test service DNS:** run `docker compose exec web getent hosts cache` and see the cache container's IP address.
- **Watch idempotency:** run `docker compose up -d` again and note that nothing is recreated.
- **Clean up:** run `docker compose down` and confirm with `docker ps` that both containers are gone.

---

## 12. Key Takeaways

- Docker Compose describes a whole multi container application in one compose.yaml and manages it with one command.
- It replaces fragile docker run scripts with a declarative file that is idempotent and reviewed like code.
- Compose creates a project network, so services reach each other by service name.
- Use docker compose with a space; the old hyphenated v1 tool is retired.
- Compose runs on one host. It is ideal for laptops, CI and small servers, not for clusters.
- Next up is **Compose File Structure**, which walks through every top level part of compose.yaml and how Compose finds and merges files.
