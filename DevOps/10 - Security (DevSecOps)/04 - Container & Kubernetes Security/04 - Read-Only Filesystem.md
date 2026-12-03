# Read-Only Filesystem

*Security (DevSecOps) › Container & Kubernetes Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-read-only-filesystem

Ahana was a site reliability engineer at an online fashion store in Hyderabad. The storefront was a Next.js app running as 6 pods on Kubernetes, and the team had already done the right thing from the last audit: every container ran as a non-root user. Then, on the first night of the big winter sale, a customer tweeted a screenshot. The sale page was showing a "special UPI offer" with a QR code that did not belong to the company.

An attacker had found a path traversal bug in the product review image upload. Instead of saving a photo under the uploads folder, the request wrote a new `index.html` into the app's prebuilt pages. The container ran as UID 10001, but a careless `chown -R` in the Dockerfile had made that user the owner of the whole `/app` folder, so the write worked. For 47 minutes, about 2,300 shoppers saw the fake page, and the company refunded ₹6.1 lakh to people who paid the scammer's QR code. Ahana's lead asked one question in the review: "Why was the app able to change its own files at all?"

![Map of this topic. A black header node, Read-Only Filesystem, points to six parts inside a dashed box. What it is, an immutable container. Kubernetes setup with readOnlyRootFilesystem and emptyDir. What it stops and what it does not. Common write paths for nginx, Java and Next.js. Docker and Compose with the read only flag and tmpfs. And interview questions, what they really ask.](../images/security-devsecops-read-only-filesystem/1796026257147-797877397.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Read-Only Root Filesystem Is

> 💡 **In one line**
> 
> A read-only root filesystem means the container's own files, everything that came from the image, are mounted so nothing can be written to them at runtime, and the app may write only to a few volumes you mount on purpose.

Every container gets a thin writable layer on top of its image layers. Anything the process writes, whether a log file, a cache or an attacker's script, lands in that layer. Turning on read only removes that writable layer from use. The kernel itself refuses the write and returns the error `EROFS`, shown to users as *Read-only file system*.

This fits a simple idea: a container should be **immutable**. If you want different code, you build a new image and redeploy. Nothing should ever be patched or changed inside a running container, so there is no reason to let anything write there.

---

## 2. What It Stops and What It Does Not

Read only is strong against tampering and persistence. It is not a cure for every attack, and an honest engineer knows both sides.

| Attack step | Writable root filesystem | Read-only root filesystem |
|---|---|---|
| Overwrite app pages or code | Works if the user owns the files | Blocked by the kernel |
| Drop a web shell next to the app | Works | Blocked |
| Install tools with apt-get or apk | Works if running as root | Blocked even as root |
| Change config such as nginx.conf | Works if writable | Blocked |
| Download a script into /tmp | Works | Still works if /tmp is a writable volume |
| Steal secrets the app can read | Works | Still works, read only does not hide data |

The last two rows matter. A writable `/tmp` is still a place to drop files, so you keep it small and, where the runtime allows, mount it with `noexec`. And read only does nothing about data the app can already read, which is why secrets handling and network policies are separate layers.

![What happens when an app opens a file to write with the open system call. If the path is on the root filesystem, which is mounted read only and highlighted in yellow, the kernel returns EROFS, Read-only file system, shown as the black outcome node. If the path is on a mounted volume such as emptyDir or tmpfs, the write succeeds, capped by sizeLimit.](../images/security-devsecops-read-only-filesystem/1796026258460-622651074.png)

*The kernel decides per path. Only the volumes you mount are writable.*

---

## 3. Trying It in Docker and Compose

Docker has a single flag for this. The outputs below are from Docker Engine 27 on an Ubuntu 24.04 laptop; your container IDs and sizes will differ.

```bash
docker run --rm --read-only alpine:3.20 touch /etc/hacked
```

*Start a container with a read only root filesystem and try to create a file.*

```plaintext
touch: /etc/hacked: Read-only file system
```

Most real apps need a scratch folder. A `tmpfs` mount gives them one in memory, and Docker lets you add mount options to it.

```bash
docker run --rm --read-only \
  --tmpfs /tmp:rw,noexec,nosuid,size=64m \
  alpine:3.20 sh -c 'touch /tmp/ok && ls -l /tmp && df -h /tmp'
```

```plaintext
total 0
-rw-r--r--    1 root     root             0 Nov 30 10:12 ok
Filesystem                Size      Used Available Use% Mounted on
tmpfs                    64.0M         0     64.0M   0% /tmp
```

- **--read-only:** mounts the container's root filesystem read only.
- **--tmpfs /tmp:** adds an in memory folder that disappears when the container stops.
- **noexec:** means files in it cannot be run as programs, so a downloaded binary will not start directly.
- **nosuid:** ignores setuid bits on files in that folder.
- **size=64m:** caps it, so a runaway process cannot eat the host's memory.

In Docker Compose the same settings look like this. `docker compose config` accepts it as written.

```yaml
services:
  storefront:
    image: registry.example.com/storefront:5.3.0
    read_only: true
    user: "10001:10001"
    tmpfs:
      - /tmp:size=64m,noexec,nosuid
      - /app/.next/cache:size=512m
    ports:
      - "3000:3000"
```

---

## 4. Finding What Your App Really Writes

Turning on read only blindly is how teams break production. First find out where the app writes. `docker diff` compares a running container with its image and lists every changed path: `A` for added, `C` for changed, `D` for deleted.

```bash
docker run -d --name sf-test -p 3000:3000 registry.example.com/storefront:5.3.0
curl -s -o /dev/null http://localhost:3000/
curl -s -o /dev/null 'http://localhost:3000/_next/image?url=%2Fimg%2Fkurta.jpg&w=640&q=75'
docker diff sf-test
```

*Run the app, hit the pages that matter, including an optimised image, then ask Docker what changed.*

```plaintext
C /app
C /app/.next
A /app/.next/cache
A /app/.next/cache/images
A /app/.next/cache/images/Xk3pQ9vB2mLr
C /tmp
```

This was Ahana's storefront. Only two places mattered: Next.js stores optimised images in `/app/.next/cache`, and Node uses `/tmp` now and then. Everything else in `/app` could be locked. Ahana ran the same check on the staging cluster for a full day of test traffic to catch writes that only happen at night, such as report jobs.

![Ahana's rollout in two rows. First row: run the app normally and exercise every feature. Then docker diff lists every written path, highlighted in yellow. Then add a volume for each real need. Second row: turn on read only with readOnlyRootFilesystem true, highlighted in yellow. Then prove it, touch fails and the app works, shown as the black outcome node.](../images/security-devsecops-read-only-filesystem/1796026263678-423674255.png)

*Measure first, then lock. Every volume you add should map to a line in docker diff.*

---

## 5. Setting It Up in Kubernetes

In Kubernetes the switch is `readOnlyRootFilesystem` in the container's securityContext. Writable paths become `emptyDir` volumes, which live as long as the pod and can be size limited.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: storefront
  namespace: shop
spec:
  replicas: 6
  selector:
    matchLabels:
      app: storefront
  template:
    metadata:
      labels:
        app: storefront
    spec:
      securityContext:
        runAsNonRoot: true
        runAsUser: 10001
        runAsGroup: 10001
        fsGroup: 10001
        seccompProfile:
          type: RuntimeDefault
      containers:
        - name: storefront
          image: registry.example.com/storefront:5.3.0
          ports:
            - containerPort: 3000
          securityContext:
            readOnlyRootFilesystem: true
            allowPrivilegeEscalation: false
            capabilities:
              drop: ["ALL"]
          volumeMounts:
            - name: tmp
              mountPath: /tmp
            - name: next-cache
              mountPath: /app/.next/cache
      volumes:
        - name: tmp
          emptyDir:
            sizeLimit: 64Mi
        - name: next-cache
          emptyDir:
            sizeLimit: 512Mi
```

*The storefront Deployment after the fix. kubeconform and yamllint pass it.*

- **readOnlyRootFilesystem: true:** is set per container, not per pod, so a sidecar needs its own setting.
- **emptyDir with sizeLimit:** gives each writable path its own space. If the pod writes more than the limit, the kubelet evicts it instead of letting it fill the node's disk.
- **fsGroup: 10001:** makes the emptyDir volumes writable by the app's group.

Ahana then checked from inside a pod. The storefront image is built on `node:22-slim`, so these are the GNU versions of the tools, run in the shop namespace on the production EKS cluster:

```bash
kubectl exec -n shop deploy/storefront -- touch /app/.next/server/pages/index.html
kubectl exec -n shop deploy/storefront -- touch /app/.next/cache/probe
```

```plaintext
touch: cannot touch '/app/.next/server/pages/index.html': Read-only file system
command terminated with exit code 1
```

The first command fails with the kernel's error, exactly the write the attacker used. The second one prints nothing, because the cache volume is writable as intended.

> **Note**
> 
> The Kubernetes *restricted* Pod Security Standard does not require readOnlyRootFilesystem. To make it mandatory across a cluster, teams add a rule in a policy engine such as Kyverno or OPA Gatekeeper and run it in audit mode first.

---

## 6. Common Write Paths and How to Handle Them

Most apps that fail under read only fail for the same few reasons. This table covers the ones you will meet most.

| Software | Where it writes | What to do |
|---|---|---|
| nginx official image | /var/cache/nginx, and /run for the pid file | Mount emptyDir on both, or use nginx-unprivileged with /tmp |
| Java and Spring Boot | /tmp for temp files and JVM perf data | Mount emptyDir on /tmp |
| Python | __pycache__ folders next to code | Set PYTHONDONTWRITEBYTECODE=1 or compile at build time |
| Next.js | .next/cache for optimised images | Mount emptyDir on that path |
| Any app writing log files | /var/log or a logs folder | Log to stdout and let the cluster collect it |

When nginx cannot write, it says so clearly at startup:

```plaintext
nginx: [emerg] mkdir() "/var/cache/nginx/client_temp" failed (30: Read-only file system)
```

The number 30 is the Linux error code for EROFS. Seeing it in any log points straight to a missing writable volume.

---

## 7. Ahana's Fix, Step by Step

The defacement was cleaned up in under an hour by rolling the pods. The real fix took two days.

1. **Patch the bug:** the upload handler now rejects any path containing `..` and saves files to S3, not the local disk.
2. **Fix ownership:** remove `chown -R` from the Dockerfile so `/app` stays owned by root.
3. **Measure writes:** run `docker diff` after a full test pass and a day on staging.
4. **Add volumes:** emptyDir for `/tmp` at 64Mi and `/app/.next/cache` at 512Mi.
5. **Lock it:** set `readOnlyRootFilesystem: true` and roll out to 1 pod first, then all 6.
6. **Keep it locked:** add a Kyverno policy in the shop namespace that rejects any pod without it.

A month later the security team ran the old exploit against staging as a check. The upload request returned an error, and the app log showed `EROFS: read-only file system, open '/app/.next/server/pages/index.html'`. The sale page stayed exactly as it was built.

> 💡 **What changed**
> 
> Even with the upload bug patched, Ahana assumed the next bug would come. Read only means the next one cannot rewrite the app either. Every pod now matches its image byte for byte, which also makes incidents easier to investigate.

---

## 8. Common Myths

**✅ Pros**

- Reality: non-root limits who you are; read only limits what can change. They solve different problems.
- Reality: most apps need only one to three writable folders.
- Reality: writable volumes like /tmp still need size limits and, where possible, noexec.
- Reality: emptyDir lives as long as the pod, which is exactly what a cache needs.

**❌ Cons**

- Myth: non-root containers do not need a read-only filesystem.
- Myth: read only breaks every real application.
- Myth: once read only is on, attackers cannot write anything.
- Myth: you need a PersistentVolume for every writable folder.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Turning it on without measuring | Pods crash with EROFS at startup or at night | Run docker diff and a staging soak first |
| Mounting a volume over all of /app | The code becomes writable again | Mount only the exact cache folder |
| Leaving emptyDir without sizeLimit | A runaway write fills the node's disk | Set a sizeLimit on every emptyDir |
| Setting it only on the main container | The sidecar stays writable | Set it on every container, including init |
| Writing logs to files | Writes fail or fill a volume | Log to stdout |

---

## 10. Interview Questions on This Topic

This usually comes right after the non-root question, as "what else would you add to this securityContext?"

| Question | What a strong answer includes |
|---|---|
| What does readOnlyRootFilesystem do? | Image files cannot be written, kernel returns EROFS, only mounted volumes are writable |
| How do you find what an app writes? | docker diff after real traffic, plus a staging soak |
| Why use emptyDir with sizeLimit? | Pod scoped scratch space, eviction instead of a full node disk |
| Is read only enough on its own? | No, /tmp can still hold files and readable secrets are still readable |
| How do you enforce it cluster wide? | Kyverno or Gatekeeper policy, audit first, since PSA restricted does not require it |

#### A weak answer and a strong one

> Read only filesystem makes the container secure because no one can write files.

> It mounts the image's files read only, so the kernel rejects writes with EROFS and attackers cannot change code, drop web shells or install tools. I first run docker diff under real traffic to find the paths the app needs, mount emptyDir with a sizeLimit for each, and keep /tmp small. It does not protect data the app can read, so I pair it with non-root, dropped capabilities and network policies. We added it after a defacement where an upload bug overwrote a page.

The strong answer explains the mechanism, the safe rollout, the limits and a real reason it was done.

---

## 11. Try This Today

All of this runs free on a laptop with Docker and kind or minikube, in about 30 minutes.

- **See the error:** run `docker run --rm --read-only alpine:3.20 touch /etc/x`.
- **Break nginx on purpose:** run `docker run --rm --read-only nginx:1.27` and read the `[emerg]` line.
- **Fix it:** add `--tmpfs /var/cache/nginx --tmpfs /run` and confirm nginx starts and serves on port 80.
- **Measure an app:** run any app you own, hit a few pages, then run `docker diff` on it.
- **Do it in a cluster:** apply a Deployment with `readOnlyRootFilesystem: true` and emptyDir volumes, then try `kubectl exec ... -- touch /app/x`.

---

## 12. Key Takeaways

- A read-only root filesystem makes the container immutable; the kernel rejects writes with EROFS.
- It stops code tampering, web shells and tool installs, but not reads of data the app already has.
- Measure with docker diff first, then give each real write path its own small volume.
- In Kubernetes, set readOnlyRootFilesystem per container and use emptyDir with sizeLimit for scratch space.
- Pair it with non-root users and dropped capabilities, and enforce it with a policy engine.
- Next up is **Image Signing (Concept)**, which makes sure the image you lock down is the exact image your pipeline built and not one someone swapped in.
