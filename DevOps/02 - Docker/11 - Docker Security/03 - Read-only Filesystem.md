# Read-only Filesystem

*Docker › Docker Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-read-only-filesystem

Prisha was an SRE at an edtech company in Pune that sent result reports to about 2 lakh students after every weekly mock test. The report service, a Node.js API, ran as 14 containers across 4 EC2 hosts. One Saturday night the CPU graphs went flat at 100%. The autoscaler added 6 more instances, the bill grew by about ₹42,000 over 31 hours, and Monday's result PDFs went out half a day late.

The cause was a vulnerable image parsing library. An attacker sent a crafted request, downloaded a cryptominer into `/app/.cache`, and started it. Restarting the containers did not help, because `docker restart` keeps the container's writable layer, so the miner was still sitting there. The containers already ran as a non root user, which stopped the attacker touching system files, but that user could still write into its own folders. Prisha's question for the post mortem was simple: why can this container write anywhere at all?

![Map of this topic. A black header node labelled Read-only Filesystem points to six parts. The read only flag, --read-only. What it stops, miners and config drift. Finding writes, with docker diff. Writable holes, tmpfs and volumes. Compose and Kubernetes, read_only and emptyDir. Interview questions, what they really ask.](../images/docker-read-only-filesystem/1796023304241-164198054.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Read-only Root Filesystem Is

> 💡 **In one line**
> 
> A read-only root filesystem mounts the container's whole filesystem, the image layers and the container's own writable layer, as read only, so nothing inside can create or change files except in the specific tmpfs mounts and volumes you add on purpose.

Normally every container gets a thin writable layer on top of its image. Any file the app creates or edits goes into that layer. It lives as long as the container exists, survives `docker restart` and disappears only when the container is removed.

The `--read-only` flag on `docker run` turns that writable layer off. The app can still read everything in the image. It can still write to volumes, bind mounts and tmpfs mounts, because those are separate mounts with their own settings. Everything else returns the error `EROFS`, read only file system.

> A container should be a sealed box. The only openings are the ones you cut yourself.

---

## 2. What It Stops

Read only works best on top of a non root user. Each closes a gap the other leaves open.

| Threat or problem | Writable container | Read only root plus tmpfs noexec |
|---|---|---|
| Attacker downloads a binary and runs it | Works, as Prisha found | Nowhere to write it, or the mount forbids executing it |
| Attacker edits app code to persist | Changes survive docker restart | Code files cannot be changed |
| Engineer hot fixes config with docker exec | Container drifts from the image | Fails, so the fix goes through a rebuild |
| App fills its own layer with logs | Host disk under /var/lib/docker fills | Writes fail early and loudly |
| Forensics after an incident | Hard to tell image from changes | The image is the container |

The CIS Docker Benchmark recommends a read only root filesystem, and Kubernetes exposes the same idea as `readOnlyRootFilesystem`. It costs nothing at run time; the work is finding out where your app writes.

---

## 3. Turning It On and Reading the First Errors

Try the flag on a plain image first. The outputs here are from Docker Engine 27 on Ubuntu 24.04.

```bash
docker run --rm --read-only alpine:3.20 sh -c 'touch /app.txt; touch /tmp/x; echo done'
```

```plaintext
touch: /app.txt: Read-only file system
touch: /tmp/x: Read-only file system
done
```

Even `/tmp` is read only, because in an image it is just a folder. Now the real app. When Prisha ran the report service with only `--read-only`, the first export request failed.

```bash
docker run -d --name report --read-only -p 8080:8080 registry.example.in/report-service:5.2.0
curl -s -o /dev/null -w '%{http_code}\n' -X POST localhost:8080/export/mock-41
docker logs --tail 2 report
```

```plaintext
500
export failed for mock-41
Error: EROFS: read-only file system, open '/tmp/export-88213.csv'
```

*From the container logs. EROFS is the error code the kernel returns for any write to a read only mount.*

---

## 4. Finding Everything the App Writes

Guessing paths one error at a time is slow. `docker diff` does it in one go: it lists every file and folder that changed in a container's writable layer compared with its image. **A** means added, **C** changed and **D** deleted.

![Two rows showing the process. First row: run the container normally and exercise every feature, then the yellow step docker diff lists changed paths, then sort each path into scratch or real data. Second row: the yellow step add tmpfs or a volume only for those paths, then the black final step, run with --read-only and test every feature again.](../images/docker-read-only-filesystem/1796023304987-653643456.png)

*Measure first, then open only the paths the app really needs.*

```bash
docker run -d --name report-probe -p 8080:8080 registry.example.in/report-service:5.2.0
curl -s -X POST localhost:8080/export/mock-41 > /dev/null
docker diff report-probe
```

*Run without --read-only, hit every feature, then compare the container with its image.*

```plaintext
C /app
A /app/.cache
A /app/.cache/pdf-fonts.json
C /tmp
A /tmp/export-88213.csv
```

Two places. `/tmp` holds the CSV for a few seconds before it is uploaded to S3, and `/app/.cache` holds a font index the PDF library builds on first use. Both are scratch data, so both can live in memory. If the diff had shown something like uploaded files or a SQLite database, that would need a volume instead.

> **Note**
> 
> Run the probe long enough to cover rare paths: a scheduled job, a log rotation, a first login. A path you miss here becomes an EROFS error in production.

---

## 5. Giving Back Only What Is Needed

There are two kinds of openings. A **tmpfs** mount lives in RAM, vanishes when the container stops and can be mounted `noexec`. A **volume** lives on disk and survives the container.

```bash
docker run -d --name report \
  --read-only \
  --tmpfs /tmp:rw,noexec,nosuid,size=64m \
  --tmpfs /app/.cache:rw,noexec,nosuid,size=16m,uid=1000,gid=1000 \
  -v exports:/data/exports \
  -p 8080:8080 \
  registry.example.in/report-service:5.2.0
```

*Each tmpfs has a size cap, and noexec means files there cannot be run as programs.*

![A black header node, what the app sees at slash, leads to a yellow node, the root filesystem, the image plus the container layer, read only. Two writable mounts sit on top of it. In white, a tmpfs at /tmp, in RAM, noexec, 64 MB. In white, a volume at /data/exports, on disk, which survives new containers.](../images/docker-read-only-filesystem/1796023305812-606341968.png)

*One read only root, plus small writable holes, each with a clear purpose.*

| App or path | Why it writes | Give it |
|---|---|---|
| nginx /var/cache/nginx and /run | Temp buffers and the PID file | tmpfs for both |
| Java /tmp | JVM performance data and temp files | tmpfs, sized for the app |
| Python __pycache__ | Compiled bytecode | Set PYTHONDONTWRITEBYTECODE=1, no mount |
| Node npm start | npm writes logs under the home folder | Run node server.js directly |
| Uploads, SQLite, data files | Real data that must survive | A named volume |

The official nginx image shows both sides of this. Without tmpfs mounts it stops at start up.

```plaintext
/docker-entrypoint.sh: Launching /docker-entrypoint.d/10-listen-on-ipv6-by-default.sh
10-listen-on-ipv6-by-default.sh: info: can not modify /etc/nginx/conf.d/default.conf (read-only file system?)
nginx: [emerg] mkdir() "/var/cache/nginx/client_temp" failed (30: Read-only file system)
```

*Key lines from docker run --read-only nginx:1.27. The info line is harmless; the emerg line is fatal.*

```bash
docker run -d --read-only --tmpfs /var/cache/nginx --tmpfs /run -p 8081:80 nginx:1.27
```

*With these two tmpfs mounts nginx starts and serves its default page.*

Two limits to remember. tmpfs uses RAM and counts towards the container's memory limit, so always set `size`. And `noexec` blocks running a file directly, but an interpreter can still read a script from there, as in `sh /tmp/x.sh`. It raises the bar; it is not a wall.

---

## 6. Compose and Kubernetes

Nobody types long `docker run` lines in production. Here is the same setup in Compose.

```yaml
services:
  report-service:
    image: registry.example.in/report-service:5.2.0
    user: "1000:1000"
    read_only: true
    tmpfs:
      - /tmp:rw,noexec,nosuid,size=64m
      - /app/.cache:rw,noexec,nosuid,size=16m,uid=1000,gid=1000
    volumes:
      - exports:/data/exports
    security_opt:
      - no-new-privileges:true
volumes:
  exports:
```

*compose.yaml, checked with yamllint.*

In Kubernetes, `readOnlyRootFilesystem` sits in the container's `securityContext`, and `emptyDir` volumes play the part of tmpfs. Setting `medium: Memory` puts an emptyDir in RAM.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: report-service
spec:
  replicas: 3
  selector:
    matchLabels:
      app: report-service
  template:
    metadata:
      labels:
        app: report-service
    spec:
      securityContext:
        runAsNonRoot: true
        runAsUser: 1000
        fsGroup: 1000
      containers:
        - name: report-service
          image: registry.example.in/report-service:5.2.0
          ports:
            - containerPort: 8080
          securityContext:
            readOnlyRootFilesystem: true
            allowPrivilegeEscalation: false
          volumeMounts:
            - name: tmp
              mountPath: /tmp
            - name: cache
              mountPath: /app/.cache
      volumes:
        - name: tmp
          emptyDir:
            medium: Memory
            sizeLimit: 64Mi
        - name: cache
          emptyDir:
            sizeLimit: 16Mi
```

*deployment.yaml, checked with kubeconform.*

Kubernetes emptyDir has no noexec option, so in a cluster the non root user, dropped capabilities and allowPrivilegeEscalation: false carry more of the weight.

---

## 7. Prisha's Fix, Done Properly

Prisha rolled the change out in one sprint.

1. **Patch the hole:** upgrade the image library and rebuild, the fix for the actual bug.
2. **Probe every service:** run each one without the flag, exercise its features and save the `docker diff` output.
3. **Remove needless writes:** set `PYTHONDONTWRITEBYTECODE=1` in the two Python workers and change `npm start` to `node server.js`.
4. **Open only what is left:** tmpfs with noexec and a size cap for scratch paths, named volumes for real data.
5. **Turn it on in Compose:** `read_only: true` for all 14 report containers and the other services.
6. **Test as in production:** the CI smoke test now runs every image with the read only settings and makes one real export.

> 💡 **What changed**
> 
> Prisha stopped asking which folders an attacker might use and started asking which folders the app truly needs. The answer was two small tmpfs mounts and one volume. Everything else became a sealed copy of the image.

Three weeks later a security researcher reported a similar bug in another dependency. In a test the exploit still ran, but the miner download failed with `Read-only file system`, and a copy forced into `/tmp` refused to start because of noexec. CPU stayed at 9%.

---

## 8. Common Myths

**✅ Pros**

- Reality: volumes and tmpfs mounts stay writable, so apps that need a scratch folder still work.
- Reality: docker restart keeps the writable layer; only a new container starts clean.
- Reality: read only and non root solve different problems and work best together.
- Reality: noexec blocks running files directly, but interpreters can still read scripts.

**❌ Cons**

- Myth: a read only container cannot write anything, so real apps cannot use it.
- Myth: restarting a container wipes whatever an attacker dropped in it.
- Myth: if the app runs as non root, read only adds nothing.
- Myth: a noexec tmpfs makes it impossible to run attacker code.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Guessing paths from errors one by one | Rare code paths fail in production | Probe with docker diff and test every feature |
| tmpfs without a size | A runaway write eats the container's memory | Always set size, such as size=64m |
| Mounting a volume over the whole /app | The code becomes writable again | Mount only the exact folder that needs writes |
| Putting real data in tmpfs | Uploads vanish on every restart | Use a named volume for anything that must survive |
| Testing only without the flag in CI | Production is the first read only run | Run CI smoke tests with the same settings |

---

## 10. Interview Questions on This Topic

This comes up in container security rounds, often right after the non root question.

| Question | What a strong answer includes |
|---|---|
| What does --read-only do? | Makes image and container layer read only; volumes and tmpfs stay writable; writes return EROFS |
| How do you find what an app writes? | Run normally, exercise features, docker diff, then tmpfs or volume per path |
| tmpfs or volume for a path? | tmpfs for scratch data in RAM with a size cap, volume for data that must persist |
| Does docker restart remove attacker files? | No, the writable layer survives restart; only a new container is clean |
| Kubernetes equivalent? | readOnlyRootFilesystem in securityContext with emptyDir, medium Memory for RAM |

#### A weak answer and a strong one

> I use --read-only so hackers cannot change files in the container.

> I run containers with a read only root filesystem. First I run the service normally, exercise every feature and use docker diff to see what it writes. Scratch paths like /tmp get a tmpfs with noexec and a size cap, and real data gets a named volume. In Kubernetes that is readOnlyRootFilesystem with emptyDir. On one project this stopped a cryptominer download after an exploit, because there was nowhere writable and executable to put it.

The strong answer shows a method, knows the limits and ends with a result.

---

## 11. Try This Today

About 15 minutes on Docker Desktop, WSL or a free tier Linux instance.

- **Break nginx on purpose:** run `docker run --rm --read-only nginx:1.27` and read the emerg line.
- **Fix it:** add `--tmpfs /var/cache/nginx --tmpfs /run -p 8081:80`, start it detached and open localhost:8081.
- **Probe an app:** run any image you use at work without the flag, use it for a few minutes, then run `docker diff` on it.
- **Prove noexec:** in a container with `--tmpfs /tmp:rw,noexec`, copy `/bin/ls` to `/tmp` and try to run it.
- **Compare restart and recreate:** create a file in a normal container, run `docker restart` and check it is still there.

---

## 12. Key Takeaways

- --read-only makes the image and the container layer read only; volumes and tmpfs mounts stay writable.
- docker restart keeps the writable layer, so read only is what really stops dropped files from staying.
- Use docker diff on a normal run to find every path the app writes before turning the flag on.
- Scratch data goes in tmpfs with noexec and a size cap; real data goes in a named volume.
- Compose uses read_only and tmpfs; Kubernetes uses readOnlyRootFilesystem with emptyDir.
- Next up is **Docker Secrets (Concept)**, which covers how to hand passwords and keys to a container without baking them into the image or its environment.
