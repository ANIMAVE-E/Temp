# OverlayFS

*Docker › Docker Internals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-overlayfs

Esha was moving the CI fleet of a logistics company in Chennai onto new RHEL 9 virtual machines. Each VM had a 200 GB XFS data disk for `/var/lib/docker`, prepared by an old provisioning script that nobody had read in years. On the first VM, Docker refused to start. The log talked about something called `d_type`, and forty engineers were waiting on builds.

A quick search suggested setting `"storage-driver": "vfs"`. Docker started, and everyone cheered. Twenty six hours later the 200 GB disk was full, builds were taking four times longer, and Esha was back at the same terminal. The vfs driver has no union mount at all; it makes a full copy of every layer for every image and container. The real problem was one flag in that old script, and fixing it properly meant understanding **OverlayFS**, the kernel file system that Docker's default driver is built on.

![Map of this topic. A black header node named OverlayFS points to a dashed box with six parts. What OverlayFS is, the kernel union file system. The four directories, lower, upper, work and merged. Mount one by hand with mount -t overlay. Docker's overlay2 layout with diff, link, lower and the l folder. Host requirements, d_type, kernel and backing file system. And interview questions, what they really ask.](../images/docker-overlayfs/1796028459020-539975731.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OverlayFS Is

> 💡 **In one line**
> 
> OverlayFS is a union file system built into the Linux kernel that lays a writable upper directory over one or more read only lower directories and presents them together as a single merged directory.

The previous lesson explained the union idea. OverlayFS is the implementation almost every container host uses today. It was merged into the mainline kernel in version 3.18 in 2014, and multiple lower layers arrived in 4.0. Docker's `overlay2` storage driver, containerd's `overlayfs` snapshotter and Podman's default storage all sit on top of it.

Because it lives in the kernel and works on ordinary directories, OverlayFS is fast. Reads go straight to the underlying file in whichever layer holds it, and the page cache is shared, so ten containers reading the same library from the same lower layer share one cached copy in memory too.

---

## 2. The Four Directories

Every overlay mount is described by four directories.

![Three directories side by side: lowerdir, the read only image layers. upperdir, highlighted in yellow, where container writes land. workdir, in grey, the scratch area for copy up. All three point down to merged, a black node, the one view that becomes the container root.](../images/docker-overlayfs/1796028459761-369309312.png)

*lowerdir, upperdir and workdir go in; merged is what the process sees.*

| Directory | What it holds | In Docker's overlay2 |
|---|---|---|
| lowerdir | One or more read only layers, separated by colons; the leftmost is the highest | The image layers plus a small init layer |
| upperdir | New and changed files, plus whiteouts for deletes | The container's diff folder |
| workdir | Empty scratch space on the same file system as upperdir, used to prepare copy ups atomically | The container's work folder |
| merged | The mount point that shows the combined view | The container's merged folder, which becomes its / |

Two rules matter. The workdir must be empty and on the same file system as the upperdir, because the kernel prepares a copied file in workdir and then renames it into place in one atomic step. And lowerdir order matters: in `lowerdir=A:B`, files in A hide the same paths in B.

---

## 3. Mount One by Hand

Nothing explains OverlayFS better than building one yourself. Run this on a throwaway Linux VM, not your laptop. It is safe, but it needs `sudo`.

```bash
#!/bin/bash
set -euo pipefail
BASE=/tmp/ov
mkdir -p "$BASE"/{lower1,lower2,upper,work,merged}
echo "app config v2" > "$BASE"/lower1/app.conf
echo "app config v1" > "$BASE"/lower2/app.conf
echo "shared library" > "$BASE"/lower2/lib.txt
echo "old cache" > "$BASE"/lower2/cache.txt
sudo mount -t overlay overlay \
  -o lowerdir="$BASE"/lower1:"$BASE"/lower2,upperdir="$BASE"/upper,workdir="$BASE"/work \
  "$BASE"/merged
ls "$BASE"/merged
cat "$BASE"/merged/app.conf
```

*Two lower layers, one upper, one work folder, mounted together at merged.*

```plaintext
app.conf  cache.txt  lib.txt
app config v2
```

The merged folder shows files from both lower layers, and `app.conf` comes from `lower1` because it is the leftmost, highest layer. Now write and delete through the merged view and look at what lands in upper.

```bash
echo "patched" | sudo tee -a /tmp/ov/merged/lib.txt
sudo rm /tmp/ov/merged/cache.txt
ls /tmp/ov/upper
stat -c '%n %F %t:%T' /tmp/ov/upper/cache.txt
cat /tmp/ov/lower2/lib.txt
findmnt -t overlay -o TARGET,FSTYPE
```

*Change one file, delete another, then inspect upper, the untouched lower layer and the mount table.*

```plaintext
patched
cache.txt  lib.txt
/tmp/ov/upper/cache.txt character special file 0:0
shared library
TARGET         FSTYPE
/tmp/ov/merged overlay
```

This is the whole mechanism in one screen. `lib.txt` was copied up into upper before being changed, while the original in `lower2` still says *shared library*. `cache.txt` became a whiteout: a character device with device number 0, 0. The output above is from an Ubuntu 24.04 VM. Clean up with `sudo umount /tmp/ov/merged`.

---

## 4. How Docker's overlay2 Lays It Out

Docker does the same thing, just with more layers and tidier folders under `/var/lib/docker/overlay2`.

![Flow in two rows. First row: docker run creates a new container. Docker makes a new layer folder with diff, work and merged. It builds the lower chain from short links in the l folder, highlighted in yellow. Second row: Docker calls mount -t overlay with lowerdir, upperdir and workdir, highlighted in yellow. The container root is ready, and merged becomes its slash directory.](../images/docker-overlayfs/1796028460440-964059368.png)

*Every container start ends with one overlay mount whose merged folder becomes the container's root.*

```bash
docker run -d --name web nginx:1.27
docker inspect --format '{{json .GraphDriver.Data}}' web | jq .
```

*Ask Docker which overlay folders back this container.*

```plaintext
{
  "LowerDir": "/var/lib/docker/overlay2/7d1c4e2b9a0f-init/diff:/var/lib/docker/overlay2/a3f05c8e1d7b/diff:/var/lib/docker/overlay2/5b9e2f4a6c1d/diff:/var/lib/docker/overlay2/e82d0b7c3f9a/diff",
  "MergedDir": "/var/lib/docker/overlay2/7d1c4e2b9a0f/merged",
  "UpperDir": "/var/lib/docker/overlay2/7d1c4e2b9a0f/diff",
  "WorkDir": "/var/lib/docker/overlay2/7d1c4e2b9a0f/work"
}
```

Real IDs are 64 hex characters; they are shortened here so the output fits. The first lower layer ending in `-init` is a tiny layer Docker adds with files like `/etc/hosts` and `/etc/resolv.conf` placeholders. The rest are the image layers. Now look inside the container's own folder.

```bash
sudo ls /var/lib/docker/overlay2/7d1c4e2b9a0f
sudo cat /var/lib/docker/overlay2/7d1c4e2b9a0f/link
sudo ls /var/lib/docker/overlay2/l | head -3
```

```plaintext
diff  link  lower  merged  work
QW3KX7N2LPA5R6TY4ZB2HJ6M3D
A7GQ2LMXK4P6TN3R5WB8YC2ZDE
BH4NVX7Q2KPLM5RT6A3ZYC8WDJ
C2RT5ZQ8M3XKLN7AP4WBY6HVJD
```

- **diff:** this layer's own files. For the container, it is the upperdir.
- **link:** a short random name for this layer.
- **l/:** a folder of symlinks named by those short names. Docker builds the lowerdir option from these short paths so the mount options stay under the kernel's size limit, even for images with many layers.
- **lower:** the chain of short names for every layer below this one.
- **merged and work:** only exist for container layers, which are the ones that get mounted.

> **Note**
> 
> Newer Docker Engine installs that use the containerd image store keep layers under containerd's snapshotter folders instead, and docker info reports the overlayfs snapshotter. The four directories and the mount itself are exactly the same.

---

## 5. What the Host Needs

OverlayFS is picky about where its folders live. This is where Esha's migration broke.

- **Kernel:** 4.0 or newer for multiple lower layers. Every supported distribution today is far past this.
- **Backing file system:** ext4, or XFS formatted with `ftype=1` so it records file types in directory entries, a feature called `d_type`. Without it, OverlayFS cannot tell whiteouts from normal files reliably, and Docker refuses to use overlay2.
- **No overlay on overlay:** the upperdir cannot itself be on an overlay mount. Docker in Docker therefore needs a volume for the inner `/var/lib/docker`.
- **Inodes:** many small files across many layers use a lot of inodes. Watch `df -i` on busy build hosts.

```bash
docker info --format '{{.Driver}} {{json .DriverStatus}}'
xfs_info /var/lib/docker | grep ftype
df -i /var/lib/docker
```

*Check the driver, the d_type support, the XFS ftype flag and inode usage.*

```plaintext
overlay2 [["Backing Filesystem","xfs"],["Supports d_type","true"],["Using metacopy","false"],["Native Overlay Diff","true"],["userxattr","false"]]
naming   =version 2              bsize=4096   ascii-ci=0, ftype=1
Filesystem       Inodes  IUsed    IFree IUse% Mounted on
/dev/nvme1n1   104857600 1862413 102995187    2% /var/lib/docker
```

Esha's first VM showed `ftype=0`. Modern `mkfs.xfs` uses `ftype=1` by default, but the old script passed `-n ftype=0` explicitly for an appliance the company had retired years ago. The flag can only be set when the file system is created, so the fix was to reformat.

```json
{
  "storage-driver": "overlay2",
  "data-root": "/var/lib/docker"
}
```

*/etc/docker/daemon.json, stating the driver explicitly so a wrong fallback can never sneak in.*

---

## 6. Esha's Migration, Fixed Properly

1. **Stop and look:** `journalctl -u docker` showed that overlay2 rejected the XFS disk because it was formatted without d_type support.
2. **Confirm:** `xfs_info /var/lib/docker | grep ftype` printed `ftype=0`.
3. **Fix the template:** removed `-n ftype=0` from the provisioning script so new disks are made with `mkfs.xfs /dev/nvme1n1` and the default `ftype=1`.
4. **Rebuild the disks:** stopped Docker, reformatted each data disk, mounted it back at `/var/lib/docker` and removed the vfs setting.
5. **Pin the driver:** set `storage-driver` to overlay2 in daemon.json, so Docker fails loudly instead of silently picking something slow.
6. **Verify:** `docker info` showed overlay2 with `Supports d_type: true` on all 14 agents before builds were allowed back.

With overlay2 back, the same day of builds used 61 GB instead of filling 200 GB, and build times dropped back from about 22 minutes to 6. Esha added the `ftype` check to the VM health script so the mistake cannot come back unnoticed.

> 💡 **What changed**
> 
> vfs hid the error by giving up on layering completely. OverlayFS needed only one thing from the disk, d_type support, and once the disk had it, layers were shared again and the disk stopped filling up.

---

## 7. Common Myths

**✅ Pros**

- Reality: OverlayFS is part of the mainline Linux kernel and used far beyond Docker.
- Reality: reads go straight to the real file, so read speed is close to the plain disk.
- Reality: the vfs driver copies every layer in full and is meant for testing only.
- Reality: d_type can only be set when an XFS file system is created.

**❌ Cons**

- Myth: OverlayFS is a Docker feature that only works inside Docker.
- Myth: every file read in a container is slow because of the layers.
- Myth: vfs is a safe drop in replacement when overlay2 fails.
- Myth: you can turn on ftype with a remount or a daemon option.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Falling back to vfs to get Docker running | Disk fills fast and builds slow down | Fix the backing file system and keep overlay2 |
| Formatting XFS with ftype=0 | overlay2 refuses to start | Use the mkfs.xfs default ftype=1 |
| Editing files under /var/lib/docker/overlay2 by hand | Layers get corrupted and images break | Use docker cp or rebuild the image |
| Running Docker in Docker without a volume | Inner daemon fails on overlay over overlay | Mount a volume at the inner /var/lib/docker |
| Watching only df -h on build hosts | Inodes run out while space looks free | Check df -i as well |

---

## 9. Interview Questions on This Topic

Senior DevOps and platform interviews often go one level below "Docker uses layers".

| Question | What a strong answer includes |
|---|---|
| What is OverlayFS? | Kernel union file system, lowerdir, upperdir, workdir, merged |
| What is workdir for? | Scratch space on the same file system to make copy up atomic |
| How does overlay2 map to a container? | Image layers are lowerdir, the diff folder is upperdir, merged becomes / |
| Why does overlay2 need d_type? | To identify whiteouts and file types; XFS needs ftype=1 |
| How is a delete stored? | A whiteout character device 0, 0 in the upperdir |

#### A weak answer and a strong one

> OverlayFS is the file system Docker uses to store image layers.

> OverlayFS is the kernel union file system. It takes read only lowerdirs, a writable upperdir and a workdir on the same file system, and exposes them as a merged mount. In overlay2, the image layers become lowerdir through short links in the l folder, the container's diff folder is the upperdir, and merged becomes the container root. Deletes are whiteout devices with number 0, 0. On XFS it needs ftype=1, which I learned when a migrated CI fleet refused to start Docker.

The strong answer names all four directories, maps them to real Docker paths and adds a real requirement learned the hard way.

---

## 10. Try This Today

Use a free tier Ubuntu EC2 instance, a Multipass VM or WSL. It takes about 20 minutes and costs nothing.

- **Build an overlay:** run the script from section 3, then add a third lower layer and check which `app.conf` wins.
- **Find the whiteout:** delete a lower file through merged and run `stat` on it in upper.
- **Map a real container:** start `nginx:1.27`, run `docker inspect --format '{{json .GraphDriver.Data}}'` and open each folder with `sudo ls`.
- **Check your host:** run `docker info` and look for `Supports d_type: true`.
- **Clean up:** `sudo umount /tmp/ov/merged` and `docker rm -f web`.

---

## 11. Key Takeaways

- OverlayFS is the kernel union file system behind overlay2 and containerd's overlayfs snapshotter.
- Every mount uses lowerdir, upperdir, workdir and merged; the leftmost lowerdir is the highest layer.
- In Docker, image layers are lowerdir, the container's diff folder is upperdir and merged becomes /.
- Deletes become whiteout character devices, and changed files are copied up into upperdir.
- The backing file system must support d_type; on XFS that means ftype=1 at format time.
- Next up is **Copy-on-Write**, which looks closely at copy up, its real cost for large files and where runtime writes should go instead.
