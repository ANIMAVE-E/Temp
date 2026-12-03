# Copy-on-Write

*Docker › Docker Internals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-copy-on-write

Harsh was a platform engineer at an insurtech company in Pune. Their claims photo checker was a Python service that loaded a 2.4 GB fraud detection model, packed inside a 3.1 GB Docker image. Each EC2 host had a 100 GB disk and normally ran 18 containers of this service. A container used to start in about 5 seconds, and the whole host sat at around 12 GB of disk use.

Then a security review asked the team to stop running as root. A developer added one line to the entrypoint script, `chown -R appuser:appuser /app/models`, and shipped it on a Tuesday. By Thursday night, during a flood claims surge in Mumbai, containers were taking 55 seconds to start, autoscaling fell behind, and disk alarms fired on four hosts at 92%. The image had not grown at all. Harsh spent two hours staring at `df -h` before understanding that every container was quietly making its own 2.4 GB copy of the model. The reason has a name: copy on write.

![Map of this topic. At the top, in black, the header Copy-on-Write. Below it six parts in two rows: the core idea, share until someone writes. See it yourself with docker diff and the upperdir. The OverlayFS layout with lowerdir, upperdir and merged. The copy up cost, Harsh's slow containers. Reads, writes and deletes and what each one does. And interview questions with common mistakes.](../images/docker-copy-on-write/1796028175333-671804639.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Copy-on-Write Means

> 💡 **In one line**
> 
> Copy on write is a strategy where many users share one read only copy of data, and a private copy is made only at the moment one of them tries to change it.

The idea is old and shows up all over computing. When Linux runs `fork()`, the parent and child share memory pages until one of them writes. Docker uses the same trick for files: every container started from an image shares the image's files, and a container gets its own copy of a file only when it modifies that file.

This is why you can start 50 containers from a 1 GB image and not use 50 GB of disk. It is also why a careless write pattern can quietly turn that 1 GB back into 50 GB, which is exactly what happened to Harsh.

> Sharing is free. Changing is what costs, and the cost is paid by the container that changes.

---

## 2. Where Docker Uses It: Layers on OverlayFS

An image is a stack of read only layers. When you start a container, Docker adds one thin writable layer on top, just for that container. On Linux hosts the storage driver that joins these together is **overlay2**, which is built on the kernel's **OverlayFS**. Newer setups using the containerd image store call the same piece the overlayfs snapshotter.

![Diagram of an overlay mount. In the top row, two directories side by side: lowerdir, the image layers, read only, and upperdir, in yellow, this container's changes. Both feed into the overlay mount, where the kernel stacks them. The result, in black, is merged, what the container sees as its root file system. Beside it, joined by a dotted line, is workdir, in grey, the scratch space the overlay uses for copy up.](../images/docker-copy-on-write/1796028176388-760277359.png)

*Three directories go in, one merged view comes out. Only the upperdir belongs to this container.*

- **lowerdir:** one or more read only directories, one per image layer. Every container from the same image points at the same lowerdirs.
- **upperdir:** the container's own writable directory. Every change the container makes lands here. Docker calls this the container layer.
- **workdir:** an empty helper directory the kernel uses to prepare files during copy up, so a half copied file never appears in the merged view.
- **merged:** the combined view that becomes `/` inside the container. If a path exists in upperdir, that version wins.

---

## 3. Reads, Writes and Deletes

Every file operation inside a container falls into one of three cases, and each one behaves differently.

![Diagram of three file operations. At the top, in black, a process touches a file that came from the image. It branches into three: read, such as cat or open read only. Write, in yellow, such as append, edit or chown. Delete, such as rm or rename. Read leads to served from lowerdir, no copy and no extra disk. Write leads to whole file copied up, in yellow, once and then written there. Delete leads to a whiteout in upperdir that hides the lower file.](../images/docker-copy-on-write/1796028177242-997484992.png)

*Reads are free, the first write copies the whole file, and deletes leave a marker.*

- **Read:** OverlayFS finds the file in the highest layer that has it and reads it straight from there. Nothing is copied.
- **First write:** the kernel copies the *entire* file from lowerdir into upperdir, then applies the change to the copy. This is called **copy up**. Later writes to that file go straight to the upperdir copy with no extra cost.
- **Metadata change:** `chmod`, `chown` and changing timestamps count as writes. On a standard Docker host they also copy up the full file, even though not a single byte of content changed.
- **Delete:** the lower layer is read only, so nothing can be removed from it. OverlayFS creates a **whiteout** in upperdir, a special character device with number 0, 0, which tells the merged view to hide the file. Deleting a whole directory uses an *opaque* marker instead.
- **New file:** a file that never existed in the image is simply created in upperdir. No copy up is needed.

---

## 4. Seeing Copy-on-Write With Your Own Eyes

You do not have to trust the theory. Start a small container that changes one file, deletes another and creates a third. The outputs below come from an Ubuntu 24.04 host running Docker Engine with the overlay2 driver; IDs and sizes will differ on yours.

```bash
docker info --format '{{.Driver}}'
docker run -d --name cow-demo alpine:3.20 sh -c 'echo hi >> /etc/motd; rm /etc/issue; touch /tmp/new.txt; sleep 3600'
docker diff cow-demo
```

*`docker diff` lists what the container changed compared to its image: A for added, C for changed, D for deleted.*

```plaintext
overlay2
7a41c09e2f6b8d0e3c5a91f4b2d7e6c80a1f3b5d9c2e4a6b8d0f1e3c5a7b9d1e
C /etc
C /etc/motd
D /etc/issue
C /tmp
A /tmp/new.txt
```

Now ask Docker where the overlay directories live, and look inside the container's upperdir on the host.

```bash
docker container inspect cow-demo --format '{{json .GraphDriver.Data}}'
sudo ls -l "$(docker container inspect cow-demo --format '{{.GraphDriver.Data.UpperDir}}')/etc"
```

```plaintext
{"LowerDir":"/var/lib/docker/overlay2/3f9c2a7d1b6e86eeb92e8eb16cdeb945378c5fdcbc936e53b507cd7940057d4e-init/diff:/var/lib/docker/overlay2/a81e5d0c4f2704c1dc95426d2d831eb5f1a053af0d0401b1d9b7b17a3124c532/diff","MergedDir":"/var/lib/docker/overlay2/3f9c2a7d1b6e86eeb92e8eb16cdeb945378c5fdcbc936e53b507cd7940057d4e/merged","UpperDir":"/var/lib/docker/overlay2/3f9c2a7d1b6e86eeb92e8eb16cdeb945378c5fdcbc936e53b507cd7940057d4e/diff","WorkDir":"/var/lib/docker/overlay2/3f9c2a7d1b6e86eeb92e8eb16cdeb945378c5fdcbc936e53b507cd7940057d4e/work"}
total 4
c--------- 1 root root 0, 0 Nov 30 10:12 issue
-rw-r--r-- 1 root root  286 Nov 30 10:12 motd
```

There it is. `motd` was copied up in full and then changed. `issue` is a character device numbered 0, 0, the whiteout. The original files are still sitting untouched in the image layer listed in LowerDir.

```bash
docker ps -s --filter name=cow-demo --format 'table {{.Names}}\t{{.Size}}'
```

```plaintext
NAMES      SIZE
cow-demo   286B (virtual 7.8MB)
```

The first number is the container's own writable layer. The *virtual* number adds the shared image layers. When you add up disk use, count the image once and the first number once per container.

---

## 5. The Real Cost of Copy Up

Copy up cost depends on the size of the file, not the size of the change. Build a test image with a 1 GB file and append a single byte to it, twice.

```dockerfile
FROM ubuntu:24.04
RUN mkdir /data && dd if=/dev/zero of=/data/big.bin bs=1M count=1024
```

*A throwaway image with one 1 GB file in its layer.*

```bash
docker build -t cow-test .
docker run --rm cow-test bash -c 'time (printf x >> /data/big.bin); time (printf x >> /data/big.bin)'
```

```plaintext
real	0m1.874s
user	0m0.000s
sys	0m1.102s

real	0m0.001s
user	0m0.000s
sys	0m0.000s
```

On a gp3 EBS volume the first one byte append took almost two seconds, because the kernel copied 1 GB into upperdir first. The second append took a millisecond.

> 💡 **The rule Harsh wrote on the team wiki**
> 
> Never modify big files that live in the image at runtime. Not with a write, not with chown, not with chmod. Set ownership and permissions at build time, and send runtime writes to a volume or tmpfs.

---

## 6. Harsh's Incident, Fixed Properly

Here is the entrypoint that caused the trouble. It looks harmless, which is why it passed review.

```bash
#!/bin/sh
set -e
chown -R appuser:appuser /app/models
exec su appuser -c "python /app/src/serve.py"
```

*entrypoint.sh: the recursive chown copies every model file into the container's upperdir on every start.*

Every new container ran that chown over 2.4 GB of model files. Each file was copied up in full, so 30 containers on a busy host meant around 72 GB of duplicate model data. Harsh fixed it in a few steps.

1. **Confirm the theory:** `docker ps -s` showed each container's own layer at about 2.4GB, matching the model size.
2. **Find the writer:** `docker diff` on one container listed every file under `/app/models` as changed.
3. **Move ownership to build time:** use `COPY --chown` so files are owned by the right user inside the image layer itself.
4. **Drop root properly:** set `USER` in the Dockerfile and delete the chown and su lines from the entrypoint.
5. **Send runtime writes elsewhere:** mount a volume for scratch files and tmpfs for `/tmp`, and make the root file system read only.
6. **Roll out and verify:** start time and per container size are checked on one canary host before the rest.

```dockerfile
FROM python:3.12-slim
RUN useradd --create-home --uid 10001 appuser
WORKDIR /app
COPY --chown=appuser:appuser requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY --chown=appuser:appuser models/ /app/models/
COPY --chown=appuser:appuser src/ /app/src/
USER 10001
CMD ["python", "src/serve.py"]
```

*Ownership is baked into the layers, so nothing needs to change at runtime.*

```yaml
services:
  claims-ai:
    image: claims-ai:2.4.1
    read_only: true
    tmpfs:
      - /tmp:size=256m
    volumes:
      - scratch:/app/scratch
volumes:
  scratch:
```

*compose.yaml: a read only root file system makes any accidental copy up fail loudly instead of filling the disk.*

```plaintext
NAMES          SIZE
claims-ai-1    48kB (virtual 3.1GB)
claims-ai-2    48kB (virtual 3.1GB)
```

Containers went back to starting in about 4 seconds. Each container's own layer dropped from 2.4 GB to 48 kB, and the busiest host went from 92% disk to 14%. The image itself never changed size.

---

## 7. Where Runtime Writes Should Go

The container layer is fine for a few small files. For anything heavy, pick a place that skips copy on write entirely. Docker's own documentation recommends volumes for write heavy data because they bypass the storage driver.

| Where data is written | Copy on write? | Survives container removal? | Good for |
|---|---|---|---|
| Container layer (upperdir) | Yes, copy up on first write | No | Tiny config tweaks, small temp files |
| Named volume | No, plain directory on the host | Yes | Databases, uploads, caches you keep |
| Bind mount | No, a host path | Yes, it is the host's file | Local development, host config files |
| tmpfs mount | No, lives in RAM | No | Scratch files, secrets, fast temp data |

> **Note**
> 
> A database such as PostgreSQL or MySQL running without a volume writes every data file through copy on write and loses everything when the container is removed. Always give databases a volume.

---

## 8. Common Myths

**✅ Pros**

- Reality: reads are served directly from the shared image layers and cost no extra disk.
- Reality: copy up copies the whole file, even for a one byte change or a chown.
- Reality: deleting an image file inside a container adds a whiteout, the image stays the same size.
- Reality: Docker did not invent copy on write; it reuses a kernel feature that is decades old in spirit.

**❌ Cons**

- Myth: every container gets its own full copy of the image when it starts.
- Myth: copy up only copies the changed bytes of a file.
- Myth: running rm inside a container or in a later RUN step frees space in the image.
- Myth: copy on write is a special Docker file system.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| chown -R or chmod -R in the entrypoint | Every file is copied up on every start | Use COPY --chown and set USER at build time |
| Running a database without a volume | Slow writes through overlay and data loss on removal | Mount a named volume for the data directory |
| Writing big logs inside the container | The container layer grows until the host disk fills | Log to stdout and let the logging driver handle it |
| rm in a later RUN to shrink an image | The file still exists in the earlier layer | Download and delete in the same RUN step |
| Reading only the virtual size | You think each container uses gigabytes | Read the first number in docker ps -s |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is copy on write in Docker? | Shared read only layers, a writable layer per container, private copy only on first write |
| What happens when a container edits a file from the image? | Copy up of the whole file into upperdir, then the write; later writes are direct |
| How does deleting a file work? | Whiteout character device in upperdir, lower layer untouched, image size unchanged |
| Why is a database in a container slow without a volume? | Writes go through the storage driver and copy up; volumes bypass it |
| How do you see what a container changed? | docker diff, docker ps -s, the UpperDir from docker inspect |

#### A weak answer and a strong one

> Copy on write means Docker copies files when it needs to, so it saves space.

> Containers share the image's read only layers through OverlayFS, and each container has its own upperdir. Reads come straight from the shared layers. The first write to an image file copies the whole file up, so chown or chmod on big files is expensive, and deletes only add a whiteout. I once traced 55 second container starts to a chown -R in an entrypoint and fixed it with COPY --chown and a read only root file system.

---

## 11. Try This Today

This takes about 15 minutes on any Linux machine with Docker, a free tier EC2 instance, or Docker Desktop. On Docker Desktop the overlay directories live inside its Linux VM, so skip the host `ls` step there.

- **Step 1:** run the `cow-demo` container from section 4 and check `docker diff`. Predict the output before you press Enter.
- **Step 2:** on a Linux host, open the UpperDir from `docker inspect` with `sudo ls -l` and find the whiteout.
- **Step 3:** build the 1 GB `cow-test` image and time the first and second append. Then try `chmod 600 /data/big.bin` and time that too.
- **Step 4:** run the same test with `-v cowdata:/data`. Docker fills a new empty volume from the image once, and after that appends never copy up, because a volume is not part of the overlay at all.
- **Clean up:** `docker rm -f cow-demo`, `docker rmi cow-test` and `docker volume rm cowdata`.

---

## 12. Key Takeaways

- Copy on write means containers share the image's files and get a private copy only when they change one.
- Docker's overlay2 driver builds each container's file system from shared lowerdirs, one writable upperdir and a merged view.
- The first write, chown or chmod on an image file copies the whole file up, no matter how small the change.
- Deletes create whiteouts, so files removed in a container or a later layer never shrink the image.
- Heavy runtime writes belong in volumes or tmpfs, and ownership belongs in the Dockerfile with COPY --chown.
- Next up is **containerd**, which explains the daemon under Docker that pulls images, prepares these snapshots and supervises every running container.
