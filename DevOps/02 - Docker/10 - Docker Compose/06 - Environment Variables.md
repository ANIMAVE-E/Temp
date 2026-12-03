# Environment Variables

*Docker › Docker Compose*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-environment-variables

Neel was a backend engineer at a lending app in Ahmedabad with about three lakh users. The staging stack ran on one EC2 machine with Docker Compose: an API, a worker, Postgres and Redis. One Tuesday the QA team ran a load test of the signup flow, and the API fired 2,400 OTP requests. Staging was supposed to use the SMS sandbox. Instead every request went to the live SMS gateway, and 2,400 real messages went out to phone numbers in an old seed file, billed at about 25 paise each.

The money was small, around ₹600. The confusion was not. Neel had set `SMS_MODE=sandbox` in the staging env file that morning and run `docker compose up -d`. The file was right. The container still said `live`. It took three hours, two engineers and a lot of guessing before someone noticed a line in `compose.yaml` that a teammate had added for a client demo: `SMS_MODE: live` under the `environment` key. That one line quietly beat the env file every time.

Nothing was broken in Docker. Compose did exactly what it is designed to do. Neel simply did not know the rules for where a variable comes from and which source wins. This topic is those rules.

![Map of this topic. A black header node reads Environment Variables and points to six parts. Two separate jobs, file values versus app values. Which value wins, the precedence order. environment and env_file, setting app values. Checking final values with compose config and printenv. The .env file, filling in compose.yaml. Interview questions, what they really ask.](../images/docker-environment-variables/1796023026404-969216638.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Environment Variables Do in Compose

> 💡 **In one line**
> 
> In Docker Compose, environment variables do two separate jobs: they fill in placeholders like `${API_TAG}` inside compose.yaml itself, and they set the key value pairs your application reads inside each container.

Most confusion comes from mixing these two jobs. The first job is called **interpolation**. Compose reads your shell and a file named `.env` in the project folder, then replaces every `${NAME}` in compose.yaml with a value before anything starts. The second job is the **container environment**, the variables your Node, Java or Python code reads with `process.env`, `System.getenv` or `os.environ`.

Why variables at all? Because the same image should run in development, staging and production without a rebuild. The image stays fixed, and things that change per environment, such as database hosts, log levels, feature flags and API keys, are injected when the container starts. That idea comes from the twelve factor app guidelines, and almost every team follows it today.

![Two stage flow. First row: the shell and the .env file, holding values like API_TAG and DB_PASSWORD, feed interpolation, highlighted in yellow, where placeholders are filled in. That produces the resolved compose model, which docker compose config shows. Second row: the resolved model goes into a merge per service of environment, env_file and the image ENV, highlighted in yellow, which produces the container environment in black, what the app actually reads.](../images/docker-environment-variables/1796023027114-344032331.png)

*Stage one fills in the compose file. Stage two builds each container's environment.*

---

## 2. Setting Values with the environment Key

The `environment` key under a service sets variables directly. It accepts a map or a list, and both produce the same result.

```yaml
services:
  api:
    image: loanapp/api:2.14.0
    environment:
      DB_HOST: postgres
      LOG_LEVEL: info
      SMS_API_KEY:
  worker:
    image: loanapp/worker:2.14.0
    environment:
      - QUEUE_URL=redis://redis:6379/0
      - LOG_LEVEL=debug
```

*The api service uses map syntax, the worker uses list syntax. Each service gets its own separate set of variables.*

- **Map syntax:** `KEY: value`. Quote values that YAML could misread, like `"true"`, `"yes"` or `"0755"`.
- **List syntax:** `- KEY=value`. Everything after the first equals sign is the value, so no YAML surprises.
- **Name with no value:** `SMS_API_KEY:` or `- SMS_API_KEY` passes the value from the shell that runs `docker compose`. If the shell does not have it, the variable is simply not set in the container.

Variables are per service. Setting `LOG_LEVEL` on the worker does nothing for the api. Two services can even use the same name with different values, which is normal.

---

## 3. Loading Values from Files with env_file

When a service needs twenty variables, listing them all in compose.yaml gets messy. The `env_file` key loads them from plain text files instead.

```yaml
services:
  api:
    image: loanapp/api:2.14.0
    env_file:
      - path: ./config/common.env
      - path: ./config/staging.env
        required: false
```

*Files load in order. If both files set the same name, the later file wins. `required: false` lets Compose start even when that file is missing.*

```plaintext
APP_ENV=staging
SMS_MODE=sandbox
TZ=Asia/Kolkata
```

*A typical env file: one `KEY=value` per line. Lines starting with # are comments.*

The long form with `path` and `required` needs Compose 2.24 or newer. The short form, a plain list of file names, works everywhere but fails if any file is missing. Paths are relative to the folder that holds compose.yaml.

---

## 4. The .env File and Interpolation

A file named exactly `.env` in the project folder is special. Compose reads it automatically, but only for interpolation. Its variables are **not** passed into containers unless you also reference them. This single fact explains a huge share of beginner bugs.

```yaml
services:
  api:
    image: loanapp/api:${API_TAG:-latest}
    environment:
      DB_PASSWORD: ${DB_PASSWORD:?set DB_PASSWORD in .env}
      LOG_LEVEL: ${LOG_LEVEL:-info}
```

*The image tag and two variables are filled in from the shell or .env before the container is created.*

```plaintext
API_TAG=2.14.0
DB_PASSWORD=stg_7f3k9q
```

*The .env file next to compose.yaml. It must never be committed to Git when it holds secrets.*

| Syntax | What it does | Example use |
|---|---|---|
| ${VAR} | Uses the value; blank with a warning if unset | Simple values you always set |
| ${VAR:-default} | Uses default if VAR is unset or empty | Log level, image tag |
| ${VAR-default} | Uses default only if VAR is unset | When empty is a valid value |
| ${VAR:?message} | Stops with an error if unset or empty | Passwords, required hosts |
| ${VAR:+other} | Uses other only if VAR is set and not empty | Optional flags |
| $$ | A literal dollar sign, no interpolation | Shell commands inside command: |

If the shell and .env both set the same name, the shell wins. You can also point Compose at a different file with `docker compose --env-file .env.prod up -d`, which is how many teams switch between staging and production values on the same compose.yaml.

---

## 5. Which Value Wins: The Precedence Order

When several sources set the same variable for a container, Compose follows a fixed order. This is the order that tripped Neel.

![Precedence chain from top to bottom. At the top, in black, docker compose run with the -e flag, a one off override. It beats the environment key in compose.yaml, highlighted in yellow. That beats env_file files, where the later file wins on a clash. That beats ENV in the Dockerfile, the default baked into the image.](../images/docker-environment-variables/1796023027823-54689488.png)

*Higher sources override lower ones for the same variable name.*

| Source | Where it is set | Priority |
|---|---|---|
| docker compose run -e | Command line, one off containers only | Highest |
| environment | Service block in compose.yaml | Beats env_file and the image |
| env_file | Files listed on the service | Beats only the image |
| ENV | Dockerfile, baked into the image | Lowest, used as a default |

Interpolation sits before all of this. A line like `LOG_LEVEL: ${LOG_LEVEL:-info}` is still an `environment` entry; the shell or .env only decides what text gets written into it. So a value from your shell can reach the container, but only through a placeholder you wrote.

> **Note**
> 
> In Neel's stack, `SMS_MODE` was set in both `env_file` and `environment`. The environment key sits higher, so `live` won, no matter how many times the env file said sandbox.

---

## 6. Checking the Final Values

Never guess what a container will get. Ask Compose. `docker compose config` prints the fully resolved file after interpolation and env file loading. The output below is from Docker Compose v2 on the staging machine; your project name and values will differ.

```bash
docker compose config
```

```plaintext
name: loanapp
services:
  api:
    environment:
      APP_ENV: staging
      DB_HOST: postgres
      DB_PASSWORD: stg_7f3k9q
      LOG_LEVEL: info
      SMS_MODE: live
      TZ: Asia/Kolkata
    image: loanapp/api:2.14.0
```

Two more checks are worth knowing. `docker compose config --variables` lists every placeholder, whether it is required and its default. And for a running container, read the real environment straight from inside it.

```bash
docker compose config --variables
docker compose exec api printenv SMS_MODE
```

```plaintext
NAME                REQUIRED            DEFAULT VALUE       ALTERNATE VALUE
API_TAG             false               latest
DB_PASSWORD         true
LOG_LEVEL           false               info
live
```

#### Changing a value needs a recreate

A container's environment is fixed when it is created. `docker compose restart api` restarts the same container with the old values. `docker compose up -d` notices the changed config and recreates the container, which is what you want.

```bash
docker compose up -d api
```

```plaintext
[+] Running 1/1
 ✔ Container loanapp-api-1  Started
```

---

## 7. Neel's Fix, Done Properly

Here is how Neel cleaned up the stack the next morning. The whole change took about 40 minutes, most of it reviewing which variables lived where.

1. **See the truth first:** `docker compose config | grep SMS_MODE` showed `live` in five seconds, the answer that had taken three hours.
2. **Pick one home per variable:** per environment values moved to `config/staging.env` and `config/prod.env`; shared values stayed in `common.env`.
3. **Remove hardcoded overrides:** the demo line under `environment` was deleted, so the env file controls SMS_MODE again.
4. **Fail loudly on missing secrets:** `DB_PASSWORD: ${DB_PASSWORD:?set DB_PASSWORD in .env}` stops startup instead of connecting with a blank password.
5. **Keep secrets out of Git:** `.env` and `config/*.env` went into `.gitignore`, with a committed `.env.example` that lists names but no values.
6. **Add a guard in CI:** the pipeline runs `docker compose config` and fails if staging resolves `SMS_MODE` to anything other than sandbox.

```bash
docker compose --env-file .env.staging config | grep -q 'SMS_MODE: sandbox' || { echo 'staging must use the SMS sandbox'; exit 1; }
```

*A one line CI check. If the resolved staging config does not say sandbox, the build fails.*

> 💡 **What changed**
> 
> Nothing about Docker. Neel learned that a variable can come from four places, that the environment key beats env_file, and that `docker compose config` shows the final answer. The next load test sent zero real SMS.

One more lesson from that week: environment variables are fine for settings, but real secrets can leak through `docker inspect`, crash dumps and logs. For passwords and keys, Compose also supports a `secrets` key that mounts them as files under `/run/secrets`. That comes later in the security module.

---

## 8. Common Myths

**✅ Pros**

- Reality: .env only fills in placeholders in compose.yaml unless a service references it.
- Reality: environment beats env_file for the same name, every time.
- Reality: restart keeps the old environment; up -d recreates with the new one.
- Reality: variables show up in docker inspect, so real secrets need more care.

**❌ Cons**

- Myth: everything in .env is automatically available inside every container.
- Myth: whichever source you edited most recently is the one that wins.
- Myth: docker compose restart picks up changes to compose.yaml and env files.
- Myth: environment variables are a safe hiding place for passwords.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Expecting .env values inside containers | The app reads an empty variable | Reference them with ${VAR} or use env_file |
| Same name in environment and env_file | The env_file edit is silently ignored | Give each variable one home |
| Committing .env with real passwords | Secrets live in Git history forever | Gitignore it and commit .env.example |
| Using plain ${VAR} for required values | A blank value starts the app wrongly | Use ${VAR:?message} to fail early |
| Unquoted true, yes or 0755 in map syntax | YAML turns them into other types | Quote them or use list syntax |
| Running restart after editing values | The container keeps old values | Run docker compose up -d |

---

## 10. Interview Questions on This Topic

Compose environment questions come up in DevOps and backend interviews, often as a debugging story.

| Question | What a strong answer includes |
|---|---|
| What is the .env file used for in Compose? | Interpolation of compose.yaml; not passed to containers by itself |
| environment vs env_file? | Inline values vs files; environment wins on a clash |
| How do you see the values a container will get? | docker compose config, then printenv inside the container |
| How do you make a variable mandatory? | ${VAR:?message} so Compose stops with a clear error |
| Why did my change not apply after restart? | Environment is fixed at creation; up -d recreates |
| Where should secrets go? | Not in Git; Compose secrets or a secrets manager for real credentials |

#### A weak answer and a strong one

> You put your variables in the .env file and Docker reads them into the container.

> Compose uses variables in two ways. The .env file and the shell fill in placeholders in compose.yaml. Containers get values from environment, env_file and the image ENV, and environment wins over env_file. When a value looks wrong I run docker compose config to see the resolved file, then printenv inside the container. In one incident an old hardcoded environment line beat our env file, and that check found it in seconds.

The strong answer separates the two jobs, states the precedence and shows a real debugging habit. That is what interviewers listen for.

---

## 11. Try This Today

This needs only Docker Desktop or Docker Engine on any laptop, about 15 minutes, and costs nothing.

- **Create the files:** a compose.yaml with one `busybox` service running `command: env`, an `app.env` with `COLOR=blue`, and a `.env` with `TAG=1.36` used as `image: busybox:${TAG}`.
- **Add a clash:** set `COLOR: red` under `environment` as well as in app.env, then run `docker compose config` and predict the winner before you look.
- **Run it:** `docker compose run --rm app` prints the environment. Then try `docker compose run --rm -e COLOR=green app` and watch the override.
- **Break it on purpose:** change the tag to `${TAG:?TAG is required}`, delete .env, and read the error message.

---

## 12. Key Takeaways

- Compose variables do two jobs: interpolation of compose.yaml, and the environment inside each container.
- The .env file feeds interpolation only; containers see its values only when you reference them.
- For the same name, run -e beats environment, which beats env_file, which beats the image ENV.
- docker compose config shows the resolved truth; printenv inside the container confirms it.
- Use ${VAR:?message} for required values and keep real secrets out of Git and plain variables.
- Next up is **depends_on**, which explains how Compose orders service startup and why started is not the same as ready.
