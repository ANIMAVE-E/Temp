# WORKDIR

*Docker › Dockerfile*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-workdir

Aditya was the only DevOps engineer at an edtech startup in Pune that ran mock exams for engineering entrance aspirants. Every Sunday at 10 AM about 40,000 students logged in at the same time, so the exam API ran as six pods on a managed Kubernetes cluster. On a Saturday evening Aditya shipped a small change to the Dockerfile: the team wanted a cleaner image, so Aditya rewrote it by hand and removed a few lines that looked like noise.

The new pods never became ready. Each one started, printed `Error: Cannot find module '/server.js'` and died. Kubernetes restarted them 14 times in 35 minutes and the rollout stalled while the old pods kept serving. The image had the code. The command was right. The only missing piece was one line, `WORKDIR /usr/src/app`, and without it Node.js was looking for `server.js` in the root of the filesystem. This lesson is about that one line and everything it quietly controls.

![Map of this topic. At the top is a black header node, WORKDIR. It points to six parts. What it sets, folder for later steps. Why cd fails, each RUN is a new shell. How paths stack, absolute and relative. Runtime effect, CMD, exec and the -w flag. WORKDIR at work, a stalled release. And interview questions, what they really ask.](../images/docker-workdir/1796022626030-731895231.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What WORKDIR Actually Does

> 💡 **In one line**
> 
> WORKDIR sets the working directory for every RUN, CMD, ENTRYPOINT, COPY and ADD instruction that comes after it, creates that directory if it does not exist, and becomes the default directory the container starts in.

Think of it as the `cd` that sticks. Once a Dockerfile says `WORKDIR /usr/src/app`, every relative path after that line resolves against `/usr/src/app`. `COPY . .` copies the build context into it, `RUN npm ci` runs inside it, and `CMD ["node", "server.js"]` looks for `server.js` inside it.

If no WORKDIR is set anywhere, the working directory is `/`. In practice your base image may already set one. The official `golang` image sets `/go`, while `node`, `python` and `alpine` leave it at `/`. That is exactly why Aditya's image broke: the old Dockerfile had set the folder, the new one relied on a base image that did not.

```dockerfile
FROM node:22-slim
WORKDIR /usr/src/app
COPY package*.json ./
RUN npm ci --omit=dev
COPY . .
CMD ["node", "server.js"]
```

*A typical Node.js Dockerfile. Everything after WORKDIR happens inside /usr/src/app, so the paths stay short.*

---

## 2. Why RUN cd Does Not Stick

Here is the Dockerfile Aditya wrote on Saturday. It looks reasonable at first glance.

```dockerfile
FROM node:22-slim
COPY . /usr/src/app
RUN cd /usr/src/app && npm ci --omit=dev
CMD ["node", "server.js"]
```

*The broken version. npm ci works because it runs in the same shell as cd, but CMD still starts in /.*

Each `RUN` instruction starts a brand new shell, runs its command and exits. A `cd` inside that shell only lasts until the shell ends. The next instruction, and the container itself, start from the working directory recorded in the image, which here is still `/`. When the pod started, the logs looked like this (from `kubectl logs`; line numbers inside Node.js will differ by version):

```plaintext
node:internal/modules/cjs/loader:1228
  throw err;
  ^

Error: Cannot find module '/server.js'
    at Module._resolveFilename (node:internal/modules/cjs/loader:1225:15)
    at Module._load (node:internal/modules/cjs/loader:1051:27)
  code: 'MODULE_NOT_FOUND',
  requireStack: []
}

Node.js v22.11.0
```

You can see the same effect in a tiny test. Build this with `docker build --progress=plain --no-cache .` and read the trimmed output that follows.

```dockerfile
FROM alpine:3.20
RUN cd /tmp && pwd
RUN pwd
```

```plaintext
#5 [2/3] RUN cd /tmp && pwd
#5 0.152 /tmp
#5 DONE 0.2s

#6 [3/3] RUN pwd
#6 0.141 /
#6 DONE 0.2s
```

![Two columns compared. Left column: WORKDIR /usr/src/app, saved in the image config, shown in yellow. Then every later step, RUN, COPY and CMD start there. Then the container starts in /usr/src/app, shown in black. Right column: RUN cd /usr/src/app, a fresh shell moves folder. Then shell exits, the folder change is lost. Then next instruction starts again in /, shown in grey.](../images/docker-workdir/1796022626803-323956419.png)

*A cd inside RUN dies with its shell. WORKDIR is stored in the image, so it lasts.*

The linter hadolint catches this pattern. Run against the broken file, it prints a warning on line 3:

```plaintext
Dockerfile:3 DL3003 warning: Use WORKDIR to switch to a directory
```

---

## 3. How Paths Stack: Absolute, Relative and Variables

WORKDIR can be used many times in one Dockerfile. An absolute path replaces the current directory. A relative path is joined to the previous WORKDIR.

```dockerfile
FROM alpine:3.20
WORKDIR /srv
WORKDIR app
WORKDIR logs
RUN pwd
```

*Each relative WORKDIR builds on the one before it.*

```plaintext
#8 [5/5] RUN pwd
#8 0.163 /srv/app/logs
#8 DONE 0.2s
```

This works, but it is hard to read. Someone who edits line 2 changes the meaning of lines 3 and 4 without noticing. hadolint flags every relative WORKDIR with rule DL3000:

```plaintext
Dockerfile:3 DL3000 error: Use absolute WORKDIR
Dockerfile:4 DL3000 error: Use absolute WORKDIR
```

#### Using variables

WORKDIR expands variables set earlier with `ENV` or `ARG`. This keeps one path in one place when several instructions need it.

```dockerfile
FROM python:3.12-slim
ENV APP_HOME=/opt/billing
WORKDIR $APP_HOME
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
CMD ["python", "main.py"]
```

*APP_HOME is set once and reused. The app can also read it at runtime because it came from ENV.*

> **Note**
> 
> Variable expansion in WORKDIR uses values from the Dockerfile, not from your laptop. If a variable was never declared with ENV or ARG, it expands to an empty string and WORKDIR may quietly point somewhere you did not expect.

---

## 4. WORKDIR Creates Missing Folders, but Watch the Owner

You never need `RUN mkdir -p /usr/src/app` before WORKDIR. If the directory does not exist, WORKDIR creates it, including any missing parent folders. It does this even if no later instruction uses the folder.

The catch is ownership. When WORKDIR runs before any `USER` instruction, the folder is created by root. If you later switch to a non root user and the app tries to write a file inside that folder, it fails. On the exam API this showed up as an upload error:

```plaintext
Error: EACCES: permission denied, mkdir '/usr/src/app/uploads'
```

The fix is to create any folder the app writes to and hand it to the app user, while you are still root.

```dockerfile
FROM node:22-slim
WORKDIR /usr/src/app
COPY --chown=node:node package*.json ./
RUN npm ci --omit=dev
COPY --chown=node:node . .
RUN mkdir -p /usr/src/app/uploads && chown node:node /usr/src/app/uploads
USER node
CMD ["node", "server.js"]
```

*The node user that ships with the official image owns the code and the one folder the app writes to.*

---

## 5. WORKDIR When the Container Runs

WORKDIR is not only a build time setting. It is saved in the image config as `WorkingDir`, and every container started from that image begins there. You can read it, and you can override it.

```bash
docker inspect --format '{{.Config.WorkingDir}}' exam-api:2.3.1
docker run --rm exam-api:2.3.1 pwd
docker run --rm -w /tmp exam-api:2.3.1 pwd
docker exec -w /usr/src/app/uploads exam-api ls
```

*`-w` (long form `--workdir`) overrides the folder for one container or one exec session.*

On a laptop with the exam API image and a running container named `exam-api`, the output looks like this; your file names will differ:

```plaintext
/usr/src/app
/usr/src/app
/tmp
q1-scan.png
q7-scan.png
```

Kubernetes has the same override. The `workingDir` field on a container replaces the image's WORKDIR for that container. This is handy for a one off job that runs a script from a different folder.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: exam-api-reindex
spec:
  restartPolicy: Never
  containers:
    - name: reindex
      image: registry.example.com/exam-api:2.3.1
      workingDir: /usr/src/app
      command: ["node", "scripts/reindex.js"]
```

*Docker Compose has the same idea under the key `working_dir`.*

![Flow from top to bottom: Dockerfile, WORKDIR /usr/src/app. Then image config, WorkingDir is saved, shown in yellow. Then container starts, docker run or a pod. From there two outcomes side by side: no override, CMD runs in /usr/src/app, shown in black. Or -w or workingDir set, the override wins, shown in grey.](../images/docker-workdir/1796022627549-876794581.png)

*The image carries a default folder. A runtime flag or pod field can replace it.*

---

## 6. Which Instructions Follow WORKDIR

| Instruction | Uses WORKDIR? | What it means in practice |
|---|---|---|
| RUN | Yes | Commands run inside the folder, so npm ci or pip install find their files |
| COPY and ADD | Yes, for the destination | COPY . . puts files into the WORKDIR; the source side is always the build context |
| CMD and ENTRYPOINT | Yes, at container start | Relative paths like server.js resolve against it |
| docker exec | Yes, unless -w is given | An exec shell opens in the WORKDIR |
| USER, ENV, EXPOSE | No | They do not touch the filesystem path |
| Later stages in a multi stage build | Only if they build FROM that stage | A new FROM of a different image starts with that image's own WORKDIR |

The last row matters in multi stage builds. If the final stage starts `FROM node:22-slim`, it does not inherit the builder stage's WORKDIR. Set it again in each stage that needs it.

---

## 7. Aditya's Release, Done Properly

On Sunday morning, with two hours to spare before the exam window, Aditya rebuilt the image the right way.

1. **Reproduce locally:** `docker run --rm exam-api:2.3.0 pwd` printed `/`, which confirmed the theory in five seconds.
2. **Set the folder once:** add `WORKDIR /usr/src/app` right after `FROM` and delete the `cd` from the RUN line.
3. **Use relative paths:** `COPY package*.json ./` and `COPY . .` now land in the right place.
4. **Fix ownership:** create `uploads` and give it to the `node` user before `USER node`.
5. **Check before pushing:** `docker inspect --format '{{.Config.WorkingDir}}'` must print `/usr/src/app`.
6. **Guard the pipeline:** add `hadolint Dockerfile` to CI so DL3000 and DL3003 fail the build next time.

The new image rolled out across all six pods in under four minutes. At 10 AM the 40,000 students got their mock test, and nobody outside the team knew anything had happened.

> 💡 **What changed**
> 
> Nothing about the code or the Kubernetes setup. Aditya stopped treating WORKDIR as decoration and started treating it as part of the image's contract: where the build runs, where the files land and where the app starts.

---

## 8. Common Myths

**✅ Pros**

- Reality: WORKDIR changes the folder for the rest of the build and for the running container.
- Reality: WORKDIR creates the folder and its parents for you.
- Reality: RUN cd only affects that single RUN; the next one starts fresh.
- Reality: each stage starts with the WORKDIR of its own base image unless you set one.

**❌ Cons**

- Myth: WORKDIR is only a build time shortcut and the container ignores it.
- Myth: you must run mkdir before WORKDIR or the build fails.
- Myth: RUN cd /app is the same as WORKDIR /app.
- Myth: the final stage inherits WORKDIR from the builder stage.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using RUN cd to change folders | Later steps and CMD still run in / | Set WORKDIR once near the top |
| Relying on the base image's WORKDIR | A base image change moves your app's start folder | Always set your own absolute WORKDIR |
| Relative WORKDIR lines | One edit silently shifts every later path | Use absolute paths, as hadolint DL3000 asks |
| Writing into a root owned WORKDIR as a non root user | EACCES errors at runtime | chown the folders the app writes to before USER |
| Using / as the app folder | Your files mix with system folders like /etc and /bin | Use a dedicated folder such as /usr/src/app or /app |

---

## 10. Interview Questions on This Topic

WORKDIR rarely gets its own question, but it hides inside Dockerfile review questions and debugging scenarios.

| Question | What a strong answer includes |
|---|---|
| What does WORKDIR do? | Sets the folder for later RUN, COPY, ADD, CMD and ENTRYPOINT, creates it, and sets the container's start folder |
| Why not use RUN cd? | Each RUN is a new shell, so the change is lost after that instruction |
| What happens with WORKDIR a after WORKDIR /b? | The result is /b/a; relative paths join the previous WORKDIR |
| How do you change it at runtime? | docker run -w, docker exec -w, workingDir in a pod spec, working_dir in Compose |
| A container says Cannot find module /server.js. Where do you look? | docker inspect for WorkingDir, then the Dockerfile for a missing or wrong WORKDIR |

#### A weak answer and a strong one

> WORKDIR is like cd. It changes the directory in the Dockerfile.

> WORKDIR sets the working directory for every later RUN, COPY, ADD, CMD and ENTRYPOINT, and it is stored in the image as WorkingDir, so the container starts there too. It creates the folder if needed. Unlike RUN cd, it survives across instructions because each RUN is a new shell. I always use one absolute path, and I once fixed a CrashLoopBackOff where the app could not find server.js because the WORKDIR line had been removed.

The strong answer covers build time and runtime, explains why cd fails, and ends with a real incident that invites a follow up question.

---

## 11. Try This Today

This takes about 15 minutes with Docker Desktop, Docker Engine on Linux, or a free Play with Docker session.

- **Prove the cd problem:** build the three line Alpine Dockerfile from section 2 with `--progress=plain --no-cache` and confirm the second `pwd` prints `/`.
- **Stack paths:** build the `/srv`, `app`, `logs` example and predict the output before you run it.
- **Inspect real images:** run `docker inspect --format '{{.Config.WorkingDir}}'` on `golang:1.23`, `node:22-slim` and `python:3.12-slim` and note which ones set a folder.
- **Override it:** run `docker run --rm -w /etc alpine:3.20 pwd` and see the flag win.
- **Lint:** install hadolint and run it on one of your own Dockerfiles. Fix any DL3000 or DL3003 it reports.

---

## 12. Key Takeaways

- WORKDIR sets the folder for every later RUN, COPY, ADD, CMD and ENTRYPOINT.
- It is saved in the image as WorkingDir, so containers start there unless -w or workingDir overrides it.
- RUN cd only lasts for one instruction, because each RUN is a new shell.
- Relative WORKDIR paths join the previous one; use absolute paths to stay clear.
- WORKDIR creates missing folders as root when no USER is set, so chown the folders your app writes to.
- Next up is **ENV**, which sets environment variables that live in the image and reach the running app.
