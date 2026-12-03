# depends_on

*Docker › Docker Compose*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-depends-on

Esha was the only DevOps engineer at a clinic booking startup in Pune. About 140 clinics used the app to manage appointments, and the backend ran with Docker Compose on two virtual machines: Postgres, Redis, a Node.js API and a small migration job. A GitHub Actions workflow deployed every merge with `docker compose up -d`. It worked most of the time. Roughly one deploy in four, the API crashed in its first second with `ECONNREFUSED`, and clinics saw booking errors until someone restarted it by hand.

The compose file already said the API `depends_on` the database, so the team assumed the order was handled. Someone added `sleep 30` to the API entrypoint as a fix. Deploys became 30 seconds slower and still failed now and then, because on a busy morning Postgres sometimes took longer than 30 seconds. Then one Monday a deploy started the API before a migration had added a new column, and 900 appointment reminders failed in 25 minutes.

The truth was simple once Esha found it. `depends_on` was doing exactly what it promises, which was much less than the team believed. This topic covers what it really guarantees, and how to make it wait for the right thing.

![Map of this topic. A black header node reads depends_on and points to six parts. Startup order, the short syntax. Migrations first, completed successfully. Started versus ready, the classic race. What it does not do, limits and options. Three conditions, the long syntax. Interview questions, what they really ask.](../images/docker-depends-on/1796023188761-230068633.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What depends_on Actually Does

> 💡 **In one line**
> 
> `depends_on` tells Docker Compose that one service needs another, so Compose creates and starts the dependency first, stops it last, and, with a condition, can wait until the dependency is healthy or has finished its job.

Without `depends_on`, Compose starts services in parallel with no particular order. With it, Compose builds a dependency graph from your file and walks it. Three behaviours come from that graph.

- **Start order:** dependencies are started before the services that need them.
- **Stop order:** `docker compose stop` and `down` stop services in reverse order, so the API stops before the database it talks to.
- **Pulling in dependencies:** `docker compose up -d api` also starts `db` and `redis` if api depends on them. Add `--no-deps` to start only api.

What it does not do by default is wait for the application inside the dependency to be ready. That gap is the heart of this topic.

---

## 2. The Short Syntax and Startup Order

The short form is a plain list of service names.

```yaml
services:
  api:
    image: clinicbook/api:3.2.0
    depends_on:
      - db
      - redis
  db:
    image: postgres:16
  redis:
    image: redis:7.4
```

*api will be started after db and redis have been started.*

Run `docker compose up -d` and Compose creates the network, then the containers, starting db and redis before api. The output below is from Docker Compose v2 on an Ubuntu 24.04 VM; timings will differ.

```plaintext
[+] Running 4/4
 ✔ Network clinic_default    Created    0.1s
 ✔ Container clinic-redis-1  Started    0.6s
 ✔ Container clinic-db-1     Started    0.7s
 ✔ Container clinic-api-1    Started    0.9s
```

Notice the timings. api started 0.2 seconds after db. In the short form, "started" means the container's main process was launched. Compose then moves straight on.

> **Note**
> 
> If two services depend on each other, Compose refuses to run and prints an error like `dependency cycle detected: api -> db -> api`. A cycle usually means a design problem, not a syntax problem.

---

## 3. Started Is Not Ready

A Postgres container process launches in well under a second. The database engine inside it then needs time to recover its data files, and on a brand new volume it also runs first time setup. Only after that does the log print `database system is ready to accept connections`. An API that connects in its first second hits a closed port.

![Race condition in two rows. First row: db starts and its process is running. The api starts at once because the short syntax is satisfied. The api connects and gets ECONNREFUSED, highlighted in yellow. Second row: Postgres finishes setup a few seconds later, and becomes ready for connections, shown in black, but the api has already crashed.](../images/docker-depends-on/1796023189455-164495843.png)

*The short syntax only waits for the process to start, so a fast app can beat a slow database.*

```plaintext
clinic-api-1  | Error: connect ECONNREFUSED 172.18.0.3:5432
clinic-api-1  |     at TCPConnectWrap.afterConnect [as oncomplete] (node:net:1611:16)
clinic-api-1 exited with code 1
```

*What Esha saw in `docker compose logs api` on the bad deploys.*

This is a race, which is why it fails only sometimes. On a quiet VM Postgres wins and the API connects fine. On a busy VM during a deploy, the API wins and crashes. The `sleep 30` hack only moved the finish line, and it made every good deploy slower too.

---

## 4. The Long Syntax: Three Conditions

The long form turns the list into a map, and each dependency gets a `condition`. This is where depends_on becomes really useful.

| Condition | Compose waits until | Good for |
|---|---|---|
| service_started | The dependency's container has started (same as short form) | Services that retry on their own |
| service_healthy | The dependency's healthcheck reports healthy | Databases, brokers, anything with a slow startup |
| service_completed_successfully | The dependency has run and exited with code 0 | Migrations, seed jobs, config generators |

#### Waiting for a healthy database

`service_healthy` only works if the dependency has a `healthcheck`. For Postgres, the image ships with `pg_isready`, which answers the exact question the API cares about.

```yaml
services:
  db:
    image: postgres:16
    environment:
      POSTGRES_USER: clinic
      POSTGRES_DB: clinic
      POSTGRES_PASSWORD: ${DB_PASSWORD:?set DB_PASSWORD}
    volumes:
      - pgdata:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -h 127.0.0.1 -U clinic -d clinic"]
      interval: 5s
      timeout: 3s
      retries: 10
      start_period: 10s

  api:
    image: clinicbook/api:3.2.0
    depends_on:
      db:
        condition: service_healthy

volumes:
  pgdata:
```

*Compose runs pg_isready every 5 seconds and starts api only after db reports healthy.*

- **-h 127.0.0.1:** checks over TCP. During first time setup on a new volume the image runs a temporary server on a local socket only, so a TCP check avoids a false healthy result.
- **start_period:** failures in the first 10 seconds do not count against the retries.
- **retries: 10:** with a 5 second interval, Compose gives Postgres roughly a minute before marking it unhealthy.

If the database never becomes healthy, Compose does not start api at all and stops with an error such as `dependency failed to start: container clinic-db-1 is unhealthy`. Failing loudly beats starting a broken API. The Health Checks topic later in this module covers healthcheck options in depth.

---

## 5. Running Migrations First

Esha's Monday incident was a second race: the API started before the migration job had finished changing the schema. `service_completed_successfully` fixes that by treating the migration as a one shot job that must exit with code 0.

```yaml
services:
  migrate:
    image: clinicbook/api:3.2.0
    command: ["npm", "run", "migrate"]
    environment:
      DATABASE_URL: postgres://clinic:${DB_PASSWORD}@db:5432/clinic
    depends_on:
      db:
        condition: service_healthy

  api:
    image: clinicbook/api:3.2.0
    environment:
      DATABASE_URL: postgres://clinic:${DB_PASSWORD}@db:5432/clinic
    depends_on:
      db:
        condition: service_healthy
      migrate:
        condition: service_completed_successfully
```

*migrate waits for a healthy db; api waits for both a healthy db and a finished migration.*

![Startup chain in two rows. First row: db starts and its healthcheck runs. db becomes healthy when pg_isready passes, highlighted in yellow. migrate runs npm run migrate. Second row: migrate exits with code 0 and the schema is up to date, highlighted in yellow. Then api starts, shown in black, with the database ready and the schema ready.](../images/docker-depends-on/1796023190199-219769139.png)

*Each step waits for the one before it, so the API never sees a half migrated database.*

```plaintext
[+] Running 5/5
 ✔ Network clinic_default      Created    0.1s
 ✔ Container clinic-redis-1    Started    0.6s
 ✔ Container clinic-db-1       Healthy    6.3s
 ✔ Container clinic-migrate-1  Exited     9.8s
 ✔ Container clinic-api-1      Started   10.2s
```

*Now db shows Healthy, migrate shows Exited and api starts only after both.*

If a migration fails, Compose stops with `service "migrate" didn't complete successfully: exit 1` and the API is never started on a broken schema. In a CI deploy that turns a silent production bug into a failed job with a clear log.

---

## 6. What depends_on Does Not Do

Knowing the limits matters as much as knowing the syntax.

- **It only acts at startup:** if Postgres crashes an hour later, Compose does not stop or pause the API. Your app still needs reconnect and retry logic, and a restart policy covers containers that die.
- **It is a Compose feature:** Docker Swarm stacks ignore it, and Kubernetes has no depends_on at all. There you use readiness probes, init containers and apps that retry.
- **It does not check the app inside:** unless you add a healthcheck and use service_healthy, "started" is all you get.

Two extra keys in the long syntax are worth knowing. `restart: true` (Compose 2.17 and later) restarts the dependent service when Compose itself restarts or updates the dependency, for example after `docker compose restart db`. `required: false` (Compose 2.20 and later) turns a missing or failed dependency into a warning, useful for optional services like a local mail catcher.

```yaml
services:
  api:
    image: clinicbook/api:3.2.0
    depends_on:
      db:
        condition: service_healthy
        restart: true
      redis:
        condition: service_started
        required: false
```

> 💡 **The rule Esha wrote on the team wiki**
> 
> depends_on decides the order things start in. Healthchecks decide when something counts as ready. Retry logic in the app handles everything that happens after startup. You need all three.

---

## 7. Esha's Deploy, Done Properly

Here is how Esha fixed the flaky deploys over one afternoon.

1. **Prove the race:** `docker compose logs api` on a failed deploy showed ECONNREFUSED less than a second after db started.
2. **Add a real healthcheck:** pg_isready over TCP with a 10 second start period on the db service.
3. **Switch to the long syntax:** api and migrate now use `condition: service_healthy` on db.
4. **Gate on migrations:** api waits on migrate with `condition: service_completed_successfully`.
5. **Remove the hack:** the `sleep 30` line came out of the entrypoint.
6. **Keep the safety net:** the API's database client got retry with backoff, so a database restart later in the day no longer kills it.

Over the next two months the team shipped 61 deploys with zero startup crashes. Average deploy time dropped from about 45 seconds to about 12, because nobody was sleeping for 30 seconds on every release any more.

---

## 8. Common Myths

**✅ Pros**

- Reality: the short syntax waits only for the container to start, not for the app to be ready.
- Reality: depends_on acts at startup only; later crashes need retries and restart policies.
- Reality: service_healthy needs a healthcheck defined on the dependency.
- Reality: Kubernetes ignores the idea entirely and uses probes and init containers.

**❌ Cons**

- Myth: listing db under depends_on means the database is ready when the API starts.
- Myth: depends_on keeps the API stopped whenever the database goes down.
- Myth: service_healthy works on any service without extra setup.
- Myth: depends_on carries over unchanged when you move to Kubernetes.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Short syntax for a database | App crashes on slow startups | Healthcheck plus service_healthy |
| sleep 30 in the entrypoint | Slow deploys that still fail sometimes | Wait on a real health signal |
| service_healthy with no healthcheck | Compose errors because nothing reports health | Add a healthcheck to the dependency |
| Migrations started in parallel with the app | App queries columns that do not exist yet | service_completed_successfully on the migration job |
| No retry logic in the app | One database restart takes the API down | Reconnect with backoff in the client |
| Using --no-deps by habit | Dependencies are not running at all | Use it only when they are already up |

---

## 10. Interview Questions on This Topic

depends_on is a favourite interview question because the common answer is half wrong.

| Question | What a strong answer includes |
|---|---|
| What does depends_on guarantee? | Start and stop order; not readiness unless a condition is used |
| How do you wait for a database to be ready? | Healthcheck such as pg_isready plus condition: service_healthy |
| How do you run migrations before the app? | One shot service with service_completed_successfully |
| What if the database restarts later? | depends_on does nothing then; app retries and restart policies |
| What replaces depends_on in Kubernetes? | Readiness probes, init containers and retrying clients |

#### A weak answer and a strong one

> depends_on makes sure the database is up before the API starts.

> By default depends_on only controls order: the database container starts first, but Postgres may not accept connections yet. I add a healthcheck with pg_isready and use condition: service_healthy, and I run migrations as a separate service that the API waits on with service_completed_successfully. Since depends_on only acts at startup, the app still retries its database connection. That combination fixed a one in four deploy failure for us.

The strong answer names the started versus ready gap, gives both conditions and remembers that startup is not the whole story.

---

## 11. Try This Today

You need only Docker on your laptop, about 20 minutes, and no cloud account.

- **Reproduce the race:** write a compose file with `postgres:16` and a `postgres:16` client service whose command is `psql -h db -U postgres -c 'select 1'`, using the short syntax. Set `POSTGRES_PASSWORD` on db and the same value as `PGPASSWORD` on the client. Run `docker compose up` and watch the client fail on a fresh volume.
- **Fix it:** add a pg_isready healthcheck to db and change the client to `condition: service_healthy`. Run again and watch db show Healthy before the client runs.
- **Add a job:** create a busybox service with `command: sh -c 'echo migrating; sleep 3'` and make the client wait on it with service_completed_successfully.
- **Break the job:** change the job to `exit 1` and read the error Compose prints.

---

## 12. Key Takeaways

- depends_on controls start order, reverse stop order and which services up pulls in.
- The short syntax waits for a container to start, not for the app inside to be ready.
- service_healthy plus a real healthcheck waits for readiness; service_completed_successfully waits for one shot jobs.
- depends_on acts only at startup, so apps still need retry logic.
- Swarm ignores depends_on and Kubernetes uses probes and init containers instead.
- Next up is **Restart Policies**, which covers how Docker brings containers back after crashes and reboots, and when it should not.
