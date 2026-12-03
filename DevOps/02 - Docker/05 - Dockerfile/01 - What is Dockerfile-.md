# What is Dockerfile?

*Docker › Dockerfile*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-what-is-dockerfile

Ishita had joined an edtech startup in Pune as a backend developer. The company ran a quiz API in Node.js that served about 30,000 students every evening. The setup guide in the repo had 23 steps: install Node 20 exactly, install a specific version of the image library, set five environment variables, run a migration script, and pray. New joiners took two full days to get the API running on their laptops, and one of them gave up and borrowed a senior's machine for a week.

Then a release broke production. The code worked on every laptop, but the staging server still had Node 18, and a single `Array.prototype.findLast` call crashed the API for 40 minutes during the evening rush. The tech lead asked Ishita to fix the setup problem for good. The answer was a file of nine lines called a **Dockerfile**, and this lesson builds exactly that file.

![Map of this topic. At the top is a black header node, What is Dockerfile. It points to a dashed box with six parts. A recipe for images, plain text read top down. Everyday instructions such as FROM, COPY, RUN and CMD. Your first Dockerfile, Ishita's Node.js API. Build and run it with docker build and docker run. Layers and order, why line order matters. And interview questions, what they really ask.](../images/docker-what-is-dockerfile/1796022438107-298483193.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Dockerfile Actually Is

> 💡 **In one line**
> 
> A Dockerfile is a plain text file of ordered instructions that tells Docker how to build an image: which base to start from, which files to copy in, which commands to run, and what to start when a container runs.

Think of it as a recipe written for a very literal cook. Docker reads it from top to bottom and does exactly what each line says, nothing more. Because the recipe lives in Git next to your code, every laptop, CI runner and server builds the same image from the same instructions.

By default Docker looks for a file named `Dockerfile`, with a capital D and no extension, at the root of the folder you build from. You can use another name such as `api.Dockerfile` and point to it with `-f`. Instruction keywords are not case sensitive, but everyone writes them in capitals so they stand out from their arguments.

---

## 2. From Dockerfile to Running Container

Three words get mixed up all the time, so it helps to pin them down early. The Dockerfile is the recipe. The image is the packaged result of following the recipe. The container is a running copy of the image.

![Flow from top to bottom. A Dockerfile, a text file in your repo, goes into docker build, which runs each instruction in order. That produces an image made of read only layers plus metadata. docker run takes the image and adds a thin writable layer. The result, shown in black, is a container, your app running as a process.](../images/docker-what-is-dockerfile/1796022439030-70545880.png)

*One Dockerfile builds one image, and one image can start many containers.*

- **Dockerfile:** source code for your environment. You edit it, review it in pull requests and version it.
- **Image:** a read only bundle of file system layers plus settings such as the start command and environment variables. You push it to a registry like Docker Hub, Amazon ECR or GitHub Container Registry.
- **Container:** an isolated process started from the image, with its own writable layer on top. Delete the container and that writable layer is gone.

---

## 3. The Instructions You Will Use Every Day

The Dockerfile reference has about 18 instructions, but a handful cover most real files. Later lessons in this module give each important one its own topic.

| Instruction | What it does | Runs at |
|---|---|---|
| FROM | Picks the base image. Must be the first instruction, apart from ARG and parser directives | Build time |
| WORKDIR | Sets the working folder for the lines after it and creates it if missing | Build and run time |
| COPY | Copies files from the build context into the image | Build time |
| ADD | Like COPY, but can also fetch URLs and unpack local tar files. Prefer COPY | Build time |
| RUN | Runs a command inside the image being built, for example installing packages | Build time |
| ENV | Sets an environment variable that stays in the image and in containers | Build and run time |
| ARG | Defines a variable passed with --build-arg, available only during the build | Build time |
| EXPOSE | Documents the port the app listens on. It does not publish the port | Documentation |
| USER | Switches to a non root user for later lines and for the container | Build and run time |
| CMD | Default command when a container starts. Easy to override | Run time |
| ENTRYPOINT | Fixed executable for the container. CMD then becomes its default arguments | Run time |

The column that matters most is the last one. `RUN` happens once, while the image is being built. `CMD` happens every time a container starts. Mixing these two up is the most common beginner confusion.

---

## 4. Ishita's First Dockerfile, Line by Line

The quiz API is a small Express app. The repo has `package.json`, `package-lock.json` and `server.js`, and the server listens on port 3000. Here is the Dockerfile Ishita wrote at the root of the repo.

```dockerfile
FROM node:24-alpine
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev
COPY . .
ENV NODE_ENV=production
EXPOSE 3000
USER node
CMD ["node", "server.js"]
```

*Nine lines replace a 23 step setup guide. The Node version is now part of the code, not part of someone's laptop.*

- **FROM node:24-alpine:** starts from the official Node.js 24 image on Alpine Linux. The tag pins the major version, so staging can never quietly run an older Node again.
- **WORKDIR /app:** every later path is relative to `/app`. No need for `cd` inside RUN lines.
- **COPY package.json package-lock.json ./:** copies only the dependency files first. The next section explains why this order saves minutes.
- **RUN npm ci --omit=dev:** installs the exact versions from the lock file and skips dev dependencies such as test tools.
- **COPY . .:** copies the rest of the source code into `/app`.
- **ENV NODE_ENV=production:** tells Express and many libraries to run in production mode.
- **EXPOSE 3000:** records that the app listens on 3000. You still publish it with `-p` at run time.
- **USER node:** the official Node image ships a user called `node`. Running as that user means a bug in the app does not hand an attacker root inside the container.
- **CMD ["node", "server.js"]:** the exec form, a JSON array. Node runs as the main process and receives stop signals directly, so `docker stop` shuts it down cleanly.

---

## 5. Building and Running It

Two commands turn the file into a running API. The `-t` flag names and tags the image, and the final dot says which folder to send as the build context.

```bash
docker build -t quiz-api:1.0 .
docker run -d --name quiz -p 8080:3000 quiz-api:1.0
curl -s http://localhost:8080/health
```

*Build the image, start a container in the background mapping host port 8080 to container port 3000, then call the health route.*

On a laptop with Docker Desktop and BuildKit, the default builder, a first build prints something like this. Your timings, sizes and line counts will differ.

```plaintext
[+] Building 38.6s (10/10) FINISHED                               docker:desktop-linux
 => [internal] load build definition from Dockerfile                          0.0s
 => => transferring dockerfile: 238B                                          0.0s
 => [internal] load metadata for docker.io/library/node:24-alpine             2.1s
 => [internal] load .dockerignore                                             0.0s
 => [1/5] FROM docker.io/library/node:24-alpine@sha256:4f3c1e…               9.8s
 => [internal] load build context                                             0.1s
 => => transferring context: 186.42kB                                         0.1s
 => [2/5] WORKDIR /app                                                        0.3s
 => [3/5] COPY package.json package-lock.json ./                              0.0s
 => [4/5] RUN npm ci --omit=dev                                              24.7s
 => [5/5] COPY . .                                                            0.1s
 => exporting to image                                                        1.4s
 => => naming to docker.io/library/quiz-api:1.0                               0.0s
```

The curl call to the health route then answers with `{"status":"ok"}`.

Only five steps are numbered: FROM, WORKDIR, two COPY lines and RUN. ENV, EXPOSE, USER and CMD do not create file system content, so they are simply written into the image settings. Check the running container with `docker ps`.

```plaintext
CONTAINER ID   IMAGE          COMMAND                  CREATED          STATUS          PORTS                                         NAMES
5b2e9a1c7d40   quiz-api:1.0   "docker-entrypoint.s…"   12 seconds ago   Up 11 seconds   0.0.0.0:8080->3000/tcp, [::]:8080->3000/tcp   quiz
```

The COMMAND column shows `docker-entrypoint.sh` because the official Node image sets that script as its ENTRYPOINT. Your CMD is passed to it as arguments, and the script then runs `node server.js`.

---

## 6. Every Instruction Becomes a Layer

An image is not one big blob. Each instruction that changes files adds a new read only **layer** on top of the previous ones, and the instructions that only change settings add metadata.

![Two rows showing how Ishita's Dockerfile becomes layers. Top row, left to right: FROM node:24-alpine gives the base image layers. COPY package files makes a small layer. RUN npm ci makes the big dependency layer, highlighted in yellow. Bottom row, left to right: COPY . . makes your source code layer, also yellow. ENV, USER and CMD add metadata only, 0 bytes. The final image, quiz-api:1.0, is shown in black.](../images/docker-what-is-dockerfile/1796022439789-945434292.png)

*Layers stack in the same order as the lines in the file.*

```bash
docker history quiz-api:1.0
```

*Shows each layer, the instruction that created it and its size.*

```plaintext
IMAGE          CREATED         CREATED BY                                      SIZE      COMMENT
8c41d2e7f0a3   4 minutes ago   CMD ["node" "server.js"]                        0B        buildkit.dockerfile.v0
<missing>      4 minutes ago   USER node                                       0B        buildkit.dockerfile.v0
<missing>      4 minutes ago   EXPOSE map[3000/tcp:{}]                         0B        buildkit.dockerfile.v0
<missing>      4 minutes ago   ENV NODE_ENV=production                         0B        buildkit.dockerfile.v0
<missing>      4 minutes ago   COPY . . # buildkit                             189kB     buildkit.dockerfile.v0
<missing>      4 minutes ago   RUN /bin/sh -c npm ci --omit=dev # buildkit     21.4MB    buildkit.dockerfile.v0
<missing>      4 minutes ago   COPY package.json package-lock.json ./ # bui…   96.2kB    buildkit.dockerfile.v0
<missing>      4 minutes ago   WORKDIR /app                                    0B        buildkit.dockerfile.v0
<missing>      5 weeks ago     CMD ["node"]                                    0B        buildkit.dockerfile.v0
```

Docker caches each layer. On the next build, if a line and the files it uses have not changed, Docker reuses the old layer and prints `CACHED`. Once one layer changes, every layer after it is rebuilt.

> 💡 **Why the order matters**
> 
> Ishita copies the package files and runs npm ci before copying the source. A code change only invalidates the last COPY layer, so a rebuild takes about 2 seconds. If `COPY . .` came first, every one line code change would reinstall all dependencies and take 25 seconds or more.

---

## 7. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using FROM node:latest | The base changes under you and builds break without any code change | Pin a version tag such as node:24-alpine |
| Copying all code before installing dependencies | Every code change reinstalls every package | Copy lock files, install, then copy the source |
| Starting the app with RUN | The command runs once at build time and the container exits | Use CMD or ENTRYPOINT to start the app |
| Expecting EXPOSE to open a port | The app is unreachable from the host | Publish with docker run -p 8080:3000 |
| Putting secrets in ENV or COPY | Anyone who pulls the image can read them | Pass secrets at run time or use build secrets |
| Leaving the container running as root | A compromised app gets root inside the container | Add a USER line with a non root user |

---

## 8. Common Myths

**✅ Pros**

- Reality: a Dockerfile is a build recipe; the image and container are what it produces.
- Reality: a few clear lines are enough for many services, and short files are easier to review.
- Reality: Dockerfiles are code, so they belong in Git and go through pull requests like any other file.
- Reality: the same Dockerfile builds the same environment in CI, on laptops and on servers.

**❌ Cons**

- Myth: a Dockerfile and a Docker image are the same thing.
- Myth: a good Dockerfile must be long and complicated.
- Myth: Dockerfiles are throwaway files that the DevOps team keeps on a server somewhere.
- Myth: Docker only helps in production, so developers can keep their own setups.

---

## 9. Ishita's Setup, Fixed Properly

Here is how Ishita rolled the change out across the team in one afternoon.

1. **Write the Dockerfile** at the repo root with the Node version pinned in FROM.
2. **Add a .dockerignore** listing `node_modules`, `.git` and `.env` so local junk and secrets stay out of the image.
3. **Lint it** with `hadolint Dockerfile` and fix any warnings.
4. **Build and test locally** with `docker build`, `docker run` and a call to `/health`.
5. **Replace the setup guide** in the README with two commands: build and run.
6. **Build the same image in CI** and deploy that exact image to staging and production.

```plaintext
node_modules
.git
.env
npm-debug.log
coverage
```

*The .dockerignore file Ishita added. Each line is a path pattern that Docker leaves out of the build context.*

The next new joiner cloned the repo, ran two commands and had the API answering in four minutes. Staging and production now run the same image built from the same nine lines, so the Node 18 surprise cannot happen again. The 40 minute outage turned into a review comment on a single line: `FROM node:24-alpine`.

---

## 10. Interview Questions on This Topic

Dockerfile basics come up early in DevOps, backend and platform interviews, often as a warm up before harder container questions.

| Question | What a strong answer includes |
|---|---|
| What is a Dockerfile? | A text recipe of ordered instructions that builds an image, kept in Git |
| Dockerfile vs image vs container? | Recipe, packaged read only layers, running process with a writable layer |
| RUN vs CMD? | RUN executes at build time and creates a layer; CMD is the default command at container start |
| Does EXPOSE publish a port? | No, it documents the port; publishing needs -p or -P at run time |
| Why copy package files before the source? | Layer caching: dependencies are reinstalled only when the lock file changes |
| COPY vs ADD? | ADD can fetch URLs and unpack tar files; COPY is explicit and preferred |

#### A weak answer and a strong one

> A Dockerfile is a file that has the commands to make a Docker container.

> A Dockerfile is a versioned text recipe that Docker reads top to bottom to build an image. FROM picks the base, COPY and RUN add layers, and CMD sets what runs when a container starts. Order matters because of layer caching, so I copy the lock file and install dependencies before copying the source. In my last project that took our rebuilds from 30 seconds to about 2.

The strong answer separates the Dockerfile from the image and container, names real instructions, explains why order matters and ends with a measured result.

---

## 11. Try This Today

This takes about 20 minutes and costs nothing. You need Docker Desktop, Docker Engine on Linux, or the free Play with Docker lab in a browser.

- **Create a tiny app:** make a folder with `package.json` and a `server.js` that returns `{"status":"ok"}` on `/health`, then run `npm install express` once to create the lock file.
- **Write the Dockerfile:** copy Ishita's nine lines and add a `.dockerignore`.
- **Build and run:** run `docker build -t quiz-api:1.0 .` then `docker run -d -p 8080:3000 quiz-api:1.0` and call the health route with curl.
- **Watch the cache:** change one line in `server.js`, rebuild, and confirm that the npm ci step shows `CACHED`.
- **Break it on purpose:** move `COPY . .` above the RUN line, change the code again, rebuild and compare the time.

---

## 12. Key Takeaways

- A Dockerfile is a plain text recipe that Docker follows from top to bottom to build an image.
- Dockerfile, image and container are three different things: recipe, package and running process.
- RUN happens at build time; CMD and ENTRYPOINT decide what happens when a container starts.
- Instructions that change files create layers, and Docker caches them in order.
- Pin base image versions, copy lock files before source code, and run as a non root user.
- Next up is **Docker Build Process**, which follows a single docker build from the moment you press Enter to the finished, tagged image.
