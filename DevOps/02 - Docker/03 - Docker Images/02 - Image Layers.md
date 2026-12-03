# Image Layers

*Docker › Docker Images*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-image-layers

Kriti was the only DevOps engineer at a B2B SaaS company in Hyderabad with 14 developers. Their Node.js API was built into a Docker image on GitHub Actions for every pull request, and every build took around 9 minutes. Developers pushed about 40 times a day, so the team spent six hours of runner time daily just waiting. The paid runner minutes were costing roughly ₹18,000 a month, and the image pushed to Amazon ECR on every merge was 1.6 GB.

The annoying part was that most commits changed two or three lines of JavaScript. Kriti could not understand why a one line change made Docker reinstall every npm package from scratch, or why adding `npm cache clean` at the end of the Dockerfile did not make the image any smaller. Both answers turned out to live in one idea: image layers. This lesson follows Kriti from that confusion to a 70 second build.

![Map of this topic. At the top is the header Image Layers. Below it six parts: what a layer is, one set of file changes. How layers stack, the overlay file system. Seeing layers with docker history. Copy on write, why deletes do not shrink an image. Layer caching, where order decides speed. And Kriti's slow builds together with interview questions.](../images/docker-image-layers/1796022573972-144301324.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Image Layer Is

> 💡 **In one line**
> 
> An image layer is a read only set of file system changes, files added, changed or deleted, produced by one build step, and an image is an ordered stack of these layers seen together as one file system.

When Docker builds a Dockerfile, each instruction that touches files records *only what changed* compared to the layer before it. `FROM node:22-slim` brings the base image's layers. `COPY package.json` adds a layer with one or two small files. `RUN npm ci` adds a layer holding the new `node_modules` folder. Each layer is stored as a compressed tar archive and identified by the `sha256` hash of its content.

Because layers are identified by content, two images that share the same base layers store those layers only once on disk and in the registry. Ten services built on `node:22-slim` do not keep ten copies of Node.js.

> A layer is a diff, not a copy. The image is the sum of all the diffs, stacked in order.

---

## 2. How Layers Stack Into One File System

A running container needs to see one normal looking file system with `/usr`, `/etc` and `/app`. Docker builds that view with a **union file system**, which on Linux today is **OverlayFS**. The image layers are the read only lower directories, a fresh writable directory is added on top for the container, and the kernel merges them into one view.

![A stack drawn from top to bottom. At the top, in black, the merged view, what the container sees. Below it, in yellow, the writable layer, the upperdir, one per container. Below that, layer 3, COPY dot dot, holding your application code. Then layer 2, RUN npm ci, holding node_modules. At the bottom, layer 1, the base image node:22-slim files.](../images/docker-image-layers/1796022575420-800358720.png)

*Read only image layers at the bottom, one writable layer per container on top, merged into a single view.*

- **Lower layers:** the image layers, read only and shared by every container from that image.
- **Upper layer:** the container's own writable layer. All new and changed files land here.
- **Merged view:** what processes inside the container see. If the same path exists in several layers, the top most one wins.

You can see which storage driver your engine uses. Depending on your Docker version and setup it prints `overlay2` (the classic image store) or `overlayfs` (the containerd image store, the default on fresh installs of recent Docker versions). Both rely on the same kernel OverlayFS.

```bash
docker info --format '{{.Driver}}'
```

*Prints the storage driver. This one is from Kriti's CI runner, an Ubuntu 24.04 server whose Docker setup still uses the classic image store.*

```plaintext
overlay2
```

---

## 3. Seeing Layers With docker history

This was Kriti's original Dockerfile. It looks harmless.

```dockerfile
FROM node:22-slim
WORKDIR /app
COPY . .
RUN npm ci
RUN npm cache clean --force
EXPOSE 3000
CMD ["node", "server.js"]
```

*The slow, heavy version. Every problem in it is about layers.*

```bash
docker history --format 'table {{.CreatedBy}}\t{{.Size}}' billing-api:slow | head -9
```

*`docker history` lists layers newest first, with the step that created each one and its size.*

```plaintext
CREATED BY                                      SIZE
CMD ["node" "server.js"]                        0B
EXPOSE map[3000/tcp:{}]                         0B
RUN /bin/sh -c npm cache clean --force # bui…   4.1kB
RUN /bin/sh -c npm ci # buildkit                611MB
COPY . . # buildkit                             812MB
WORKDIR /app                                    0B
CMD ["node"]                                    0B
ENTRYPOINT ["docker-entrypoint.sh"]             0B
```

This output is from Kriti's MacBook with Docker Desktop; your sizes will differ. Three things jump out. `COPY . .` is 812 MB because there was no `.dockerignore`, so the laptop's own `node_modules` and the whole `.git` folder went into the image. `npm ci` added 611 MB, of which about 180 MB was npm's download cache. And the cleanup layer is only 4.1 kB, because it saved nothing. Lines with 0B are metadata steps; the base image's own layers sit further down the list.

---

## 4. Which Instructions Create Layers

| Instruction | Creates a file layer? | What it stores |
|---|---|---|
| FROM | Brings in the base image's layers | Everything the base image contains |
| RUN | Yes | Files the command added, changed or deleted |
| COPY and ADD | Yes | The copied files |
| WORKDIR | Yes, if it creates the folder (often 0B) | An empty directory |
| ENV, LABEL, EXPOSE, USER | No | Settings in the image config |
| CMD and ENTRYPOINT | No | The start command in the config |

This is why Docker experts care so much about `RUN` and `COPY`. They are the lines that add weight and the lines that decide whether the cache can be reused.

---

## 5. Copy on Write and Why Deletes Do Not Shrink Images

Layers are read only. So what happens when a later step deletes a file that an earlier layer added? Docker cannot edit the earlier layer. Instead the new layer records a tiny marker called a **whiteout** that says "hide this path". The file disappears from the merged view, but its bytes are still inside the old layer, still pulled, still pushed and still stored.

That is exactly what happened to Kriti's `npm cache clean --force`. The 180 MB cache was written in the `npm ci` layer. Cleaning it in the next `RUN` only added whiteouts worth 4.1 kB.

The same rule applies inside a running container. When a process changes a file from a lower layer, OverlayFS first **copies the whole file up** into the writable layer and changes the copy. This is called *copy on write*. It is fast for small config files and slow for a 2 GB database file, which is one reason data belongs in volumes, not in the container layer.

> **Note**
> 
> To really save space, create and delete temporary files in the same RUN instruction, for example `RUN npm ci --omit=dev && npm cache clean --force`. Then the cache never lands in any layer.

---

## 6. Layer Caching: Order Decides Speed

BuildKit, the builder inside Docker, keeps every layer it builds. On the next build it walks the Dockerfile from the top and asks one question per line.

![A decision flow from top to bottom. The next Dockerfile line, such as FROM, COPY or RUN, goes to a yellow question: same line and same inputs, meaning the same files and the same parent layer? If yes, the result is CACHED, reuse the layer. If no, rebuild this layer and run the step again, which leads to a black box: every later layer rebuilds too.](../images/docker-image-layers/1796022576112-637666141.png)

*One changed line invalidates its own layer and every layer after it.*

For `COPY`, the inputs are the checksums of the copied files. In Kriti's Dockerfile, `COPY . .` came before `npm ci`. Any change to any file, even a README, changed that layer, so `npm ci` ran again on every single build. The fix is to copy the files that rarely change first.

```dockerfile
FROM node:22-slim
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force
COPY . .
EXPOSE 3000
CMD ["node", "server.js"]
```

*Dependencies first, code last, cleanup in the same RUN.*

```plaintext
node_modules
.git
.env
*.log
coverage
```

*.dockerignore in the project root, so local junk and secrets never reach the build.*

Now a code only change rebuilds just the last layer. A rebuild after editing one file looks like this on Kriti's runner:

```plaintext
 => [internal] load build context                                0.2s
 => => transferring context: 48.31kB                              0.0s
 => [1/5] FROM docker.io/library/node:22-slim@sha256:6c51...       0.0s
 => CACHED [2/5] WORKDIR /app                                     0.0s
 => CACHED [3/5] COPY package.json package-lock.json ./           0.0s
 => CACHED [4/5] RUN npm ci --omit=dev && npm cache clean --force 0.0s
 => [5/5] COPY . .                                                0.1s
 => exporting to image                                            0.4s
```

Notice the build context dropped to 48 kB because `.dockerignore` keeps `node_modules` and `.git` out. On CI runners that start empty, the cache has to be saved and restored too, for example with `docker/build-push-action` and `cache-from: type=gha` on GitHub Actions.

---

## 7. Kriti's Build, Fixed

Kriti made the change in one afternoon and measured before and after on the same pipeline.

1. **Measure:** ran `docker history` on the old image and listed the three largest layers.
2. **Add .dockerignore:** removed `node_modules`, `.git`, logs and `.env` from the build context.
3. **Reorder:** copied `package.json` and `package-lock.json` before the source code.
4. **Clean in the same layer:** joined `npm ci --omit=dev` and `npm cache clean --force` into one `RUN`.
5. **Persist the cache in CI:** enabled the GitHub Actions cache backend for BuildKit.
6. **Measure again:** image down from 1.6 GB to 310 MB, code only builds down from 9 minutes to about 70 seconds.

> 💡 **What changed**
> 
> No new tool and no bigger runner. Kriti only changed the order of lines and where files were deleted. Layers were always there; once Kriti read them with docker history and planned the Dockerfile around the cache, the monthly runner bill fell from about ₹18,000 to under ₹4,000.

---

## 8. Common Myths

**✅ Pros**

- Reality: deleting files in a later layer hides them but keeps their bytes in the image.
- Reality: fewer layers matter less than putting slow, rarely changing steps first.
- Reality: identical layers are stored once and shared between images and containers.
- Reality: ENV, EXPOSE and CMD change only the config and add no file layer.

**❌ Cons**

- Myth: a cleanup RUN at the end of the Dockerfile makes the image smaller.
- Myth: squeezing everything into one giant RUN is always best.
- Myth: every image keeps its own private copy of the base image.
- Myth: every Dockerfile line adds megabytes to the image.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| COPY . . before installing dependencies | Every code change reinstalls all packages | Copy lock files first, install, then copy code |
| No .dockerignore | node_modules, .git and .env end up in the image | Add a .dockerignore before the first build |
| Deleting files in a separate RUN | Image size does not drop at all | Create and delete in the same RUN |
| Writing big data into the container layer | Slow copy up and data lost with the container | Use volumes for databases and uploads |
| Putting secrets in a layer then deleting them | The secret is still readable in the old layer | Use build secrets or runtime env, never COPY them |

---

## 10. Interview Questions on This Topic

Layer questions separate people who have used Docker from people who have only read about it.

| Question | What a strong answer includes |
|---|---|
| What is an image layer? | Read only diff of file changes from one step, content addressed, stacked in order |
| How does a container see one file system? | OverlayFS merges read only lower layers with one writable upper layer |
| Why does deleting a file not shrink an image? | Whiteouts hide it; bytes stay in the earlier layer |
| How does build caching work? | Line by line, same instruction and inputs reuse the layer; one miss rebuilds all later layers |
| How would you speed up a slow Docker build? | Lock files first, .dockerignore, clean in same RUN, persist cache in CI |

#### A weak answer and a strong one

> Every line in the Dockerfile makes a layer, and layers are cached so builds are faster.

> Each RUN, COPY or ADD step stores only the files it changed as a read only, content addressed layer, and OverlayFS stacks them under one writable layer per container. BuildKit reuses a layer when the instruction and its inputs match, but one miss rebuilds everything after it. So I copy package-lock.json and install before copying source, clean caches in the same RUN because a later delete only adds a whiteout, and keep .git and node_modules out with .dockerignore. That took one of our builds from 9 minutes to about 70 seconds.

The strong answer explains the mechanism, names the trap with deletes and backs it with a measured result.

---

## 11. Try This Today

This takes about 20 minutes on Docker Desktop, a Linux VM or the free Play with Docker lab.

- **Build the slow way:** make a tiny Node project with `npm init -y` and one dependency, use the first Dockerfile above, and build it as `layers:slow`.
- **Read the layers:** run `docker history layers:slow` and find the biggest layer.
- **Prove deletes do not shrink:** add `RUN dd if=/dev/zero of=/big bs=1M count=100` then `RUN rm /big`, rebuild and compare `docker image ls` sizes.
- **Fix the order:** switch to the second Dockerfile plus a `.dockerignore`, build twice, change one line of code, build again and look for CACHED in the output.
- **Clean up:** `docker image rm layers:slow layers:fast` and `docker builder prune`.

---

## 12. Key Takeaways

- An image layer is a read only diff of file changes from one build step, identified by its content hash.
- OverlayFS stacks image layers under one writable layer per container and shows a merged view.
- Deleting a file in a later layer only hides it; create and clean up in the same RUN.
- The build cache works top down, and one changed line rebuilds every layer after it.
- Copy lock files and install dependencies before copying source code, and always use .dockerignore.
- Next up is **Base Image**, which covers the FROM line, how to choose between full, slim, Alpine and distroless bases, and why that choice drives size and security.
