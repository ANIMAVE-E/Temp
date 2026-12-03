# Runtime Variables

*Docker › Environment Variables*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-runtime-variables

Veer was a backend engineer at a food delivery startup in Chennai with about 40,000 orders a day. The orders API had three Dockerfiles: one for dev, one for staging and one for production. Each had the payment gateway URL, database host and log level written straight into an `ENV` line. Every release meant three builds, three image tags and three chances to mix something up.

One Saturday at 7:40 PM, right in the dinner rush, someone pushed the staging image to production by mistake. It pointed at the payment gateway's sandbox. For 25 minutes customers saw "payment successful", but no real money moved, and 1,140 orders had to be cancelled and re-placed by the support team. The fix that Veer pushed for the next week was simple: build one image, and give it its settings when it starts. That is what runtime variables are for.

![Map of this topic. At the top is Runtime Variables. Below it are six parts: the -e flag, KEY=value at docker run. Who wins, runtime beats image ENV. Reading them back with env, docker inspect and docker exec. Veer's wrong gateway, 1,140 failed orders. Compose environment, the same idea in YAML. And interview questions, what they really ask.](../images/docker-runtime-variables/1796023153012-132601765.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Runtime Variables Are

> 💡 **In one line**
> 
> Runtime variables are environment variables you hand to a container when it starts, with `-e` or Compose `environment`, so one unchanged image can run with different settings in every environment.

Every Linux process has an environment: a list of `KEY=value` strings it inherits when it starts. Your app reads them with `os.environ` in Python, `process.env` in Node.js or `System.getenv` in Java. Docker builds that list for the main process of the container, PID 1, from the image defaults plus whatever you pass at run time.

This idea comes from the twelve factor app guidelines: keep config in the environment, not in code or in the image. The image holds the program. The environment holds the answers to "which database, which gateway, how much logging".

> Build once, configure at start. If you rebuild an image just to change a URL, the URL is in the wrong place.

---

## 2. Passing Variables with -e

The `-e` flag, long form `--env`, sets one variable. Repeat it for more. The outputs below come from Docker Engine 27 on Ubuntu 24.04; the hostname will differ on your machine.

```bash
docker run --rm -e LOG_LEVEL=debug -e REGION=ap-south-1 alpine:3.20 env
```

*`env` prints the full environment of the process inside the container.*

```plaintext
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
HOSTNAME=6c1f0a92d4b7
LOG_LEVEL=debug
REGION=ap-south-1
HOME=/root
```

`PATH` comes from the image, `HOSTNAME` and `HOME` are set by Docker, and the two in the middle are yours.

#### Pass a value from your own shell

If you write only the name, Docker copies the value from the shell where you ran the command. This keeps values out of your shell history.

```bash
export PAYMENT_API_URL=https://api.sandbox.example-pay.in
docker run --rm -e PAYMENT_API_URL alpine:3.20 printenv PAYMENT_API_URL
```

```plaintext
https://api.sandbox.example-pay.in
```

If that name is not set in your shell, the variable is simply not set inside the container. No error, just missing. That is why apps should check their required variables at startup, which you will see in section 6.

#### Quoting matters

Your shell processes the command before Docker sees it. A value with spaces needs quotes, and a value with `$` needs single quotes, or the shell will try to expand it first.

```bash
docker run --rm -e 'GREETING=Namaste from Chennai' -e 'PRICE_TAG=$9 plan' alpine:3.20 sh -c 'echo "$GREETING | $PRICE_TAG"'
```

```plaintext
Namaste from Chennai | $9 plan
```

---

## 3. Who Wins When Values Clash

A variable can be set in several places. Docker and Compose merge them in a fixed order, and the later source wins.

![Precedence of environment variables from lowest to highest in two rows. Top row: image ENV defaults such as LOG_LEVEL=info, then Compose env_file, which beats the image, then Compose environment, which beats env_file. Bottom row: run -e, meaning docker run -e or docker compose run -e, highlighted in yellow as the highest priority, then in black the environment of PID 1, which is what the app sees.](../images/docker-runtime-variables/1796023153771-149591267.png)

*Each layer overrides the one above it. The app only ever sees the merged result.*

Here is the Dockerfile for Veer's single image. The `ENV` lines are safe defaults, not environment specific values.

```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
ENV PORT=8000 \
    LOG_LEVEL=info \
    PYTHONUNBUFFERED=1
USER 10001
EXPOSE 8000
CMD ["python", "app.py"]
```

*No URLs, no hostnames, no passwords. Only defaults that are safe everywhere.*

```bash
docker run --rm orders-api:2.3 printenv LOG_LEVEL
docker run --rm -e LOG_LEVEL=debug orders-api:2.3 printenv LOG_LEVEL
```

```plaintext
info
debug
```

---

## 4. Reading the Variables Back

When a container behaves oddly, the first question is "what settings did it actually get?". Three commands answer it.

| Command | What it shows | Good for |
|---|---|---|
| `docker exec orders env` | Environment of a new process in the running container | Quick look from inside |
| `docker inspect --format '{{json .Config.Env}}' orders` | The list Docker stored for the container | Checking without entering it |
| `docker exec orders cat /proc/1/environ` | The real environment of PID 1, separated by null bytes | Proving what the app started with |
| `docker compose config` | The final merged Compose file with values filled in | Catching Compose mistakes before deploy |

```bash
docker inspect --format '{{range .Config.Env}}{{println .}}{{end}}' orders | grep -E '^(PAYMENT|DATABASE|LOG|PORT)'
```

*Prints one variable per line and keeps only the ones the app cares about.*

```plaintext
PAYMENT_API_URL=https://api.example-pay.in
DATABASE_URL=postgres://orders@db.internal:5432/orders
PORT=8000
LOG_LEVEL=info
```

Docker lists the values you passed at run time first, then the image defaults you did not override. That ordering is a quick hint about where each value came from.

> **Note**
> 
> Anyone who can run `docker inspect` on the host can read every variable in plain text. That is fine for URLs and log levels. For passwords and API keys it is a real risk, and the topic on passing secrets covers better options.

---

## 5. Changing a Variable Means a New Container

The environment is fixed the moment the container is created. `docker restart` starts the same container again with the same variables, and `docker update` cannot change them. To change a value you remove and recreate the container.

```bash
docker rm -f orders
docker run -d --name orders -p 8000:8000 \
  -e PAYMENT_API_URL=https://api.example-pay.in \
  -e DATABASE_URL=postgres://orders@db.internal:5432/orders \
  -e LOG_LEVEL=warning \
  orders-api:2.3
```

Compose does this for you. Edit the value in `compose.yaml`, run `docker compose up -d`, and Compose notices the config changed and recreates only that service.

```yaml
services:
  orders:
    image: registry.example.com/orders-api:2.3
    ports:
      - "8000:8000"
    environment:
      PAYMENT_API_URL: https://api.example-pay.in
      DATABASE_URL: postgres://orders@db.internal:5432/orders
      LOG_LEVEL: warning
    restart: unless-stopped
```

*The map form of `environment`. A list of `KEY=value` strings works too.*

---

## 6. Fail Fast When a Variable Is Missing

A missing variable is worse than a wrong one, because the app may start and quietly fall back to something unexpected. Veer added a startup check to the orders API, so a container with incomplete settings stops immediately with a clear message.

```python
import os
import sys

REQUIRED = ["PAYMENT_API_URL", "DATABASE_URL"]

missing = [name for name in REQUIRED if not os.environ.get(name)]
if missing:
    sys.exit("missing required environment variables: " + ", ".join(missing))

PAYMENT_API_URL = os.environ["PAYMENT_API_URL"]
DATABASE_URL = os.environ["DATABASE_URL"]
LOG_LEVEL = os.environ.get("LOG_LEVEL", "info")
PORT = int(os.environ.get("PORT", "8000"))

print(f"orders-api starting on port {PORT}, log level {LOG_LEVEL}")
```

*`config.py`, imported first by `app.py`. Every value arrives as a string, so convert numbers yourself.*

```bash
docker run --rm -e DATABASE_URL=postgres://orders@db.internal:5432/orders orders-api:2.3
echo "exit code: $?"
```

```plaintext
missing required environment variables: PAYMENT_API_URL
exit code: 1
```

> 💡 **Why this matters**
> 
> With the check in place, a half configured deploy fails in two seconds on the first container, and the orchestrator keeps the old version running. Without it, the app might start with an empty gateway URL and fail on the first customer payment instead.

---

## 7. Veer's Release, Done Properly

![One image, three environments. At the top in black, build once: orders-api:2.3. It feeds three targets: the dev laptop with the sandbox gateway URL, the staging VM also with the sandbox URL, and the production VM with the live URL, highlighted in yellow. All three lead to the same outcome in black: same bytes everywhere, only the settings differ.](../images/docker-runtime-variables/1796023154675-802281354.png)

*The image is identical in every environment. Only the variables passed at start change.*

1. **Strip environment values out of the Dockerfile:** keep only safe defaults like PORT and LOG_LEVEL.
2. **Build one image per commit:** tag it `orders-api:2.3` and push it once.
3. **Keep settings per environment:** each server's Compose file or deploy config holds its own values.
4. **Add the startup check:** required variables missing means exit code 1, not a quiet start.
5. **Verify after deploy:** `docker exec orders printenv PAYMENT_API_URL` must show the live gateway in production.
6. **Promote, do not rebuild:** the exact image tested on staging is the one that goes to production.

Two months later a new engineer again tried to deploy with the sandbox URL in production by copying the staging Compose file. The post deploy check caught it in under a minute, before a single order went through. No cancelled orders, no Saturday night calls.

---

## 8. Common Myths

**✅ Pros**

- Reality: -e values override ENV defaults, so one image serves every environment.
- Reality: restart reuses the old environment; you must recreate the container.
- Reality: every variable is a plain string; the app converts numbers and booleans.
- Reality: docker inspect shows variables in plain text to anyone with Docker access.

**❌ Cons**

- Myth: you need a separate image for dev, staging and production.
- Myth: docker restart picks up the new value you just exported.
- Myth: MAX_WORKERS=4 arrives in the app as a number.
- Myth: environment variables are a safe place for any secret.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Baking environment URLs into ENV | Wrong image in the wrong place hits real systems | Set URLs at run time, keep only safe defaults in ENV |
| Using -e NAME with an unset shell variable | The variable is silently missing in the container | Check required variables at app startup |
| Expecting restart to apply new values | The container keeps its old environment | Recreate it with docker run or compose up -d |
| Forgetting quotes around $ or spaces | The shell changes the value before Docker sees it | Wrap the whole KEY=value in single quotes |
| Putting passwords in -e on shared hosts | They appear in docker inspect and shell history | Use secrets, covered in the coming topics |

---

## 10. Interview Questions on This Topic

Questions here test whether you know how one image moves through environments safely.

| Question | What a strong answer includes |
|---|---|
| How do you pass config to a container? | -e at docker run, Compose environment, ENV only for defaults |
| ENV vs -e, which wins? | -e at run time overrides the image ENV value |
| How do you see a running container's variables? | docker exec env, docker inspect .Config.Env, /proc/1/environ |
| How do you change a variable on a live container? | You cannot; recreate it, Compose does it on up -d |
| Why not one image per environment? | Untested bytes reach production; build once and promote |

#### A weak answer and a strong one

> We put the settings in the Dockerfile with ENV and build the image for each environment.

> We build one image per commit and pass settings at start with -e or Compose environment, which override the ENV defaults in the image. The app checks required variables on boot and exits if any are missing. After a deploy we confirm with docker exec printenv. Changing a value means recreating the container, and real secrets go through a secrets mechanism, not plain variables.

The strong answer covers precedence, verification, the recreate rule and the security limit, all in under a minute.

---

## 11. Try This Today

Any machine with Docker works. This takes about 15 minutes and costs nothing.

- **See the basics:** run `docker run --rm -e CITY=Chennai alpine:3.20 env` and spot which lines came from you.
- **Test precedence:** build a tiny image with `ENV MODE=default`, then run it with and without `-e MODE=custom` and `printenv MODE`.
- **Pass from the shell:** run `export TOKEN=abc`, then `docker run --rm -e TOKEN alpine:3.20 printenv TOKEN`. Unset it and try again.
- **Prove restart does not help:** start a container with `-e LEVEL=1`, restart it, then check `docker inspect`. Recreate it with `LEVEL=2` and check again.
- **Clean up:** remove your test containers and images with `docker rm -f` and `docker rmi`.

---

## 12. Key Takeaways

- Runtime variables let one image run with different settings in every environment.
- -e KEY=value sets a value; -e KEY copies it from your shell, or leaves it unset if missing.
- Run time values override image ENV defaults; Compose environment overrides env_file.
- The environment is fixed at creation, so changing it means recreating the container.
- Apps should check required variables at startup, and secrets need more than plain variables.
- Next up is **.env Files**, which shows how to keep dozens of variables in one file and load them with --env-file and Compose.
