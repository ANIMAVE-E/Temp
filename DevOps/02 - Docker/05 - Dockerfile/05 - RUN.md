# RUN

*Docker › Dockerfile*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-run

Anaya worked on the platform team of an edtech company in Hyderabad. Their main product was a Django app that served live classes to about 80,000 students. Developers pushed around 60 commits a day, and every single one waited 14 minutes for the Docker build in CI. Even a one word change in a template rebuilt the whole image from the pip install step, which downloaded about 700 MB of packages every time.

Then one Monday the build broke completely. A developer had added `libpq5` to an `apt-get install` line, and the build failed with `404 Not Found` from the Debian mirror. Nothing was wrong with the mirror. The `apt-get update` sat in its own `RUN` line, its cached layer was four months old, and it was asking for package versions that no longer existed. Anaya spent the afternoon reading about one instruction: `RUN`.

![Map of this topic. A black header node reads RUN and points to six parts. What RUN does, commands at build time. Shell and exec form, sh -c or a JSON array. Layers and size, the apt-get pattern. The build cache, when RUN is skipped. Anaya's pipeline, 14 minutes down to 2. And interview questions, what they really ask.](../images/docker-run/1796022636723-199570505.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What RUN Actually Does

> 💡 **In one line**
> 
> `RUN` executes a command while the image is being built, and saves whatever that command changed in the filesystem as a new layer of the image.

Installing system packages, installing Python or Node dependencies, compiling code, creating users and directories: all of this happens through `RUN`. It runs once, at build time, on the build machine. It does not run when a container starts. That job belongs to `CMD` and `ENTRYPOINT`.

Under the hood, BuildKit takes the image built so far, starts a temporary container from it, runs your command inside, and records the difference in the filesystem. That difference becomes a new read only layer, and the temporary container is thrown away.

![Flow from top to bottom. The image so far, the layers from FROM and earlier instructions. A temporary container is started from that image. The command runs, for example /bin/sh -c apt-get install, highlighted yellow. The filesystem diff of files added, changed and removed, also yellow. Finally a new read only layer is committed and the container is removed, shown in black.](../images/docker-run/1796022637594-422194052.png)

*Each RUN turns a command into one filesystem diff, stored as one layer.*

> **Note**
> 
> Processes started in a RUN do not survive. If you start a database in one RUN line, it is gone by the next one. Only files on disk are kept, never running processes or memory.

---

## 2. Shell Form and Exec Form

`RUN` comes in two forms, and the difference is whether a shell is involved.

```dockerfile
RUN apt-get update && apt-get install -y --no-install-recommends curl
RUN ["pip", "install", "--no-cache-dir", "requests==2.32.3"]
```

*The first line is shell form. The second is exec form, a JSON array.*

|  | Shell form | Exec form |
|---|---|---|
| How it is written | RUN command arg1 arg2 | RUN ["command", "arg1", "arg2"] |
| What actually runs | /bin/sh -c "command arg1 arg2" on Linux | The program directly, no shell |
| Variables like $HOME | Expanded by the shell | Not expanded |
| &&, pipes, redirects | Work | Do not work unless you call a shell yourself |
| Needs a shell in the image | Yes | No |
| Common use | Almost every RUN line | Images without a shell, exact arguments |

In exec form, the JSON must use double quotes. Single quotes make Docker treat the whole thing as shell form, which leads to confusing errors.

#### Changing the shell

The default `/bin/sh` on Debian is dash, which does not support bash features like `pipefail`. The `SHELL` instruction changes the shell for every later shell form `RUN`.

```dockerfile
FROM debian:bookworm-slim
SHELL ["/bin/bash", "-o", "pipefail", "-c"]
RUN apt-get update \
    && apt-get install -y --no-install-recommends curl ca-certificates \
    && rm -rf /var/lib/apt/lists/*
RUN curl -fsSL https://get.helm.sh/helm-v3.16.2-linux-amd64.tar.gz \
    | tar -xz -C /usr/local/bin --strip-components=1 linux-amd64/helm
```

*Without pipefail, a failed curl in a pipe can still let the step pass, because only the exit code of tar counts.*

#### Heredocs for long scripts

Current BuildKit releases support heredocs, so you can write a multi line script without a wall of backslashes.

```dockerfile
FROM debian:bookworm-slim
RUN <<EOT
set -eu
apt-get update
apt-get install -y --no-install-recommends curl ca-certificates
rm -rf /var/lib/apt/lists/*
EOT
```

*set -eu stops the script at the first failing command or unset variable, just like && would.*

---

## 3. Every RUN Is a Layer

Because each `RUN` becomes its own layer, deleting a file in a later `RUN` does not shrink the image. The file still exists in the earlier layer; the later layer only hides it.

```dockerfile
RUN curl -fsSLO https://example.com/sdk-1.2.0.tar.gz
RUN tar -xzf sdk-1.2.0.tar.gz -C /opt
RUN rm sdk-1.2.0.tar.gz
```

*Three layers. The 300 MB archive is still inside the image even after the rm.*

```dockerfile
RUN curl -fsSLO https://example.com/sdk-1.2.0.tar.gz \
    && tar -xzf sdk-1.2.0.tar.gz -C /opt \
    && rm sdk-1.2.0.tar.gz
```

*One layer. The archive is created and deleted inside the same step, so it never lands in the image.*

#### The apt-get pattern every Dockerfile should use

```dockerfile
RUN apt-get update \
    && apt-get install -y --no-install-recommends libpq5 \
    && rm -rf /var/lib/apt/lists/*
```

- **update and install together:** so the package lists are always fresh whenever the install line changes. This is what broke Anaya's build.
- **-y:** answers yes to prompts, because nobody can type during a build.
- **--no-install-recommends:** skips optional packages, often saving tens of megabytes.
- **rm -rf /var/lib/apt/lists/*:** deletes the downloaded package index in the same layer.

The linter hadolint will also flag unpinned packages as rule DL3008. Pinning exact versions like `libpq5=15.10-0+deb12u1` gives repeatable builds, but versions disappear from the mirrors as patches land, so many teams pin the base image tag instead and accept the latest patch from apt.

---

## 4. How the Build Cache Treats RUN

BuildKit decides whether to rerun a `RUN` by looking at two things only: the parent layer and the exact text of the instruction. It does not look at the internet, the package mirror or the time. If both match a previous build, the old layer is reused.

![Decision flow. The next RUN line asks: same parent, same text? If yes, the step is CACHED and the old layer is reused in zero seconds. If no, the command executes and a new layer is built. That leads to the final black node: every later step rebuilds too.](../images/docker-run/1796022638307-597566340.png)

*A cache miss on one step forces every step after it to rebuild.*

That rule explains both of Anaya's problems. The stale `apt-get update` layer matched by text, so it was reused for months. And the pip install sat after `COPY . .`, so any code change altered the parent layer and forced pip to run again.

```dockerfile
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
```

*Copy only the dependency file first. Now pip reruns only when requirements.txt changes.*

Two build flags help when you need fresh results. `docker build --no-cache` ignores the cache for every step. `docker build --pull` also checks the registry for a newer base image. Many teams run a scheduled nightly build with both, so security patches arrive without waiting for a code change.

---

## 5. BuildKit Mounts: Cache and Secrets

BuildKit lets a `RUN` line mount extra things that are available during that step but never saved in the layer.

| Flag | Example | What it gives you |
|---|---|---|
| --mount=type=cache | target=/root/.cache/pip | A download cache that survives between builds |
| --mount=type=secret | id=pip_conf,target=/etc/pip.conf | A secret file that never enters any layer |
| --mount=type=bind | source=go.sum,target=go.sum | Read a file from the context without a COPY layer |
| --mount=type=ssh | for git clone of private repos | Uses your SSH agent without copying keys |
| --network=none | RUN --network=none make test | Runs the step with no network access |

```dockerfile
COPY requirements.txt .
RUN --mount=type=cache,target=/root/.cache/pip \
    pip install -r requirements.txt
```

*Even when requirements.txt changes, pip reuses wheels it downloaded before.*

```dockerfile
RUN --mount=type=secret,id=pip_conf,target=/etc/pip.conf \
    pip install --no-cache-dir -r requirements.txt
```

*The private index token lives in pip.conf only for this step.*

```bash
docker build --secret id=pip_conf,src=$HOME/.config/pip/pip.conf -t classes-web:dev .
```

*Pass the secret at build time instead of using ARG or ENV, which are visible in the image history.*

---

## 6. Anaya's Pipeline, Fixed Properly

Here is the Dockerfile Anaya ended up with. Each `RUN` has one clear job.

```dockerfile
FROM python:3.12-slim-bookworm
SHELL ["/bin/bash", "-o", "pipefail", "-c"]
ENV PYTHONDONTWRITEBYTECODE=1 PIP_DISABLE_PIP_VERSION_CHECK=1
WORKDIR /app
RUN apt-get update \
    && apt-get install -y --no-install-recommends libpq5 \
    && rm -rf /var/lib/apt/lists/*
COPY requirements.txt .
RUN --mount=type=cache,target=/root/.cache/pip \
    pip install -r requirements.txt
COPY . .
RUN python manage.py collectstatic --noinput
USER 1000
CMD ["gunicorn", "config.wsgi:application", "--bind", "0.0.0.0:8000"]
```

1. **Merged update and install:** one `RUN` for apt, with the list cleanup in the same step.
2. **Reordered for the cache:** `requirements.txt` is copied and installed before the rest of the code.
3. **Added a cache mount:** pip keeps its wheel cache between builds on the CI runner.
4. **Turned on pipefail:** a broken pipe can no longer pass silently.
5. **Scheduled a nightly rebuild:** `--pull --no-cache` every night picks up security fixes.

After a template change, the build log looks like this on the CI runner; timings will differ on your machine.

```plaintext
 => [1/7] FROM docker.io/library/python:3.12-slim-bookworm@sha256:7d2c...   0.0s
 => CACHED [2/7] WORKDIR /app                                               0.0s
 => CACHED [3/7] RUN apt-get update     && apt-get install -y --no-install  0.0s
 => CACHED [4/7] COPY requirements.txt .                                    0.0s
 => CACHED [5/7] RUN --mount=type=cache,target=/root/.cache/pip     pip in  0.0s
 => [6/7] COPY . .                                                          0.4s
 => [7/7] RUN python manage.py collectstatic --noinput                      6.8s
 => exporting to image                                                      2.1s
```

*Trimmed BuildKit output. Only the last two steps actually ran.*

Code only builds dropped from 14 minutes to about 2, including tests. The image shrank from 1.2 GB to 410 MB because the apt lists and pip caches no longer landed in any layer. The 404 never came back.

> 💡 **What changed**
> 
> The commands were mostly the same. What changed was where each `RUN` sat, what it was grouped with, and what it was allowed to leave behind in its layer.

---

## 7. Common Myths

**✅ Pros**

- Reality: RUN only executes at build time; CMD and ENTRYPOINT decide what runs at container start.
- Reality: deleting a file in a later RUN hides it but the bytes stay in the earlier layer.
- Reality: the cache only compares instruction text and parent layer, so it never notices new packages upstream.
- Reality: fewer layers help only when files are created and removed in the same step; merging unrelated steps hurts caching.

**❌ Cons**

- Myth: RUN runs every time a container starts.
- Myth: an rm in a later line makes the image smaller.
- Myth: Docker reruns apt-get update when the mirror changes.
- Myth: you should cram the whole Dockerfile into one giant RUN.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| apt-get update in its own RUN | Stale package lists and 404 errors months later | Chain update and install with && |
| COPY . . before installing dependencies | Every code change reinstalls all packages | Copy the lock or requirements file first |
| Cleaning up in a separate RUN | Image stays just as big | Clean up in the same RUN that created the files |
| Passing tokens with ARG or ENV | Secrets show up in docker history | Use --mount=type=secret |
| Piping curl into tar without pipefail | A failed download still passes the step | Set SHELL with -o pipefail |
| Starting a service in RUN | It is gone in the next step | Start services with CMD or ENTRYPOINT |

---

## 9. Interview Questions on This Topic

RUN questions usually appear as a Dockerfile review: the interviewer shows a slow, fat Dockerfile and asks what you would change.

| Question | What a strong answer includes |
|---|---|
| RUN versus CMD? | Build time versus container start time |
| Shell form versus exec form? | /bin/sh -c and variable expansion versus a direct exec |
| Why chain apt-get update and install? | Cache reuses the old update layer and lists go stale |
| Why did rm not shrink my image? | Layers are additive; delete in the same RUN |
| How do you speed up dependency installs? | Copy lock file first, cache mounts, order by change rate |
| How do you use a secret during build? | --mount=type=secret, never ARG or ENV |

#### A weak answer and a strong one

> RUN runs commands in the Dockerfile. I use it to install packages and I put commands together to reduce layers.

> RUN executes at build time in a temporary container and commits the filesystem diff as a layer. The cache compares only the parent layer and the instruction text, so I chain apt-get update with install, copy the lock file before the code, and clean up in the same step. For private packages I use a secret mount, and for speed a cache mount. On my last team that took code only builds from 14 minutes to about 2.

The strong answer explains the mechanism first, then turns each rule into a reason, and ends with a measured result.

---

## 10. Try This Today

About 20 minutes with Docker Desktop or Docker Engine on any Linux machine, both free.

- **See layers grow:** build a Dockerfile that downloads a large file in one RUN and deletes it in the next. Check the size with `docker image ls`, then merge the two steps and compare.
- **Watch the cache:** build a small Python app twice with `--progress=plain`, change one source file, and note which steps print CACHED.
- **Fix the order:** move the requirements COPY before the code COPY and build again after a code change.
- **Lint it:** run `hadolint Dockerfile` and read what each rule code means.

---

## 11. Key Takeaways

- `RUN` executes at build time and saves the filesystem diff as a new layer.
- Shell form runs through `/bin/sh -c`; exec form runs the program directly with no variable expansion.
- Create and clean up files in the same `RUN`, and always chain `apt-get update` with the install.
- The cache compares only parent layer and instruction text, so order steps from least to most often changed.
- Use BuildKit cache mounts for speed and secret mounts for credentials.
- Next up is **CMD**, which sets the default command a container runs when it starts, the part RUN never touches.
