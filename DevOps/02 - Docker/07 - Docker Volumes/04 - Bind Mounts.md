# Bind Mounts

*Docker › Docker Volumes*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-bind-mounts

Yuvan was a backend developer at a billing SaaS startup in Chennai with a team of six engineers. The billing API was a Node.js service, and the team had moved local development into Docker so that everyone ran the same Node version and the same Postgres. That part worked. The trouble was the loop. Every time someone changed a single line, they ran `docker compose up --build`, waited about 3 minutes for the image to rebuild and the container to restart, and then tested.

Yuvan counted one ordinary day: 38 rebuilds. That was close to two hours of staring at build logs, per developer, per day. A senior engineer said "just bind mount the code" in a standup and moved on. Yuvan tried it that afternoon with `-v .:/app`, and the container crashed instantly with `Error: Cannot find module 'express'`. Worse, a test run left a `coverage` folder on the laptop owned by root that Yuvan could not delete without `sudo`. Bind mounts looked like magic in the standup and like a trap in practice.

![Map of this topic. A black header node labelled Bind Mounts points to six parts. What it is, a host folder that is shared. Two syntaxes, -v and --mount. Hidden image files, missing node_modules. Live reload, edit on host and run inside. Ownership and safety, UIDs and read only. Yuvan's slow team, 3 minute rebuilds.](../images/docker-bind-mounts/1796028120158-483043638.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Bind Mount Is

> 💡 **In one line**
> 
> A bind mount makes an existing file or folder on the host appear at a path inside a container, so both sides see the very same files and every change on one side shows up on the other immediately.

There is no copy and no sync job. The Linux kernel has a feature called a bind mount that lets the same directory appear at a second path. Docker uses it to attach a host path such as `/home/yuvan/billing-api/src` to a container path such as `/app/src`. Reads and writes go straight to the host's disk.

The key difference from a named volume: a volume is storage that Docker creates and manages under `/var/lib/docker/volumes`. A bind mount is storage that *you* already own, at a path you choose, and Docker simply points the container at it. Docker does not list it in `docker volume ls` and never deletes it.

> A volume is Docker's folder that your container uses. A bind mount is your folder that Docker lends to the container.

---

## 2. Two Ways to Write a Bind Mount

Docker accepts two syntaxes. They create the same kind of mount, but they behave differently in one important case.

```bash
docker run -d --name api -p 3000:3000 \
  -v "$PWD/src":/app/src:ro \
  billing-api:dev

docker run -d --name api2 -p 3001:3000 \
  --mount type=bind,source="$PWD/src",target=/app/src,readonly \
  billing-api:dev
```

*The short -v form is host:container:options. The --mount form spells out every field by name.*

- **Source must be a path:** in `-v`, a value that starts with `/`, `./` or `$PWD` is a bind mount. A plain word like `pgdata` is a named volume. One missing slash quietly changes the mount type.
- **Absolute paths on the CLI:** `docker run` needs an absolute host path, which is why people write `"$PWD/src"`. Quote it, because a path with a space breaks otherwise.
- **:ro or readonly:** the container can read but not write. Use it whenever the container only needs to read.
- **:z and :Z:** only on SELinux hosts such as RHEL or Fedora. They relabel the host path so the container is allowed to read it. `--mount` does not support them.

#### The difference that bites: a missing host path

```bash
docker run --rm --mount type=bind,source=/home/yuvan/missing,target=/data alpine:3.20 ls /data
docker run --rm -v /home/yuvan/missing:/data alpine:3.20 ls -ld /data
```

*Same typo in both. On a Linux host the outputs look like this.*

```plaintext
docker: Error response from daemon: invalid mount config for type "bind": bind source path does not exist: /home/yuvan/missing

Run 'docker run --help' for more information
drwxr-xr-x    2 root     root          4096 Nov 30 10:14 /data
```

`--mount` fails loudly. `-v` silently creates an empty folder owned by root on the host and mounts that. The container starts, finds nothing, and you spend twenty minutes wondering where your config went. Prefer `--mount` in scripts for exactly this reason.

| Behaviour | -v host:container | --mount type=bind |
|---|---|---|
| Host path missing | Creates an empty root owned folder | Fails with an error |
| Read only | :ro | readonly |
| SELinux relabel | :z or :Z | Not supported |
| Mount propagation | :rshared and similar | bind-propagation=rshared |
| Readability in scripts | Short but easy to misread | Longer, every field named |

---

## 3. How Live Code Reload Actually Works

This is the reason developers love bind mounts. The image contains Node, the dependencies and a start command. The source code comes from the laptop. When you save a file, the process inside the container sees the new file on its next read.

![Flow in two rows. First row from left to right: Edit in VS Code, saving src/routes/invoice.js. The host folder ~/billing-api/src. The kernel bind mount in yellow, the same files at a second path. Second row: the container path /app/src sees the change. In black, node --watch restarts and the new code runs in 2 seconds.](../images/docker-bind-mounts/1796028121004-160665182.png)

*Nothing is copied. The container reads the same files your editor just wrote.*

Seeing a new file is only half of it. Your app must also reload. Node 22 has a built in `--watch` flag, Python's Flask and Uvicorn have `--reload`, and Spring Boot has DevTools. The bind mount delivers the file; the watcher restarts the process.

> **Note**
> 
> On Docker Desktop for Mac and Windows, containers run inside a small Linux VM, so bind mounted files cross a file sharing layer. Code folders work well, but folders with tens of thousands of small files, like node_modules, are noticeably slower than on a Linux host. Mount only what you edit.

---

## 4. Where Did node_modules Go?

Yuvan's crash had a simple cause. A bind mount does not merge with what the image has at that path. It *covers* it completely, like placing a new folder on top of the old one.

![Decision diagram from top to bottom. A black node says the image has /app with package.json and node_modules. One branch, in white, mounts the whole project folder . onto /app; it leads to a grey result where node_modules is hidden and the app fails with Cannot find module express. The other branch, in yellow, mounts only ./src onto /app/src; it leads to a yellow result where node_modules is still visible, the app starts and edits show live.](../images/docker-bind-mounts/1796028121751-247676781.png)

*A bind mount hides whatever the image had at the target path. Mount narrowly.*

The image had run `npm ci` and created `/app/node_modules`. Mounting the laptop's project folder on `/app` replaced all of `/app`, and the laptop had no `node_modules`. Even if it had, packages with native code built for macOS would not load on Linux.

This is different from a new named volume, which Docker first fills with the image's files. Bind mounts never get that copy. The host folder always wins.

#### Two clean fixes

- **Mount narrowly:** bind mount `./src` onto `/app/src` and leave the rest of `/app` from the image. This is the simplest fix.
- **Mask with a volume:** keep `.:/app` but add an anonymous volume at `/app/node_modules`. The more specific mount wins, so the image's packages show through.

---

## 5. Ownership, Permissions and Safety

The root owned `coverage` folder was the second surprise. On a Linux host, the files a container writes keep the numeric user ID of the process that wrote them. If the container runs as root, the files are owned by root on your machine too.

```bash
docker run --rm -v "$PWD":/work alpine:3.20 touch /work/by-root.txt
docker run --rm --user "$(id -u):$(id -g)" -v "$PWD":/work alpine:3.20 touch /work/by-me.txt
ls -l by-*.txt
```

*The second command runs the container process with your own user and group IDs.*

```plaintext
-rw-r--r-- 1 yuvan yuvan 0 Nov 30 10:21 by-me.txt
-rw-r--r-- 1 root  root  0 Nov 30 10:21 by-root.txt
```

That output is from an Ubuntu 24.04 laptop running Docker Engine. On Docker Desktop for Mac, the file sharing layer maps ownership to your Mac user, so the problem often appears only later on a Linux CI runner. Build images that run as a normal user, or pass `--user` when the container writes into a bind mount.

#### Treat a bind mount like giving away a key

- **Read only by default:** config files, certificates and source code for a watcher rarely need write access.
- **Never mount / or /etc:** a container that can write to host system paths can break or take over the host.
- **Think twice about docker.sock:** mounting `/var/run/docker.sock` lets the container control Docker, which is equal to root on the host. Only trusted tools like CI agents should get it.

```bash
docker inspect -f '{{json .Mounts}}' api
```

*Check what a running container actually mounted. Output is shown pretty printed here.*

```plaintext
[
  {
    "Type": "bind",
    "Source": "/home/yuvan/billing-api/src",
    "Destination": "/app/src",
    "Mode": "ro",
    "RW": false,
    "Propagation": "rprivate"
  }
]
```

---

## 6. Yuvan's Dev Loop, Fixed Properly

With the two surprises understood, Yuvan rebuilt the setup in about an hour. Here is the image, which runs as the unprivileged `node` user that the official image already includes.

```dockerfile
FROM node:22-alpine
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY src ./src
USER node
EXPOSE 3000
CMD ["node", "src/server.js"]
```

*Dockerfile. Production uses exactly this image with the code baked in.*

```yaml
services:
  api:
    build: .
    command: ["node", "--watch", "src/server.js"]
    ports:
      - "3000:3000"
    environment:
      DATABASE_URL: postgres://billing:billing@db:5432/billing
    volumes:
      - type: bind
        source: ./src
        target: /app/src
        read_only: true
    depends_on:
      - db
  db:
    image: postgres:16
    environment:
      POSTGRES_USER: billing
      POSTGRES_PASSWORD: billing
    volumes:
      - pgdata:/var/lib/postgresql/data
volumes:
  pgdata:
```

*compose.yaml for local development. Compose resolves ./src relative to this file, so it works on every laptop.*

1. **Build once:** `docker compose up --build` builds the image with dependencies inside it.
2. **Mount only the code:** `./src` is bind mounted read only, so `/app/node_modules` from the image stays visible.
3. **Let the app reload:** `node --watch` restarts the process when a file under `src` changes.
4. **Keep data in a volume:** Postgres writes to the named volume `pgdata`, not to a host folder.
5. **Rebuild only on dependency changes:** after editing `package.json`, run `docker compose up --build` again.

```plaintext
api-1  | Billing API listening on port 3000
api-1  | Restarting 'src/server.js'
api-1  | Billing API listening on port 3000
```

That second line appeared about 2 seconds after Yuvan saved a file. Across the team, 38 rebuilds a day turned into 2 or 3, and roughly two hours per developer came back every day. The root owned folders stopped too, because the container now runs as `node`, which has UID 1000, the same as the first user on most Linux laptops.

> 💡 **What changed**
> 
> Docker did not get faster. Yuvan stopped rebuilding an image to deliver code that was already on the laptop. The image carries the stable parts, the bind mount carries the changing part, and a narrow read only mount avoids both surprises.

---

## 7. Common Myths

**✅ Pros**

- Reality: a bind mount covers the target path completely; image files there become invisible.
- Reality: production containers should carry their code in the image; bind mounts are mainly a development tool.
- Reality: -v creates a missing host path as an empty folder; only --mount stops you.
- Reality: Docker never deletes a bind mount source; docker volume prune does not touch it.

**❌ Cons**

- Myth: a bind mount merges your folder with what the image already has.
- Myth: bind mounting code is the normal way to deploy to production.
- Myth: a typo in the host path always gives an error.
- Myth: removing the container or pruning volumes cleans up bind mounted files.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Mounting . onto /app | node_modules and build output from the image vanish | Mount ./src only, or mask node_modules with a volume |
| Typo in a -v host path | Empty root owned folder, app finds no config | Use --mount in scripts so it fails loudly |
| Container runs as root | Root owned files appear in your project | Use a USER in the image or pass --user |
| Writable mounts everywhere | A bug or attacker can change host files | Add :ro or readonly unless writes are needed |
| Hardcoded paths like /home/yuvan | Compose file breaks on teammates' laptops | Use paths relative to the compose file |
| Bind mounting a single config file | Editors that save by replacing the file leave the container on the old copy | Mount the parent folder instead |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a bind mount? | A host path made visible at a container path, same files, no copy |
| Bind mount vs named volume? | Who manages the storage, where it lives, portability, prefill behaviour |
| Why did my image files disappear? | The mount covers the target path; mount narrowly or mask with a volume |
| -v vs --mount for binds? | -v creates missing paths, --mount errors; readonly and propagation syntax |
| Why are files root owned on my host? | UIDs carry across; run as a non root user or pass --user |
| Risks of mounting docker.sock? | Full control of Docker, effectively root on the host |

#### A weak answer and a strong one

> A bind mount is like a volume. You use -v to share a folder between the host and the container.

> A bind mount attaches an existing host path to a container path, so both see the same files with no copy. Docker does not manage it, so it is not in docker volume ls and nothing prunes it. It covers whatever the image had at that path, which is why mounting a whole Node project hides node_modules. I use it for live reload in development, mounted read only, and keep production code inside the image.

The strong answer explains the mechanism, names a real trap and says where to use it.

---

## 10. Try This Today

This takes about 15 minutes with Docker Desktop or Docker Engine on any free Linux VM.

- **Create a page:** make a folder with an `index.html` that says Hello.
- **Serve it:** run `docker run --rm -d --name web -p 8080:80 --mount type=bind,source="$PWD",target=/usr/share/nginx/html,readonly nginx:1.27` and open `http://localhost:8080`.
- **Edit live:** change the text in `index.html`, refresh the browser, and see it change with no rebuild.
- **Break it on purpose:** repeat with a misspelled source path using `-v`, then with `--mount`, and compare what happens.
- **Check the mount:** run `docker inspect -f '{{json .Mounts}}' web` and find Type, Source and RW.

---

## 11. Key Takeaways

- A bind mount shows an existing host path inside a container; both sides see the same files instantly.
- Docker does not manage bind mounts, so they never appear in docker volume ls and are never pruned.
- A bind mount covers the target path completely, so mount narrowly to keep the image's files visible.
- -v creates a missing host path silently, while --mount fails with a clear error.
- Use :ro or readonly by default, run containers as a non root user, and guard docker.sock.
- Next up is **Volume Lifecycle**, which follows a volume from creation through attach, detach and reuse to its final removal.
