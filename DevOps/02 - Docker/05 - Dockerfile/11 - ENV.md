# ENV

*Docker › Dockerfile*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-env

Charvi ran the platform team at a logistics company in Gurugram that handled about 9,000 parcel orders an hour during the festive sale. The orders API was a Node.js service on Kubernetes, and its Dockerfile had grown over two years. Near the bottom sat a few lines nobody looked at anymore: `ENV DB_HOST=staging-db.internal` and `ENV DB_PASSWORD=Orders@2024`, added once so a developer could test locally.

During a Helm chart cleanup on a Tuesday afternoon, the `DB_HOST` entry was accidentally dropped from the production values file. Nothing failed. The pods started, passed their health checks and happily connected to `staging-db.internal`, because the image still carried that value. Both databases lived in the same VPC. For 18 minutes about 2,300 real orders went into the staging database before a warehouse supervisor called to ask why the dashboard was empty. The next week a security review found the database password sitting in plain text in the image history. Both problems came from one instruction: `ENV`.

![Map of this topic. At the top is a black header node, ENV. It points to six parts. What it sets, variables in the image. Where it is visible, build steps and containers. Substitution, PATH, defaults and gotchas. Runtime overrides, -e, env files and pods. ENV at work, Charvi's wrong database. And interview questions, what they really ask.](../images/docker-env/1796022785363-206196935.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What ENV Actually Does

> 💡 **In one line**
> 
> ENV sets an environment variable that every later instruction in the build can use and that is saved in the image, so every container started from that image gets it by default.

The syntax is `ENV NAME=value`. You can set several variables in one instruction, which keeps the Dockerfile tidy. Quote values that contain spaces.

```dockerfile
FROM node:22-slim
ENV NODE_ENV=production \
    PORT=8080
WORKDIR /usr/src/app
COPY package*.json ./
RUN npm ci --omit=dev
COPY . .
EXPOSE 8080
CMD ["node", "server.js"]
```

*Two variables in one ENV instruction. Both are visible to npm ci during the build and to node server.js at runtime.*

You will still see an older form, `ENV NODE_ENV production`, with a space instead of an equals sign. It works for one variable, but it is deprecated. Recent versions of Docker print a build check warning for it:

```plaintext
 1 warning found (use docker --debug to expand):
 - LegacyKeyValueFormat: "ENV key=value" should be used instead of legacy "ENV key value" format (line 2)
```

---

## 2. Where an ENV Value Is Visible

An ENV value is visible in two places: in every instruction after it during the build, and in every container started from the image. It lands in the image config under `Config.Env`, next to the variables the base image already set.

```bash
docker run --rm orders-api:1.4.0 printenv NODE_ENV PORT
docker inspect --format '{{json .Config.Env}}' orders-api:1.4.0
```

*printenv shows what the process sees. docker inspect shows what the image carries.*

On a laptop with the orders API image built from the Dockerfile above, the output looks like this; the Node.js and Yarn versions come from the base image and will differ on yours:

```plaintext
production
8080
["PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin","NODE_VERSION=22.11.0","YARN_VERSION=1.22.22","NODE_ENV=production","PORT=8080"]
```

Notice that you did not set `PATH` or `NODE_VERSION`. They came from `node:22-slim`. ENV values flow down from the base image, and a stage in a multi stage build only inherits them if it builds `FROM` the stage that set them.

![Flow from top to bottom. Base image ENV, such as PATH and NODE_VERSION. Then your Dockerfile ENV, which adds or replaces values. Then the image config, where Config.Env is saved, shown in yellow. Then a runtime override with -e, --env-file or pod env. At the bottom, in black, the process environment, which is what the app reads.](../images/docker-env/1796022786020-244271162.png)

*Each layer can add or replace a value. The last one to set it wins.*

---

## 3. Variable Substitution and Its Gotchas

Later instructions can read an ENV value with `$NAME` or `${NAME}`. Two modifiers are supported: `${NAME:-word}` uses *word* when the variable is unset or empty, and `${NAME:+word}` uses *word* only when it is set.

```dockerfile
FROM python:3.12-slim
ENV APP_HOME=/opt/orders \
    PYTHONUNBUFFERED=1
ENV PATH="${APP_HOME}/venv/bin:${PATH}"
WORKDIR ${APP_HOME}
RUN python -m venv venv
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
CMD ["python", "main.py"]
```

*PATH is extended so pip and python resolve to the virtual environment without typing full paths.*

Two gotchas catch people often.

- **Same line substitution:** inside one ENV instruction, `$NAME` uses the value from before that instruction. That is why `PATH` above is on its own line, after `APP_HOME` is already set.
- **Exec form CMD does not expand:** `CMD ["echo", "Listening on $PORT"]` prints the literal text `$PORT`, because no shell runs. Use `CMD ["sh", "-c", "echo Listening on $PORT"]` or read the variable inside your app.

---

## 4. Overriding ENV at Runtime

Image values are defaults. Whoever runs the container can replace them, and this is where Charvi's bug lived: the override was missing, so the default won silently.

```bash
docker run --rm -e NODE_ENV=staging orders-api:1.4.0 printenv NODE_ENV
cat prod.env
docker run --rm --env-file ./prod.env orders-api:1.4.0 printenv DB_HOST
```

*`-e` sets one variable. `--env-file` reads `NAME=value` lines from a file.*

```plaintext
staging
DB_HOST=orders-db.prod.internal
LOG_LEVEL=info
orders-db.prod.internal
```

Kubernetes does the same with the `env` list in a container spec. A value set there replaces the image's ENV value with the same name, and `valueFrom.secretKeyRef` pulls a value from a Secret instead of writing it in plain text.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders-api
spec:
  replicas: 4
  selector:
    matchLabels:
      app: orders-api
  template:
    metadata:
      labels:
        app: orders-api
    spec:
      containers:
        - name: orders-api
          image: registry.example.com/orders-api:1.5.0
          env:
            - name: DB_HOST
              value: orders-db.prod.internal
            - name: DB_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: orders-db
                  key: password
```

*Environment specific values live in the deployment, not in the image.*

---

## 5. Useful ENV Lines and Ones to Avoid

| ENV line | Why people use it | Watch out for |
|---|---|---|
| PATH="/opt/venv/bin:${PATH}" | Tools in a custom folder work without full paths | Always keep ${PATH} at the end or system tools disappear |
| PYTHONUNBUFFERED=1 | Python logs appear in docker logs right away | None, it is safe for most services |
| NODE_ENV=production | Frameworks like Express switch to production behaviour | npm install skips devDependencies when it is set |
| JAVA_TOOL_OPTIONS="-XX:MaxRAMPercentage=75" | The JVM sizes its heap from the container memory limit | The JVM prints a Picked up JAVA_TOOL_OPTIONS line at start |
| LANG=C.UTF-8 | Tools handle non ASCII text such as Hindi names correctly | Only use locales that exist in the image |
| DEBIAN_FRONTEND=noninteractive | Stops apt from asking questions during the build | As ENV it leaks into the running container; use ARG or set it inline on the RUN line |

ENV also affects the build cache. Changing an ENV value invalidates the cache for that instruction and every instruction after it. Put values that change often, such as a version label, near the bottom of the Dockerfile so the slow `npm ci` or `pip install` layers above stay cached.

---

## 6. ENV and Secrets Do Not Mix

Anything in ENV is part of the image. Anyone who can pull the image can read it, and it stays in the history even if a later instruction changes the value. This is what the security review ran against Charvi's old image:

```bash
docker history --no-trunc --format '{{.CreatedBy}}' orders-api:1.3.0 | grep '^ENV'
```

```plaintext
ENV DB_PASSWORD=Orders@2024
ENV DB_HOST=staging-db.internal
ENV PORT=8080
ENV NODE_ENV=production
ENV YARN_VERSION=1.22.22
ENV NODE_VERSION=22.11.0
```

Recent Docker versions warn you at build time when an ENV or ARG name looks like a secret:

```plaintext
 - SecretsUsedInArgOrEnv: Do not use ARG or ENV instructions for sensitive data (ENV "DB_PASSWORD") (line 6)
```

![Two columns compared. Left column: secret at runtime from a Kubernetes Secret or an env file, shown in yellow. Then never in the image, so history stays clean. Then, in black, rotate safely with no rebuild needed. Right column: ENV DB_PASSWORD written in the Dockerfile. Then stored in the image, in the config and history. Then, in grey, anyone who can pull the image can read the password.](../images/docker-env/1796022786804-505127852.png)

*A secret in ENV ships with every copy of the image. A runtime secret stays out of it.*

> **Note**
> 
> Deleting the ENV line in a new image does not clean up old images. Every tag already pushed still carries the value, so the only real fix is to rotate the secret.

---

## 7. Charvi's Fix, Done Properly

Charvi treated the incident as two separate problems: a dangerous default and a leaked secret.

1. **Rotate first:** change the database password, since every old image still contains it.
2. **Strip the image:** keep only safe, environment free values in ENV, such as `NODE_ENV` and `PORT`. Remove `DB_HOST` and `DB_PASSWORD` completely.
3. **Move config to the deployment:** `DB_HOST` in the Helm values for each environment, the password through `secretKeyRef`.
4. **Fail fast:** add a small start script that refuses to start when a required variable is missing.
5. **Check in CI:** fail the pipeline on any SecretsUsedInArgOrEnv warning.
6. **Verify:** run the history command again and confirm no secret appears.

```bash
#!/bin/sh
set -eu
: "${DB_HOST:?DB_HOST must be set}"
: "${DB_PASSWORD:?DB_PASSWORD must be set}"
exec node server.js
```

*start.sh. The `${NAME:?message}` form makes the shell exit with an error when the variable is empty or missing.*

```dockerfile
COPY --chmod=755 start.sh /usr/local/bin/start.sh
CMD ["/usr/local/bin/start.sh"]
```

*The last two lines of the new Dockerfile.*

When the same Helm mistake was replayed in a test cluster, the pod failed immediately with a clear log line instead of quietly using the wrong database:

```plaintext
/usr/local/bin/start.sh: 3: DB_HOST: DB_HOST must be set
```

> 💡 **What changed**
> 
> The image stopped pretending to know which database it should use. It now carries only values that are true everywhere, and anything that differs between staging and production must come from outside, or the pod refuses to start.

---

## 8. Common Myths

**✅ Pros**

- Reality: ENV values are stored in the image and can be read with docker inspect or docker history.
- Reality: runtime values from -e, --env-file or a pod spec replace the image default.
- Reality: exec form CMD does not expand $NAME; only a shell does.
- Reality: removing an ENV line does not remove it from images already pushed.

**❌ Cons**

- Myth: ENV values are hidden inside the image, so passwords are safe there.
- Myth: once ENV is set in the image, it cannot be changed without a rebuild.
- Myth: CMD ["echo", "$PORT"] prints the port number.
- Myth: deleting the secret from the Dockerfile fixes the leak.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Passwords or tokens in ENV | Anyone with pull access reads them | Use Kubernetes Secrets or runtime env files |
| Environment specific defaults like DB_HOST | A missing override silently uses the wrong system | Leave them unset and fail fast at start |
| ENV DEBIAN_FRONTEND=noninteractive | The setting leaks into every container | Use ARG or set it inline on the apt-get line |
| PATH=/opt/app/bin without ${PATH} | ls, sh and other system tools stop resolving | Prepend and keep ${PATH} at the end |
| Changing ENV near the top of the file | Every layer after it rebuilds | Put frequently changing values near the bottom |

---

## 10. Interview Questions on This Topic

ENV questions usually lead into ARG, secrets and configuration management, so expect follow ups.

| Question | What a strong answer includes |
|---|---|
| What does ENV do? | Sets a variable for later build steps and stores it in the image for every container |
| How do you override it? | docker run -e or --env-file, Compose environment, Kubernetes env and envFrom |
| ENV vs ARG? | ENV persists in the image and runtime; ARG exists only during the build |
| Why not put a password in ENV? | It is visible in docker inspect and docker history to anyone who can pull the image |
| Why does CMD ["echo", "$PORT"] not work? | Exec form runs without a shell, so no variable expansion happens |

#### A weak answer and a strong one

> ENV is used to set environment variables in Docker, like the database URL and password.

> ENV sets a variable that later build steps can use and that is saved in the image config, so every container gets it by default. I use it for values that are the same everywhere, such as NODE_ENV or a PATH entry. Anything that differs per environment comes from the deployment, and secrets come from a secret store, because ENV values show up in docker history. I once traced 18 minutes of orders written to staging back to an image default for DB_HOST.

The weak answer actually recommends the exact mistake that causes leaks. The strong one separates safe defaults from environment config and secrets, and backs it with a real incident.

---

## 11. Try This Today

This takes about 20 minutes with Docker Desktop, Docker Engine on Linux or a free Play with Docker session.

- **Build and inspect:** build the Node.js Dockerfile from section 1 with a one line `server.js`, then run the `printenv` and `docker inspect` commands from section 2.
- **Override:** run the same image with `-e NODE_ENV=staging` and with an `--env-file` of your own.
- **See the leak:** add `ENV API_TOKEN=test123`, build, read the SecretsUsedInArgOrEnv warning, then find the value with `docker history --no-trunc`.
- **Exec form test:** compare `CMD ["echo", "$PORT"]` with `CMD ["sh", "-c", "echo $PORT"]`.
- **Fail fast:** write the `start.sh` from section 7 and run the container without `DB_HOST` to see it stop.

---

## 12. Key Takeaways

- ENV sets a variable for later build steps and stores it in the image for every container.
- Runtime values from -e, --env-file, Compose or a pod spec override the image default.
- Keep only values that are true in every environment in ENV; leave per environment config to the deployment.
- Never put passwords or tokens in ENV; they are readable through docker inspect and docker history.
- Exec form CMD does not expand variables, and changing ENV early in a Dockerfile breaks the cache below it.
- Next up is **ARG**, which defines variables that exist only while the image is being built.
