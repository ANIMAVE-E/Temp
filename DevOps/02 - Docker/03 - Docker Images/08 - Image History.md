# Image History

*Docker › Docker Images*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-image-history

Meher was a DevOps engineer at a healthtech company in Hyderabad that stored patient records for about 300 clinics. The main service, `records-api`, was a Node.js app. Nobody had touched its Dockerfile in a year, and the image had quietly grown to 2.6 GB. Each of the 35 deploys a day spent about 6 minutes just pushing and pulling it, and the ECR bill for old images had crossed ₹9,000 a month.

Then a security audit came back with a worse finding. The auditor had pulled the image and found a private npm token sitting in plain text inside it. The token gave read access to the company's internal packages. Meher was asked two questions on the same morning: why is this image so big, and how did a token end up inside it?

The Dockerfile had no obvious answers. The image did. One command, `docker history`, answered both questions in under ten minutes, and this topic walks through exactly how.

![Map of this topic. A black header node reads Image History and points to a dashed box with six parts in two rows. Top row: what history shows, one row per build step. Reading the output, newest step on top. Useful flags, no trunc and format. Bottom row: finding bloat, the biggest layers first. Finding secrets, build args left behind. Interview questions, what they really ask.](../images/docker-image-history/1796022696735-718389723.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What docker history Shows

> 💡 **In one line**
> 
> `docker history` lists the build steps recorded inside a local image, newest first, with the instruction that created each step, when it ran and how much data it added.

Every Dockerfile instruction leaves a record in the image's configuration. Instructions that change files, such as `RUN`, `COPY` and `ADD`, also create a layer. Instructions that only set metadata, such as `ENV`, `WORKDIR`, `CMD` and `USER`, create a history row with size `0B`.

The command is `docker history IMAGE`, and `docker image history IMAGE` is the same thing. It reads only the local image store, so it is instant and makes no network call. If the image is not on your machine, pull it first; otherwise Docker answers with `No such image`.

> A Dockerfile tells you what someone meant to build. docker history tells you what was actually built.

---

## 2. Reading the Output Column by Column

Meher pulled the production image and ran the command. The output below is from Docker Engine 27 with BuildKit on an Ubuntu 24.04 server; your IDs, times and sizes will differ.

```bash
docker history records-api:1.0.0
```

```plaintext
IMAGE          CREATED          CREATED BY                                      SIZE      COMMENT
a2f4c6e81b39   12 minutes ago   CMD ["node" "server.js"]                        0B        buildkit.dockerfile.v0
<missing>      12 minutes ago   RUN |1 NPM_TOKEN=npm_FAKE7Qx2LmA9 /bin/sh -c…   0B        buildkit.dockerfile.v0
<missing>      12 minutes ago   RUN |1 NPM_TOKEN=npm_FAKE7Qx2LmA9 /bin/sh -c…   412MB     buildkit.dockerfile.v0
<missing>      13 minutes ago   COPY . . # buildkit                             1.13GB    buildkit.dockerfile.v0
<missing>      13 minutes ago   ARG NPM_TOKEN                                   0B        buildkit.dockerfile.v0
<missing>      13 minutes ago   WORKDIR /app                                    0B        buildkit.dockerfile.v0
<missing>      2 weeks ago      CMD ["node"]                                    0B        buildkit.dockerfile.v0
<missing>      2 weeks ago      ENTRYPOINT ["docker-entrypoint.sh"]             0B        buildkit.dockerfile.v0
...
```

| Column | What it means | What to watch for |
|---|---|---|
| IMAGE | ID of the image at that step | Usually  for every row except the top one |
| CREATED | How long ago the step ran | Base image rows are older than your own rows |
| CREATED BY | The instruction, cut to 45 characters | Use --no-trunc to read it in full |
| SIZE | Data that step added to the image | Big numbers here are where your bloat lives |
| COMMENT | Which builder wrote the row | buildkit.dockerfile.v0 means a BuildKit build |

The `<missing>` rows scare people, but they are normal. Older Docker builds saved an intermediate image for every step. BuildKit and pulled images keep only the final image, so the earlier steps have no image ID of their own. The layers are all there; they just do not have separate names.

---

## 3. Why History Reads Bottom to Top

A Dockerfile starts with `FROM` at the top. `docker history` lists the newest step first, so your last instruction is row one and the base image is at the bottom. Read it upwards to replay the Dockerfile.

![The main steps in docker history order, simplified. Top row from left to right: top, CMD, 0B, the newest step, in black. Then RUN npm ci, 412MB of packages. Then COPY . ., 1.13GB, the surprise, in yellow. An arrow goes down to the second row: WORKDIR /app, 0B, metadata only. Then bottom, the node:24 base, the oldest layers from upstream, in grey.](../images/docker-image-history/1796022697515-960141614.png)

*History puts the newest step on top and the base image at the bottom. The yellow step is where Meher's image went wrong.*

On a Linux server you can flip the order so it matches the Dockerfile. This is handy when the original Dockerfile is lost and you want an approximate version back.

```bash
docker history --format '{{.CreatedBy}}' records-api:1.0.0 | tac
```

*`tac` prints lines in reverse. On a Mac use `tail -r` instead.*

---

## 4. Flags That Make History Useful

The default view is cut short to fit a terminal. These flags turn it into a proper investigation tool.

| Flag | What it does | When to use it |
|---|---|---|
| --no-trunc | Shows full CREATED BY text and full IDs | Reading a long RUN command |
| --human=false (-H=false) | Sizes in bytes and times as timestamps | Sorting rows by size in a script |
| --format | Picks fields with a Go template | Building your own short report |
| -q, --quiet | Prints only the IDs | Rarely; most rows print  |
| --platform | Picks one platform of a multi platform image | Checking the arm64 or amd64 variant |

The fields you can use in `--format` are `.ID`, `.CreatedSince`, `.CreatedAt`, `.CreatedBy`, `.Size` and `.Comment`. Meher's favourite one liner lists the three heaviest steps.

```bash
docker history --human=false --format '{{.Size}}\t{{.CreatedBy}}' records-api:1.0.0 | sort -nr | head -3
```

*Sizes in plain bytes sort correctly with `sort -nr`.*

```plaintext
1131245568	COPY . . # buildkit
588129792	RUN /bin/sh -c set -ex;  apt-get update;  apt…
412316860	RUN |1 NPM_TOKEN=npm_FAKE7Qx2LmA9 /bin/sh -c…
```

---

## 5. Finding Bloat With History

The top row in that list was the answer to the first question. `COPY . .` added 1.13 GB, yet the actual source code was about 6 MB. The repository had no `.dockerignore`, so the build context sent everything: the developer's local `node_modules` (780 MB), the `.git` folder (290 MB) and test fixtures with sample scans.

Then Meher spotted something odd. A later row, `RUN rm -rf .git tests`, was `0B`. Somebody had tried to clean up, and it had saved nothing.

![Top row from left to right: COPY . . adds .git, 290MB. Then RUN rm -rf .git adds a whiteout, 0B, in yellow. Then the final image still ships 290MB. An arrow goes down to the second row: .dockerignore, .git never sent, in yellow. Then a black node, small layer from the very start.](../images/docker-image-history/1796022698208-599770409.png)

*Layers only ever add. Deleting in a later step hides a file but does not remove its bytes.*

Layers are stacked and read only. When a later step deletes a file, Docker records a small *whiteout* marker that hides it, but the bytes stay in the earlier layer and are still pushed and pulled. The same thing happened with `npm ci`: it deleted the copied `node_modules` and reinstalled 412 MB, so the image carried both.

> **Note**
> 
> The rule history teaches: if you download or copy something you do not want in the final image, remove it in the same RUN step, keep it out with .dockerignore, or leave it behind in an earlier stage of a multi stage build.

---

## 6. Finding Secrets in History

The second question had an uglier answer. Rows two and three in the output began with `RUN |1 NPM_TOKEN=npm_FAKE7Qx2LmA9`. When a Dockerfile declares `ARG` and a later `RUN` uses it, the build argument and its value are written into the history of that step. Anyone who can pull the image can read it.

```bash
docker history --no-trunc --format '{{.CreatedBy}}' records-api:1.0.0 | grep -i -E 'token|password|secret'
```

*A quick check every team should run on images before they leave the building.*

```dockerfile
FROM node:24
WORKDIR /app
ARG NPM_TOKEN
COPY . .
RUN echo "//registry.npmjs.org/:_authToken=${NPM_TOKEN}" > .npmrc && npm ci && rm .npmrc
RUN rm -rf .git tests
CMD ["node", "server.js"]
```

*The old Dockerfile. Deleting .npmrc in the same step kept the file out of the layer, but the ARG value still went into history.*

Running `hadolint` on that file flags it straight away with rule DL3064: potentially sensitive data should not be used in ARG or ENV. Values set with `ENV` are even worse, because they stay in the image configuration and in every container started from it.

> 💡 **Treat a leaked secret as burned**
> 
> Rebuilding the image does not un-leak a token. Old tags, CI caches and anyone who already pulled the image still have it. Meher revoked the npm token first, created a new one, and only then fixed the Dockerfile.

---

## 7. Meher's Image, Fixed Properly

The fix took one afternoon and followed a clear order.

1. **Revoke:** disable the leaked npm token and issue a new one.
2. **Ignore:** add a `.dockerignore` with `node_modules`, `.git`, `tests`, `.env` and `*.log`.
3. **Use a secret mount:** pass the `.npmrc` with BuildKit `--secret` so it never becomes an ARG or a layer.
4. **Split stages:** install production packages in a `deps` stage and copy only `node_modules` into a slim final image.
5. **Verify with history:** check sizes and search CREATED BY for secrets before pushing.
6. **Clean the registry:** delete the old leaky tags from ECR and add a lifecycle rule for untagged images.

```dockerfile
FROM node:24-slim AS deps
WORKDIR /app
COPY package.json package-lock.json ./
RUN --mount=type=secret,id=npmrc,target=/root/.npmrc npm ci --omit=dev

FROM node:24-slim
WORKDIR /app
ENV NODE_ENV=production
COPY --from=deps /app/node_modules ./node_modules
COPY . .
USER node
CMD ["node", "server.js"]
```

*The secret is mounted only while npm ci runs and is never stored in a layer or in history.*

```bash
docker build --secret id=npmrc,src="$HOME/.npmrc" -t records-api:2.0.0 .
docker history records-api:2.0.0 | head -8
```

```plaintext
IMAGE          CREATED         CREATED BY                                      SIZE      COMMENT
5b7e03d9c2a1   2 minutes ago   CMD ["node" "server.js"]                        0B        buildkit.dockerfile.v0
<missing>      2 minutes ago   USER node                                       0B        buildkit.dockerfile.v0
<missing>      2 minutes ago   COPY . . # buildkit                             6.2MB     buildkit.dockerfile.v0
<missing>      2 minutes ago   COPY /app/node_modules ./node_modules # buil…   148MB     buildkit.dockerfile.v0
<missing>      2 minutes ago   ENV NODE_ENV=production                         0B        buildkit.dockerfile.v0
<missing>      2 minutes ago   WORKDIR /app                                    0B        buildkit.dockerfile.v0
<missing>      2 weeks ago     CMD ["node"]                                    0B        buildkit.dockerfile.v0
```

No token anywhere, `COPY . .` down from 1.13 GB to 6.2 MB, and the whole image under 400 MB instead of 2.6 GB. Deploys dropped from about 6 minutes of image transfer to under one, and the auditor's finding was closed the same week.

---

## 8. Common Myths

**✅ Pros**

- Reality: deleting a file in a later step adds a whiteout; the bytes stay in the earlier layer.
- Reality:  is normal for BuildKit builds and pulled images; the layers are present.
- Reality: ARG values used by RUN steps are recorded in history and readable by anyone with the image.
- Reality: history is metadata written by the builder, so treat it as a strong clue, not proof of file contents.

**❌ Cons**

- Myth: rm -rf in a later RUN makes the image smaller.
- Myth:  rows mean the image is broken or incomplete.
- Myth: build arguments are safe for secrets because they are not in the final container.
- Myth: docker history shows every file each layer contains.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reading history top down like a Dockerfile | Steps seem to run in reverse and confuse you | Read upwards or pipe through tac |
| Skipping --no-trunc | The part of the command that matters is cut off | Use --no-trunc for any RUN you investigate |
| Cleaning up in a separate RUN | A 0B row and no size saving | Clean up in the same RUN or use stages |
| Passing tokens with ARG or ENV | Secrets visible to anyone who pulls | Use RUN --mount=type=secret |
| No .dockerignore | COPY . . ships .git and node_modules | Ignore everything the app does not need |

---

## 10. Interview Questions on This Topic

History questions usually come up in image size or image security discussions.

| Question | What a strong answer includes |
|---|---|
| What does docker history show? | Build steps newest first, instruction, age, size added, builder comment |
| Why do most rows say ? | BuildKit and pulled images keep no intermediate image IDs; layers still exist |
| Why did rm in a later step not shrink the image? | Layers are additive; a whiteout hides the file but bytes remain |
| How can a secret leak through history? | ARG values used in RUN and ENV values are recorded; use secret mounts |
| How do you find what makes an image big? | history with -H=false sorted by size, then fix context, stages, cleanup |

#### A weak answer and a strong one

> docker history shows the history of an image, like when it was created.

> docker history lists every build step in a local image, newest first, with the instruction and the size it added. I use it with --human=false and sort to find the heaviest layers, and with --no-trunc to read full RUN commands. It once showed me a 1.13 GB COPY step caused by a missing .dockerignore, and an npm token leaked through an ARG, which we replaced with a BuildKit secret mount.

The strong answer names the flags, explains the order, and links the command to two real problems it solves.

---

## 11. Try This Today

This takes about 20 minutes on any machine with Docker installed. Nothing here costs money.

- **Read an official image:** `docker pull nginx:1.27`, then `docker history nginx:1.27`. Find the biggest row and read it with `--no-trunc`.
- **Watch a useless cleanup:** build a tiny Dockerfile from `alpine:3.20` that runs `dd if=/dev/zero of=/big bs=1M count=50` in one RUN and `rm /big` in the next. Check history and `docker image ls`.
- **Fix it:** do both in one RUN, rebuild and compare the sizes.
- **Leak a fake secret:** add `ARG TOKEN` and `RUN echo done`, build with `--build-arg TOKEN=fake123`, then find it with `docker history --no-trunc`.

---

## 12. Key Takeaways

- docker history lists build steps newest first with the instruction and the size each one added.
-  rows are normal for BuildKit builds and pulled images.
- Sort by size with --human=false to find bloat fast, and use --no-trunc to read full commands.
- Deleting files in a later step never shrinks an image; clean up in the same step or use stages.
- ARG and ENV values can leak into history, so pass secrets with BuildKit secret mounts.
- Next up is **Image Inspect**, which shows the full JSON metadata of an image: its config, layers, architecture and digests.
