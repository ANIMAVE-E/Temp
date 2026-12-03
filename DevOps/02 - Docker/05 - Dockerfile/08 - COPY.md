# COPY

*Docker › Dockerfile*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-copy

Siddhant joined an edtech company in Hyderabad as its second DevOps engineer. The main product was a Node.js API serving around 2 lakh students, built into a Docker image on a self hosted GitHub Actions runner about 40 times a day. Every build took close to seven minutes, even when a developer changed one line in one file. That was more than four hours of runner time a day, and developers had started batching changes just to avoid the wait.

Then the security team ran an image scan before a school partnership audit. The 1.4 GB image in the registry contained the whole `.git` folder, a `node_modules` folder from someone's laptop and, worst of all, a `.env` file with the production MongoDB password. Anyone with pull access could read it. All three problems came from one line near the top of the Dockerfile: `COPY . .`.

![Map of this topic. At the top is a black header node, COPY. Below it, a dashed box holds six parts in two rows. Top row: context to image, what COPY really reads. Paths and slashes, where files land. Build cache, order decides speed. Bottom row: ownership and stages, chown, chmod and from. The dockerignore file, keep junk and secrets out. And interview questions, what they really ask.](../images/docker-copy/1796022665020-667465182.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What COPY Does

> 💡 **In one line**
> 
> COPY takes files and folders from the build context, or from an earlier build stage, and writes them into the image at a path you choose, creating a new layer.

`COPY` is how your application gets into the image. It does only that one job, which is exactly why it is the recommended way to add files. The next topic covers `ADD`, which does extra things like unpacking archives, and that extra behaviour is why most teams avoid it for ordinary files.

```dockerfile
COPY package.json /app/
COPY src/ /app/src/
COPY ["config files/app.json", "/app/config/"]
```

*The basic forms. Use the JSON array form only when a path contains spaces.*

The key word is **build context**. COPY cannot read anything on your machine directly. It can only read the folder you passed to `docker build`, usually `.`, after the `.dockerignore` filter has run. That is also why `COPY ../shared /app/shared` fails: anything outside the context does not exist for the builder.

![How files reach the image, in two rows. Top row: a white node, project folder, with code, node_modules, .git and .env, goes to a yellow node, the dockerignore file, which drops what is listed, and then to a white node, build context, sent to BuildKit. Bottom row: a yellow node, COPY instruction, picks files from the context, and leads to a black node, new image layer, with the files at the destination.](../images/docker-copy/1796022666188-784300807.png)

*COPY only sees what survives .dockerignore and gets sent as the build context.*

---

## 2. Where Files Land: Paths and Trailing Slashes

Most COPY surprises are path surprises. A relative destination is relative to `WORKDIR`, and a missing destination folder is created for you. The rest depends on slashes and on whether the source is a file or a folder.

| Instruction | What you get | Why |
|---|---|---|
| COPY src/ /app/src/ | /app/src/index.ts and friends | Contents of src go into /app/src |
| COPY src /app/ | /app/index.ts, no src folder | A folder source copies its contents, not the folder itself |
| COPY app.js /app/ | /app/app.js | Trailing slash means a directory |
| COPY app.js /app | A file named /app, if /app does not already exist | No trailing slash means a file path |
| COPY a.json b.json /app | Build error | Several sources need a destination ending in / |
| COPY package*.json ./ | package.json and package-lock.json | Wildcards follow Go filepath.Match rules |

The second row catches almost everyone once. If you want the folder name kept, put it in the destination: `COPY src/ ./src/`.

> **Note**
> 
> A habit that prevents most path bugs: set WORKDIR once, then always end directory destinations with a slash, like ./ or ./src/.

---

## 3. .dockerignore: Deciding What COPY Can See

A `.dockerignore` file sits next to the Dockerfile and lists paths to leave out of the build context. Without it, `COPY . .` really means everything.

```plaintext
.git
node_modules
dist
coverage
.env
.env.*
*.log
```

*Siddhant's .dockerignore. Each line is a pattern; a line starting with ! adds a file back.*

- **.git:** often hundreds of MB, and it changes on every commit, which breaks the cache for COPY . .
- **node_modules and dist:** should be built inside the image for the right OS, not copied from a Mac.
- **.env files:** secrets never belong in an image. Pass them at run time instead.
- **Logs and coverage:** noise that only makes the context bigger.

The difference shows up in the very first line of the build output. These are from Siddhant's runner, before and after adding the file:

```plaintext
before
 => [internal] load build context                              41.8s
 => => transferring context: 1.12GB                             41.6s

after
 => [internal] load build context                               0.2s
 => => transferring context: 2.31MB                              0.1s
```

> 💡 **Deleting a secret later does not help**
> 
> If a COPY puts .env into one layer and a later RUN rm .env removes it, the file is still inside the earlier layer and anyone can extract it with docker save. Keep secrets out of the context, and rotate any secret that was ever in an image.

---

## 4. COPY and the Build Cache

For most instructions, Docker reuses a cached layer when the instruction text is the same. COPY is different: BuildKit also computes a checksum of the files being copied. If any copied file changes, that COPY misses the cache, and so does every step after it. File timestamps are ignored, only content and metadata like permissions count.

![Cache decision for a COPY step. A white node, COPY package files, where BuildKit checksums them, leads to a yellow node, checksums changed, compared with the last build. If no, a black node, CACHED, npm ci reused in 0 seconds. If yes, a white node, cache miss, npm ci runs again, which leads to a grey node, every later step also rebuilds.](../images/docker-copy/1796022666895-863318770.png)

*A cache miss on one COPY rebuilds everything below it, so the order of COPY lines decides build speed.*

That explains Siddhant's seven minute builds. With `COPY . .` before `npm ci`, any change to any file invalidated the dependency install. The fix is to copy the files that change rarely first, install, and only then copy the code.

```dockerfile
FROM node:22-alpine
WORKDIR /app
COPY . .
RUN npm ci && npm run build
CMD ["node", "dist/server.js"]
```

*Before: one code change reinstalls every dependency.*

```dockerfile
FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY tsconfig.json ./
COPY src/ ./src/
RUN npm run build

FROM node:22-alpine
ENV NODE_ENV=production
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force
COPY --from=build --chown=1000:1000 /app/dist ./dist
USER 1000
EXPOSE 3000
CMD ["node", "dist/server.js"]
```

*After: dependencies first, code last, and a second stage that only takes the built output. hadolint reports nothing on it.*

Here is a rebuild on the runner after a developer changed one file in `src/`. Your timings will differ.

```plaintext
 => CACHED [build 2/7] WORKDIR /app                                   0.0s
 => CACHED [build 3/7] COPY package.json package-lock.json ./         0.0s
 => CACHED [build 4/7] RUN npm ci                                     0.0s
 => CACHED [build 5/7] COPY tsconfig.json ./                          0.0s
 => [build 6/7] COPY src/ ./src/                                      0.1s
 => [build 7/7] RUN npm run build                                    14.2s
 => CACHED [stage-1 3/5] COPY package.json package-lock.json ./       0.0s
 => CACHED [stage-1 4/5] RUN npm ci --omit=dev && npm cache clean     0.0s
 => [stage-1 5/5] COPY --from=build --chown=1000:1000 /app/dist ./dist  0.1s
```

---

## 5. Ownership, Permissions and Copying Between Stages

COPY has a few flags that matter in real Dockerfiles.

| Flag | What it does | Example |
|---|---|---|
| --chown=user:group | Sets the owner of copied files; default is root (UID 0) | COPY --chown=1000:1000 dist ./dist |
| --chmod=mode | Sets permissions at copy time | COPY --chmod=0755 start.sh /usr/local/bin/ |
| --from=stage | Copies from an earlier build stage or another image | COPY --from=build /app/dist ./dist |
| --link | Puts the files in an independent layer so cache survives base image changes | COPY --link --from=build /app/dist ./dist |

Two details save real space. First, set ownership with `--chown` instead of a later `RUN chown -R`. The RUN version writes a second copy of every file into a new layer, which can double the size of that folder in the image. Second, `--from` also accepts an image name, so `COPY --from=nginx:1.27-alpine /etc/nginx/nginx.conf /tmp/` works without a stage of your own.

In the official Node images the `node` user has UID 1000. Using the number rather than the name helps Kubernetes, because `runAsNonRoot` can only verify a numeric user.

```bash
docker history --format '{{.Size}}\t{{.CreatedBy}}' registry.example.in/api:2.0 | head -6
```

```plaintext
0B      CMD ["node" "dist/server.js"]
0B      EXPOSE map[3000/tcp:{}]
0B      USER 1000
3.9MB   COPY /app/dist ./dist # buildkit
48.2MB  RUN /bin/sh -c npm ci --omit=dev && npm cache clean --force # buildkit
412kB   COPY package.json package-lock.json ./ # buildkit
```

*Top layers of the new image. The compiled code is only 3.9 MB.*

---

## 6. Common Myths

**✅ Pros**

- Reality: COPY reads only the build context after .dockerignore, never your whole disk.
- Reality: a folder source copies its contents, so you name the folder in the destination.
- Reality: a file removed in a later layer still lives in the earlier one.
- Reality: COPY is cached by file checksums, so order matters more than anything else.

**❌ Cons**

- Myth: COPY can pull files from anywhere on the build machine.
- Myth: COPY src /app/ creates /app/src.
- Myth: RUN rm .env after COPY removes the secret from the image.
- Myth: Docker caches COPY only by the instruction text.

---

## 7. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| COPY . . before installing dependencies | Every code change reinstalls everything | Copy lock files, install, then copy code |
| No .dockerignore | Huge context, .git and secrets in the image | Ignore .git, node_modules, .env and logs |
| COPY ../shared ./shared | Build fails, path is outside the context | Move the build context up or restructure |
| RUN chown -R after COPY | Files are duplicated in a new layer | Use COPY --chown |
| Copying node_modules from a Mac | Native modules built for the wrong OS crash | Run npm ci inside the image |
| Destination without a trailing slash | File written as /app instead of /app/app.js | End directory paths with / |

---

## 8. Interview Questions on This Topic

COPY questions usually test whether you understand the build context and caching.

| Question | What a strong answer includes |
|---|---|
| COPY vs ADD? | COPY only copies; ADD also extracts local tar files and fetches URLs; prefer COPY |
| Why copy package.json first? | Layer cache by file checksum, dependencies change less often than code |
| What is the build context? | The folder sent to the builder, filtered by .dockerignore; COPY sees nothing else |
| How do you keep secrets out of images? | .dockerignore, runtime env or secret mounts, never COPY then rm |
| What does COPY --from do? | Copies from an earlier stage or image, the core of multi stage builds |

#### A weak answer and a strong one

> COPY copies files from the computer into the Docker image so the app can run.

> COPY takes files from the build context, which is the folder sent to BuildKit after .dockerignore, and writes them as a new layer. It is cached by a checksum of the files, so I copy package.json and the lock file first, run npm ci, and copy source code last. On my last project that took a one line change rebuild from about seven minutes to under a minute. I also use COPY --from in multi stage builds so the final image only has the compiled output, and I keep .env files out with .dockerignore.

The strong answer defines the build context, explains the cache with a measured result and mentions multi stage builds and secrets. Each part invites a follow up the candidate can answer.

---

## 9. Siddhant's Fix, Step by Step

1. **Rotate first:** change the MongoDB password that had leaked, and delete the old image tags from the registry.
2. **Add .dockerignore:** the context dropped from 1.12 GB to 2.31 MB.
3. **Reorder COPY:** lock files, then `npm ci`, then source code.
4. **Split into two stages:** build with dev dependencies, ship only `dist` and production dependencies.
5. **Fix ownership:** `COPY --chown=1000:1000` and `USER 1000` so the app does not run as root.
6. **Check the result:** `docker history` and an image scan in CI on every build.

The next week the numbers spoke for themselves. A typical rebuild after a code change took about 40 seconds instead of seven minutes, the image shrank from 1.4 GB to 214 MB, and the scan found no secrets. Runner time fell from more than four hours a day to under 30 minutes.

---

## 10. Try This Today

About 20 minutes on Docker Desktop or a free tier Ubuntu instance.

- **Create a tiny project:** `npm init -y`, a `src/index.js` that prints a line, and a large dummy file with `head -c 200000000 /dev/zero > big.bin`.
- **Build with COPY . .:** and note the "transferring context" size in the output.
- **Add .dockerignore:** with `big.bin` and `node_modules`, rebuild and compare the size.
- **Test the cache:** change only `src/index.js` and rebuild once with `COPY . .` first and once with `COPY package*.json ./` first.
- **Test the slash rule:** try `COPY src /app/` and run `docker run --rm image ls /app` to see where the files went.

---

## 11. Key Takeaways

- COPY reads only the build context, which is your folder after .dockerignore.
- A folder source copies its contents; end directory destinations with a slash.
- COPY is cached by file checksums, so copy rarely changing files first and source code last.
- Use --chown and --chmod at copy time, and --from to take only build output from earlier stages.
- Never let secrets reach the context; removing them in a later layer does not erase them.
- Next up is **ADD**, which covers what ADD does beyond COPY, such as unpacking archives and fetching URLs, and when that is actually worth using.
