# CMD

*Docker › Dockerfile*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-cmd

Pranav was on the SRE team of a food delivery company in Gurugram. The orders API ran as 40 pods on Amazon EKS, and the team deployed six or seven times a day. Every deploy had the same two problems. A rollout took about 22 minutes, and the dashboards showed a burst of 502 errors each time, roughly 200 failed orders per deploy. During the dinner rush that meant real customers staring at a spinner while their biryani order vanished.

Pranav noticed something odd in the pod events. Every old pod sat in `Terminating` for exactly 30 seconds, then got killed. The app had a clean shutdown handler, yet it never seemed to run. The last line of the Dockerfile read `CMD node migrate.js && node server.js 2>&1 | tee -a /app/logs/server.log`, added months earlier so logs would also land in a file. That one line was the whole story, and fixing it is what this lesson is about.

![Map of this topic. A black header node reads CMD and points to six parts. What CMD is, the default start command. Three forms, exec, shell and default args. Overriding CMD, with docker run, Compose and Kubernetes. PID 1 and signals, why stops take 30 seconds. Pranav's deploys, 200 failed orders down to zero. And interview questions, what they really ask.](../images/docker-cmd/1796022843329-366331410.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CMD Actually Is

> 💡 **In one line**
> 
> `CMD` sets the default command, or the default arguments, that a container runs when it starts, and anyone starting the container can replace it.

`CMD` does nothing during the build. Docker simply writes it into the image config. When you later run `docker run orders-api:2.4.0` with nothing after the image name, Docker reads that config and starts the process it describes.

Compare it with `RUN` from the last lesson. `RUN npm ci` happens once, on the build machine, and leaves files in a layer. `CMD ["node", "server.js"]` happens every time a container starts, on whatever server runs it. When that process exits, the container stops.

```bash
docker image inspect --format '{{json .Config.Entrypoint}} {{json .Config.Cmd}}' node:22-bookworm-slim
```

*See the ENTRYPOINT and CMD stored in an image's config.*

```plaintext
["docker-entrypoint.sh"] ["node"]
```

*Output for the official Node image. Its entrypoint script runs whatever CMD it receives using exec.*

---

## 2. The Three Forms of CMD

| Form | Example | What runs |
|---|---|---|
| Exec form | CMD ["node", "server.js"] | node directly, as the main process |
| Shell form | CMD node server.js | /bin/sh -c "node server.js" |
| Default parameters | CMD ["--port", "8080"] | Arguments appended to ENTRYPOINT |

- **Exec form:** a JSON array with double quotes. No shell is started, so the program becomes the main process and receives signals directly. This is what Docker's own documentation recommends.
- **Shell form:** a plain string. Docker wraps it in `/bin/sh -c`, so variables, `&&` and pipes work, but the shell sits between Docker and your app.
- **Default parameters:** used only together with an `ENTRYPOINT` in exec form. CMD then supplies arguments that users can easily replace.

If you need a variable in exec form, call a shell yourself and use `exec` so the app still replaces the shell: `CMD ["sh", "-c", "exec node server.js --port $PORT"]`.

---

## 3. Only the Last CMD Counts

A Dockerfile can contain several `CMD` lines, but only the last one is kept. Earlier ones are silently replaced. The same is true across images: if your Dockerfile has no `CMD`, the container uses the one inherited from the base image.

| Base image | Inherited CMD | What happens with no CMD of your own |
|---|---|---|
| node:22-bookworm-slim | ["node"] | Starts an interactive Node prompt, then exits without a terminal |
| python:3.12-slim | ["python3"] | Starts a Python prompt, then exits |
| nginx | ["nginx", "-g", "daemon off;"] | Runs nginx in the foreground |
| ubuntu:24.04 | ["/bin/bash"] | Starts bash, which exits at once without -it |

Notice `daemon off;` in the nginx image. A container lives only as long as its main process. If the command starts a background daemon and returns, the container exits immediately. That is why `CMD service nginx start` is a classic beginner bug: the service starts, the command returns, and the container stops.

---

## 4. Overriding CMD at Runtime

Because CMD is only a default, the same image can run as a web server, a worker or a one off script. Every tool has its own way to replace it.

| Where | Replaces CMD | Replaces ENTRYPOINT |
|---|---|---|
| docker run | Anything after the image name | --entrypoint |
| Docker Compose | command: | entrypoint: |
| Kubernetes pod spec | args: | command: |
| Amazon ECS task definition | command | entryPoint |

> **Note**
> 
> The Kubernetes names trip up almost everyone. In a pod spec, `command` replaces the image ENTRYPOINT and `args` replaces CMD. Setting `command` when you meant `args` quietly skips the image's entrypoint script.

```bash
docker run --rm orders-api:2.4.0 node worker.js
docker run --rm -it orders-api:2.4.0 bash
```

*The first runs the worker instead of the API. The second opens a shell for debugging.*

```yaml
services:
  api:
    image: orders-api:2.4.0
    ports:
      - "8080:8080"
  worker:
    image: orders-api:2.4.0
    command: ["node", "worker.js"]
```

*One image, two services. Compose's command key replaces CMD for the worker.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders-worker
spec:
  replicas: 4
  selector:
    matchLabels:
      app: orders-worker
  template:
    metadata:
      labels:
        app: orders-worker
    spec:
      terminationGracePeriodSeconds: 30
      containers:
        - name: worker
          image: registry.example.com/orders-api:2.4.0
          args: ["node", "worker.js"]
```

*args keeps the image ENTRYPOINT and swaps only CMD.*

![Decision flow. First question in yellow: are there arguments after the image name in docker run IMAGE ARGS? If yes, your arguments replace CMD. If no, the image CMD is used, the last CMD or the inherited one. Both paths lead to a second yellow question: is an ENTRYPOINT set? If yes, the ENTRYPOINT runs and CMD is passed as its arguments. If no, CMD runs as the program itself. Both outcomes are black nodes.](../images/docker-cmd/1796022844866-882019377.png)

*How Docker decides what actually runs when a container starts.*

---

## 5. PID 1, Signals and the 30 Second Stop

When you run `docker stop`, Docker sends `SIGTERM` to the container's main process, PID 1, waits 10 seconds by default, then sends `SIGKILL`. Kubernetes does the same when it deletes a pod, but waits `terminationGracePeriodSeconds`, which defaults to 30.

With shell form, PID 1 is usually `/bin/sh`, and your app is its child. Some shells replace themselves with the last simple command, but you cannot rely on that: a pipe, a second command or a different shell keeps the shell in front. The shell does not pass `SIGTERM` on to the child, and Linux ignores signals sent to PID 1 unless that process has installed a handler. So the app never hears about the shutdown, keeps serving, and is killed mid request when the timer runs out.

![Two rows showing what happens after docker stop or a pod delete sends SIGTERM to PID 1. Top row, shell form: SIGTERM hits /bin/sh, then a grey node, signal ignored and node never hears it, then SIGKILL later and requests are cut off. Bottom row, exec form in yellow: SIGTERM hits node, then the handler runs and finishes open requests, then a black node, clean exit in about 2 seconds.](../images/docker-cmd/1796022844105-449066265.png)

*The same SIGTERM, two very different endings.*

```bash
docker top orders-api
```

*Run on the host. Shows the processes inside the container and their parent ids.*

```plaintext
UID    PID     PPID    C   STIME   TTY   TIME       CMD
1000   41822   41799   0   19:02   ?     00:00:00   /bin/sh -c node migrate.js && node server.js 2>&1 | tee -a /app/logs/server.log
1000   41870   41822   3   19:02   ?     00:00:04   node server.js
1000   41871   41822   0   19:02   ?     00:00:00   tee -a /app/logs/server.log
```

*Output from the old image on a Linux host; your ids will differ. The shell is the container's PID 1, and node and tee are its children.*

```bash
time docker stop orders-api
```

*Run in bash. The old image always hit the 10 second timeout.*

```plaintext
orders-api

real    0m10.412s
user    0m0.021s
sys     0m0.014s
```

Exec form fixes half of this: the app becomes PID 1 and receives the signal. The other half is that the app must actually handle `SIGTERM`. A Node process running as PID 1 with no `process.on("SIGTERM")` handler will ignore it too. If you cannot change the app, start containers with `docker run --init`, which puts a tiny init process in front that forwards signals and reaps zombie processes.

---

## 6. How CMD Works With ENTRYPOINT

When an image has both, Docker joins them: ENTRYPOINT is the fixed program and CMD is the default list of arguments. The next lesson covers ENTRYPOINT in depth, but this short table shows how the two combine.

| ENTRYPOINT | CMD | Process that runs |
|---|---|---|
| Not set | ["node", "server.js"] | node server.js |
| ["docker-entrypoint.sh"] | ["node", "server.js"] | docker-entrypoint.sh node server.js |
| ["curl"] | ["--help"] | curl --help, or curl plus your arguments |
| Shell form, curl | Anything | /bin/sh -c curl, and CMD is ignored |

That last row matters: a shell form ENTRYPOINT ignores CMD completely. Use exec form for both so they combine the way you expect.

---

## 7. Pranav's Deploys, Fixed Properly

1. **Found the cause:** `docker top` showed `/bin/sh` as PID 1, and `time docker stop` always took the full timeout.
2. **Moved migrations out:** database migrations now run once per release as a Kubernetes Job, not inside every pod's start command.
3. **Dropped the tee:** logs go only to stdout, where Kubernetes already collects them, so no pipe is needed.
4. **Switched to exec form:** the last line became `CMD ["node", "server.js"]`. The Node image's entrypoint script uses `exec`, so node ends up as PID 1.
5. **Checked the handler:** confirmed the `SIGTERM` handler stops accepting new connections and closes the server once in-flight requests finish.
6. **Reused the image:** the worker Deployment uses `args` to run `worker.js` from the same image.

```dockerfile
FROM node:22-bookworm-slim
ENV NODE_ENV=production
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev
COPY . .
USER node
EXPOSE 8080
CMD ["node", "server.js"]
```

```plaintext
orders-api

real    0m1.874s
user    0m0.019s
sys     0m0.012s
```

*time docker stop with the new image.*

Pods now terminated in about 2 seconds instead of 30. Rollouts across all 40 pods dropped from 22 minutes to about 6, and the following week of deploys showed zero 502 bursts and zero failed orders during releases.

> 💡 **What changed**
> 
> The app code already knew how to shut down cleanly. It simply never got the message, because a shell sat in between. Exec form removed the middleman.

---

## 8. Common Myths

**✅ Pros**

- Reality: CMD only sets a default; docker run arguments, Compose command and Kubernetes args all replace it.
- Reality: only the last CMD in a Dockerfile is kept.
- Reality: shell form can leave /bin/sh as PID 1 in front of your app, and the shell does not forward signals.
- Reality: in Kubernetes, args replaces CMD and command replaces ENTRYPOINT.

**❌ Cons**

- Myth: CMD always runs, whatever the user passes.
- Myth: several CMD lines run one after another.
- Myth: shell form and exec form behave the same at runtime.
- Myth: Kubernetes command maps to Docker CMD.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Shell form CMD for the main app | SIGTERM can be lost behind the shell | Use exec form, a JSON array |
| Single quotes in the JSON array | Docker treats it as shell form | Always use double quotes |
| CMD service nginx start | Daemon goes to background and container exits | Run the process in the foreground |
| Chaining migrations, app and tee in one CMD | Shell stays as PID 1 and migrations run on every pod | Run migrations as a Job and log to stdout |
| Using command in Kubernetes to change arguments | The image ENTRYPOINT is skipped | Use args to replace CMD |
| No SIGTERM handler in the app | Even exec form ignores the stop signal | Handle SIGTERM or run with --init |

---

## 10. Interview Questions on This Topic

CMD questions usually lead into a deeper discussion of signals and graceful shutdown, which interviewers love for SRE roles.

| Question | What a strong answer includes |
|---|---|
| RUN versus CMD? | Build time layer versus default command at container start |
| Shell form versus exec form for CMD? | sh -c as PID 1 versus the app as PID 1 receiving signals |
| What if a Dockerfile has two CMD lines? | Only the last one is kept |
| How do you override CMD in Kubernetes? | args replaces CMD, command replaces ENTRYPOINT |
| Why does my container take 10 seconds to stop? | SIGTERM not reaching or not handled by PID 1, then SIGKILL |
| Why did my container exit right away? | The main process ended or went to the background |

#### A weak answer and a strong one

> CMD is the command that runs when the container starts. You can write it as a string or as an array.

> CMD is the default command or default arguments stored in the image config, and only the last one counts. I always use exec form so the app is PID 1 and gets SIGTERM directly; with shell form, /bin/sh sits in front and the app gets killed after the grace period. In Kubernetes I override it with args, not command. That change once took our pod shutdowns from 30 seconds to 2 and removed the 502 bursts we saw on every deploy.

The strong answer connects the syntax to a real production behaviour and shows the candidate has debugged it.

---

## 11. Try This Today

About 15 minutes with Docker Desktop or Docker Engine on any Linux machine, both free.

- **Shell form:** build an image from `alpine:3.20` with `CMD sleep 300 | cat`. Start it detached and run `docker top` to see the shell as the parent.
- **Exec form:** change it to `CMD ["sleep", "300"]` and time `docker stop`. It still takes 10 seconds, because sleep has no SIGTERM handler. Then start it with `docker run --init` and time the stop again.
- **Override:** run the same image with `echo hello` after the image name and see CMD replaced.
- **Inspect:** check `.Config.Cmd` on `nginx`, `python:3.12-slim` and your own image.

---

## 12. Key Takeaways

- `CMD` sets the default command or arguments for a container and runs at start, never at build time.
- Only the last CMD counts, and images inherit CMD from their base when they have none.
- Exec form makes your app PID 1 so it receives SIGTERM; shell form hides it behind /bin/sh.
- Override with arguments to `docker run`, Compose `command` or Kubernetes `args`.
- The main process must stay in the foreground and handle SIGTERM for clean, fast shutdowns.
- Next up is **ENTRYPOINT**, which fixes the program a container always runs and turns CMD into its default arguments.
