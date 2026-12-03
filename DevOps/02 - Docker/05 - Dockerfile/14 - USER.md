# USER

*Docker › Dockerfile*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-user

Viraj was a platform engineer at a logistics company in Hyderabad that tracked about 60,000 shipments a day. A large private bank wanted to use their tracking API, and the bank's security team sent a checklist before signing. Item 14 said: *no production container may run as root*. Viraj ran Trivy across the company's 42 images that evening. Thirty eight of them failed that one check.

The deadline was 12 days. Viraj's first attempt was quick: add `USER nobody` to the shipment API Dockerfile and redeploy to staging. Within two minutes the label printing endpoint crashed with `Permission denied`, and on the Kubernetes cluster the new pods never even started. This topic walks through what `USER` really does, why both failures happened, and how Viraj got all 42 images passing without breaking a single feature.

![Map of this topic. A black header node labelled USER points to six parts. Why root is risky, because UID 0 is real root. Creating a user with useradd or adduser. What USER changes, for RUN, CMD and ENTRYPOINT. File ownership, COPY --chown and EACCES errors. Kubernetes rules, where numeric UIDs win. Interview questions, what they really ask.](../images/docker-user/1796022613198-105681097.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What USER Actually Does

> 💡 **In one line**
> 
> USER is a Dockerfile instruction that sets the user, and optionally the group, that every following RUN instruction and the container's main process (CMD or ENTRYPOINT) run as, so the app does not run as root by default.

The syntax is `USER <user>[:<group>]` or `USER <UID>[:<GID>]`. The user must already exist in the image if you use a name, and the last `USER` line in the final stage decides who the container runs as.

If a Dockerfile has no USER line, and the base image does not set one, the container runs as **root**, UID 0. Most official language images, such as `python`, `node` and `golang`, leave the user as root, even when they ship a ready made non root account.

```bash
docker image inspect python:3.12-slim --format 'user=[{{.Config.User}}]'
docker run --rm python:3.12-slim id
```

*An empty user in the image config means root. The output is from Docker Engine 27 on Ubuntu 24.04.*

```plaintext
user=[]
uid=0(root) gid=0(root) groups=0(root)
```

---

## 2. Why Root in a Container Is a Real Risk

Containers isolate processes with namespaces and cgroups, but with default Docker settings the root user inside a container is the same UID 0 as root on the host. Docker drops many capabilities, so container root is weaker than host root, yet it is still the most dangerous user to hand an attacker.

| Situation | If the app runs as root | If the app runs as UID 10001 |
|---|---|---|
| Remote code execution bug in a library | Attacker can rewrite any file in the container | Attacker is limited to files UID 10001 owns |
| Host directory bind mounted into the container | Files can be changed or created as host root | Only files the host lets UID 10001 touch |
| Container escape through a kernel bug | Attacker may land as root on the host | Attacker lands as an unprivileged user |
| Installing tools after a break in | apt or apk works, so attackers add tools | Package installs fail |

Running as non root does not make a container secure on its own. It is one layer, and a cheap one, which is why almost every benchmark, including the CIS Docker Benchmark, asks for it. hadolint warns with rule DL3002 when the last USER is root, and Trivy flags images with no non root user.

> Root inside a container is not fake root. It is real root with some of its powers taken away.

---

## 3. Creating a Non Root User

The commands depend on the base image's distribution. Use a fixed UID and GID above 10000 so they never clash with users on the host or in mounted volumes.

```dockerfile
FROM python:3.12-slim
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
WORKDIR /app
RUN groupadd --system --gid 10001 app \
 && useradd --system --uid 10001 --gid app --no-create-home --shell /usr/sbin/nologin app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY --chown=app:app . .
RUN mkdir -p /app/tmp && chown app:app /app/tmp
USER 10001:10001
EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
```

*Viraj's final shipment API Dockerfile. Packages install as root, then the user switch happens just before CMD.*

| Base image | Create a user | Ready made user |
|---|---|---|
| Debian or Ubuntu (python:3.12-slim) | groupadd --system and useradd --system | Ubuntu 24.04 image has ubuntu, UID 1000 |
| Alpine (node:22-alpine) | addgroup -S -g 10001 app and adduser -S -u 10001 -G app -H app | Node images have node, UID 1000 |
| Distroless | No shell, so you cannot run useradd | The :nonroot tags use nonroot, UID 65532 |
| Red Hat UBI | useradd works | UBI language images such as ubi9/python-312 use UID 1001 |

The `--no-create-home` and `/usr/sbin/nologin` options keep the account minimal: no home directory to fill with secrets, no login shell.

---

## 4. What USER Changes and What It Does Not

USER affects instructions that execute something. It does not change who owns files that are copied in.

![Build timeline across two rows. First row: FROM and RUN instructions run as root, UID 0. RUN useradd creates the app user with UID 10001. COPY --chown, highlighted in yellow, makes the files owned by app. Second row: USER 10001:10001, highlighted in yellow, switches the user for everything after it. Finally, in black, CMD at run time starts the process as UID 10001.](../images/docker-user/1796022613865-578553306.png)

*Do privileged work first, switch user late, and set file ownership explicitly.*

- **Affected by USER:** RUN, CMD and ENTRYPOINT that come after it, plus `docker exec` sessions, which default to the image user.
- **Not affected:** COPY and ADD. Copied files are owned by root unless you pass `--chown`, whatever USER says.
- **Order matters:** a RUN that installs packages after USER app fails, because apt and pip system installs need root.
- **Multi stage builds:** each stage starts from its own base image user. Only the final stage's last USER reaches production.

You can switch back for one privileged step with `USER root`, do the work, and switch again. Keep the final USER non root.

---

## 5. Fixing File Ownership

This was Viraj's first failure. The label endpoint wrote PDFs to `/app/tmp`. The files had been copied in as root, so the app user could read them but not write next to them.

```plaintext
File "/app/labels.py", line 41, in render_label
    with open(path, "wb") as f:
         ^^^^^^^^^^^^^^^
PermissionError: [Errno 13] Permission denied: '/app/tmp/label-58213.pdf'
```

*From the staging container logs after adding USER without fixing ownership.*

```bash
docker run --rm --entrypoint sh shipment-api:2.3 -c 'id; ls -ld /app/tmp'
```

*Checking who the container runs as and who owns the folders.*

```plaintext
uid=10001(app) gid=10001(app) groups=10001(app)
drwxr-xr-x 2 app  app  4096 Nov 30 09:12 /app/tmp
```

After the fix, `COPY --chown=app:app` sets ownership while copying, and the extra `mkdir` and `chown` prepares the one folder the app writes to. Give the app user write access only where it needs it. Code files can stay owned by root and read only, which is even safer when the app never changes them.

> **Note**
> 
> Avoid `RUN chown -R app:app /app` after a big COPY. It copies every file into a new layer and can double the image size. `COPY --chown` sets ownership in the same layer.

---

## 6. Numeric UIDs, Kubernetes and OpenShift

Viraj's second failure was on Kubernetes. The cluster policy set `runAsNonRoot: true`, and the image said `USER app`. The kubelet cannot look inside `/etc/passwd` to learn which UID *app* is, so it refuses to start the container.

```plaintext
NAME                            READY   STATUS                       RESTARTS   AGE
shipment-api-6d9c7b8f5d-2xkqp   0/1     CreateContainerConfigError   0          41s

Error: container has runAsNonRoot and image has non-numeric user (app), cannot verify user is non-root
```

*From kubectl get pods and kubectl describe pod on the staging cluster.*

![Decision flow. A black header: pod with runAsNonRoot true. It leads to a white node: the kubelet reads the user, from the pod spec first, then the image USER. Three outcomes follow. In yellow, numeric and not 0, such as USER 10001, so the pod starts. In white, named user only, such as USER app, which cannot be verified. In grey, root or empty, which is blocked because it would run as root.](../images/docker-user/1796022614503-307877630.png)

*Use a numeric USER and the check passes without extra pod settings.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: shipment-api
spec:
  replicas: 3
  selector:
    matchLabels:
      app: shipment-api
  template:
    metadata:
      labels:
        app: shipment-api
    spec:
      securityContext:
        runAsNonRoot: true
        runAsUser: 10001
        runAsGroup: 10001
        fsGroup: 10001
      containers:
        - name: api
          image: registry.example.in/shipment-api:2.3
          ports:
            - containerPort: 8000
          securityContext:
            allowPrivilegeEscalation: false
            readOnlyRootFilesystem: true
            capabilities:
              drop: ["ALL"]
          volumeMounts:
            - name: tmp
              mountPath: /app/tmp
      volumes:
        - name: tmp
          emptyDir: {}
```

*The pod spec can also set the user. fsGroup makes mounted volumes writable by group 10001, and the emptyDir gives the read only container one writable folder.*

OpenShift goes further. Under its default restricted security context constraint, it ignores the image USER and runs the container with a random high UID from the project's range, with group 0. Images built for OpenShift make writable paths group owned by 0 and group writable, usually with `chgrp -R 0 /app/tmp && chmod -R g=u /app/tmp`.

---

## 7. Viraj's Audit, Fixed Properly

With both failures understood, Viraj turned the fix into a repeatable recipe and finished all 42 images in 8 working days.

1. **Find the root images:** Trivy and hadolint listed every Dockerfile with no USER or a last USER of root.
2. **Pick one UID:** 10001 for every service, so volume permissions and pod specs stayed consistent.
3. **Create the user early, switch late:** useradd near the top, USER 10001:10001 just before CMD.
4. **Set ownership while copying:** COPY --chown for app files and a chown only on the folders the app writes to.
5. **Test by running, not just building:** each image ran its health check and one real request in CI as UID 10001.
6. **Lock it in:** hadolint DL3002 became a failing CI check, and the cluster kept runAsNonRoot on every namespace.

For debugging, Viraj still had root when needed, without baking it into the image.

```bash
docker run --rm --user 0 shipment-api:2.3 id
docker exec -u 0 -it shipment-api sh
docker run --rm --user 4242:4242 shipment-api:2.3 id
```

*`--user` overrides USER at run time. A UID that has no entry in /etc/passwd still works, it simply has no name.*

```plaintext
uid=0(root) gid=0(root) groups=0(root)
uid=4242 gid=4242 groups=4242
```

> 💡 **What changed**
> 
> Viraj stopped treating USER as a single line to paste. It is a contract with the rest of the Dockerfile and the platform: the user must exist, own what it writes, and be numeric so Kubernetes can check it.

The bank's next scan reported 42 of 42 images running as non root, and the contract was signed on schedule.

---

## 8. Common Myths

**✅ Pros**

- Reality: by default, container root is the same UID 0 as host root, with some capabilities dropped.
- Reality: USER does not change COPY ownership; use --chown or chown the folders that need writes.
- Reality: Kubernetes runAsNonRoot can only verify a numeric UID.
- Reality: you can still debug as root with docker exec -u 0 when you need it.

**❌ Cons**

- Myth: root inside a container is harmless because it is isolated.
- Myth: after USER app, every copied file belongs to app automatically.
- Myth: USER app and USER 10001 behave the same everywhere.
- Myth: a non root image makes debugging impossible.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| USER before package installs | apt, apk or pip fails with permission errors | Install as root, switch USER near the end |
| No --chown on COPY | App crashes with EACCES when writing | COPY --chown and chown only writable folders |
| RUN chown -R on a big folder | Image size can nearly double | Set ownership during COPY instead |
| Named USER with runAsNonRoot | Pods stuck in CreateContainerConfigError | Use a numeric USER such as 10001:10001 |
| Only checking the build | Runtime permission bugs reach production | Run the container and hit a real endpoint in CI |

---

## 10. Interview Questions on This Topic

Questions about USER often lead into wider container security discussions, so answer with the reasons, not just the syntax.

| Question | What a strong answer includes |
|---|---|
| Why not run containers as root? | UID 0 maps to host root by default; impact of RCE, mounts and escapes |
| Which instructions does USER affect? | RUN, CMD, ENTRYPOINT and exec; not COPY or ADD ownership |
| Why a numeric UID? | runAsNonRoot can verify it; no dependency on /etc/passwd |
| App gets permission denied after adding USER. Fix? | COPY --chown, chown writable folders, or mount a writable volume |
| How does OpenShift differ? | Random UID in group 0, so make writable paths group 0 and group writable |

#### A weak answer and a strong one

> We use USER so the container is not root. It is a best practice for security.

> Without USER the process runs as UID 0, which is real root with fewer capabilities, so an RCE or a bind mount becomes far more dangerous. I create a system user with a fixed UID like 10001, install packages as root, COPY with --chown, and set USER 10001:10001 just before CMD so Kubernetes runAsNonRoot can verify it. When we rolled this out across 42 images, the two things that broke were write permissions and named users on Kubernetes.

The strong answer gives the reason, the exact recipe and the real failure modes, which is what interviewers listen for.

---

## 11. Try This Today

This needs only Docker Desktop, Docker in WSL, or a free tier Ubuntu instance, and takes about 20 minutes.

- **See the default:** run `docker run --rm python:3.12-slim id` and confirm UID 0.
- **Build a non root image:** write a Dockerfile from `python:3.12-slim` that creates UID 10001, copies a tiny script with --chown and sets `USER 10001:10001`.
- **Break it on purpose:** make the script write to a folder you did not chown and read the Permission denied error.
- **Fix it:** add `mkdir` and `chown` for that folder, rebuild and run again.
- **Override at run time:** try `--user 0` and `--user 4242:4242` and compare the `id` output.
- **Lint it:** run `hadolint Dockerfile` with and without the USER line and look for DL3002.

---

## 12. Key Takeaways

- Without USER, containers run as root, UID 0, which is real root with some capabilities removed.
- USER changes who runs RUN, CMD, ENTRYPOINT and exec sessions, but not who owns copied files.
- Create a system user with a fixed UID, install as root, COPY --chown, then switch USER just before CMD.
- Use a numeric USER such as 10001:10001 so Kubernetes runAsNonRoot can verify it, and plan for random UIDs on OpenShift.
- Use docker run --user or docker exec -u 0 to debug without shipping a root image.
- Next up is **VOLUME**, which covers where a container's data should live so it survives restarts and rebuilds.
