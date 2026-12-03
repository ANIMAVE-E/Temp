# USER Instruction

*Docker › Docker Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-user-instruction

Aryan was the only platform engineer at a healthtech company in Chennai that stored lab reports for about 300 clinics. Eighteen services ran in Docker on six EC2 hosts. Before a large hospital chain would sign a contract worth ₹1.2 crore a year, it paid an outside firm to run a penetration test. The tester uploaded a crafted PDF to the thumbnail service, hit a bug in an old image library and got a shell inside the container in 9 minutes.

The report was blunt. The first command the tester ran was `id`, and it printed `uid=0(root)`. From there the tester installed `curl` with apt, read every file in the container, and wrote a file into `/var/log/thumbnailer`, a folder bind mounted from the host, as root. Fourteen of the 18 services ran as root. The strangest finding was that three of them already had a `USER app` line in their Dockerfiles and still ran as root. Aryan had three weeks before the retest.

![Map of this topic. A black header node labelled USER Instruction points to six parts. Root risk, what UID 0 allows. Real user, checked with inspect, top and id. Hardened image, with a numeric UID. Dropping privileges, gosu at start. Beyond USER, user namespaces and rootless mode. Interview questions, what they really ask.](../images/docker-user-instruction/1796023069377-298862338.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What USER Means for Security

> 💡 **In one line**
> 
> The USER instruction sets the default user and group that the container's main process runs as, and in security terms it is the cheapest way to make sure a bug in your app hands an attacker an unprivileged account instead of root.

You already know the syntax: `USER 10001:10001` or `USER app:app`, and the last USER in the final stage wins. This lesson looks at the security side. The key word in the definition is **default**. USER is written into the image config, and anything that starts the container can replace it: `docker run --user`, the `user:` key in a Compose file, or a Kubernetes `runAsUser`. That is exactly how Aryan's three services ended up as root.

![Top to bottom chain showing who decides the user. A white node, image config, USER 10001:10001. Then a yellow node, run time overrides such as docker run --user and the compose user key. Then a white node, platform rules such as Kubernetes runAsUser and OpenShift security context constraints. At the bottom a black node, process UID, what the kernel actually sees.](../images/docker-user-instruction/1796023070866-354035791.png)

*The image only suggests a user. Every layer below it can change the answer.*

> USER sets a default. Only the running process tells you the truth.

---

## 2. What Root Buys an Attacker

Without user namespaces, UID 0 inside a container is the same UID 0 the host kernel knows. Docker removes many capabilities, so it is a weaker root, but it is still the best account an attacker can land on.

| After a break in | Process runs as root | Process runs as UID 10001 |
|---|---|---|
| Install tools with apt or apk | Works, attacker adds curl, nmap, miners | Fails with permission denied |
| Change app code or config in the image | Can rewrite any file | Cannot touch root owned files |
| Write to a bind mounted host folder | Files land on the host owned by root | Only where the host allows UID 10001 |
| Read secrets in other users' files | Every file is readable | Only files the app user can read |
| Use a kernel bug to escape | May become root on the host | Lands as an unprivileged host UID |

Running as non root is not a complete defence. It is one layer that costs almost nothing, which is why the CIS Docker Benchmark asks for it and why scanners flag it.

---

## 3. Checking Who a Container Really Runs As

Aryan's first job was to find the truth for all 18 services. Three commands answer it. The outputs below are from Docker Engine 27 on Amazon Linux 2023; your IDs will differ.

```bash
docker image inspect registry.example.in/thumbnailer:3.3.1 --format 'image user=[{{.Config.User}}]'
docker inspect thumbnailer --format 'container user=[{{.Config.User}}]'
docker top thumbnailer
```

*The image config, the running container's config, and the process list as the host kernel sees it.*

```plaintext
image user=[app]
container user=[root]
UID      PID     PPID    C    STIME   TTY   TIME       CMD
root     48213   48190   0    10:02   ?     00:00:01   /usr/local/bin/python /usr/local/bin/gunicorn --bind 0.0.0.0:8080 src.app:app
```

The image said `app`, but the container said `root`. Someone had added `user: root` to the Compose file months earlier to get past a volume permission error, and nobody removed it. `docker top` runs `ps` on the host, so its UID column is the one that matters.

```bash
docker exec thumbnailer id
```

*`docker exec` uses the container's user unless you pass `-u`.*

```plaintext
uid=0(root) gid=0(root) groups=0(root)
```

---

## 4. A Hardened Dockerfile Pattern

Here is the thumbnail service after Aryan's rewrite. Every line has a security reason.

```dockerfile
FROM python:3.12-slim AS build
WORKDIR /build
COPY requirements.txt .
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

FROM python:3.12-slim
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
RUN groupadd --system --gid 10001 app \
 && useradd --system --uid 10001 --gid 10001 --no-create-home --shell /usr/sbin/nologin app \
 && find / -xdev -perm /6000 -type f -exec chmod a-s {} + \
 && mkdir -p /data/uploads \
 && chown 10001:10001 /data/uploads
COPY --from=build /install /usr/local
WORKDIR /app
COPY src/ ./src/
USER 10001:10001
EXPOSE 8080
CMD ["gunicorn", "--bind", "0.0.0.0:8080", "--workers", "3", "src.app:app"]
```

*Checked with hadolint, no warnings.*

- **Numeric UID and GID:** `USER 10001:10001` works even if `/etc/passwd` is missing, and Kubernetes can verify a number is not 0. A name like `app` cannot be checked by the kubelet.
- **Code stays owned by root:** `COPY src/` without `--chown` leaves files owned by root with mode 644. The app can read its code but cannot rewrite it, so an attacker cannot plant a backdoor that survives a worker restart.
- **One writable folder:** only `/data/uploads` belongs to UID 10001. When a fresh named volume is mounted there, Docker copies this ownership into the volume.
- **Setuid bits removed:** `find / -xdev -perm /6000` finds binaries like `su` and `passwd` that can raise privileges, and `chmod a-s` disarms them.
- **No login shell, no home:** the account exists only to own a process.

Scanners catch the obvious cases. hadolint rule DL3002 fires only when the last USER is explicitly root, so it says nothing about a Dockerfile with no USER at all. Trivy's misconfiguration check DS002 does flag a missing USER, so Aryan ran both.

```bash
hadolint --no-color Dockerfile.old
```

```plaintext
Dockerfile.old:4 DL3002 warning: Last USER should not be root
Dockerfile.old:4 DL3066 info: Non-numeric user-id may not be resolvable by host system
```

---

## 5. Entrypoints That Start as Root

Some containers genuinely need root for a moment at start, usually to fix ownership on a bind mounted host folder they cannot control at build time. The official postgres and redis images handle this with a privilege drop: start as root, do the one privileged step, then replace the process with the app running as a normal user.

```bash
#!/bin/sh
set -eu
if [ "$(id -u)" = "0" ]; then
  chown -R 10001:10001 /data/uploads
  exec gosu 10001:10001 "$0" "$@"
fi
exec "$@"
```

*entrypoint.sh, checked with shellcheck. On Alpine images use su-exec instead of gosu.*

The first pass runs as root, fixes the folder and calls itself again through `gosu` as UID 10001. The second pass skips the `if` and uses `exec` so the app becomes PID 1 and receives stop signals directly.

> **Note**
> 
> A privilege drop still starts the container as root, so a Kubernetes pod with `runAsNonRoot: true` will refuse it. Prefer fixing ownership at build time, as in the Dockerfile above, and keep the drop pattern for images you do not control.

#### Ports below 1024

Non root processes traditionally cannot bind ports under 1024. Since Docker Engine 20.10, Docker sets `net.ipv4.ip_unprivileged_port_start=0` inside each container's own network namespace, so a non root nginx can listen on 80. Other runtimes and host networking may not do this, so the safe habit is to listen on 8080 inside the container and map the port outside.

---

## 6. Defence Beyond the USER Line

USER limits what the app process can do. Three more settings limit what happens if something still tries to become root.

| Setting | Where you set it | What it stops |
|---|---|---|
| no-new-privileges | docker run --security-opt no-new-privileges, or daemon.json | setuid binaries and file capabilities raising privileges after start |
| userns-remap | daemon.json on the host, needs a daemon restart | container UID 0 being host UID 0 |
| Rootless Docker | dockerd runs as a normal user | the daemon itself having root on the host |
| Kubernetes equivalent | allowPrivilegeEscalation: false, runAsNonRoot: true | the same escalation, enforced by the cluster |

```json
{
  "userns-remap": "default",
  "no-new-privileges": true
}
```

*/etc/docker/daemon.json. The value default makes Docker create a dockremap user and use its range from /etc/subuid.*

![Two rows showing user namespace remapping. First row: a white node, container UID 0, then a yellow node, userns-remap with offset 231072, then a black node, host UID 231072. Second row: a white node, container UID 10001, then a yellow node, same offset plus 231072, then a black node, host UID 241073.](../images/docker-user-instruction/1796023071957-695046622.png)

*With userns-remap, every container UID is shifted into a range the host treats as nobody special.*

userns-remap is powerful but heavy. Images and containers move to a new folder such as `/var/lib/docker/231072.231072`, so existing ones vanish from view after the switch, and bind mounts need matching ownership. Aryan kept it on the list for later and turned on no-new-privileges first.

---

## 7. Aryan's Services, Fixed Properly

With the checks and the pattern ready, Aryan worked through all 18 services in 11 working days.

1. **Measure the truth:** `docker top` on every host, not just the Dockerfiles, which found the three Compose overrides.
2. **Pick one UID:** 10001:10001 for every service, so volumes and file permissions stayed predictable.
3. **Rewrite the Dockerfiles:** numeric USER, root owned code, one writable folder, setuid bits removed.
4. **Delete the overrides:** every `user: root` in Compose was removed and replaced with the numeric user.
5. **Add no-new-privileges:** per service in Compose and as a daemon default.
6. **Gate it in CI:** a small script fails the pipeline if an image runs as root or uses a named user.

```yaml
services:
  thumbnailer:
    image: registry.example.in/thumbnailer:3.4.0
    user: "10001:10001"
    security_opt:
      - no-new-privileges:true
    ports:
      - "8080:8080"
    volumes:
      - uploads:/data/uploads
volumes:
  uploads:
```

*compose.yaml. Setting user here as well makes the intent visible to anyone reading the file.*

```bash
#!/usr/bin/env bash
set -euo pipefail
image="$1"
user="$(docker image inspect "$image" --format '{{.Config.User}}')"
uid="${user%%:*}"
if [ -z "$uid" ] || [ "$uid" = "root" ] || [ "$uid" = "0" ]; then
  echo "FAIL: $image runs as root (USER='$user')"
  exit 1
fi
case "$uid" in
  *[!0-9]*)
    echo "FAIL: $image uses a named user '$user', use a numeric UID"
    exit 1
    ;;
esac
echo "OK: $image runs as $user"
```

*check-user.sh, run in CI after every build. Checked with shellcheck.*

```plaintext
OK: registry.example.in/thumbnailer:3.4.0 runs as 10001:10001
```

> 💡 **What changed**
> 
> Aryan stopped trusting the Dockerfile alone. The fix was a chain: a numeric USER in the image, no overrides in Compose, no way to climb back up, and a CI check plus docker top to prove the process UID every time.

At the retest the tester used the same PDF trick and got a shell again, because the library bug was fixed only a week later. This time `id` printed `uid=10001`, apt failed, the code was read only to that user, and the host log folder was out of reach. The report rated the finding medium, and the hospital chain signed.

---

## 8. Common Myths

**✅ Pros**

- Reality: USER is a default; Compose, docker run and Kubernetes can all override it, so check the running process.
- Reality: container root is the host's UID 0 with fewer capabilities, unless user namespaces are on.
- Reality: since Docker 20.10 a non root process can bind port 80 inside a container, and 8080 works everywhere.
- Reality: a non root user is one layer; you still patch images, drop capabilities and limit mounts.

**❌ Cons**

- Myth: if the Dockerfile has USER, the container can never run as root.
- Myth: root inside a container is fake and harmless.
- Myth: web servers must run as root to listen on port 80.
- Myth: once the app is non root, the container is secure.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Adding user: root to fix a volume error | The image's USER is silently ignored | Fix ownership in the image or the volume |
| Using COPY --chown on all the code | The app can rewrite its own code after a break in | Keep code root owned, chown only writable folders |
| USER app instead of a number | Kubernetes runAsNonRoot cannot verify it | Use USER 10001:10001 |
| Leaving sudo or setuid binaries in the image | An attacker can climb back to root | Remove setuid bits and add no-new-privileges |
| Checking only hadolint | No USER at all passes DL3002 | Also run Trivy and check docker top |

---

## 10. Interview Questions on This Topic

Security rounds often include a non root question, usually as a follow up to a Dockerfile you wrote.

| Question | What a strong answer includes |
|---|---|
| Why not run containers as root? | Container root is host UID 0 without userns; apt, file writes, mounts and escapes all get easier |
| Your image has USER but runs as root. Why? | Overrides: docker run --user, compose user:, Kubernetes runAsUser; verify with docker top |
| Why a numeric UID? | Works without /etc/passwd, kubelet can verify non root, consistent volume ownership |
| How do official images handle root at start? | Entrypoint fixes ownership then execs gosu or su-exec to drop to a normal user |
| What is userns-remap? | Maps container UIDs to a subordinate host range, so container root is an unprivileged host user |

#### A weak answer and a strong one

> I add USER to the Dockerfile so the container does not run as root.

> I create a system user with a fixed UID like 10001, keep the code root owned, give that user only the folders it writes to, and end with USER 10001:10001. Then I verify the running process with docker top, because Compose or Kubernetes can override USER. I add no-new-privileges, and in CI a check fails any image that runs as root. On one project this turned a pen test shell from root into an account that could not install anything.

The strong answer treats USER as part of a chain and proves the result.

---

## 11. Try This Today

This takes about 20 minutes on Docker Desktop, WSL or a free tier Linux instance.

- **See the default:** run `docker run --rm python:3.12-slim id` and note that it prints root.
- **Build the hardened image:** copy the Dockerfile above with a tiny Flask app in `src/app.py` and run `docker build -t thumb .`.
- **Prove the user:** start it with `docker run -d --name thumb -p 8080:8080 thumb`, then compare `docker top thumb` and `docker exec thumb id`.
- **Try to break it:** run `docker exec thumb sh -c 'touch /app/src/x'` and watch it fail, then try `touch /data/uploads/x` and watch it work.
- **Override it:** run the image with `--user 0` and see how easily USER is replaced.

---

## 12. Key Takeaways

- USER sets a default user; docker run, Compose and Kubernetes can override it, so always check the running process.
- Use a numeric UID and GID, keep code owned by root, and give the app user only the folders it writes to.
- Remove setuid bits and turn on no-new-privileges so nothing can climb back to root.
- If root is needed at start, drop to a normal user with gosu or su-exec and exec the app.
- userns-remap and rootless Docker add deeper layers when the risk justifies the extra setup.
- Next up is **Read-only Filesystem**, which shows how to stop even the app user from writing anywhere it should not.
