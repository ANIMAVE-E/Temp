# RUN vs CMD

*Docker › Dockerfile*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-run-vs-cmd

Diya was a backend engineer at a food delivery startup in Pune. The menu service, a Node.js API, ran as containers on Amazon ECS. Every evening at about 7:45 PM orders jumped, and autoscaling added up to 14 new tasks in a few minutes. One Friday the new tasks took almost 3 minutes each to become healthy. The old tasks were overloaded while the new ones were still starting, and for 25 minutes about 11% of menu requests failed. Support counted close to 900 angry tickets.

Diya opened the Dockerfile. The last line was `CMD npm install && node server.js`. Every single container, on every single start, was downloading about 210 MB of packages from the npm registry before it could serve one request. Two of the new tasks even failed because the registry timed out. The fix was one word in the right place, but to find it Diya first had to understand the difference between RUN and CMD.

![Map of this topic. A black header node reads RUN vs CMD and points to six parts. Two moments in time, build time versus start time. RUN at build time, result saved in a layer. CMD at start time, the default process. Several of each, layers versus last one wins. Diya's dinner rush, 3 minute starts fixed. Interview questions, what they really ask.](../images/docker-run-vs-cmd/1796022800240-181336575.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Two Instructions, Two Moments in Time

> 💡 **In one line**
> 
> RUN executes a command while the image is being built and saves the result as a layer, while CMD only records the default command that runs later, every time a container starts from that image.

Both instructions take a command, which is why beginners mix them up. The real difference is *when* the command runs.

- **RUN:** happens during `docker build`. It runs once per build, and whatever it changes on the filesystem is frozen into the image.
- **CMD:** happens during `docker run`. Nothing executes at build time. Docker just stores the command in the image's configuration.

![Timeline of RUN and CMD from top to bottom. A white Dockerfile node with RUN and CMD lines goes to a yellow docker build node where every RUN executes now. That leads to a white image node holding layers plus CMD metadata. Then a yellow docker run node reads the stored CMD and leads to a black container node where the CMD process becomes PID 1.](../images/docker-run-vs-cmd/1796022801253-705594554.png)

*RUN work is finished before the image exists. CMD work starts only when a container starts.*

|  | RUN | CMD |
|---|---|---|
| When it executes | During docker build | When a container starts |
| How often | Once per build (or never, if cached) | On every container start |
| What it produces | A new filesystem layer | Metadata only, 0 bytes |
| How many per stage | As many as you need | Only the last one counts |
| Typical use | Install packages, compile, create users | Start the server or worker |
| Overridden by | Nothing at run time | Arguments after the image name |

---

## 2. RUN: Work Done Once While Building

Each RUN starts a temporary container from the image built so far, runs the command inside it, and saves the filesystem changes as a new read only layer. Containers started later get those files for free.

```dockerfile
FROM node:24-alpine
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev
COPY . .
USER node
EXPOSE 3000
CMD ["node", "server.js"]
```

*The packages are installed once at build time. The container only starts node.*

```bash
docker build -t menu-api:2.0 .
```

On Docker Engine 27 with BuildKit, the output looks roughly like this; your timings will differ:

```plaintext
[+] Building 41.2s (10/10) FINISHED                          docker:default
 => [internal] load build definition from Dockerfile                  0.0s
 => [internal] load metadata for docker.io/library/node:24-alpine      1.8s
 => [internal] load .dockerignore                                      0.0s
 => [1/5] FROM docker.io/library/node:24-alpine@sha256:4b1c...         5.9s
 => [internal] load build context                                      0.1s
 => [2/5] WORKDIR /app                                                 0.1s
 => [3/5] COPY package.json package-lock.json ./                       0.0s
 => [4/5] RUN npm ci --omit=dev                                       31.6s
 => [5/5] COPY . .                                                     0.1s
 => exporting to image                                                 2.9s
```

Notice there is no CMD step in the list. CMD did not run anything. Run the same build again without changing `package-lock.json` and step 4 shows `CACHED`, so it takes 0 seconds.

#### Proof that RUN makes layers and CMD does not

```bash
docker history menu-api:2.0 | head -6
```

```plaintext
IMAGE          CREATED         CREATED BY                                      SIZE      COMMENT
7c2e91d0a4f3   2 minutes ago   CMD ["node" "server.js"]                        0B        buildkit.dockerfile.v0
<missing>      2 minutes ago   EXPOSE map[3000/tcp:{}]                         0B        buildkit.dockerfile.v0
<missing>      2 minutes ago   USER node                                       0B        buildkit.dockerfile.v0
<missing>      2 minutes ago   COPY . . # buildkit                             1.3MB     buildkit.dockerfile.v0
<missing>      2 minutes ago   RUN /bin/sh -c npm ci --omit=dev # buildkit     96.4MB    buildkit.dockerfile.v0
```

The RUN line added 96.4 MB of `node_modules`. The CMD line added nothing, because it is only a note in the image config.

---

## 3. CMD: The Default Command for Every Container

CMD answers one question: if someone runs this image without saying what to run, what should start? You can read the stored value with `docker image inspect`.

```bash
docker image inspect --format '{{json .Config.Cmd}}' menu-api:2.0
docker run --rm menu-api:2.0 node --version
```

*The second command passes its own command after the image name, which replaces CMD for that one container.*

```plaintext
["node","server.js"]
v24.11.1
```

The server did not start in the second run. Docker used `node --version` instead of CMD, printed the version and the container exited. That override is the whole point of CMD: a sensible default that people can swap.

- **Docker Compose:** the `command:` key replaces CMD.
- **Kubernetes:** the container's `args` field replaces CMD, while `command` replaces ENTRYPOINT.
- **Base images:** CMD is inherited. `node` images default to `node`, `python` images to `python3` and `ubuntu` to `/bin/bash`, until your Dockerfile sets its own.

---

## 4. What Happens When You Write Several of Each

RUN stacks. Ten RUN lines give ten layers, executed top to bottom. CMD does not stack. If a stage has two CMD lines, only the last one is kept.

```dockerfile
FROM python:3.13-slim
CMD ["python3", "-m", "http.server", "8000"]
CMD ["python3", "--version"]
```

Recent Docker versions run build checks and print a warning for this; the image still builds and runs the second command:

```plaintext
 1 warning found (use docker --debug to expand):
 - MultipleInstructionsDisallowed: Multiple CMD instructions should not be used in the same stage because only the last one will be used (line 2)
```

If you want several commands when the container starts, do not add more CMD lines. Either run one process per container, or point CMD at a small script that does the setup and then uses `exec` to start the main program.

![Decision flow. A yellow node asks: a command in your Dockerfile, when must it happen? If it should happen once and keep the result, use RUN for installing, compiling and creating users, which leads to a black node: baked into a layer, every container gets it. If it should happen on every container start, use CMD to start the main process, which leads to a black node: default process, replaced by docker run arguments.](../images/docker-run-vs-cmd/1796022802256-875755605.png)

*Ask when the command must happen. The answer picks the instruction.*

---

## 5. Shell Form and Exec Form for Both

Both instructions accept two syntaxes, and the choice matters more for CMD than for RUN.

| Form | Example | What Docker actually runs |
|---|---|---|
| RUN shell form | RUN npm ci --omit=dev | /bin/sh -c "npm ci --omit=dev" |
| RUN exec form | RUN ["npm", "ci", "--omit=dev"] | npm directly, no shell |
| CMD shell form | CMD node server.js | /bin/sh -c "node server.js" |
| CMD exec form | CMD ["node", "server.js"] | node directly as PID 1 |

For RUN, shell form is normal and useful, because you often want `&&`, pipes and variables. For CMD, prefer exec form. With shell form, `/bin/sh` becomes PID 1 and may not pass `SIGTERM` on to your app, so `docker stop` waits 10 seconds and then kills it hard. Docker's build checks flag this as `JSONArgsRecommended`.

> **Note**
> 
> Exec form is a JSON array, so it needs double quotes. `CMD ['node', 'server.js']` with single quotes is not valid JSON, and Docker quietly treats the whole line as shell form.

---

## 6. Diya's Dockerfile, Fixed Properly

This was the Dockerfile that caused the Friday outage:

```dockerfile
FROM node:24-alpine
WORKDIR /app
COPY . .
CMD npm install && node server.js
```

*Package installation hidden inside CMD, so it runs on every start.*

Diya fixed it in one short pull request:

1. **Move the install into RUN:** copy only `package.json` and `package-lock.json`, then `RUN npm ci --omit=dev` so packages are installed once, at build time, from the exact lock file.
2. **Copy the source after it:** code changes no longer invalidate the cached install layer.
3. **Keep CMD for the process only:** `CMD ["node", "server.js"]` in exec form, so `SIGTERM` reaches node directly.
4. **Drop root:** add `USER node`, the non root user the official image already provides.
5. **Measure:** start a container locally and time how long it takes to answer `/health`.

```bash
docker run -d --name menu -p 3000:3000 menu-api:2.0
time curl -s --retry 10 --retry-connrefused --retry-delay 1 localhost:3000/health
```

```plaintext
{"status":"ok"}

real	0m1.84s
user	0m0.01s
sys	0m0.01s
```

The next Friday, autoscaling added 16 tasks at 7:50 PM. Each one was healthy in about 2 seconds after the image was pulled, and the error rate stayed under 0.1%. The image was bigger by 96 MB, which ECS pulls once per host and then reuses.

> 💡 **What changed**
> 
> The same commands ran, but at a different moment. Installing packages moved from every container start to one build, so the slow and risky work happens in CI where a failure blocks a deploy, not in production where it blocks customers.

---

## 7. Common Myths

**✅ Pros**

- Reality: CMD executes nothing during docker build; it is stored as metadata.
- Reality: only the last CMD in a stage takes effect.
- Reality: RUN output is frozen into the image, so it cannot depend on runtime data.
- Reality: anyone can replace CMD by typing a command after the image name.

**❌ Cons**

- Myth: CMD runs at build time just like RUN.
- Myth: several CMD lines run one after another.
- Myth: RUN can read environment values you pass with docker run -e.
- Myth: CMD locks a container to one command forever.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Installing packages in CMD | Slow, flaky starts and untested dependency versions | Install with RUN at build time |
| Starting the server with RUN | The build hangs, because the server never exits | Start long running processes with CMD |
| Running migrations in RUN | No database exists at build time, so the build fails | Run migrations as a separate job at deploy time |
| Writing CMD in shell form | SIGTERM is lost and stops take 10 seconds | Use exec form with a JSON array |
| Adding a second CMD for a sidecar task | The first CMD is silently ignored | One process per container, or an exec wrapper script |

---

## 9. Interview Questions on This Topic

This is a favourite screening question because the answer shows whether a candidate understands build time versus run time.

| Question | What a strong answer includes |
|---|---|
| What is the difference between RUN and CMD? | Build time versus container start, layer versus metadata |
| What happens with two CMD lines? | Only the last one is used; build checks warn about it |
| How do you override CMD? | Arguments after the image name, command in Compose, args in Kubernetes |
| Why prefer exec form for CMD? | The app is PID 1 and receives SIGTERM for a clean shutdown |
| Where should npm install go? | RUN, after copying only the lock files, so the layer caches |

#### A weak answer and a strong one

> RUN runs a command and CMD also runs a command, but CMD is the main one.

> RUN executes during docker build and commits the result as a layer, so it is for installing and compiling. CMD runs nothing at build time; it stores the default command for each container start, and docker run arguments replace it. Only the last CMD counts, and I write it in exec form so the app gets SIGTERM. I once moved an npm install out of CMD into RUN and container start time dropped from about 3 minutes to 2 seconds.

The strong answer names the two moments, says what each produces, covers overrides and signals, and ends with a real result.

---

## 10. Try This Today

This takes about 15 minutes on Docker Desktop, or on a free tier Linux VM with Docker installed.

- **Build:** create a Dockerfile `FROM alpine:3.22` with `RUN date > /built-at.txt` and `CMD ["sh", "-c", "cat /built-at.txt; date"]`, then build it.
- **Run it twice:** a minute apart. The first time stays the same because RUN ran once; the second time changes because CMD runs on every start.
- **Override:** run `docker run --rm yourimage echo hello` and confirm CMD was replaced.
- **Inspect:** compare `docker history` sizes for the RUN and CMD lines.

---

## 11. Key Takeaways

- RUN executes during docker build and saves its result as an image layer.
- CMD executes nothing at build time; it stores the default command for every container start.
- Many RUN lines stack, but only the last CMD in a stage counts.
- Arguments after the image name, Compose command and Kubernetes args all replace CMD.
- Install and compile with RUN, start the process with CMD in exec form.
- Next up is **ENV vs ARG**, which explains build time and run time variables, and why neither is safe for secrets.
