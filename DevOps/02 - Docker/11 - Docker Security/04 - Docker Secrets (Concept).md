# Docker Secrets (Concept)

*Docker › Docker Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-secrets-concept

Harsh led the backend team at a lending startup in Gurugram. The payout service sent about ₹14 crore a day to borrowers' bank accounts, and its Dockerfile had grown the easy way: `ENV` lines for the AWS keys, an `ARG` for the private npm token, and the database password passed with `-e` at run time. It worked, and nobody looked at it twice.

Then an intern, preparing a demo for a college hackathon, pushed a copy of the image to a public Docker Hub repository. Automated scanners found the AWS keys within about 40 minutes. By the time an AWS cost alert woke Harsh at 4 AM, someone had launched 22 large instances in another region, and the bill had already crossed ₹3 lakh. Rotating the keys took 20 minutes. Finding every other place the same password and token lived took four days.

![Map of this topic. A black header node labelled Docker Secrets (Concept) points to six parts. Where secrets leak, ENV, ARG and image history. Files, not variables, under /run/secrets. Compose secrets, with file sources. Swarm secrets, encrypted and rotated. Build secrets, with RUN --mount. Interview questions, what they really ask.](../images/docker-docker-secrets-concept/1796023479792-269998577.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Docker Secrets Are

> 💡 **In one line**
> 
> A Docker secret is a small piece of sensitive data, such as a password, token or key, that Docker delivers to a container at run time as a file under /run/secrets, so it never sits in the image, the Dockerfile or the container's environment variables.

The word covers three related features. **Swarm secrets** are the original: stored encrypted in the cluster and given only to the services that need them. **Compose secrets** use the same `/run/secrets` layout on a single host. **Build secrets** in BuildKit give a secret to one `RUN` step during `docker build` and leave nothing behind in the image.

All three share one idea: a secret is data you mount, not configuration you bake in. Kubernetes Secrets, AWS Secrets Manager and HashiCorp Vault follow the same principle at a larger scale.

> If a value would hurt you on a public Docker Hub page, it does not belong in a Dockerfile or an environment variable.

---

## 2. Where Secrets Leak Today

Harsh's post mortem started by checking what the leaked image actually revealed. The output below is from Docker Engine 27; the keys are the example values from AWS documentation.

```bash
docker history --no-trunc --format '{{.CreatedBy}}' payout-api:1.8 | grep -E 'AWS|NPM'
```

```plaintext
RUN |1 NPM_TOKEN=npm_q8Xr2EXAMPLEtoken4Lm /bin/sh -c npm ci --omit=dev # buildkit
ENV AWS_SECRET_ACCESS_KEY=wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY
ENV AWS_ACCESS_KEY_ID=AKIAIOSFODNN7EXAMPLE
```

*History lists the newest step first.*

Every `ENV` value and every build argument used by a `RUN` step is saved in the image metadata. Anyone who can pull the image can read them.

| How the secret was passed | Where it shows up | Who can see it |
|---|---|---|
| ENV in the Dockerfile | docker history, docker inspect, every container | Anyone who pulls the image |
| ARG used in a RUN step | docker history as RUN \|1 NAME=value | Anyone who pulls the image |
| COPY .env then RUN rm .env | The earlier layer still holds the file | Anyone who extracts the layers |
| docker run -e DB_PASSWORD=... | docker inspect, /proc/PID/environ, shell history | Anyone in the docker group on that host |
| Mounted file under /run/secrets | Only inside that container | Processes that can read the file |

Environment variables at run time are better than baked values, but they still leak in quiet ways: crash reporters dump them, child processes inherit them, and debug endpoints print them.

---

## 3. Files, Not Environment Variables

The safer contract is a file. The secret lives at a known path, the app reads it once at start, and nothing else sees it.

![Top to bottom chain. A white node, the secret source, a file or the Swarm store. A white node, the Docker engine, which sends it only to that service. A yellow node, /run/secrets/db_password, a file inside the container. A black node, the app reads the file, never in env or image.](../images/docker-docker-secrets-concept/1796023480683-951970040.png)

*The secret reaches exactly one place: a file inside the container that needs it.*

Many official images already support this through a `_FILE` suffix. The postgres image reads `POSTGRES_PASSWORD_FILE`, and mysql and mariadb have the same pattern. The variable holds a path, not the password. Your own apps can follow the same convention in a few lines.

```python
import os
from pathlib import Path


def read_secret(name):
    path = os.environ.get(f"{name}_FILE")
    if path:
        return Path(path).read_text().strip()
    return os.environ[name]


DB_PASSWORD = read_secret("DB_PASSWORD")
```

*Reads DB_PASSWORD_FILE when it is set and falls back to DB_PASSWORD for local development.*

The `.strip()` matters. A file saved by an editor usually ends with a newline, and a password with a hidden newline fails authentication in a way that wastes an afternoon.

---

## 4. Compose Secrets on a Single Host

Compose gives you the `/run/secrets` layout without a cluster. Each secret is declared once at the top level and then granted to the services that need it.

```yaml
services:
  payout-api:
    image: registry.example.in/payout-api:1.9.0
    environment:
      DB_HOST: db
      DB_PASSWORD_FILE: /run/secrets/db_password
    secrets:
      - db_password
  db:
    image: postgres:17
    environment:
      POSTGRES_PASSWORD_FILE: /run/secrets/db_password
    secrets:
      - db_password
secrets:
  db_password:
    file: ./secrets/db_password.txt
```

*compose.yaml, checked with yamllint. Add the secrets folder to .gitignore and .dockerignore.*

```bash
docker compose exec payout-api ls -l /run/secrets
```

```plaintext
total 4
-r--r----- 1 1000 10001 25 Nov 28 10:14 db_password
```

Know what this is and what it is not. Without Swarm, Compose simply bind mounts the file read only into the container. It is not encrypted, and the file keeps its owner and mode from the host, which is why the output shows host UID 1000 and group 10001. Harsh set the host file to mode 440 with the app's group, so the container user could read it and other users on the host could not.

> **Note**
> 
> `POSTGRES_PASSWORD_FILE` is used only when the database is first created on an empty data volume. Changing the file later does not change the password inside an existing database; you change it with `ALTER ROLE` first.

---

## 5. Swarm Secrets and Rotation

In Swarm mode, secrets become a real store. The value is encrypted in the managers' Raft log, sent over mutual TLS only to nodes that run a task needing it, and mounted in a tmpfs, so it never touches the node's disk. A secret can be up to 500 KB.

```bash
openssl rand -base64 24 | tr -d '\n' | docker secret create payout_db_password_v1 -
docker secret ls
docker service create --name payout-api \
  --secret source=payout_db_password_v1,target=db_password \
  -e DB_PASSWORD_FILE=/run/secrets/db_password \
  registry.example.in/payout-api:1.9.0
```

*Reading from stdin with - keeps the value out of shell history and out of any file.*

```plaintext
k3x9l2m8q4w7e1r5t6y0u2i8o
ID                          NAME                    DRIVER    CREATED         UPDATED
k3x9l2m8q4w7e1r5t6y0u2i8o   payout_db_password_v1             4 seconds ago   4 seconds ago
```

`docker secret inspect` shows metadata only, never the value. Secrets are also immutable, so rotation means creating a new one and swapping it in. Using `target=db_password` keeps the path inside the container the same, so the app needs no change.

```bash
#!/usr/bin/env bash
set -euo pipefail
openssl rand -base64 24 | tr -d '\n' | docker secret create payout_db_password_v2 -
docker service update \
  --secret-rm payout_db_password_v1 \
  --secret-add source=payout_db_password_v2,target=db_password \
  payout-api
```

*rotate.sh, checked with shellcheck. The service update rolls tasks one by one, and the old secret can be removed once no service uses it.*

---

## 6. Build Secrets with BuildKit

Some secrets are needed only while building, like the private npm token that broke Harsh's image. BuildKit can mount a secret into a single `RUN` step. It never becomes part of a layer, and it is not recorded in history.

```dockerfile
FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN --mount=type=secret,id=npmrc,target=/root/.npmrc npm ci --omit=dev
COPY . .

FROM node:22-alpine
WORKDIR /app
COPY --from=build /app ./
USER 1000:1000
CMD ["node", "server.js"]
```

*Checked with hadolint. The .npmrc file exists inside the build only while npm ci runs.*

```bash
docker build --secret id=npmrc,src="$HOME/.npmrc" -t payout-api:1.9.0 .
docker history --no-trunc --format '{{.CreatedBy}}' payout-api:1.9.0 | grep -c npm_
```

*BuildKit is the default builder in current Docker Engine and Docker Desktop. The second command counts history lines that contain a token.*

```plaintext
0
```

![Two rows comparing build approaches. First row: ARG NPM_TOKEN passed with --build-arg, then RUN npm ci with the token in the command, ending in a grey node, image history, token visible forever. Second row: --secret id=npmrc from a file on the build host, then the yellow step RUN --mount, which exists only for one step, ending in a black node, final image with no trace of the token.](../images/docker-docker-secrets-concept/1796023481374-662181868.png)

*Same build, two very different images.*

In GitHub Actions, `docker/build-push-action` passes the same kind of secret through its `secrets` input, so CI never needs a build argument for a token.

---

## 7. Harsh's Fix, Done Properly

After the keys were rotated, Harsh had the team replace every secret path in one week.

1. **Treat leaked values as burned:** rotate the AWS keys, npm token and database password, then delete the public repository.
2. **Drop the AWS keys entirely:** the service moved to an EC2 instance role, so no AWS key lives in any container.
3. **Move build tokens to BuildKit:** `RUN --mount=type=secret` for npm, with the token stored in GitHub Actions secrets.
4. **Move run time secrets to files:** Compose secrets on the single staging host, Swarm secrets in production, and `_FILE` variables in the app.
5. **Scan before every push:** a secret scanner such as gitleaks on the repository and a check of `docker history` output in CI.
6. **Write a rotation runbook:** the v1 to v2 swap script, tested once a quarter.

| Option | Encrypted at rest | Best for |
|---|---|---|
| Compose secrets (no Swarm) | No, plain bind mounted file | Single host, staging, local development |
| Swarm secrets | Yes, in the Raft log | Swarm clusters |
| BuildKit build secrets | Never stored | Tokens needed only during docker build |
| Kubernetes Secrets | Depends on the cluster's encryption at rest setup | Kubernetes clusters, often with an external store |
| AWS Secrets Manager, Vault | Yes, with access policies and audit logs | Production at scale, automatic rotation |

> 💡 **What changed**
> 
> Harsh stopped thinking of secrets as configuration that rides along with the image. Each secret now has one home, reaches only the container that needs it as a file, and can be rotated without a rebuild.

Two months later the team ran the old intern mistake as a drill and pushed the new image to a private test repository. A scanner found nothing in the layers or history, because there was nothing to find.

---

## 8. Common Myths

**✅ Pros**

- Reality: deleting a file in a later layer leaves it readable in the earlier layer.
- Reality: build arguments used in RUN steps are recorded in image history.
- Reality: Compose secrets without Swarm are plain files, protected only by host permissions.
- Reality: base64 in a Kubernetes Secret is encoding, not encryption.

**❌ Cons**

- Myth: RUN rm .env removes the secret from the image.
- Myth: ARG is safe for tokens because it is not kept at run time.
- Myth: Compose secrets are encrypted like Swarm secrets.
- Myth: a Kubernetes Secret is encrypted because it looks scrambled.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting keys in ENV | Anyone who pulls the image reads them | Mount them as files at run time |
| Passing tokens with --build-arg | Token lands in docker history | Use docker build --secret and RUN --mount |
| Committing secrets/db_password.txt | Password lives in Git forever | Add it to .gitignore and .dockerignore |
| Not trimming the file content | A trailing newline breaks the login | Strip whitespace when reading the file |
| Rotating only the secret object | The database still has the old password | Change it in the database, then swap the secret |

---

## 10. Interview Questions on This Topic

Expect at least one secrets question in any DevOps interview that touches containers or CI.

| Question | What a strong answer includes |
|---|---|
| Why not put a password in ENV? | Stored in image config and history, visible in docker inspect, inherited and logged |
| How do Docker secrets reach the app? | Mounted as files under /run/secrets, app reads the file, _FILE convention |
| Compose secrets vs Swarm secrets? | Compose bind mounts a host file, Swarm encrypts in Raft and uses tmpfs |
| How do you use a private token in docker build? | BuildKit --secret with RUN --mount=type=secret, nothing in layers |
| How do you rotate a Swarm secret? | Create v2, service update with secret-rm and secret-add, same target path |

#### A weak answer and a strong one

> We keep passwords in a .env file and pass them with environment variables, so they are not in the code.

> I keep secrets out of images entirely. Build time tokens go through BuildKit build secrets, so they never reach a layer. At run time secrets are mounted as files under /run/secrets, using Swarm secrets or Kubernetes Secrets backed by a manager like AWS Secrets Manager, and apps read them through a _FILE variable. In CI I check image history for leaks. After a leaked image once cost my team over ₹3 lakh, we moved AWS access to instance roles so no key lives in a container at all.

The strong answer covers build time and run time separately and shows the candidate has thought about leaks, not just storage.

---

## 11. Try This Today

About 20 minutes on Docker Desktop or any Linux machine with Docker.

- **See a leak:** build a tiny image with `ENV API_KEY=demo123` and find it with `docker history --no-trunc`.
- **Fix the build:** replace it with `RUN --mount=type=secret,id=key cat /run/secrets/key`, build with `--secret id=key,src=key.txt` and check history again.
- **Use Compose secrets:** run the postgres example above with a password file and confirm `docker inspect` shows only the _FILE path.
- **Try Swarm locally:** run `docker swarm init`, create a secret from stdin, attach it to a service and read `/run/secrets` inside the task. Finish with `docker swarm leave --force`.

---

## 12. Key Takeaways

- Secrets in ENV or build arguments end up in image history and are readable by anyone who pulls the image.
- Docker secrets arrive as files under /run/secrets, and apps read them through a _FILE variable.
- Compose secrets are plain bind mounted files; Swarm secrets are encrypted in Raft and mounted in tmpfs.
- BuildKit build secrets give a token to one RUN step and leave nothing in the image.
- Rotation means a new secret, a service update with the same target path and a change in the backing system.
- Next up is **Image Vulnerability Scanning**, which shows how tools like Trivy and Docker Scout find known security bugs in the packages inside your images.
