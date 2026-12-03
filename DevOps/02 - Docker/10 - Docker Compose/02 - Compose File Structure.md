# Compose File Structure

*Docker › Docker Compose*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-compose-file-structure

Aadhya was the only DevOps engineer at an insurance tech startup in Chennai. Its app, PolicyDesk, helped about 2,500 insurance agents issue motor policies from their phones. The staging server was a single VM running Docker Compose, and deploys were simple: `git pull` and `docker compose up -d --build`.

One Wednesday the staging disk hit 100% and the API stopped. Aadhya cleared 31 GB of logs, and two days later it filled again. The API was logging at *debug* level, yet `compose.yaml` clearly said `LOG_LEVEL: info`. The same week the security team's scan reported that Postgres on the staging VM was answering on port 5432, even though nothing in `compose.yaml` published that port. Aadhya spent three hours reading the same 140 lines of YAML and could not find either setting.

Both settings were real. They were simply not in the file Aadhya was reading. Understanding how a compose file is structured, and how Compose finds and merges files, solves this kind of mystery in two seconds.

![Map of this topic. A black header node reads Compose File Structure and points to six parts. Finding the file, names and flags. Top level elements, the root keys. Inside a service, keys and syntax forms. Override files, how files merge. Seeing the real file, Aadhya's staging fix. And interview questions, what they really ask.](../images/docker-compose-file-structure/1796028318320-554888193.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Compose File Actually Is

> 💡 **In one line**
> 
> A compose file is a YAML document, written to the Compose Specification, that describes an application as top level elements, mainly services plus the networks, volumes, configs and secrets they use, which Compose turns into real Docker objects.

The **Compose Specification** is the open standard that defines which keys are allowed and what they mean. Docker Compose implements it, and so do other tools such as Podman Compose. Because the file follows a specification, the same `compose.yaml` reads the same way on a laptop, a CI runner or a VM.

Being YAML matters too. Indentation is the structure. Two spaces in the wrong place can move a key from one service to another, or out of a service completely. Always indent with spaces, never tabs.

---

## 2. How Compose Finds Your File

When you type `docker compose up` without naming a file, Compose looks for these names in the current folder, in this order of preference:

- `compose.yaml`, the preferred name today
- `compose.yml`
- `docker-compose.yaml` and `docker-compose.yml`, kept for older projects

If no such file is in the current folder, Compose searches the parent folders, so commands work from a subfolder of the project. If two supported names sit side by side, Compose warns and picks `compose.yaml`. On an Ubuntu laptop the warning looks like this:

```plaintext
WARN[0000] Found multiple config files with supported names: /home/aadhya/policydesk/compose.yaml, /home/aadhya/policydesk/docker-compose.yml
WARN[0000] Using /home/aadhya/policydesk/compose.yaml
```

Then comes the rule that caused Aadhya's trouble. If a file called `compose.override.yaml` (or `docker-compose.override.yaml`) exists next to the main file, Compose **loads it automatically** and merges it on top. You never asked for it, and nothing on screen tells you it was used.

![How Compose decides which files to read, in priority order across two rows. Step 1, in yellow: if -f is given, use only those files. Step 2, in yellow: else, if COMPOSE_FILE is set, use that list. Step 3: else search for compose.yaml here, then in parent folders. Second row: step 4, add the override file, only in the step 3 case and only if it is present, leading to the black final node, the final list of files, ready to merge.](../images/docker-compose-file-structure/1796028319126-173526797.png)

*Naming files with -f or COMPOSE_FILE switches off the automatic override.*

```bash
docker compose -f compose.yaml -f compose.staging.yaml up -d
COMPOSE_FILE=compose.yaml:compose.staging.yaml docker compose up -d
```

*Two ways to name files explicitly. On Linux and macOS the COMPOSE_FILE list is separated by colons.*

---

## 3. The Top Level Elements

A compose file has only a handful of keys at the root. Everything else lives under them.

```yaml
name: policydesk

services:
  api:
    image: ghcr.io/policydesk/api:1.8.2

networks:
  backend:

volumes:
  pgdata:

configs:
  nginx_conf:
    file: ./nginx/nginx.conf

secrets:
  db_password:
    file: ./secrets/db_password.txt
```

*A skeleton showing every common top level element.*

| Element | What it declares | Required? |
|---|---|---|
| name | Project name used as the prefix for containers, networks and volumes | No, defaults to the folder name |
| services | Every container of the app and how to run it | Yes, in practice |
| networks | Extra networks beyond the automatic default one | No |
| volumes | Named volumes that services mount for lasting data | Only if a service uses a named volume |
| configs | Non secret files mounted into containers, such as nginx.conf | No |
| secrets | Sensitive values such as passwords, mounted as files | No |
| include | Other compose files pulled in as a whole, with their own paths | No |
| x- fields | Your own reusable blocks; Compose ignores them | No |

> **Note**
> 
> There is no `version` element any more. Current Compose ignores it and prints a warning that the attribute is obsolete. Delete it from old files.

---

## 4. Inside a Service

Each key under `services` is a name you choose, and its value is a map of settings for that container. These are the keys you will use most:

- **image or build:** where the container comes from: a ready image, or a folder with a Dockerfile.
- **command and entrypoint:** override the image's CMD and ENTRYPOINT.
- **ports:** publish container ports on the host, as `HOST:CONTAINER`.
- **environment and env_file:** variables for the process inside the container.
- **volumes:** named volumes or bind mounts into the container.
- **depends_on:** start order between services.
- **restart and healthcheck:** what to do when the process exits, and how to test that it works.

Many keys accept a **short syntax** and a **long syntax**. The short one is a compact string; the long one is a map with named fields. They produce the same result, but the long form can express options the string cannot, such as binding a port to one host address only.

```yaml
services:
  db:
    image: postgres:16
    ports:
      - "127.0.0.1:5432:5432"

  admin:
    image: adminer:5
    ports:
      - target: 8080
        published: "8081"
        host_ip: 127.0.0.1
        protocol: tcp
```

*Short syntax on db and long syntax on admin. Both bind only to 127.0.0.1, so the ports are not reachable from other machines.*

Always quote short port mappings. YAML 1.1 parsers read some unquoted values such as `22:22` as a base 60 number, a classic trap that quoting avoids.

---

## 5. Reusing Values With Extension Fields and Anchors

PolicyDesk's API and worker shared the same database and Redis settings. Copying them twice meant they drifted. Compose ignores any top level key that starts with `x-`, and YAML anchors let you reuse such a block.

```yaml
name: policydesk

x-app-env: &app-env
  DATABASE_URL: postgres://policy:devpass@db:5432/policy
  REDIS_URL: redis://cache:6379
  TZ: Asia/Kolkata

services:
  api:
    build: ./api
    ports:
      - "8080:8080"
    environment:
      <<: *app-env
      LOG_LEVEL: info
    depends_on:
      - db
      - cache
    restart: unless-stopped

  worker:
    build: ./api
    command: ["node", "worker.js"]
    environment:
      <<: *app-env
      LOG_LEVEL: info
    depends_on:
      - db
      - cache

  db:
    image: postgres:16
    environment:
      POSTGRES_USER: policy
      POSTGRES_PASSWORD: devpass
      POSTGRES_DB: policy
    volumes:
      - pgdata:/var/lib/postgresql/data

  cache:
    image: redis:7

volumes:
  pgdata:
```

*compose.yaml for PolicyDesk. &app-env names the block, *app-env reuses it and <<: merges it into each environment map.*

- **&app-env:** an anchor that gives the block a name.
- ***app-env:** an alias that points back to it.
- **<<::** the YAML merge key, which copies the anchored map in. Keys written after it, like `LOG_LEVEL`, are added or win over copied ones.

---

## 6. Several Files: Overrides and Merging

Real projects keep one base file and small extra files per environment. Compose merges them in order, and later files change earlier ones.

![How files are merged, in two rows. First row: compose.yaml, the base file, and compose.override.yaml or extra files given with -f both flow into a yellow merge step where later files win. Second row: the merge produces the yellow final model, which docker compose config shows, and from it the black node, containers created from the merged result.](../images/docker-compose-file-structure/1796028320295-381066413.png)

*Compose never runs your files one by one. It runs the single merged model.*

This was the override file in PolicyDesk's repo. A developer had written it for local debugging and committed it.

```yaml
services:
  api:
    environment:
      LOG_LEVEL: debug
    ports:
      - "9229:9229"
    volumes:
      - ./api:/app
  db:
    ports:
      - "5432:5432"
```

*compose.override.yaml: debug logs, a Node.js debugger port, live source code and Postgres published on every interface.*

| Kind of key | Examples | How a later file changes it |
|---|---|---|
| Single value | image, command, restart | Replaced by the later value |
| Lists of ports and similar | ports, expose, dns | Later entries are added to the list |
| Keyed maps | environment, labels | Merged by key; the later value wins for the same key |
| Mounts | volumes | Merged by container path; the later mount wins for the same path |
| Reset | ports: !reset [] | Clears what earlier files set |

---

## 7. Aadhya's Staging, Fixed With docker compose config

The tool that would have saved three hours is `docker compose config`. It loads exactly the files a real command would load, merges them, fills in defaults and prints the final model.

```bash
docker compose config | grep -E 'LOG_LEVEL|published'
```

*Run from the project folder on the server to show the merged settings that matter here.*

On the staging VM the output was this:

```plaintext
      LOG_LEVEL: debug
        published: "8080"
        published: "9229"
        published: "5432"
      LOG_LEVEL: info
```

Debug logging on the API, a debugger port and Postgres published on all interfaces. All three came from the override file. Aadhya then made these changes:

1. **Keep the override for laptops only:** developers still get debug mode automatically with plain `docker compose up`.
2. **Add a staging file:** `compose.staging.yaml` sets `LOG_LEVEL: warn` and nothing else.
3. **Name files explicitly on the server:** the staging `.env` file gets `COMPOSE_FILE=compose.yaml:compose.staging.yaml`, which switches off the automatic override.
4. **Check before every deploy:** the deploy script runs `docker compose config --quiet` first, which prints nothing and exits 0 when the merged file is valid.
5. **Prove the fix:** `docker compose config | grep published` now shows only port 8080.

The disk stayed at 22% for the next month, and the next security scan came back clean.

> 💡 **The real lesson**
> 
> compose.yaml is not the whole truth. The truth is the merged model, and docker compose config is the only honest way to see it. Run it whenever a container does something the file seems not to say.

---

## 8. Common Myths

**✅ Pros**

- Reality: Compose may also load compose.override.yaml without being asked.
- Reality: the version field is obsolete and ignored; the Compose Specification needs none.
- Reality: ports from a later file are added to the list, not swapped in.
- Reality: Compose ignores x- fields, so they are a safe place for reusable blocks.

**❌ Cons**

- Myth: the containers always match exactly what compose.yaml says.
- Myth: you must pick the right version number for features to work.
- Myth: an override file replaces the whole ports list of a service.
- Myth: Compose has no safe place for your own reusable blocks.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Committing a dev override and deploying from the repo | Debug settings and open ports reach servers | Name files with -f or COMPOSE_FILE on servers |
| Mixing tabs and spaces | YAML parse errors or keys under the wrong service | Use two spaces and an editor with YAML support |
| Unquoted port mappings | Odd values parsed as numbers | Always quote, such as "8080:8080" |
| Copying the same env block into every service | Values drift and one service breaks | Use an x- field with an anchor |
| Debugging by reading compose.yaml only | Hours lost on settings hidden in other files | Run docker compose config first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are the top level elements? | name, services, networks, volumes, configs, secrets, include, x- fields; no version |
| How does Compose pick its files? | -f, then COMPOSE_FILE, then compose.yaml search plus automatic override |
| How do multiple files merge? | Later wins for single values, lists like ports are added, maps merge by key |
| How do you see what will actually run? | docker compose config, and --quiet to only validate |
| How do you avoid repeating config? | x- extension fields with YAML anchors and the merge key |

#### A weak answer and a strong one

> A compose file has a version at the top and then services with their images and ports.

> A compose file follows the Compose Specification. The main element is services, with networks, volumes, configs and secrets beside it, and version is obsolete. Compose also loads compose.override.yaml automatically unless I pass -f or set COMPOSE_FILE, and later files win. When a container behaves differently from the file, I run docker compose config to see the merged model. That is how I once traced debug logging on staging to a committed override file.

The strong answer knows the current specification, explains merging and shows a debugging habit with a real story behind it.

---

## 11. Try This Today

About 15 minutes on any machine with Docker Desktop or Docker Engine. No containers even need to start.

- **Write a base file:** a `compose.yaml` with a `web` service using `nginx:1.27` and the port `"8080:80"`.
- **Add an override:** a `compose.override.yaml` that adds the port `"8443:443"` and an environment variable `MODE: dev`.
- **Look at the merge:** run `docker compose config` and confirm both ports and the variable are present.
- **Switch it off:** run `docker compose -f compose.yaml config` and see the override disappear.
- **Break it on purpose:** add a tab before a key, run `docker compose config --quiet` and read the error.

---

## 12. Key Takeaways

- A compose file is YAML written to the Compose Specification, with services at its heart.
- compose.yaml is the preferred name, and Compose searches parent folders when it is not in the current one.
- compose.override.yaml loads automatically unless you name files with -f or COMPOSE_FILE.
- Later files win for single values, ports lists grow and maps merge by key.
- docker compose config shows the real merged model; use it before guessing.
- Next up is **Services**, which goes deep into defining each container: images, builds, commands and how one service can become many containers.
