# Environment Variables

*Security (DevSecOps) › Secrets Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-environment-variables

Prisha was an SRE at a logistics startup in Gurugram that tracked about 2 lakh shipments a day. During a late night hotfix in October, a developer added a route called `/debug/env` to the Python tracking API to check whether a new setting had loaded. It returned `dict(os.environ)` as JSON. The hotfix shipped, the route stayed, and nobody remembered it.

Eleven days later a security researcher emailed the support inbox. Anyone on the internet could open that URL and see the database password, the payment gateway key secret, the SMS provider token and three more credentials. Prisha spent the whole Saturday rotating six secrets across 14 services. On Monday the engineering head asked, "We moved everything into environment variables last year. Weren't they supposed to be safe?" This lesson explains exactly what environment variables protect you from, and what they do not.

![Map of this topic. A black header node reads Environment Variables and points to six parts. How they work, inherited from the parent. Setting them, with systemd and Docker. Kubernetes and CI, secretKeyRef and masking. Where they leak, proc, docker inspect and debug routes. Env vs files and managers. And interview questions, what they really ask.](../images/security-devsecops-environment-variables/1796024346335-257089948.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Environment Variables Are

> 💡 **In one line**
> 
> An environment variable is a named text value that a process receives from its parent when it starts, which lets you give an app its settings and secrets at runtime instead of writing them into the code.

Every process on Linux, macOS and Windows carries a small list of `NAME=value` pairs. `PATH`, `HOME` and `LANG` are ones you already use. Apps add their own, like `DB_HOST` or `DB_PASSWORD`.

The big win is separation. The same container image can run in staging and production with different values, and the password never appears in Git. That is why the Twelve Factor App guidelines recommend config in the environment. The catch is that environment variables were designed for configuration, not for hiding things. They solve "keep secrets out of code" and nothing more.

---

## 2. How They Are Passed Around

When a process starts another process, the child gets a copy of the parent's exported variables. That copy is fixed at start. Changing the parent later does not change the child.

```bash
export DB_PASSWORD='demo-only-value'
bash -c 'echo "child sees: $DB_PASSWORD"'
LOCAL_ONLY='not-exported'
bash -c 'echo "child sees: [$LOCAL_ONLY]"'
```

*Exported variables reach child processes. Plain shell variables do not.*

```plaintext
child sees: demo-only-value
child sees: []
```

On Linux the kernel also exposes each process's starting environment as a file. The owner of the process and root can read it:

```bash
pid=$(pgrep -f tracking-api | head -n 1)
sudo cat "/proc/$pid/environ" | tr '\0' '\n' | grep '^DB_'
```

*Entries in this file are separated by null bytes, so `tr` turns them into new lines.*

On an Ubuntu 24.04 server running Prisha's tracking API, the output looks like this:

```plaintext
DB_HOST=tracking-db.internal
DB_USER=tracking_rw
DB_PASSWORD=Qx7!pL2v9Rm4Tz8w
```

![How one environment variable spreads. A parent process, a shell or systemd, sets DB_PASSWORD. The app process, highlighted in yellow, gets a full copy at start. From the app three arrows go to child processes that inherit it, to /proc/PID/environ readable by the owner and root, and to a debug route or crash dump that copies it outside, shown in grey. All three lead to a black node: many places to leak, one value with many copies.](../images/security-devsecops-environment-variables/1796024347202-421032109.png)

*One variable set once ends up copied into many places.*

---

## 3. Setting Them on Servers and Containers

#### systemd services

For an app running as a systemd service, keep the values in a root owned file and point the unit at it:

```plaintext
[Service]
User=tracking
EnvironmentFile=/etc/tracking-api/env
ExecStart=/opt/tracking-api/bin/start
```

*Part of `/etc/systemd/system/tracking-api.service`. systemd reads the file before starting the app as the tracking user.*

```bash
sudo chown root:root /etc/tracking-api/env
sudo chmod 600 /etc/tracking-api/env
sudo systemctl daemon-reload
sudo systemctl restart tracking-api
```

*Only root can read the file; the app still receives the values.*

#### Docker

```bash
docker run -d --name tracking-api --env-file ./prod.env tracking-api:1.8.0
docker inspect --format '{{json .Config.Env}}' tracking-api
```

*`--env-file` keeps values off the command line, but `docker inspect` still shows them.*

```plaintext
["DB_HOST=tracking-db.internal","DB_USER=tracking_rw","DB_PASSWORD=Qx7!pL2v9Rm4Tz8w","PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"]
```

Anyone who can run Docker commands on that host can read every secret passed this way. Membership of the `docker` group is effectively root anyway, so treat it that way.

#### Docker Compose with secrets as files

```yaml
services:
  api:
    image: tracking-api:1.8.0
    environment:
      DB_HOST: tracking-db.internal
      DB_PASSWORD_FILE: /run/secrets/db_password
    secrets:
      - db_password
secrets:
  db_password:
    file: ./db_password.txt
```

*The password is mounted as a file at `/run/secrets/db_password`; the environment only holds its path.*

This `_FILE` pattern is widely used. The official PostgreSQL and MySQL images, for example, accept `POSTGRES_PASSWORD_FILE` and `MYSQL_ROOT_PASSWORD_FILE`.

---

## 4. Reading Them Safely in Code

Good apps do two things: fail fast when a required value is missing, and support the file pattern so the platform can choose the safer option.

```python
import os
import sys
from pathlib import Path


def read_secret(name: str) -> str:
    file_path = os.environ.get(f"{name}_FILE")
    if file_path:
        return Path(file_path).read_text(encoding="utf-8").strip()
    value = os.environ.get(name)
    if not value:
        sys.exit(f"missing required setting {name}")
    return value


DB_PASSWORD = read_secret("DB_PASSWORD")
```

*Prefer the file when `DB_PASSWORD_FILE` is set, fall back to the variable, and exit with a clear message if neither exists.*

Notice what the error message prints: the *name* of the setting, never its value. The same rule applies to log lines, exception messages and health check responses.

---

## 5. Kubernetes and CI Pipelines

#### Kubernetes

In Kubernetes a Secret object can reach a container in two ways: as an environment variable through `secretKeyRef`, or as files in a mounted volume.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: tracking-api
spec:
  replicas: 3
  selector:
    matchLabels:
      app: tracking-api
  template:
    metadata:
      labels:
        app: tracking-api
    spec:
      containers:
        - name: api
          image: tracking-api:1.8.0
          env:
            - name: DB_USER
              valueFrom:
                secretKeyRef:
                  name: db-creds
                  key: username
            - name: DB_PASSWORD_FILE
              value: /run/secrets/db/password
          volumeMounts:
            - name: db-creds
              mountPath: /run/secrets/db
              readOnly: true
      volumes:
        - name: db-creds
          secret:
            secretName: db-creds
```

*The user name comes in as an env var; the password comes in as a read only file.*

![Two ways a Kubernetes Secret named db-creds reaches an app, shown as a black node at the top. Left path: as an env var through secretKeyRef, fixed when the container starts. Right path, highlighted in yellow: as a mounted file at /run/secrets/db that updates in place. Both paths lead to the app container, which reads DB_PASSWORD.](../images/security-devsecops-environment-variables/1796024348058-231586106.png)

*Env vars are frozen at container start. Mounted files can pick up a rotated value without a restart.*

The difference matters for rotation. If the Secret changes, env vars keep the old value until the pod restarts, while mounted files are refreshed by the kubelet after a short delay, as long as you do not use `subPath`.

#### GitHub Actions

```yaml
name: deploy
on:
  push:
    branches: [main]
permissions:
  contents: read
jobs:
  migrate:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - name: Run migrations
        env:
          DB_PASSWORD: ${{ secrets.DB_PASSWORD }}
        run: ./scripts/migrate.sh
```

*The secret is given only to the one step that needs it, not to the whole job.*

GitHub masks registered secret values as `***` in logs. Masking matches the exact value only, so if a script base64 encodes or splits the secret and prints it, the changed form appears in plain text.

---

## 6. Where Environment Variables Leak

| Leak path | How it happens | Fix |
|---|---|---|
| Debug endpoints | A route returns os.environ or process.env | Never expose the environment; remove debug routes in review |
| /proc/PID/environ | Same user or root reads the file | Run each app as its own user, limit sudo |
| docker inspect | Anyone with Docker access sees Config.Env | Use files from /run/secrets instead |
| Image layers | ENV or ARG with a password in a Dockerfile | Pass secrets only at runtime or with build secrets |
| Crash reports | Error tools capture the full environment | Scrub known secret names before sending |
| CI logs | set -x or env prints everything | Avoid printing env; rely on masking only as a backup |
| Child processes | Every script the app runs inherits all values | Pass only what each child needs |

> **Note**
> 
> `kubectl describe pod` shows `secretKeyRef` entries as references, not values. But a password written directly as a literal `value:` in a Deployment shows up in plain text there, in Git and in every manifest dump.

---

## 7. Env Vars vs Files vs a Secrets Manager

|  | Environment variable | Mounted file | Fetched from a secrets manager |
|---|---|---|---|
| Keeps secret out of code | Yes | Yes | Yes |
| Visible in docker inspect | Yes | No, only the path | No |
| Inherited by child processes | Yes | No | No |
| Picks up rotation without restart | No | Yes, if the app rereads it | Yes, if the app refetches |
| Access is logged | No | No | Yes, every read can be audited |
| Effort to set up | Lowest | Low | Medium |

Environment variables are fine for config and acceptable for low risk secrets in small setups. For database passwords, payment keys and anything you must rotate, files or a secrets manager are the better default.

---

## 8. Prisha's Fix, Done Properly

1. **Remove the hole:** delete the `/debug/env` route and add a review checklist item for any route that returns config.
2. **Rotate everything that was exposed:** all six secrets, starting with the payment key and database password.
3. **Move high value secrets to files:** mount them from Kubernetes Secrets at `/run/secrets` and use the `read_secret` helper.
4. **Keep env vars for plain config:** hosts, ports, feature flags and log levels stay where they are.
5. **Scrub crash reports:** configure the error reporter to drop keys matching PASSWORD, TOKEN and SECRET.
6. **Check from outside:** run `docker inspect` and `kubectl describe` and confirm no secret value appears.

> 💡 **What changed**
> 
> Two months later, a new service crashed during a deploy and its error report landed in the shared alerts channel. The report listed DB_HOST and LOG_LEVEL. The password was never in the environment, so there was nothing to scrub and nothing to rotate.

---

## 9. Myths vs Reality

**✅ Pros**

- Reality: env vars keep secrets out of Git, but the running process exposes them in several ways.
- Reality: a .env file is just a plain text file and needs the same care as any secret.
- Reality: CI masking only hides the exact value, so changed forms of the secret still print.
- Reality: changing a Kubernetes Secret does not update env vars in running pods.

**❌ Cons**

- Myth: once a secret is in an environment variable, it is secure.
- Myth: a .env file is safe because it is not code.
- Myth: CI masking means you can print secrets freely in pipelines.
- Myth: updating the Secret instantly updates every running pod.

---

## 10. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Committing .env to Git | Every secret lands in history | Commit a .env.example with dummy values |
| Logging the whole config at startup | Passwords appear in log storage | Log names and non secret values only |
| Putting passwords in Dockerfile ENV | Anyone who pulls the image can read them | Inject at runtime |
| Setting secrets at job level in CI | Every step, including third party actions, can read them | Scope env to the one step that needs it |
| Expecting a rotated Secret to apply live | Pods keep the old env value | Use mounted files or restart pods |

---

## 11. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Are environment variables a secure place for secrets? | Better than code, but exposed via proc, inspect, children and logs |
| How can you read another process's environment on Linux? | /proc/PID/environ, readable by the owner and root |
| Env var vs mounted secret in Kubernetes? | Env is fixed at start; files refresh unless subPath is used |
| How do CI systems protect secrets? | Masking exact values, step scoped env, limited permissions |
| What is the _FILE convention? | Env holds a path; the secret lives in a protected file |

#### A weak answer and a strong one

> Environment variables are secure because the password is not in the code.

> Environment variables keep secrets out of Git, which is their real value, but they are not a vault. Every child process inherits them, root and the owning user can read /proc/PID/environ, docker inspect shows them, and debug routes or crash reports can dump them. I keep plain config in env vars and give high value secrets to the app as mounted files or fetch them from a secrets manager, so they can also be rotated without a restart.

The strong answer gives credit where it is due, lists concrete leak paths and ends with a practical design choice. That balance is what interviewers look for.

---

## 12. Try This Today and Key Takeaways

This takes about 15 minutes on any Linux machine, WSL or a free tier VM.

- **Start a process:** in a terminal, run `DEMO_TOKEN=abc123 sleep 300 &` to start a background process.
- **Read its environment:** in the same terminal, run `tr '\0' '\n' < /proc/$!/environ | grep DEMO` and see the value.
- **Try Docker:** start a container with `-e DEMO_TOKEN=abc123` and find the value with `docker inspect`.
- **Switch to a file:** use the Compose example above and confirm `docker inspect` now shows only the path.

#### Key Takeaways

- Environment variables keep secrets out of code, but they were built for config, not for hiding values.
- Every child process inherits them, and /proc, docker inspect, debug routes and crash reports can expose them.
- Mounted files and the _FILE pattern keep secrets out of inspect output and allow rotation without restarts.
- In CI, scope secrets to single steps and never rely on masking alone.
- Read secrets once, fail fast if missing, and never print their values.
- Next up is **Secret Rotation**, which shows how to replace secrets regularly without breaking the apps that use them.
