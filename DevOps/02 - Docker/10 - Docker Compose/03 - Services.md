# Services

*Docker › Docker Compose*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-services

Siya had joined a grocery delivery startup in Pune as the first DevOps hire. The product was small but busy: a Node.js API, a background worker that assigned riders, a PostgreSQL database and Redis. Every new developer got a 14 step setup document. Install Postgres 16, not 15. Start Redis on 6379. Run the API in one terminal tab and the worker in another. The average new joiner lost 6 hours on day one, and two of the last five never got the worker running at all.

The team already had a `compose.yaml`, written in a hurry by someone who had left. It had one giant service that ran the API and the worker together through a shell script, a hard coded `container_name`, and a database URL pointing at `localhost`. When the rider assignment queue backed up during a Diwali sale test and someone tried to run three workers, Compose refused. Siya realised the problem was not Docker. The file did not understand what a **service** is.

![Map of this topic. A black header node, Compose Services, points to six parts. What a service is, one blueprint for many containers. Services find each other, the service name is DNS. Anatomy of a service, image, ports, command and env. One service at a time, logs, exec, run and restart. Scaling a service, replicas and naming. Interview questions, what they really ask.](../images/docker-services/1796023009981-681636503.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Compose Service Actually Is

> 💡 **In one line**
> 
> A service is a named entry under `services:` in a Compose file that describes how to run one kind of container (its image, command, ports, environment and storage), and Compose creates one or more identical containers from that description.

The key word is *kind*. A service is not a container. It is a blueprint plus a desired count. When you say `docker compose up`, Compose reads every service, works out what containers should exist, and creates or updates them to match. If the service says one copy, you get one container. Ask for three, and you get three containers that share the same configuration.

A good rule is one process type per service. Siya's API and worker run from the same code, but they do different jobs, scale differently and fail differently. So they become two services, even though they use the same image.

> A service answers the question "what should be running?". A container answers "what is running right now?".

---

## 2. Anatomy of a Service Definition

Here is the file Siya wrote to replace the old one. It is a realistic local development stack with five services.

```yaml
name: kirana

services:
  api:
    build:
      context: ./api
      args:
        NODE_VERSION: "22"
    image: kirana/api:dev
    command: ["node", "server.js"]
    ports:
      - "8080:3000"
    environment:
      DATABASE_URL: postgres://kirana:kirana@db:5432/kirana
      REDIS_URL: redis://cache:6379
    depends_on:
      - db
      - cache
    restart: unless-stopped

  worker:
    build: ./api
    command: ["node", "worker.js"]
    environment:
      DATABASE_URL: postgres://kirana:kirana@db:5432/kirana
      REDIS_URL: redis://cache:6379
    depends_on:
      - db
      - cache
    restart: unless-stopped

  db:
    image: postgres:16-alpine
    environment:
      POSTGRES_USER: kirana
      POSTGRES_PASSWORD: kirana
      POSTGRES_DB: kirana
    ports:
      - "127.0.0.1:5432:5432"
    volumes:
      - dbdata:/var/lib/postgresql/data

  cache:
    image: redis:7-alpine

  adminer:
    image: adminer:4
    ports:
      - "8081:8080"
    profiles: ["debug"]

volumes:
  dbdata:
```

*compose.yaml with five services. The top level `version:` key is obsolete in Compose v2 and later, so it is left out.*

The keys you will use in almost every service:

| Key | What it does | Example from the file |
|---|---|---|
| image | Image to run, pulled if not present locally | postgres:16-alpine |
| build | Build an image from a Dockerfile instead of pulling | context ./api with a build arg |
| command | Overrides the image's CMD | ["node", "worker.js"] |
| ports | Publishes container ports on the host | "8080:3000" |
| environment | Sets environment variables in the container | DATABASE_URL, REDIS_URL |
| volumes | Mounts named volumes or host folders | dbdata:/var/lib/postgresql/data |
| depends_on | Controls start order between services | api starts after db and cache |
| restart | What Docker does when the container exits | unless-stopped |
| profiles | Service starts only when its profile is enabled | adminer under debug |

Networks, volumes, environment variables, `depends_on`, restart policies and health checks each get their own topic in this module. Here the focus is the service itself: what it is, how it becomes containers, and how you work with it.

---

## 3. image or build: Where the Container Comes From

Every service needs an image. There are three patterns, and the file above uses all three.

- **image only:** `db` and `cache` use ready made images from Docker Hub. Compose pulls them if they are missing.
- **build only:** `worker` builds from `./api`. With no `image` key, Compose names the result after the project and service, here `kirana-worker`.
- **build plus image:** `api` builds from `./api` and tags the result as `kirana/api:dev`. That is handy when you later push the same image to a registry.

```bash
docker compose build api
docker image ls --filter reference='kirana*'
```

*Build only the api service, then list the images Compose produced.*

On Docker Desktop on a Mac the output looks like this; image IDs and sizes will differ.

```plaintext
REPOSITORY      TAG       IMAGE ID       CREATED          SIZE
kirana/api      dev       3f9c1e2a7b4d   12 seconds ago   231MB
kirana-worker   latest    8a41d0c6e913   2 hours ago      231MB
```

> **Note**
> 
> Changing code does not rebuild an image on its own. After you edit the Dockerfile or source that is copied into the image, run `docker compose up -d --build` or `docker compose build`, otherwise Compose happily keeps running the old image.

---

## 4. From One Service to Many Containers

![How services become containers. A black node, compose.yaml with project name kirana, points to a row of three yellow services: api built from ./api, worker built from ./api with another command, and db using image postgres:16. Below them is a row of white containers: kirana-api-1, a single container; kirana-worker-1 to 3, three replicas; and kirana-db-1, a single container. Each service points to its own containers.](../images/docker-services/1796023010881-622713085.png)

*The service is the blueprint. Containers are named project, service and a number.*

Compose names each container `project-service-number`. The project name comes from the `name:` key, the `-p` flag, or the folder name if neither is set. That naming is how Compose knows which containers belong to which service.

#### Scaling a service

```bash
docker compose up -d --scale worker=3
docker compose ps
```

*Run three copies of the worker. The same count can live in the file as `deploy: replicas: 3`.*

On a laptop running this stack, `docker compose ps` shows something like this; times and some columns will differ.

```plaintext
NAME              IMAGE                COMMAND                  SERVICE   CREATED          STATUS          PORTS
kirana-api-1      kirana/api:dev       "docker-entrypoint.s…"   api       3 minutes ago    Up 3 minutes    0.0.0.0:8080->3000/tcp
kirana-cache-1    redis:7-alpine       "docker-entrypoint.s…"   cache     3 minutes ago    Up 3 minutes    6379/tcp
kirana-db-1       postgres:16-alpine   "docker-entrypoint.s…"   db        3 minutes ago    Up 3 minutes    127.0.0.1:5432->5432/tcp
kirana-worker-1   kirana-worker        "docker-entrypoint.s…"   worker    3 minutes ago    Up 3 minutes    
kirana-worker-2   kirana-worker        "docker-entrypoint.s…"   worker    9 seconds ago    Up 8 seconds    
kirana-worker-3   kirana-worker        "docker-entrypoint.s…"   worker    9 seconds ago    Up 8 seconds    
```

Two things stop a service from scaling, and the old file had both.

- **A fixed container_name:** Docker container names must be unique, so a service with `container_name: worker` can only ever have one container. Compose refuses to scale it.
- **A fixed host port:** If the worker published `"9000:9000"`, the second copy would fail with *port is already allocated*, because only one process can hold host port 9000. Services you scale should publish no host port, or a range.

---

## 5. How Services Find Each Other

This is the part that broke the old setup. Inside a container, `localhost` means *that container*, not your laptop and not the database. The API was looking for Postgres inside its own container and finding nothing.

Compose puts every service of a project on a shared default network, and Docker runs a small DNS server for it. The **service name is the hostname**. So the API reaches Postgres at `db:5432` and Redis at `cache:6379`. If a service has three replicas, its name resolves to all three addresses.

![Request flow in two rows. First row: the laptop browser calls localhost:8080, the published port forwards host port 8080 to container port 3000, and the api container listening on 3000 receives the request, highlighted in yellow. Second row: the api container asks Docker DNS, which resolves db to 172.18.0.2, highlighted in yellow, and the request reaches the db container running Postgres on 5432, shown in black.](../images/docker-services/1796023011588-462744150.png)

*Your laptop uses the published port. Containers use the service name and the container port.*

```bash
docker compose exec api getent hosts db cache
```

*Ask the api container how it resolves the other service names.*

```plaintext
172.18.0.2      db
172.18.0.3      cache
```

Notice the two different ports in the picture. Your browser uses the **host** port 8080. The API talks to the database on the **container** port 5432. A database does not need to be published at all for other services to reach it; Siya published it only on `127.0.0.1` so developers could open it with a local SQL client without exposing it to the office Wi-Fi.

---

## 6. Commands That Target One Service

Almost every Compose command takes service names at the end. That is what makes services so pleasant to work with: you restart or debug one piece without touching the rest.

| Command | What it does |
|---|---|
| docker compose up -d api | Starts api and the services it depends on |
| docker compose up -d --no-deps api | Recreates only api, leaves its dependencies alone |
| docker compose logs -f --tail 50 worker | Follows logs from every worker replica |
| docker compose exec db psql -U kirana | Opens psql inside the running db container |
| docker compose run --rm api npm test | Starts a one off api container, runs tests, removes it |
| docker compose restart worker | Restarts the worker containers without recreating them |
| docker compose stop cache | Stops cache but keeps the container |
| docker compose --profile debug up -d | Also starts services in the debug profile, like adminer |

```bash
docker compose logs --tail 3 worker
```

*Logs from all replicas are mixed, each line prefixed with its container name.*

```plaintext
worker-1  | assigned order 88412 to rider 2231
worker-3  | assigned order 88413 to rider 1974
worker-2  | assigned order 88414 to rider 2048
```

> 💡 **Restart is not recreate**
> 
> `docker compose restart` only stops and starts the same container, so changes to compose.yaml such as a new environment variable are not picked up. `docker compose up -d` compares the file with what is running and recreates only the containers whose configuration changed.

---

## 7. Siya's Stack, Fixed Properly

This is how Siya turned a broken file into something a new joiner runs in one command.

1. **Split by process type:** one service each for api, worker, db and cache, instead of one service running a shell script.
2. **Remove container_name:** let Compose name containers so any service can scale.
3. **Use service names:** replace `localhost` with `db` and `cache` in connection strings.
4. **Publish only what humans open:** 8080 for the API, Postgres only on 127.0.0.1, nothing for the worker.
5. **Hide optional tools in a profile:** adminer starts only with `--profile debug`.
6. **Check the merged result:** `docker compose config` prints the final file and catches typos before anything starts.

The setup document shrank from 14 steps to two: clone the repo and run `docker compose up -d --build`. The next new joiner had the API answering on `localhost:8080` in 11 minutes, most of it downloading images. During the next load test, Siya ran `--scale worker=4`, the queue drained in under two minutes, and nobody had to edit a single line.

---

## 8. Common Myths

**✅ Pros**

- Reality: a service is a blueprint; it can run zero, one or many identical containers.
- Reality: two services can share one image and differ only in command and settings.
- Reality: Compose v2 ignores the version key and warns that it is obsolete.
- Reality: services on the same project network reach each other without any published port.

**❌ Cons**

- Myth: a service and a container are the same thing.
- Myth: every service needs its own Dockerfile.
- Myth: you must start every Compose file with version: "3.8".
- Myth: a database must publish its port before the API can connect.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using localhost to reach another service | Connection refused, because localhost is the container itself | Use the service name, like db:5432 |
| Setting container_name everywhere | The service cannot be scaled and names clash across projects | Let Compose name containers |
| Running two processes in one service | One crash hides the other, and you cannot scale them separately | One process type per service |
| Publishing a fixed port on a scaled service | Second replica fails with port is already allocated | Publish no port, or put a proxy in front |
| Editing code and running only restart | The old image keeps running | Use up -d --build after changes |
| Publishing databases on 0.0.0.0 | Anyone on the network can try to log in | Do not publish, or bind to 127.0.0.1 |

---

## 10. Interview Questions on This Topic

Compose questions come up in most junior and mid level DevOps interviews, often as a whiteboard exercise.

| Question | What a strong answer includes |
|---|---|
| What is a service in Docker Compose? | A named container blueprint plus count; Compose turns it into containers |
| image vs build? | Pull a ready image or build from a Dockerfile; both together tags the build |
| How do services talk to each other? | Default project network, Docker DNS, service name as hostname, container port |
| How do you scale a service? | --scale or deploy.replicas; no container_name, no fixed host port |
| restart vs up -d? | restart reuses the container; up -d recreates containers whose config changed |

#### A weak answer and a strong one

> A service is basically a container that you write in the docker compose file.

> A service is a blueprint under services in compose.yaml: image or build, command, ports, environment and volumes. Compose creates one or more containers from it, named project, service, number. Services find each other by name through Docker's DNS on the project network. At my last team I split an API and worker that shared one service, removed container_name, and we could scale workers from one to four during load tests.

The strong answer separates service from container, explains discovery and ends with a real change and its result.

---

## 11. Try This Today

You need Docker Desktop or Docker Engine with the Compose plugin. Everything is free and takes about 25 minutes.

- **Write a two service file:** `web` using `nginx:1.27-alpine` published on 8080, and `cache` using `redis:7-alpine` with no ports.
- **Check it:** run `docker compose config` and read the merged output.
- **Start and inspect:** `docker compose up -d`, then `docker compose ps`, and note the container names.
- **Test discovery:** `docker compose exec web nslookup cache` should print an IP for cache.
- **Scale:** `docker compose up -d --scale cache=2`, then run the nslookup command again and count the addresses.
- **Clean up:** `docker compose down`.

---

## 12. Key Takeaways

- A service is a blueprint under `services:`; containers are what Compose creates from it.
- Use `image` to pull, `build` to build, and both to build and tag.
- Containers are named project, service and number, which is how Compose tracks them.
- Services reach each other by service name and container port, never by localhost.
- Avoid `container_name` and fixed host ports on anything you might scale.
- Next up is **Networks**, which explains the default project network and how custom networks keep services apart.
