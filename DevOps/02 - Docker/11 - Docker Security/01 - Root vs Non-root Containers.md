# Root vs Non-root Containers

*Docker › Docker Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-root-vs-non-root-containers

Harsh was a platform engineer at a payroll SaaS company in Gurugram. About 600 companies ran their monthly salaries through it, and a large private bank was about to sign a contract worth ₹1.2 crore a year. The bank had one condition: an external penetration test had to come back clean. Harsh was sure it would. The services ran in Docker on a set of hardened Ubuntu VMs, the firewall was tight, and TLS was everywhere.

On day two the testers found a bug in the PDF report service, an old HTML to PDF library that could be tricked into running a command. That alone was a medium finding. What turned it critical was what they found once inside: the process was running as root, and the container had `/var/run/docker.sock` mounted for an old feature that restarted workers. Within 20 minutes they had used the socket to start a new container with the host's disk mounted, and they were effectively root on the VM that held 14 months of salary slips. The report also listed 27 of 34 company images as running as uid 0.

The bank gave Harsh's team 3 weeks to fix it and pass a retest. The fix began with a question nobody had ever asked about these images: which user does this process actually run as?

![Map of this topic. A black header node reads Root vs Non-root Containers and points to six parts. What root really is, uid 0 on a shared kernel. Switching to non-root, the user flag, the compose user key and the USER instruction. Checking a container, inspect, id and docker top. Harsh's pentest, the retest that passed. Why it matters, mounts and the Docker socket. Interview questions, what they really ask.](../images/docker-root-vs-non-root-containers/1796028512753-761021722.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Root in a Container Really Means

> 💡 **In one line**
> 
> A root container runs its main process as user ID 0, and because containers share the host kernel, that uid 0 is the same uid 0 the host knows, unless you add user namespaces; a non-root container runs as an ordinary UID such as 1000 or 10001 that has no special rights anywhere.

A container is a normal Linux process with namespaces and cgroups around it. Namespaces change what the process can see. By default they do not change who the process is. Docker does not turn on the user namespace unless you configure it, so the kernel checks permissions for uid 0 in a container exactly as it would for uid 0 on the host.

Docker does take some power away. It drops many Linux capabilities by default, such as `SYS_ADMIN`, and applies a seccomp profile that blocks dozens of risky system calls. But root in a container still keeps capabilities like `CHOWN`, `DAC_OVERRIDE` and `SETUID`. `DAC_OVERRIDE` alone means it can read and write files regardless of their permission bits. So it is less than full host root, and still far more than an app needs.

---

## 2. Root Is the Default Nobody Chose

If a Dockerfile has no `USER` instruction, and the base image did not set one, the process runs as root. Most official base images, such as `ubuntu`, `debian`, `python` and `node`, leave the user unset. The `node` image does include a ready made user called `node` with UID 1000, but it does not switch to it for you.

#### Checking which user a container runs as

```bash
docker image inspect --format 'User: "{{.Config.User}}"' payroll/reports:2.8.0
docker exec reports id
docker top reports -eo user,pid,args
```

*The first reads the image config, the second asks inside the container, and the third shows the process as the host sees it.*

On one of Harsh's VMs, before the fix, the output looked like this.

```plaintext
User: ""
uid=0(root) gid=0(root) groups=0(root)
USER                PID                 ARGS
root                48211               node /app/server.js
```

An empty `User` means root. The last line is the important one: from the host, the container's Node.js process is simply a root process. To audit a whole server, Harsh used a short script.

```bash
#!/usr/bin/env bash
set -euo pipefail

docker ps --format '{{.Names}}' | while read -r name; do
  user="$(docker inspect --format '{{.Config.User}}' "$name")"
  printf '%-16s %s\n' "$name" "${user:-root (not set)}"
done
```

*audit.sh lists every running container and the user it was started with.*

```plaintext
reports          root (not set)
payroll-api      root (not set)
payroll-web      101
redis            root (not set)
```

Some images start as root and drop privileges themselves. The official `postgres` and `redis` entrypoints switch to their own user before starting the server, so check `docker top` too, not only the config.

---

## 3. Why It Matters: Mounts and the Socket

![Two paths side by side, each running top to bottom. Left path: the app runs as root, uid 0 inside. The kernel sees uid 0 because there is no user namespace. An attacker who gets a shell, highlighted in yellow, finds mounts and the Docker socket open. Right path: the app runs as uid 10001, set by USER. The kernel sees uid 10001, an ordinary user. An attacker who gets a shell, shown in black, gets permission denied.](../images/docker-root-vs-non-root-containers/1796028513525-716295583.png)

*The same bug lands very differently depending on the user.*

A container escape through a kernel bug is rare. The everyday danger is simpler: things you mounted into the container. Here is a demonstration on a test VM, where `/srv/reports` is owned by root with mode 755.

```bash
docker run --rm -v /srv/reports:/data alpine:3.20 touch /data/from-root
ls -l /srv/reports/from-root
docker run --rm --user 10001:10001 -v /srv/reports:/data alpine:3.20 touch /data/from-app
```

*The first container runs as root, the second as UID 10001.*

```plaintext
-rw-r--r-- 1 root root 0 Nov 27 11:02 /srv/reports/from-root
touch: /data/from-app: Permission denied
```

The root container created a root owned file on the host. The same is true for the Docker socket, which is owned by `root:docker` with mode 660. A root process can use it to start any container it likes, including one with the host disk mounted. A process running as UID 10001, which is not in the docker group, gets this:

```plaintext
permission denied while trying to connect to the Docker daemon socket at unix:///var/run/docker.sock
```

| What the attacker tries | Inside a root container | Inside a non-root container |
|---|---|---|
| Write to a bind mounted host folder | Works, files are owned by root | Only where UID 10001 has permission |
| Use a mounted docker.sock | Full control of the Docker host | Permission denied |
| Install tools with apt or apk | Works | Fails, cannot write system paths |
| Change files in the image | Can edit binaries and configs | Only files the app user owns |
| Exploit a kernel bug to escape | Lands as root on the host | Lands as an unprivileged user |

---

## 4. Running as Non-root

Moving an image from root to non-root follows the same six steps every time.

![Six steps to a non-root container in two rows. First row: check the user with inspect and docker top. Pick a numeric UID such as 1000 or 10001, highlighted in yellow. Fix ownership with COPY --chown. Second row: set the user with USER or the user flag, highlighted in yellow. Drop extras with cap_drop ALL. Final black node: enforce it with runAsNonRoot.](../images/docker-root-vs-non-root-containers/1796028514242-617993941.png)

*From an image that runs as root to one that cannot.*

There are three places to set the user. Each one overrides the one before it.

```dockerfile
FROM node:22-bookworm-slim
WORKDIR /app
COPY --chown=node:node package.json package-lock.json ./
RUN npm ci --omit=dev
COPY --chown=node:node . .
USER 1000:1000
EXPOSE 3000
CMD ["node", "server.js"]
```

*Dockerfile. USER sets the default for every container from this image. The numeric form 1000:1000 is the built in node user.*

```yaml
services:
  reports:
    image: payroll/reports:3.1.0
    user: "10001:10001"
    cap_drop:
      - ALL
    security_opt:
      - no-new-privileges:true
    read_only: true
    tmpfs:
      - /tmp
    volumes:
      - /srv/reports:/data
```

*compose.yaml. The user key overrides the image, and the rest removes extra powers.*

```bash
docker run -d --name reports --user 10001:10001 --cap-drop ALL --security-opt no-new-privileges:true payroll/reports:3.1.0
```

*The same settings with plain docker run.*

- **--user or user::** sets UID and GID. A UID with no entry in `/etc/passwd` still works; `id` just shows no name.
- **--cap-drop ALL:** removes every capability. Most web apps need none.
- **no-new-privileges:** stops a process from gaining privileges through setuid binaries like `su` or `sudo`.
- **read_only:** makes the image filesystem read only, with `tmpfs` for the folders that must be writable.

Some images are built non-root from the start. Google's distroless images have `:nonroot` tags that run as UID 65532, and `nginxinc/nginx-unprivileged` runs nginx as a normal user on port 8080. The `USER` instruction itself gets a full topic next.

---

## 5. The Friction, and How to Fix It

| Problem after switching | Why it happens | Fix |
|---|---|---|
| EACCES writing to /app/uploads | Files were copied as root | COPY --chown, or create the folder and chown it in the Dockerfile |
| Cannot write to a bind mount | Host folder is owned by root | chown the host folder to the app UID, or use a named volume |
| Cannot bind port 80 | Ports below 1024 can need privileges | Listen on 8080 and map 80:8080 outside |
| Random UID on OpenShift | restricted-v2 SCC assigns a UID from the project range | Make writable folders owned by group 0 with group write |
| runAsNonRoot refuses the pod | Image USER is a name, not a number | Use a numeric USER such as 1000:1000 |

On ports, Docker Engine sets `net.ipv4.ip_unprivileged_port_start` to 0 inside container network namespaces, so binding port 80 as non-root usually works under Docker. Other runtimes and clusters may not do this, which is why listening on 8080 is the portable habit.

> **Note**
> 
> Running as non-root does not stop a bug from being exploited. It limits what the attacker can do afterwards. That is the whole value, and it is a large one.

---

## 6. Going Further: User Namespaces and Enforcement

| Approach | Container root maps to | Trade off |
|---|---|---|
| Default root container | Host uid 0, with reduced capabilities | Easy, but weakest |
| Non-root USER | An ordinary host UID such as 10001 | Small image changes, works everywhere |
| userns-remap in daemon.json | A high, unprivileged host UID range | Daemon wide, can complicate volume ownership |
| Rootless Docker or Podman | The daemon itself runs as a normal user | Some networking and storage limits |

These layers stack. Non-root USER is the baseline because it travels with the image to any runtime. In Kubernetes you enforce it rather than hope for it.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: reports
spec:
  replicas: 2
  selector:
    matchLabels:
      app: reports
  template:
    metadata:
      labels:
        app: reports
    spec:
      securityContext:
        runAsNonRoot: true
        runAsUser: 10001
        runAsGroup: 10001
        fsGroup: 10001
        seccompProfile:
          type: RuntimeDefault
      containers:
        - name: reports
          image: payroll/reports:3.1.0
          ports:
            - containerPort: 8080
          securityContext:
            allowPrivilegeEscalation: false
            capabilities:
              drop: ["ALL"]
```

*With runAsNonRoot, the kubelet refuses to start a container that would run as UID 0.*

The Pod Security Standards *restricted* profile requires these settings, and namespaces can enforce it with the label `pod-security.kubernetes.io/enforce: restricted`.

---

## 7. Harsh's Retest, Done Properly

1. **Remove the socket:** the worker restart feature moved to a small API call, and `docker.sock` came out of every compose file.
2. **Audit:** run `audit.sh` on every VM and list the 27 root images by owner team.
3. **Fix images:** add `COPY --chown` and a numeric `USER`, and move apps from port 80 to 8080.
4. **Fix mounts:** `chown -R 10001:10001 /srv/reports` on the hosts that bind mount it.
5. **Harden runtime:** add `cap_drop: ALL`, `no-new-privileges` and `read_only` where the app allowed it.
6. **Gate CI:** fail the build if `docker image inspect` shows an empty or 0 user.

Two weeks later the testers ran the same PDF exploit. It still gave them a shell, because that library fix was scheduled separately. But the shell was `uid=10001`, `apk add` failed, the socket was gone, and the only host path they could write to was the report folder the app itself owned. The finding dropped from critical to low, and the bank signed.

> 💡 **What changed**
> 
> The bug was the same and the servers were the same. Only the user changed, and that turned a full host takeover into a contained, low impact finding. Non-root is cheap insurance you buy before you need it.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: without user namespaces, uid 0 in a container is uid 0 on the host kernel.
- Reality: non-root limits damage after a breach; it does not fix the bug itself.
- Reality: most apps run fine as non-root after a few ownership fixes.
- Reality: Docker usually lets non-root bind port 80, but 8080 works everywhere.

**❌ Cons**

- Myth: root in a container is a fake root and cannot hurt the host.
- Myth: non-root makes a container unhackable.
- Myth: switching to non-root breaks every application.
- Myth: a non-root process can never listen on port 80.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Mounting docker.sock into app containers | Root in the container controls the host | Never mount it into app containers |
| USER with a name only | Kubernetes cannot verify it is non-root | Use numeric UID and GID |
| chmod 777 to fix permission errors | Any user can now change your files | chown to the app UID instead |
| Adding USER before installing packages | apt or npm install fails | Install as root, switch USER near the end |
| Trusting the image without checking | Base image may still run as root | Check with inspect and docker top |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Is root in a container the same as root on the host? | Same uid 0 without user namespaces, fewer capabilities, still dangerous |
| How do you check a container's user? | docker inspect Config.User, docker exec id, docker top |
| Why is mounting docker.sock dangerous? | Root can start privileged containers and own the host |
| How do you run as non-root in Kubernetes? | runAsNonRoot, runAsUser, allowPrivilegeEscalation false, drop ALL |
| Rootless Docker versus userns-remap? | Rootless runs the daemon as a user; remap maps container root to a high UID range |

#### A weak answer and a strong one

> Containers are isolated, so running as root inside is fine. We only worry about root on the host.

> Containers share the host kernel, and Docker does not enable user namespaces by default, so uid 0 inside is uid 0 to the kernel, with fewer capabilities. I set a numeric USER in the image, drop all capabilities, add no-new-privileges, and in Kubernetes enforce runAsNonRoot. In a pentest we passed, the same exploit that once reached the host through a mounted docker.sock only got a uid 10001 shell after the fix.

The strong answer explains the kernel reason, lists concrete settings and shows the difference with a real result.

---

## 10. Try This Today

Use Docker Desktop or the free Play with Docker lab. It takes about 15 minutes.

- **Check:** run `docker run --rm alpine:3.20 id` and then `docker run --rm --user 10001:10001 alpine:3.20 id`.
- **See the host view:** start `docker run -d --name sleeper alpine:3.20 sleep 600` and run `docker top sleeper -eo user,pid,args`.
- **Test a mount:** create a folder, mount it with `-v`, and try `touch` as root and as 10001.
- **Fix an image:** take a small Node or Python Dockerfile, add `COPY --chown` and a numeric `USER`, rebuild, and confirm with `docker exec` and `id`.

---

## 11. Key Takeaways

- Without user namespaces, uid 0 in a container is uid 0 to the host kernel, with a reduced capability set.
- No USER instruction means root, and most base images leave it unset.
- Check users with docker image inspect, docker exec id and docker top.
- Non-root does not stop a bug; it shrinks what an attacker can do with it.
- Use a numeric USER, fix ownership with COPY --chown, and add cap_drop ALL and no-new-privileges.
- Never mount docker.sock into application containers.
- Next up is **USER Instruction**, which shows how to create users and groups in a Dockerfile and place USER correctly between build steps.
