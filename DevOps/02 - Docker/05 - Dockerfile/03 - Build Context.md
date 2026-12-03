# Build Context

*Docker › Dockerfile*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-build-context

Trisha worked on the platform team of an OTT streaming company in Hyderabad. The company kept everything in one big monorepo: the web player, the content API, shared libraries and a folder of sample video files the QA team used for tests. The API's Dockerfile sat at the repo root, and CI ran `docker build -t content-api .` about 60 times a day.

Two problems landed in the same week. First, a developer pointed out that every CI build spent 2 minutes 40 seconds on a single line, `transferring context: 3.42GB`, before any instruction even ran. Second, a security audit pulled the API image from the internal registry, unpacked it and found `.env.production` inside, complete with a live payment gateway key. Both problems had the same root cause, and it was hiding in the last character of the build command: the dot.

![Map of this topic. At the top is a black header node, Build Context. It points to a dashed box with six parts. What the context is, the dot in docker build. Where it comes from, a folder, a Git URL or stdin. Seeing what is inside, with a quick debug build. The .dockerignore file, patterns and exceptions. The context boundary, no files from outside. And Trisha's monorepo, 3.4 GB down to 2 MB.](../images/docker-build-context/1796022789175-440442842.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Build Context Is

> 💡 **In one line**
> 
> The build context is the set of files you hand to the builder when you run docker build, usually the folder given as the last argument, and COPY and ADD can only read files from inside it.

In `docker build -t content-api .` the dot is not decoration. It is a path, and it means "use the current folder, and everything under it, as the context". The Dockerfile says what to do. The context says what files are available while doing it. They are related, but they are not the same thing.

By default Docker looks for the Dockerfile at the root of the context. You can keep it somewhere else with `-f`, for example `docker build -f docker/api.Dockerfile .`, but the context is still the dot. Moving the Dockerfile never changes which files COPY can reach.

---

## 2. Where a Context Can Come From

A local folder is the common case, but `docker build` accepts a few other sources.

| Command | Context | When it is useful |
|---|---|---|
| docker build . | The current local folder | Everyday builds |
| docker build services/api | Another local folder | One service inside a monorepo |
| docker build https://github.com/org/repo.git#main:services/api | A Git repository, branch main, subfolder services/api | Building straight from a repo without cloning first |
| docker build https://example.com/ctx.tar.gz | A remote tarball, downloaded and unpacked | Prepared build bundles |
| docker build - < Dockerfile | No context at all, only the Dockerfile from stdin | Images that never COPY local files |
| docker build -f- . | Dockerfile from stdin, local folder as context | Quick throwaway builds and scripts |

> **Note**
> 
> For a Git context, the part after `#` is `ref:subfolder`. The builder clones the repo itself, so no local files are sent at all.

---

## 3. How the Context Reaches the Builder

![Flow from top to bottom. You run docker build PATH, and PATH is the context root. The client reads .dockerignore at the context root, highlighted in yellow. It filters the file list and drops ignored paths. It sends what is left to BuildKit, also yellow. Finally, shown in black, COPY and ADD instructions can read only these files.](../images/docker-build-context/1796022790014-283965020.png)

*The .dockerignore filter runs on your machine, before anything is sent.*

- **Filtering happens first:** ignored files never leave your machine or CI runner, so they cannot slow the transfer or end up in a layer.
- **BuildKit is incremental:** on a repeat build it receives only files that changed, but the first build on a fresh CI runner sends everything that is not ignored.
- **The Dockerfile and .dockerignore are always sent:** even if you list them in .dockerignore, because the builder needs them. Listing them only stops COPY from putting them in the image.
- **A remote builder makes it worse:** with a cloud or remote BuildKit instance, every megabyte of context crosses the network.

---

## 4. Seeing What Is Inside Your Context

The fastest way to check what the builder really receives is a throwaway build that copies the whole context and lists it. The Dockerfile comes from stdin, so nothing new is written to the repo.

```bash
docker build --no-cache --progress=plain -f- . <<'EOF'
FROM busybox:1.37
COPY . /ctx
RUN du -sh /ctx /ctx/* /ctx/.[!.]* 2>/dev/null || true
EOF
```

*Copies the full filtered context into a tiny busybox image and prints the total plus the size of every top level entry, hidden ones included.*

Run at the root of Trisha's monorepo before the fix, the interesting part of the output looked like this. Your sizes will differ.

```plaintext
#5 [internal] load build context
#5 transferring context: 3.42GB 158.3s done
#5 DONE 158.4s

#7 [3/3] RUN du -sh /ctx /ctx/* /ctx/.[!.]* 2>/dev/null || true
#7 0.512 3.4G	/ctx
#7 0.518 9.8M	/ctx/libs
#7 0.913 1.1G	/ctx/node_modules
#7 0.914 4.0K	/ctx/package.json
#7 0.931 212.0M	/ctx/services
#7 0.948 1.2G	/ctx/test-media
#7 0.949 4.0K	/ctx/.env.production
#7 0.951 884.6M	/ctx/.git
#7 DONE 1.0s
```

Over 3 GB of the context was node_modules, Git history and test videos that the API never uses. Worse, a production secrets file was sitting right there for `COPY . .` to pick up. The API source itself, inside `services`, was a small slice of what got sent.

---

## 5. The .dockerignore File

A file named `.dockerignore` at the root of the context lists paths to leave out, one pattern per line. The syntax will feel like .gitignore, but it follows Go's file path matching with a few extras.

```plaintext
.git
node_modules
**/node_modules
.env
.env.*
!.env.example
coverage
test-media
**/*.mp4
*.log
Dockerfile
.dockerignore
```

*Trisha's .dockerignore for the API. Each line is a pattern relative to the context root.*

| Pattern | What it matches |
|---|---|
| node_modules | node_modules at the context root only |
| **/node_modules | node_modules at any depth |
| .env.* | files such as .env.production and .env.staging at the root |
| !.env.example | an exception: keep this file even though .env.* matched it |
| **/*.mp4 | every .mp4 file in any folder |
| *.log | log files at the root only, not in subfolders |

- **Order matters:** the last matching line wins, so put `!` exceptions after the broader rule.
- **Root only by default:** a plain name matches only at the context root. Use `**/` to match at any depth.
- **One file per Dockerfile:** with BuildKit, a file named after the Dockerfile, such as `api.Dockerfile.dockerignore` next to `api.Dockerfile`, takes priority over the root .dockerignore.

> 💡 **Ignore is not a secrets strategy**
> 
> A .dockerignore keeps secrets out of new images, but any image already pushed with a secret inside still has it in a layer. Trisha rotated the payment gateway key the same day, because removing a file from future builds does not remove it from old ones.

---

## 6. The Context Boundary

The API needed code from `libs/shared`, so the obvious idea was to build from `services/api` and copy the library with a relative path. It fails.

```plaintext
 => ERROR [3/6] COPY ../../libs/shared ./shared                         0.0s
------
 > [3/6] COPY ../../libs/shared ./shared:
------
ERROR: failed to build: failed to solve: failed to compute cache key: failed to calculate checksum of ref 1f0c6e2a…: "/libs/shared": not found
```

*Output trimmed; the exact wording varies by Docker version.*

BuildKit treats the context root as `/`, so `../..` simply stops at the root and it looks for `/libs/shared` inside `services/api`. Files outside the context do not exist as far as the build is concerned. This is deliberate: a Dockerfile must never be able to read your home folder or SSH keys. There are two clean ways around it.

- **Widen the context and narrow with ignore:** build from the repo root with `-f services/api/Dockerfile .` and use the Dockerfile specific ignore file to exclude everything the API does not need.
- **Add a named context:** keep `services/api` as the main context and pass the library as a second, named context.

![A named context example. On the top row are two inputs side by side: the main context, the services/api folder, in white, and a named context called shared, the libs/shared folder, in yellow. Both point to the Dockerfile, which uses COPY . . for the main context and COPY --from=shared for the library. The Dockerfile produces the image content-api:2.0, shown in black, containing the app plus the shared library.](../images/docker-build-context/1796022790732-242812874.png)

*Named contexts let one build read from two folders without sending the whole repo.*

```bash
cd services/api
docker build --build-context shared=../../libs/shared -t content-api:2.0 .
```

*The flag names a second context. Run from services/api, so the main context stays small.*

```dockerfile
FROM node:24-alpine
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev
COPY --from=shared . ./shared
COPY . .
USER node
CMD ["node", "src/server.js"]
```

*COPY --from=shared reads from the named context instead of from an earlier build stage.*

In GitHub Actions, `docker/build-push-action` takes the same thing through its `build-contexts` input, so the CI build matches the local one.

---

## 7. Trisha's Monorepo, Fixed Properly

1. **Measure first:** run the debug build and note the context size and the biggest folders.
2. **Shrink the context:** build from `services/api` instead of the repo root.
3. **Add .dockerignore:** exclude Git history, node_modules, test media, logs and every .env file except the example.
4. **Bring in shared code properly:** pass `libs/shared` as a named context.
5. **Rotate the leaked key** and delete the old image tags from the registry.
6. **Guard it in CI:** fail the build if the transferring context line ever reports more than 50 MB.

|  | Before | After |
|---|---|---|
| Context size | 3.42 GB | 2.1 MB |
| Context transfer on a fresh runner | about 158 s | under 1 s |
| Total CI build time | about 9 min | about 3 min |
| .env.production inside the image | Yes | No |

Sixty builds a day each saved over two and a half minutes, and the next security audit found no secrets in any API image. All of it came from respecting what the dot means.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running docker build . from the home folder or repo root | Gigabytes are sent and builds crawl | Build from the smallest folder that has what you need |
| No .dockerignore at all | node_modules, .git and secrets reach the builder | Add one with the first Dockerfile, every time |
| COPY ../something | Build fails with not found | Widen the context or use a named context |
| Putting .dockerignore next to the Dockerfile in a subfolder | It is ignored when the context is elsewhere | Put it at the context root or use NAME.Dockerfile.dockerignore |
| Treating .dockerignore as secret removal | Old images still contain the secret | Rotate the secret and remove old tags |

---

## 9. Common Myths

**✅ Pros**

- Reality: the context is a whole folder or source, not just the Dockerfile.
- Reality: -f moves the Dockerfile, but COPY still reads only from the context.
- Reality: ignored files never leave your machine, so they cannot slow the build or leak into it.
- Reality: a context can be a local folder, a Git URL, a tarball or nothing at all.

**❌ Cons**

- Myth: Docker only sends the Dockerfile to the builder.
- Myth: putting the Dockerfile in a parent folder lets COPY reach parent folders.
- Myth: .dockerignore only matters for image size, not for speed or security.
- Myth: you always need a local folder to run docker build.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the build context? | The files sent to the builder, usually the PATH argument; COPY and ADD can only read from it |
| Why can't COPY ../file work? | The context root acts as /, paths cannot escape it, by design for security |
| How do you speed up a slow context transfer? | Smaller context folder, .dockerignore, measure with a debug build |
| How do you share code across services in a monorepo? | Build from root with a Dockerfile specific ignore, or use --build-context named contexts |
| Does .dockerignore remove secrets from images? | Only from new builds; rotate the secret and remove old images |

#### A weak answer and a strong one

> The build context is the folder where the Dockerfile is.

> The build context is the set of files given to BuildKit, normally the path at the end of docker build. The client filters it with .dockerignore and sends the rest, and COPY can only read from it, so ../ paths fail. In a monorepo I cut our context from 3.4 GB to 2 MB by building from the service folder, adding a strict .dockerignore and passing a shared library with --build-context, which also kept an .env file out of the image.

The weak answer confuses the context with the Dockerfile location. The strong one explains filtering, the boundary and a real fix with numbers.

---

## 11. Try This Today

Free and about 20 minutes on Docker Desktop, Docker Engine or Play with Docker.

- **Make a heavy folder:** create a project folder, add a small app, then `mkdir junk && dd if=/dev/zero of=junk/big.bin bs=1M count=500` and an `.env` file with a fake secret.
- **Measure:** run the debug build from section 4 and note the transferring context size and the files listed.
- **Ignore:** add `junk` and `.env` to .dockerignore, rerun and compare.
- **Hit the boundary:** add `COPY ../somefile .` to a Dockerfile and read the error, then fix it with `--build-context`.

---

## 12. Key Takeaways

- The build context is the set of files handed to the builder, usually the path at the end of docker build.
- COPY and ADD can only read from the context, and paths cannot escape its root.
- A .dockerignore at the context root filters files on your machine before anything is sent.
- Build from the smallest folder you can, and use named contexts for shared code in monorepos.
- Ignoring a secret protects future images only; rotate anything that was already pushed.
- Next up is **FROM**, which looks at choosing and pinning the base image that every Dockerfile starts from.
