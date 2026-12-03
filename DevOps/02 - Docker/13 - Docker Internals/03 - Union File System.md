# Union File System

*Docker › Docker Internals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-union-file-system

Yuvan looked after the build servers at a data analytics company in Pune. Two Jenkins agents, each with a 100 GB disk, built and tested about 60 Docker images a day for the data science team. Every third day one agent hit 100% disk, builds failed with `no space left on device`, and Yuvan lost about two hours cleaning up while ten engineers waited.

A senior engineer suggested buying 500 GB disks, which would add about ₹18,000 a month to the AWS bill. Before approving it, Yuvan dug into what was actually using the space. The answer surprised everyone. Twenty containers from the same 2.3 GB image were not using 46 GB; they shared one copy. The real waste came from a model archive that was deleted in a Dockerfile but still lived inside the image, and from test containers writing 6 GB of temp files each into their own top layer. Both problems came from one idea Yuvan had never properly learned: the **union file system**.

![Map of this topic. A black header node named Union File System points to a dashed box with six parts. What a union mount is, many folders in one view. Image and container layers, read only plus writable. Seeing it in Docker, with docker diff, docker ps -s and docker system df. Reads, writes and deletes, where the top layer wins. Storage drivers, overlay2 and the rest. And interview questions, what they really ask.](../images/docker-union-file-system/1796028293049-439469822.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Union File System Is

> 💡 **In one line**
> 
> A union file system stacks several directories, called layers or branches, on top of each other and shows them as one single directory tree, where a file in a higher layer hides the same path in the layers below.

Picture transparent sheets on an overhead projector. Each sheet has some drawings. Stack them and you see one picture. If the top sheet draws over a spot, you see the top drawing, not the one underneath.

That is exactly how a Docker container sees its file system. The image is a set of read only layers. Docker adds one thin writable layer on top and asks the kernel to **union mount** them together. Inside the container, `ls /` shows one normal looking root directory. The process cannot tell which layer any file came from.

The idea is older than Docker. Live CDs used union mounts to make a read only disc feel writable, and early Docker used AUFS. Today Docker on Linux uses the kernel's own **OverlayFS**, through the `overlay2` storage driver.

---

## 2. Read Only Image Layers and One Writable Layer

Every instruction in a Dockerfile that changes files, such as `RUN`, `COPY` and `ADD`, creates a new read only layer. When you start a container, Docker stacks those layers and puts a fresh, empty writable layer on top.

![Stack from top to bottom. At the top, in black, the merged view, the root directory a container sees. Below it, in yellow, the container layer, thin and writable. Then the app layer from COPY . /app, read only. Then the dependency layer from pip install, read only. At the bottom the base layer from python:3.12-slim, read only.](../images/docker-union-file-system/1796028295239-9254914.png)

*Only the top layer is writable. Everything below it belongs to the image and never changes.*

- **Image layers:** read only, identified by a content hash, and shared by every container and every image that uses them.
- **Container layer:** writable, private to one container, created when the container is created and deleted when the container is removed.
- **Merged view:** what the process sees at `/`. It is not stored anywhere; the kernel builds it on the fly.

This is why Yuvan's twenty containers did not use 46 GB. All twenty pointed at the same read only layers on disk. Each one only paid for its own small writable layer.

---

## 3. How Reads, Writes and Deletes Work

Every file operation inside the container follows one of three paths.

![A black node at the top, a process touches the file /etc/app/config.yaml, branches into three columns. Left column: read, search layers top down, then first match wins and no copy is made. Middle column: write when the file is in a lower layer, then copy up, highlighted in yellow, which edits the copy on top. Right column: delete when lower layers are read only, then a whiteout, highlighted in yellow, which hides the file.](../images/docker-union-file-system/1796028296118-645475726.png)

*Reads are free. Writes and deletes always land in the top layer, never in the image.*

- **Read:** the file system looks for the path from the top layer down and returns the first match. No data is copied, so reads are as fast as a normal disk.
- **Write to an existing file:** the whole file is first copied up into the writable layer, then changed there. The original in the image layer stays untouched. This is copy-on-write, and it gets its own lesson soon.
- **Create a new file:** it is written straight into the writable layer.
- **Delete:** the lower layer cannot be changed, so a **whiteout** marker is placed in the writable layer to hide the file. AUFS used special files named `.wh.<name>`; OverlayFS uses a character device with device number 0/0.

> **Note**
> 
> A whiteout hides a file, it does not free space. The original bytes still sit in the lower layer. That one fact explains most "why is my image so big" questions.

---

## 4. Seeing the Layers With Docker Commands

The outputs below come from an Ubuntu 24.04 host running Docker Engine with the classic `overlay2` storage driver. Newer installs that use the containerd image store report the `overlayfs` snapshotter instead; the union idea is the same. Your IDs and sizes will differ.

#### Which storage driver is in use?

```bash
docker info --format '{{.Driver}}'
```

```plaintext
overlay2
```

#### What did a container change?

`docker diff` lists every path in the writable layer: `A` for added, `C` for changed and `D` for deleted.

```bash
docker run -d --name web nginx:1.27
docker exec web sh -c 'echo ok > /usr/share/nginx/html/health.html && rm /etc/nginx/conf.d/default.conf'
docker diff web
```

*Start nginx, add one file and delete one file, then ask Docker what changed in the top layer.*

```plaintext
C /etc
C /etc/nginx
C /etc/nginx/conf.d
D /etc/nginx/conf.d/default.conf
C /run
A /run/nginx.pid
C /usr
C /usr/share
C /usr/share/nginx
C /usr/share/nginx/html
A /usr/share/nginx/html/health.html
C /var
C /var/cache
C /var/cache/nginx
A /var/cache/nginx/client_temp
A /var/cache/nginx/fastcgi_temp
A /var/cache/nginx/proxy_temp
A /var/cache/nginx/scgi_temp
A /var/cache/nginx/uwsgi_temp
```

Notice that nginx itself wrote `/run/nginx.pid` and the cache folders at start up. Those also live in the writable layer.

#### How big is each writable layer?

```bash
docker ps -s --format 'table {{.Names}}\t{{.Size}}'
```

```plaintext
NAMES     SIZE
web       1.09kB (virtual 192MB)
```

The first number is the private writable layer. The *virtual* number adds the shared image layers underneath. Adding up virtual sizes across containers double counts the shared part, which is exactly the mistake that made Yuvan's team expect 46 GB.

#### Where is the disk really going?

```bash
docker system df
```

```plaintext
TYPE            TOTAL     ACTIVE    SIZE      RECLAIMABLE
Images          14        6         18.42GB   11.07GB (60%)
Containers      23        20        121.4GB   1.8GB (1%)
Local Volumes   3         1         412MB     0B (0%)
Build Cache     187       0         9.63GB    9.63GB
```

On Yuvan's agent this one command told the story. Containers, which means writable layers, were using 121 GB, far more than all images together.

---

## 5. Why Deleting in a Later Layer Does Not Shrink the Image

This is the first thing Yuvan fixed. The data science image downloaded a 1.4 GB model archive, unpacked it, and deleted the archive in a later step.

```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY model.tar.gz /tmp/model.tar.gz
RUN tar -xzf /tmp/model.tar.gz -C /opt
RUN rm /tmp/model.tar.gz
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
CMD ["python", "main.py"]
```

*Before: the archive sits in the COPY layer forever. The rm only adds a whiteout in a new layer.*

Because layers are read only, `RUN rm` cannot reach back into the earlier `COPY` layer. It only adds a whiteout on top. The 1.4 GB is still shipped, pulled and stored. The fix is to make sure the archive never lands in any layer at all. A BuildKit bind mount gives the `RUN` step temporary access to the file from the build context.

```dockerfile
FROM python:3.12-slim
WORKDIR /app
RUN --mount=type=bind,source=model.tar.gz,target=/tmp/model.tar.gz \
    tar -xzf /tmp/model.tar.gz -C /opt
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
USER 65534
CMD ["python", "main.py"]
```

*After: the archive is mounted only while tar runs, so only the unpacked model is stored in the layer.*

Remember to add `model.tar.gz` to `.dockerignore` if a later `COPY . .` would pick it up again.

---

## 6. Storage Drivers Compared

Docker calls the code that builds the union view a **storage driver**. You will mostly meet overlay2, but older servers and interviews still mention the others.

| Driver | How it builds layers | Where you see it today |
|---|---|---|
| overlay2 | Kernel OverlayFS, true union mount | Default on every current Linux distribution |
| overlayfs snapshotter | Same kernel OverlayFS through containerd | Docker installs using the containerd image store, and Kubernetes nodes |
| fuse-overlayfs | OverlayFS in user space through FUSE | Older rootless setups on old kernels |
| btrfs and zfs | File system snapshots instead of a union mount | Hosts already standardised on those file systems |
| vfs | No union at all, full copy per layer | Testing only; slow and uses a lot of disk |
| aufs and devicemapper | Older union and block level designs | Deprecated and removed from recent Docker releases |

Changing the storage driver makes existing images and containers invisible, because each driver stores layers in its own folder under `/var/lib/docker`.

---

## 7. Yuvan's Build Server, Fixed Properly

With the union model clear, the fix took one afternoon and no new disks.

1. **Measure:** ran `docker system df` and `docker ps -s` and found 121 GB in writable layers and 9.6 GB of unused build cache.
2. **Fix the image:** switched the model step to a BuildKit bind mount. The image dropped from 2.3 GB to 880 MB.
3. **Move temp writes out of the union:** test containers now mount `--tmpfs /tmp:size=2g`, so scratch files go to memory and vanish on exit instead of growing the writable layer.
4. **Remove containers after tests:** added `--rm` to every test `docker run`, which deletes the writable layer when the container exits.
5. **Clean up on a schedule:** a nightly `docker builder prune -f --filter until=72h` and `docker image prune -f`.

```bash
docker run --rm --tmpfs /tmp:size=2g \
  -v "$PWD/reports:/app/reports" \
  registry.example.com/ds-tests:1.8 pytest -q
```

*Scratch files go to tmpfs, reports that must survive go to a bind mount, and --rm removes the writable layer at the end.*

Two weeks later both agents sat at around 38% disk. Builds stopped failing, and the ₹18,000 a month disk upgrade was cancelled.

> 💡 **What changed**
> 
> The disks were never too small. The team was paying twice: once for bytes hidden behind whiteouts, and again for writable layers that should never have held big files. Knowing which layer a byte lives in is the whole skill.

---

## 8. Common Myths

**✅ Pros**

- Reality: containers from the same image share its read only layers on disk.
- Reality: deleting a file in a later layer only hides it; the bytes stay in the image.
- Reality: the image never changes; all container writes go to its own writable layer.
- Reality: reads come straight from the layer that holds the file, at normal disk speed.

**❌ Cons**

- Myth: twenty containers from a 2 GB image use 40 GB of disk.
- Myth: RUN rm in a later step makes the image smaller.
- Myth: a container that edits /etc changes the image for everyone.
- Myth: a union file system makes every file read slow.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Downloading and deleting in separate RUN steps | The deleted bytes stay in the earlier layer | Do it in one RUN step or use a bind mount |
| Writing logs and temp data inside the container | Writable layers grow and fill the host disk | Use volumes, bind mounts or tmpfs |
| Adding up virtual sizes from docker ps -s | Shared layers are counted many times | Use docker system df for the real total |
| Treating the container layer as storage | Data disappears with docker rm | Keep state in named volumes |
| Switching the storage driver on a live host | All existing images and containers vanish from view | Plan a migration and re-pull images |

---

## 10. Interview Questions on This Topic

This topic checks whether you understand images beyond `docker build`.

| Question | What a strong answer includes |
|---|---|
| What is a union file system? | Several layers stacked into one view, upper layers hide lower ones |
| How do containers from one image save disk? | They share read only image layers; each has only a thin writable layer |
| What happens when a container deletes an image file? | A whiteout in the writable layer hides it; the image layer is unchanged |
| Which storage driver does Docker use today? | overlay2 on kernel OverlayFS, or the containerd overlayfs snapshotter |
| Why did RUN rm not shrink the image? | Earlier layers are read only, so the bytes stay; delete in the same step |

#### A weak answer and a strong one

> A union file system is how Docker stores images in layers so they are smaller.

> A union file system stacks read only image layers with one writable container layer and shows them as one tree, where the top layer wins. Containers share the image layers, so twenty containers from one image store it once. Deletes add a whiteout instead of freeing space, which is why RUN rm in a later step does not shrink an image. Docker does this today with overlay2 on kernel OverlayFS. I once cut a CI image from 2.3 GB to 880 MB by fixing exactly that.

The strong answer explains the mechanism, names the real driver and connects it to a real fix with numbers.

---

## 11. Try This Today

Any Linux machine or VM with Docker works, including a free tier EC2 instance. It takes about 15 minutes.

- **Check the driver:** run `docker info --format '{{.Driver}}'`.
- **Watch the writable layer:** start `docker run -d --name u1 nginx:1.27`, add and delete a file with `docker exec`, then run `docker diff u1`.
- **Prove sharing:** start `u2` and `u3` from the same image and compare `docker ps -s` with `docker system df`.
- **Prove whiteouts:** build a tiny image that copies a 100 MB file and removes it in the next `RUN`, then check `docker image ls`. Rebuild with a single step and compare.
- **Clean up:** `docker rm -f u1 u2 u3`.

---

## 12. Key Takeaways

- A union file system stacks layers into one view, and the top layer wins.
- Image layers are read only and shared; each container gets one thin private writable layer.
- Writes copy the file up, new files go to the top layer, and deletes leave a whiteout.
- Deleting in a later Dockerfile step never shrinks an image.
- docker diff, docker ps -s and docker system df show exactly where the bytes live.
- Next up is **OverlayFS**, which opens up the kernel file system behind overlay2 and shows its lowerdir, upperdir and merged folders on a real host.
