# Why Volumes?

*Docker › Docker Volumes*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-why-volumes

Avni was a backend developer at a healthtech startup in Hyderabad that builds a lab report portal for diagnostic centres. Fourteen centres uploaded PDF reports, and patients downloaded them with a link sent over SMS. The portal ran as a single Docker container on an EC2 instance, and every uploaded file was saved to `/app/uploads` inside the container.

One Thursday evening Avni shipped version 1.8 the usual way: `docker rm -f reports`, then `docker run` with the new tag. The new container started in four seconds and the health check was green. Ten minutes later the first centre called. Every report uploaded in the last six weeks, about 2,300 PDFs, returned a 404. Patients were standing at reception asking for results, and the team spent the next two days asking centres to upload everything again.

Nothing had crashed. Docker did exactly what it is designed to do. The files lived in the container's own writable layer, and removing the container removed them. This topic explains why that happens and why volumes exist.

![Map of this topic. A black header node named Why Volumes? points to six parts. The writable layer, which dies with the container. See the loss: stop, rm and run again. What a volume changes: data outlives containers. Volumes, binds and tmpfs, three ways to store. Avni's lost uploads, 2,300 reports, fixed. And interview questions, what they really ask.](../images/docker-why-volumes/1796023115212-414854450.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Why Volumes Exist

> 💡 **In one line**
> 
> A Docker volume is storage managed by Docker that lives outside any container's filesystem, so data written to it survives when containers are stopped, removed, upgraded or replaced.

Containers are meant to be disposable. You should be able to delete one and start a fresh one from the image at any time, for a new version, a config change or a crash. That is what makes rollouts and scaling simple.

But almost every real system has some data that must not be disposable: database files, user uploads, generated reports, certificates. Volumes split the two cleanly. The container is cattle you can replace. The volume is the part you keep.

> Treat the container as temporary and the volume as permanent.

---

## 2. The Writable Layer and Why It Is Temporary

An image is a stack of read only layers. When Docker starts a container, it adds one thin **writable layer** on top. Every file the app creates or changes goes into that layer, using copy on write: if the app edits a file from the image, Docker first copies it up into the writable layer and changes the copy.

That writable layer belongs to exactly one container. Its life is tied to the container's life.

| Action | Writable layer data | Volume data |
|---|---|---|
| docker stop, then docker start | Kept | Kept |
| docker restart or a crash with a restart policy | Kept | Kept |
| docker rm or docker rm -f | Deleted | Kept |
| New container from a new image tag | Starts empty | Reattached, same data |
| docker run --rm, when the container exits | Deleted | Named volumes kept; anonymous ones removed |

This is the part that confuses beginners. Data survives a stop and start, so it feels safe for weeks. Then the first real deployment, which always creates a new container, wipes it.

![Where a container's writes go. A white node, the app process, writes to /app/uploads. With no volume, an arrow goes to a grey node, the writable layer, deleted by docker rm, which sits on top of the white node image layers, read only and shared. With a volume mounted, an arrow goes to a yellow node, volume reports-uploads, which lives outside the container and is stored on a black node, host disk at /var/lib/docker/volumes.](../images/docker-why-volumes/1796023116504-206371064.png)

*Same app, same path. Whether the data survives depends only on what is mounted at that path.*

---

## 3. See the Problem With Your Own Eyes

Run these on any machine with Docker. The outputs are from Docker Engine on Ubuntu 24.04; your container IDs will differ.

```bash
docker run -d --name scratchpad alpine:3.22 sleep 3600
docker exec scratchpad sh -c 'mkdir -p /data && echo "report 1042" > /data/note.txt'
docker exec scratchpad cat /data/note.txt
docker diff scratchpad
```

*Start a container, write a file inside it, read it back and ask Docker what changed in the writable layer.*

```plaintext
4b7e2c91d3a05f6e8b1c2d4f6a8e0b3c5d7f9a1e2c4b6d8f0a3c5e7b9d1f2a4c
report 1042
A /data
A /data/note.txt
```

`docker diff` lists changes in the writable layer: `A` for added, `C` for changed and `D` for deleted. Now replace the container the way a deployment would.

```bash
docker stop scratchpad && docker start scratchpad
docker exec scratchpad cat /data/note.txt
docker rm -f scratchpad
docker run -d --name scratchpad alpine:3.22 sleep 3600
docker exec scratchpad cat /data/note.txt
```

```plaintext
scratchpad
scratchpad
report 1042
scratchpad
9c1a3e5f7b2d4c6e8a0f1b3d5c7e9a2f4b6d8c0e1a3f5b7d9c2e4a6f8b0d1c3e
cat: can't open '/data/note.txt': No such file or directory
```

The file survived the stop and start. It vanished the moment the container was removed and a new one took its place, even though the image and the name were identical. That is Avni's Thursday evening in five commands.

---

## 4. What a Volume Changes

Now do the same thing with a volume mounted at `/data`.

```bash
docker volume create reports-data
docker run --rm -v reports-data:/data alpine:3.22 sh -c 'echo "report 1042" > /data/note.txt'
docker run --rm -v reports-data:/data alpine:3.22 cat /data/note.txt
docker volume inspect reports-data --format '{{ .Mountpoint }}'
```

*Two completely separate containers, both removed on exit, share one volume.*

```plaintext
reports-data
report 1042
/var/lib/docker/volumes/reports-data/_data
```

The first container wrote the file and was deleted. The second container, a brand new one, read the same file. The data lives in a directory Docker manages on the host, shown by `Mountpoint`. On Docker Desktop for Mac or Windows that path is inside Docker's Linux VM, not on your own disk.

- **Independent life:** a volume exists until you remove it with `docker volume rm`, no matter how many containers come and go.
- **Shareable:** several containers can mount the same volume, which a writable layer can never do.
- **Faster writes:** volume writes skip the storage driver's copy on write work, so databases and heavy write paths perform close to the host disk.
- **Easy to back up:** the data sits in one known place you can archive or snapshot.
- **Portable drivers:** the default `local` driver uses the host disk, and volume plugins can back a volume with network storage.

---

## 5. Volumes, Bind Mounts and tmpfs

Docker gives you three ways to put data outside the writable layer. The next topics cover each one in depth, but you should know the shape of all three now.

| Type | Where the data lives | Managed by | Typical use |
|---|---|---|---|
| Named volume | Docker's area, /var/lib/docker/volumes on Linux | Docker | Databases, uploads, anything that must persist |
| Anonymous volume | Same area, with a random 64 character name | Docker | Created by VOLUME in an image; easy to orphan |
| Bind mount | Any host path you choose, such as /srv/reports | You | Local development, mounting config files |
| tmpfs mount | Host memory only, never written to disk | Docker, Linux only | Secrets or scratch files that must not persist |

Docker's own documentation recommends volumes as the preferred way to persist data generated by containers. Bind mounts depend on the host's directory layout and permissions, so they are better for development than for production data.

![A container replacement with a volume, shown in two rows. First row: reports:1.8 running, with its files in the volume, then docker rm -f reports, the container is gone, then a yellow node, the volume stays with 2,300 PDFs untouched. An arrow goes down to the second row: reports:1.9 starts with the same --mount flag, then a black node, same files at /app/uploads.](../images/docker-why-volumes/1796023117438-6493851.png)

*With a volume, replacing the container is routine. Without one, it is data loss.*

---

## 6. Avni's Portal, Fixed Properly

Here is what Avni changed so the next release could not lose a single report.

1. **Create a volume once:** `docker volume create reports-uploads`.
2. **Mount it at the upload path:** the app still writes to `/app/uploads`; only the storage behind it changes.
3. **Put the deploy in a script:** the mount flag can never be forgotten by hand.
4. **Back the volume up daily:** a short lived container archives it to a tar file.
5. **Test a replacement on staging:** upload a file, redeploy, and check the file still downloads.

```bash
#!/usr/bin/env bash
set -euo pipefail
TAG="${1:?usage: deploy.sh TAG}"
IMAGE="123456789012.dkr.ecr.ap-south-1.amazonaws.com/reports:${TAG}"
docker pull "$IMAGE"
docker rm -f reports 2>/dev/null || true
docker run -d --name reports \
  --restart unless-stopped \
  -p 8080:8080 \
  --mount type=volume,source=reports-uploads,target=/app/uploads \
  "$IMAGE"
```

*deploy.sh: the container is replaced on every release, but the volume is always reattached at the same path.*

```bash
#!/usr/bin/env bash
set -euo pipefail
docker run --rm \
  -v reports-uploads:/data:ro \
  -v "$PWD":/backup \
  alpine:3.22 tar czf "/backup/uploads-$(date +%F).tar.gz" -C /data .
```

*backup.sh: mount the volume read only, plus the current folder, and write a dated archive. Copy it to Amazon S3 afterwards.*

The next release went out the same Thursday slot. The old container was removed, the new one started, and all 2,300 reports, plus everything uploaded since, were still there. Avni added one more line to the runbook: anything a user gives us goes on a volume.

> 💡 **The real lesson**
> 
> The bug was not in the code or in Docker. It was a wrong assumption that a container's filesystem is a safe place to keep data. Once you ask "what happens to this path when the container is replaced?" for every path the app writes to, this class of incident disappears.

---

## 7. Common Myths

**✅ Pros**

- Reality: data in the writable layer survives stop and start, and is deleted by docker rm.
- Reality: volumes are standard for databases in containers, as long as backups exist.
- Reality: a volume is not a backup; deleting it or corrupting it loses the data.
- Reality: the image stays read only; uploads at runtime never go back into it.

**❌ Cons**

- Myth: stopping a container deletes everything inside it.
- Myth: you should never run a database in a container.
- Myth: once data is on a volume, it is safe forever.
- Myth: files a container writes are saved into its image.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Saving uploads in the container's filesystem | The next deployment deletes them | Mount a named volume at the upload path |
| Trusting that stop and start kept data | The first docker rm wipes it | Ask what happens when the container is replaced |
| Mounting the volume at the wrong path | The app keeps writing to the writable layer | Check the exact path in the app's config |
| Using docker rm -v or --rm carelessly | Anonymous volumes are deleted with the container | Use named volumes for data you need |
| Treating a volume as a backup | One docker volume rm and it is gone | Archive volumes regularly and copy off the host |

---

## 9. Interview Questions on This Topic

Storage questions come up early in Docker interviews because they reveal whether you have run containers in production.

| Question | What a strong answer includes |
|---|---|
| Why do we need Docker volumes? | Writable layer is tied to the container; volumes persist, share and perform better |
| Does data survive docker stop? | Yes; it is lost on docker rm, not on stop |
| Volume vs bind mount? | Docker managed area vs any host path; volumes preferred for persistent data |
| Where are volumes stored? | /var/lib/docker/volumes on Linux; inside the VM on Docker Desktop |
| Why are volume writes faster? | They bypass the storage driver's copy on write |

#### A weak answer and a strong one

> Volumes are used to store data in Docker so that it is not lost.

> A container's writes go to its own writable layer, which survives a stop but is deleted with docker rm, and every new release creates a new container. A volume is Docker managed storage outside that layer, so the data outlives the container, can be shared and skips copy on write overhead. We once lost 2,300 uploaded reports on a redeploy; mounting a named volume at the upload path and backing it up daily fixed it.

The strong answer explains the mechanism, names the exact command that deletes data and ends with a real incident.

---

## 10. Try This Today

Free, about 15 minutes, on any laptop with Docker Desktop or a free tier Linux VM.

- **Lose data on purpose:** run the scratchpad commands from section 3 and watch the file vanish after `docker rm`.
- **Keep it with a volume:** repeat with `-v practice-data:/data` and confirm a brand new container still reads the file.
- **Look inside:** run `docker volume ls` and `docker volume inspect practice-data` and note the Mountpoint.
- **Back it up:** use the backup.sh pattern to create a tar file, then list its contents with `tar tzf`.
- **Clean up:** remove the volume with `docker volume rm practice-data`.

---

## 11. Key Takeaways

- Every container gets a thin writable layer that belongs to it alone and is deleted by docker rm.
- Data in that layer survives stop and start, which is why the loss surprises people on the first real deployment.
- Volumes are Docker managed storage outside the container, so data survives replacement, can be shared and writes faster.
- Docker offers volumes, bind mounts and tmpfs mounts; volumes are the preferred choice for persistent data.
- A volume is not a backup. Archive it regularly and keep the copy off the host.
- Next up is **Named Volumes**, which shows how to create, attach, inspect and manage volumes with clear names in daily work.
