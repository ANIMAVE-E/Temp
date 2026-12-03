# Passing Secrets (Concept)

*Docker › Environment Variables*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-passing-secrets-concept

Saanvi was a backend engineer at an edtech company in Hyderabad that collected school fees online for about 600 schools. The fees API ran in Docker on two servers, and every secret it needed went in the easy way: `docker run -e DB_PASSWORD=... -e PG_KEY_SECRET=...`, written into a deploy script that also lived in the team's wiki.

In March, during the busiest fee week of the year, the API started timing out. A contractor helping with the debugging ran `docker inspect fees-api` and pasted the full output into a shared Slack channel with 240 members, and then into a ticket with an outside monitoring vendor. Buried in the `Env` section were the database password and the payment gateway secret key. Nobody noticed for two days. When the security team did, Saanvi had to rotate six secrets across 14 containers. Payments were paused for 25 minutes during the switch, and about 1,800 parents saw a failed checkout. The secrets had been *passed* correctly. They had just been passed in a way that left copies everywhere.

![Map of this topic. A black header node reads Passing Secrets (Concept) and points to six parts in a dashed box. Where secrets leak: inspect, environ and history. Build time traps with ENV and ARG. Ranking the methods from worst to best. Files, not values, using mounts and the _FILE convention. Compose and cloud, with secrets and secret managers. And interview questions, what they really ask.](../images/docker-passing-secrets-concept/1796028441380-515417221.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Passing a Secret Means

> 💡 **In one line**
> 
> Passing a secret means getting a password, key or token from where it is stored into a running container, and doing it so the value never lands in the image, the command line, `docker inspect` or logs, ideally by handing the container a read only file instead of the value itself.

You have learned how environment variables configure a container. Most of that config is harmless: a port, a log level, a feature flag. A secret is different because every copy of it is a liability. If a value appears in five places, you must protect five places and clean five places when it leaks.

So the question is never just *can the app read it?* Every method can do that. The question is *where else does the value end up?* This topic ranks the common methods by that question, so you can pick the right one before you need the Docker Secrets feature or Kubernetes.

> A secret is only as safe as the most careless place a copy of it lives.

---

## 2. Where Secrets Leak

#### At run time

Docker stores every `-e` value in the container's configuration on the host. Anyone who can run Docker commands on that host can read it, and so can anyone who can exec into the container.

```bash
docker run -d --name fees-api -e DB_PASSWORD='Fe3s#Prod2026' fees-api:5.1
docker inspect -f '{{json .Config.Env}}' fees-api
docker exec fees-api sh -c 'tr "\0" "\n" < /proc/1/environ | grep DB_'
```

*Start with a secret in `-e`, then read it back two different ways.*

On an Ubuntu 24.04 host with Docker Engine 27 the output looks like this, trimmed:

```plaintext
["DB_PASSWORD=Fe3s#Prod2026","PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin","LANG=C.UTF-8"]
DB_PASSWORD=Fe3s#Prod2026
```

And that is before you count the copies outside Docker: the shell history on the server, the deploy script in Git, the CI job log that echoed the command, and the crash reporting tool that attaches environment variables to every error by default.

![Diagram of where an environment variable secret travels, from top to bottom. A white node, docker run -e DB_PASSWORD=value, points to a yellow node, the container config stored by the daemon. From there three grey nodes show where it leaks: docker inspect, readable by anyone with Docker access. /proc/1/environ, readable by anyone who can exec into the container. And child processes, crash reports and debug logs.](../images/docker-passing-secrets-concept/1796028442413-956999463.png)

*One -e flag, at least three places to read the value back.*

#### At build time

Build time is worse, because the image gets pushed and copied. An `ENV` line bakes the value into the image config. An `ARG` feels temporary, but when a `RUN` step uses it, BuildKit records it in the layer history.

```bash
docker build --build-arg NPM_TOKEN=npm_8fK2xQr7Lm -t fees-api:5.1 .
docker history --no-trunc --format '{{.CreatedBy}}' fees-api:5.1 | grep NPM_TOKEN
```

```plaintext
RUN |1 NPM_TOKEN=npm_8fK2xQr7Lm /bin/sh -c npm ci # buildkit
```

Anyone who pulls the image can run that command. Deleting the variable in a later layer does not help, because older layers stay in the image.

---

## 3. Ranking the Methods

Here are the ways teams pass secrets, from worst to best, judged by where copies end up.

| Method | Where the value can be seen | Verdict |
|---|---|---|
| ENV in the Dockerfile | Image config, every registry, every pull | Never for secrets |
| ARG or --build-arg used in RUN | Image history, CI logs | Never for secrets |
| -e NAME=value on the command line | Shell history, scripts, inspect, environ | Avoid |
| -e NAME with the value from the shell | inspect and environ, not history | Local development only |
| --env-file secrets.env | inspect and environ, plus the file on disk | Acceptable for small setups |
| Read only file mount | Only the file, readable by the app | Good |
| Compose or Swarm secrets | A file under /run/secrets | Good, and the standard |
| Secret manager at startup | Fetched at run time, audited, rotated | Best for production |

Notice that `--env-file` only moves the values out of your command line. Once the container starts, they sit in its config exactly like `-e` values, and `docker inspect` shows them all.

---

## 4. Files, Not Values

The big shift is simple: give the container a *path* to the secret, not the secret. The value lives in one file on the host, readable only by its owner, and is mounted read only into the container.

```bash
sudo install -d -m 700 /etc/fees-api/secrets
printf '%s' "$NEW_DB_PASSWORD" | sudo tee /etc/fees-api/secrets/db_password > /dev/null
sudo chmod 600 /etc/fees-api/secrets/db_password
docker run -d --name fees-api \
  -v /etc/fees-api/secrets/db_password:/run/secrets/db_password:ro \
  -e DB_PASSWORD_FILE=/run/secrets/db_password \
  fees-api:5.2
```

*The environment now holds only a path. The value is in one file with mode 600.*

The `_FILE` suffix is a widely used convention. Many official images support it: the `postgres` image reads `POSTGRES_PASSWORD_FILE`, and the `mysql` and `mariadb` images have the same pattern. Your own app can follow it in a few lines.

```python
import os
from pathlib import Path


def secret(name):
    file_path = os.environ.get(f"{name}_FILE")
    if file_path:
        return Path(file_path).read_text().strip()
    value = os.environ.get(name)
    if value is None:
        raise RuntimeError(f"{name} or {name}_FILE must be set")
    return value


DB_PASSWORD = secret("DB_PASSWORD")
```

*Prefers the file, falls back to a plain variable for local development, and fails loudly if neither is set.*

Now `docker inspect` shows `DB_PASSWORD_FILE=/run/secrets/db_password`, which is useless to anyone reading a pasted output.

![Flow of a file based secret in two rows. Top row from left to right: a secret file on the host, owner only with mode 600. Then a read only mount at /run/secrets/db_password, highlighted in yellow. Then the app reads the file once at startup. Bottom row: docker inspect shows only the path, then a black node, rotate safely by replacing the file and restarting.](../images/docker-passing-secrets-concept/1796028443112-893165061.png)

*The value lives in one place. Everything else only knows where to look.*

---

## 5. Compose Secrets on a Single Host

Compose turns the same idea into a few lines of YAML. It mounts each secret at `/run/secrets/NAME` for the services that ask for it, and for no other service.

```yaml
services:
  api:
    image: ghcr.io/example/fees-api:5.2
    environment:
      DB_PASSWORD_FILE: /run/secrets/db_password
    secrets:
      - db_password
      - pg_key_secret
  db:
    image: postgres:16
    environment:
      POSTGRES_PASSWORD_FILE: /run/secrets/db_password
    secrets:
      - db_password

secrets:
  db_password:
    file: ./secrets/db_password.txt
  pg_key_secret:
    file: ./secrets/pg_key_secret.txt
```

*Both services get the database password. Only the API gets the payment gateway key.*

- **Top level secrets:** names each secret and where it comes from, here a file next to the Compose file.
- **Service level secrets:** chooses which services see which secrets.
- **Keep the folder out of Git:** add `secrets/` to `.gitignore` and create the files on the server, not in the repo.

> **Note**
> 
> Without Swarm, Compose file secrets are bind mounts of plain files. They are not encrypted at rest. The gain is that the value stays out of the image, the config, inspect output and process environment. Swarm adds encryption, which the Docker Secrets topic covers.

---

## 6. Build Secrets and Cloud Managers

For build time, BuildKit lets one `RUN` step see a secret file that never becomes part of any layer.

```dockerfile
FROM node:22-alpine
WORKDIR /app
COPY package.json package-lock.json ./
RUN --mount=type=secret,id=npmrc,target=/root/.npmrc npm ci --omit=dev
COPY . .
USER 1000
CMD ["node", "server.js"]
```

*Build with `docker build --secret id=npmrc,src=$HOME/.npmrc -t fees-api:5.2 .` and the token never reaches the image history.*

In production on a cloud, the source of truth usually moves to a managed service, and the platform passes the value in at start.

| Platform | Where the secret lives | How it reaches the container |
|---|---|---|
| Amazon ECS | AWS Secrets Manager or SSM Parameter Store | Task definition secrets with valueFrom, injected at start |
| Kubernetes | A Secret object, often synced from a vault | Mounted as a volume file or set as an env var |
| Azure Container Apps | Container app secrets or Azure Key Vault | Referenced by name in env settings |
| Plain Docker host | A vault such as HashiCorp Vault | An agent writes a file the container mounts |

The same rule carries over. When a platform offers both a file and an env var, the file leaks to fewer places.

---

## 7. Saanvi's Fix, Done Properly

1. **Rotate first:** new database password and new payment gateway key, old ones revoked, done in a 25 minute window.
2. **Find every copy:** searched Git history, the wiki, CI logs and shell history, and removed the old values.
3. **Remove ENV and ARG secrets** from the Dockerfile and switched the npm token to `RUN --mount=type=secret`.
4. **Move to Compose secrets:** files under `/etc/fees-api/secrets` with mode 600, mounted at `/run/secrets`.
5. **Add the _FILE helper** to the app, so the environment holds paths only.
6. **Turn off env capture** in the error tracker so crash reports no longer attach every variable.
7. **Add a CI check** that fails any Dockerfile with ENV or ARG names containing PASSWORD, SECRET, TOKEN or KEY.

A month later another debugging session happened, and someone pasted `docker inspect` into Slack again. This time the Env section showed `DB_PASSWORD_FILE=/run/secrets/db_password` and nothing else of value. Nobody had to rotate anything, and the next fee week ran with zero payment pauses.

> 💡 **What changed**
> 
> The app still reads the same password. What changed is that the value now exists in one file on each server, and every other place only holds a path to it.

---

## 8. Common Myths

**✅ Pros**

- Reality: --env-file values end up in the container config, visible to docker inspect.
- Reality: ARG values used in RUN are saved in image history.
- Reality: a private registry still shares the image with everyone who can pull it.
- Reality: Compose file secrets are plain files, so protect them with permissions.

**❌ Cons**

- Myth: an env file keeps secrets out of docker inspect.
- Myth: build args disappear after the build finishes.
- Myth: a secret in the image is fine because the registry is private.
- Myth: Compose secrets are encrypted on disk.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| ENV API_KEY=... in the Dockerfile | Every pull of the image has the key | Pass it at run time as a mounted file |
| Running docker compose config in CI | It prints interpolated values into logs | Never print resolved config in shared logs |
| Logging all env vars at startup | Secrets land in log storage for months | Log variable names, never values |
| Committing the secrets folder | Values live forever in Git history | Ignore it and create files on the server |
| Same secret in dev and prod | A laptop leak exposes production | Separate secrets per environment |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why not pass secrets with -e? | inspect, /proc/1/environ, child processes, history and logs all hold copies |
| Is an env file safer? | Only off the command line; values still sit in the container config |
| Why are ARG secrets dangerous? | RUN steps record them in image history for anyone who pulls |
| What is the _FILE convention? | Env holds a path, the app reads the file; postgres supports it |
| How do you pass a secret at build time? | BuildKit --secret with RUN --mount=type=secret |
| What do you do after a leak? | Rotate first, then find and remove every copy, then fix the method |

#### A weak answer and a strong one

> I put secrets in a .env file and pass them with --env-file so they are not hard coded.

> Env vars are readable through docker inspect and /proc/1/environ and often end up in logs, so I pass a path instead: a read only file at /run/secrets with a _FILE variable, using Compose secrets on one host or the platform's secret manager in the cloud. Build time tokens go through BuildKit --secret so they never reach image history. After a leak I rotate first, then clean up copies.

The strong answer names the exact leak paths, gives a method for both run time and build time, and knows the order of steps when something goes wrong.

---

## 11. Try This Today

About 20 minutes on Docker Desktop, any Linux VM or the free Play with Docker site. Use fake values only.

- **See the leak:** run `docker run -d --name demo -e DEMO_SECRET=hello123 alpine:3.20 sleep 600` and find the value with `docker inspect`.
- **Read it from inside:** run `docker exec demo cat /proc/1/environ` and spot it again.
- **Switch to a file:** write `hello123` to a file, mount it read only at `/run/secrets/demo`, and check that inspect now shows only the path.
- **Try Compose:** copy the Compose example with a postgres service and `POSTGRES_PASSWORD_FILE`, run `docker compose up -d`, and connect with the password from the file.

---

## 12. Key Takeaways

- Every way of passing a secret works; the difference is how many copies it leaves behind.
- `-e` and `--env-file` values are readable with docker inspect and /proc/1/environ.
- ENV and ARG secrets end up in the image and its history, so never use them for secrets.
- Pass a path, not a value: a read only file at /run/secrets plus a `_FILE` variable.
- Use Compose secrets on one host, BuildKit `--secret` for builds and a secret manager in the cloud.
- Next up is **Why Docker Compose?**, which shows how one YAML file replaces a pile of long docker run commands, including the secrets setup you just learned.
