# Image Size Optimization

*Docker › Docker Performance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-image-size-optimization

Kartik ran DevOps for a hyperlocal delivery startup in Hyderabad. The order tracking API, written in TypeScript, ran on an EKS cluster that scaled from 4 to 14 nodes every evening when the 7 PM dinner rush began. One Friday the rush came early because of a cricket match, and for about three minutes riders saw a spinning wheel instead of their next pickup. Support got 1,100 tickets in an hour.

The post mortem found nothing wrong with the code. The autoscaler had added nodes on time, but each new node spent 48 seconds just pulling the tracking image before a single pod could start. The image was 1.42 GB. The same report showed the ECR repository holding 640 GB of old tags and a Trivy scan listing 870 known vulnerabilities, most of them in compilers and image libraries the API never touched.

Kartik's manager asked a simple question: "Why is a 2 MB TypeScript app shipping a gigabyte?"

![Map of this topic. A black header node labelled Image Size Optimization points to a dashed box with six parts. Top row: why size costs you, pull time, storage and CVEs, in yellow. Measure first, history and registry size. Slimmer base, less junk, slim tags and .dockerignore. Bottom row: multi-stage build, ship only the runtime, in yellow. Layer order, pull only what changed. Interview questions, what they really ask, in grey.](../images/docker-image-size-optimization/1796028352125-967676598.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Image Size Optimization Means

> 💡 **In one line**
> 
> Image size optimization means removing everything from a container image that the app does not need at run time, so the image builds, pushes, pulls and starts faster, costs less to store and carries fewer packages that can have vulnerabilities.

Most of a fat image is not your app. It is a full operating system, compilers used once during the build, development dependencies, test files and whatever happened to sit in the project folder. Optimization is the habit of asking, for every megabyte, "does the running container need this?"

This is a performance topic as much as a tidiness one. Size shows up as seconds during scale out, minutes in CI and rupees on the registry bill.

---

## 2. Where Size Costs You Time and Money

| Where | What a fat image does | Why it matters |
|---|---|---|
| New cluster nodes | Every node pulls the full image before the first pod starts | Slow scale out exactly when traffic spikes |
| CI pipelines | Every build pushes changed layers and often pulls the base | Longer pipelines, more runner minutes |
| Registry storage | Every tag keeps its unique layers | ECR bills per GB per month for stored data |
| Security scans | More packages means more CVEs to triage | Teams waste days on packages the app never loads |
| Network transfer | Pulls across regions or the internet cost bandwidth | Data transfer charges and slow edge sites |

> **Note**
> 
> A node only pulls layers it does not already have. That is why size and layer order work together, as section 7 shows.

---

## 3. Measure Before You Cut

Start with numbers. The outputs below are from Docker Engine 27 on an Ubuntu 24.04 build server using the classic image store; your sizes will differ. Docker Desktop with the containerd store can show both disk usage and content size.

```bash
docker image ls kartik/track-api --format 'table {{.Repository}}\t{{.Tag}}\t{{.Size}}'
```

```plaintext
REPOSITORY         TAG       SIZE
kartik/track-api   fat       1.42GB
```

`docker history` shows which instruction added how much. The newest layers are at the top.

```bash
docker history --format 'table {{.Size}}\t{{.CreatedBy}}' kartik/track-api:fat | head -7
```

```plaintext
SIZE      CREATED BY
0B        CMD ["npm" "start"]
0B        EXPOSE map[3000/tcp:{}]
18.4MB    RUN /bin/sh -c npm run build # buildkit
236MB     RUN /bin/sh -c npm install # buildkit
96.3MB    COPY . . # buildkit
0B        WORKDIR /app
```

Everything below those lines is the `node:24` base, about 1.07 GB. For a file by file view, the open source tool `dive` lets you browse each layer and shows wasted space.

The size Docker prints is uncompressed. Registries store and send compressed layers, which are usually a third or less of that. On ECR you can read the compressed size directly.

```bash
aws ecr describe-images --repository-name track-api --image-ids imageTag=fat --query 'imageDetails[0].imageSizeInBytes'
```

```plaintext
512338944
```

![How the 1.42 GB image adds up, from top to bottom. A yellow node, node:24 base, about 1.07 GB of Debian plus compilers. A white node, COPY . ., 96 MB including .git and local node_modules. A yellow node, npm install, 236 MB including dev dependencies. A white node, npm run build, 18 MB of compiled JavaScript. A black node at the bottom, final image, 1.42 GB pulled on every node.](../images/docker-image-size-optimization/1796028352741-627806197.png)

*The app itself is the smallest part. The base and the dependencies are where the gigabyte hides.*

---

## 4. Pick a Slimmer Base Image

Official images come in variants. The default tag is built for convenience, with compilers and libraries for building almost anything. A running Node.js API needs very little of that.

| Tag | Approximate size | What is inside | Good for |
|---|---|---|---|
| node:24 | about 1.1 GB | Full Debian with gcc, make, git, image libraries | Build stages that compile native modules |
| node:24-slim | about 230 MB | Minimal Debian with glibc and Node.js | Most production Node.js services |
| node:24-alpine | about 160 MB | Alpine Linux with musl libc and Node.js | Small images when native modules work on musl |

Sizes are uncompressed for linux/amd64 and shift a little with every release. Always pin a major version tag such as `node:24-slim`, never `latest`, so a base update does not surprise you. The difference between Alpine and distroless images is the whole of the next topic.

---

## 5. Keep Junk Out: .dockerignore and Clean Layers

That 96 MB `COPY . .` layer held the `.git` folder, Kartik's local `node_modules` built on a Mac, test coverage reports and log files. A `.dockerignore` file stops them from entering the build context at all.

```plaintext
node_modules
.git
coverage
dist
*.log
.env
Dockerfile
.dockerignore
```

*.dockerignore in the project root. Excluding .env also keeps secrets out of the image.*

The second rule: a file deleted in a later layer still takes space in the earlier one. Layers only add. Cleanup must happen in the **same** RUN instruction that created the files.

```dockerfile
FROM debian:trixie-slim
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl \
    && rm -rf /var/lib/apt/lists/*
```

*`--no-install-recommends` skips optional packages, and removing the apt lists in the same RUN keeps them out of every layer. Teams that need fully repeatable builds also pin package versions.*

---

## 6. Multi-stage Build for a Node.js API

The biggest single win is a multi-stage build. The first stage has everything needed to compile. The final stage starts fresh and copies in only the results.

```dockerfile
FROM node:24-slim AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY tsconfig.json ./
COPY src ./src
RUN npm run build && npm prune --omit=dev

FROM node:24-slim
ENV NODE_ENV=production
WORKDIR /app
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
COPY package.json ./
USER 1000
EXPOSE 3000
CMD ["node", "dist/server.js"]
```

*The build stage compiles TypeScript and then removes dev dependencies. The runtime stage gets only dist, production node_modules and package.json.*

- **npm ci:** installs exactly what package-lock.json says, which is faster and reproducible.
- **npm prune --omit=dev:** removes TypeScript, test frameworks and linters after the build.
- **COPY --from=build:** pulls files from the earlier stage. Nothing else from that stage reaches the final image.
- **CMD with node directly:** skips the npm wrapper, saving memory and passing stop signals to the app properly.
- **USER 1000:** the UID of the official image's built in non-root node user, given as a number so platforms can verify it is not root, and the files stay owned by root so the app cannot rewrite itself.

![Multi-stage flow in two rows. First row, left to right: a white node, build stage running npm ci. A white node, compile and prune, tsc then drop dev dependencies. A yellow node, COPY --from with dist and production modules. Second row: a white node, runtime stage on a slim base running as UID 1000. A black node, final image, 268 MB with no compilers.](../images/docker-image-size-optimization/1796028353468-503501754.png)

*Only the yellow arrow crosses between stages. Everything else in the build stage is thrown away.*

---

## 7. Layer Order: Pull Only What Changed

A node that already has a layer skips it. A registry that already has a layer skips the upload. So a good image is not just small, it changes in small pieces.

- **Put stable things first:** the base image and dependency install come before the source code, so a code change only rebuilds and ships the last few MB.
- **Copy lock files before source:** `COPY package.json package-lock.json` then `npm ci` means dependencies are cached until the lock file changes.
- **Share one base across services:** if ten services use the same `node:24-slim` digest, a node pulls that base once for all of them.

With Kartik's new Dockerfile, a typical code change produced a new image whose only new layers were `dist` and `package.json`, about 2 MB. Nodes that already ran the previous version pulled just that.

---

## 8. Kartik's Image, Before and After

1. **Measured:** `docker history` showed the base, npm install and COPY as the three big layers.
2. **Added .dockerignore:** the build context dropped from 96 MB to 3 MB, and builds started faster.
3. **Switched to a multi-stage build on node:24-slim:** compilers and dev dependencies stopped reaching production.
4. **Reordered layers:** lock files first, source last.
5. **Cleaned the registry:** an ECR lifecycle policy kept the last 30 tagged images and expired untagged ones after 7 days.

```bash
docker image ls kartik/track-api --format 'table {{.Repository}}\t{{.Tag}}\t{{.Size}}'
```

```plaintext
REPOSITORY         TAG       SIZE
kartik/track-api   slim      268MB
kartik/track-api   fat       1.42GB
```

The compressed size in ECR went from about 512 MB to about 82 MB. On a fresh node the pull dropped from 48 seconds to 9. That day's Trivy scan went from 870 findings to 41, because the compilers and image libraries were simply gone. Registry storage fell from 640 GB to under 40 GB after the lifecycle policy ran. The next cricket evening, new pods were serving traffic about 40 seconds sooner, and the support queue stayed quiet.

> 💡 **What changed**
> 
> The app code did not change at all. Kartik stopped shipping the workshop along with the product. The build tools stayed in the build stage, the junk stayed on the laptop, and only the running app travelled to production.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: base images and dependencies usually dwarf your code, so they are where the savings are.
- Reality: a slim image also scales out faster, builds faster and has fewer CVEs to triage.
- Reality: deleting files in a later layer does not shrink the image; cleanup must be in the same RUN.

**❌ Cons**

- Myth: my code is small, so my image is small.
- Myth: image size only matters for disk space, and disks are cheap.
- Myth: adding RUN rm -rf at the end of the Dockerfile cleans things up.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using the default node or python tag in production | Ships compilers and hundreds of unused packages | Use a slim tag in the runtime stage |
| No .dockerignore | .git, local node_modules and .env end up in the image | Add a .dockerignore before the first build |
| COPY . . before installing dependencies | Every code change reinstalls and reships all packages | Copy lock files first, then install, then copy source |
| Keeping dev dependencies in production | Test tools and TypeScript add hundreds of MB | Run npm prune --omit=dev or npm ci --omit=dev |
| Never cleaning the registry | Old tags pile up and the storage bill grows every month | Set a lifecycle policy on the repository |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you reduce a Docker image's size? | Slim base, multi-stage build, .dockerignore, cleanup in the same RUN, no dev dependencies |
| Why does deleting files in a later layer not help? | Layers are additive; the earlier layer still holds the bytes |
| Why does image size affect autoscaling? | New nodes must pull the image before pods start, so pull time adds to scale out |
| What is the difference between docker image ls size and registry size? | Local size is uncompressed; the registry stores and sends compressed layers |
| How does layer order affect deploys? | Stable layers first means only small top layers change and get pulled |

#### A weak answer and a strong one

> I would use Alpine to make the image smaller.

> I measure first with docker history to see which layers are big. Then I add a .dockerignore, use a multi-stage build so compilers and dev dependencies stay in the build stage, and pick a slim runtime base. I order layers so lock files and dependencies come before source code. On a Node.js API this took us from 1.42 GB to 268 MB and cut node pull time from 48 seconds to 9.

---

## 11. Try This Today

You need Docker and any small Node.js or Python project. It takes about 30 minutes and costs nothing.

- **Build the naive way:** a single stage on the default tag with `COPY . .` first, then note the size with `docker image ls`.
- **Read the layers:** run `docker history` and write down the three biggest lines.
- **Fix it:** add a .dockerignore, switch to a multi-stage build with a slim runtime stage and reorder the layers.
- **Compare:** rebuild, compare sizes, then change one line of source and rebuild again to see how few layers change.

---

## 12. Key Takeaways

- Image size costs pull time during scale out, CI minutes, registry money and CVE triage.
- Measure with docker image ls and docker history before changing anything.
- A .dockerignore and cleanup inside the same RUN stop junk from ever entering a layer.
- A multi-stage build with a slim runtime base removes compilers and dev dependencies from production.
- Stable layers first means each deploy ships only a few changed MB.
- Next up is **Alpine vs Distroless Images**, which compares the two most popular ways to go smaller than slim and the trade offs each one brings.
