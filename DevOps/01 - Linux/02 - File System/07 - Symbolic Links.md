# Symbolic Links

*Linux › File System*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-symbolic-links

Shaurya was the only DevOps engineer at an edtech startup in Pune that ran live quizzes for about 40,000 school students. The quiz API lived on four Ubuntu servers, and every release was the same ritual: build on Jenkins, then `rsync` the new files straight over the old ones in `/var/www/app`, then restart the service. It mostly worked.

One Thursday evening, at 7:05 PM, the rsync on server three stopped halfway because the network blinked. That server now had new JavaScript files mixed with old ones. Around 6,000 students in the evening batch saw a blank quiz screen. Rolling back meant rebuilding the previous version from Git and copying it again, which took 25 minutes while the support WhatsApp group exploded. The fix Shaurya found that night was not a new tool. It was a feature Linux has had for decades: the symbolic link.

![Map of this topic. A black header node, Symbolic Links, points to a dashed box with six parts. What a symlink is, a pointer by path. Creating links with ln -s, absolute or relative. Inspecting links with readlink, stat and find. Broken links and other traps. Release switching, Shaurya's 10 second rollback. And interview questions, what they really ask.](../images/linux-symbolic-links/1796020846796-279793094.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Symbolic Link Is

> 💡 **In one line**
> 
> A symbolic link, or symlink, is a tiny special file whose only content is a path to another file or directory, and the kernel quietly follows that path whenever a program opens the link.

Think of a symlink as a signboard. The board does not hold the shop. It only says where the shop is. When a program opens `/var/www/app/current`, the kernel reads the signboard, sees `releases/2026-11-30-1012`, and continues the journey there. The program never notices.

Because a symlink stores a path and not the data, it has some clear properties. It can point to a directory. It can point to a file on another disk or partition. It can even point to something that does not exist yet, in which case it is called a **broken** or **dangling** link. Unlike a Windows desktop shortcut, every program and every command follows it.

> A symlink is a name that points to another name. It never points to the data itself.

---

## 2. Creating Links with ln -s

The command is `ln` with the `-s` flag. The order is always **target first, link name second**, the same order as `cp` source and destination. The outputs below are from an Ubuntu 24.04 server; your dates, users and sizes will differ.

```bash
cd /var/www/app
ln -s releases/2026-11-30-1012 current
ls -l
```

*Create a link called current that points to a release folder, then list the directory.*

```plaintext
total 8
lrwxrwxrwx 1 deploy deploy   24 Nov 30 10:12 current -> releases/2026-11-30-1012
drwxr-xr-x 4 deploy deploy 4096 Nov 30 10:12 releases
drwxr-xr-x 4 deploy deploy 4096 Nov 28 16:40 shared
```

The `l` at the start marks a symlink and the arrow shows where it points. The size, 24 bytes, is exactly the length of `releases/2026-11-30-1012`. The link holds only the path text.

#### Absolute or relative target

- **Absolute:** `ln -s /var/www/app/releases/2026-11-30-1012 current` stores the full path. It works from anywhere but breaks if you move the whole app folder.
- **Relative:** `ln -s releases/2026-11-30-1012 current` stores a path that is resolved *from the directory where the link lives*, not from your current directory. Move the whole tree and it still works.
- **Let ln work it out:** `ln -sr` takes any target you type and stores the correct relative path for you. This is a GNU coreutils flag, so it works on Linux servers but not on a stock Mac.

#### Useful flags

| Flag | What it does | When you need it |
|---|---|---|
| -s | Make a symbolic link instead of a hard link | Almost always, for links in DevOps work |
| -f | Remove an existing file with the link name first | Replacing an old link |
| -n | Treat an existing link to a directory as a plain file | Replacing current instead of creating a link inside it |
| -r | Store a relative path to the target | Folders that may be moved or copied |
| -v | Print each link it creates | Scripts where you want a log line |

The `-n` flag deserves a sentence. Without it, `ln -sf releases/2026-11-30-1500 current` sees that `current` is a directory (through the link) and quietly creates a broken link called `2026-11-30-1500` inside the old release, while `current` keeps pointing at the old code. That is why you so often see `ln -sfn` together.

---

## 3. How the Kernel Follows a Link

When a program opens a path, the kernel walks it one component at a time. If one of those components is a symlink, the kernel reads the stored text and continues the walk from there.

![How a path through a symlink is resolved, from top to bottom. A program opens /var/www/app/current/server.js. The kernel walks the path and finds that current is a symlink, highlighted in yellow. It reads the stored text, releases/2026-11-30-1012. It resumes the walk from /var/www/app, the directory that holds the link. Finally it opens the real file, releases/2026-11-30-1012/server.js, shown in black.](../images/linux-symbolic-links/1796020847410-872345659.png)

*The program asked for one path. The kernel silently swapped in another.*

Two limits keep this safe. A link can point to another link, but the kernel gives up after 40 hops and returns `Too many levels of symbolic links`, which is the `ELOOP` error. And symlink permissions do not matter on Linux. Every link shows `lrwxrwxrwx`, and access is decided by the permissions of the real target.

> **Note**
> 
> Most distributions also set `fs.protected_symlinks = 1`. In world writable sticky directories like /tmp, the kernel refuses to follow a link owned by another user. This blocks an old attack where someone plants a link in /tmp that points to a file a root script will overwrite.

---

## 4. Inspecting Links and Finding Broken Ones

Four commands tell you where things really live.

```bash
readlink current
readlink -f current/server.js
stat current
```

*`readlink` prints the stored text. `readlink -f` follows every link and prints the final absolute path. `stat` shows the link's own inode.*

```plaintext
releases/2026-11-30-1012
/var/www/app/releases/2026-11-30-1012/server.js
  File: current -> releases/2026-11-30-1012
  Size: 24        	Blocks: 0          IO Block: 4096   symbolic link
Device: 259,1	Inode: 524318      Links: 1
Access: (0777/lrwxrwxrwx)  Uid: ( 1001/  deploy)   Gid: ( 1001/  deploy)
Access: 2026-11-30 10:12:41.118203511 +0000
Modify: 2026-11-30 10:12:41.114203445 +0000
Change: 2026-11-30 10:12:41.114203445 +0000
 Birth: 2026-11-30 10:12:41.114203445 +0000
```

Notice `Blocks: 0`. On ext4, a short target path is stored directly inside the inode, so the link uses no data block at all. `realpath` gives the same answer as `readlink -f` and is also part of coreutils.

#### Finding broken links

A link whose target was deleted stays behind looking normal in `ls`, but anything that opens it fails. GNU `find` has a test made for this: `-xtype l` matches links whose target cannot be reached.

```bash
find /etc/nginx/sites-enabled -xtype l
cat /etc/nginx/sites-enabled/old-admin
```

```plaintext
/etc/nginx/sites-enabled/old-admin
cat: /etc/nginx/sites-enabled/old-admin: No such file or directory
```

This is a classic cause of `nginx -t` failing after someone deletes a file from `sites-available` but forgets its link in `sites-enabled`. Remove the stale link with `rm` or `unlink`. Both delete only the link and never touch the target.

---

## 5. Where Linux Itself Uses Symlinks

Symlinks are everywhere on a server. On an Ubuntu 24.04 EC2 instance:

```bash
ls -l /bin /etc/localtime /etc/resolv.conf
```

```plaintext
lrwxrwxrwx 1 root root  7 Apr 22  2024 /bin -> usr/bin
lrwxrwxrwx 1 root root 27 Nov 12 09:03 /etc/localtime -> /usr/share/zoneinfo/Etc/UTC
lrwxrwxrwx 1 root root 39 Nov 12 09:03 /etc/resolv.conf -> ../run/systemd/resolve/stub-resolv.conf
```

| Where | What the link does | Why it matters to you |
|---|---|---|
| /bin, /sbin, /lib | Point into /usr on merged /usr systems | Ubuntu, Debian 12 and RHEL all use this layout |
| /etc/localtime | Points to a zone file such as Asia/Kolkata | timedatectl set-timezone just changes this link |
| /etc/alternatives | Chains like /usr/bin/java to a chosen JDK | update-alternatives switches versions by relinking |
| /etc/nginx/sites-enabled | Links to files in sites-available | Enable a site by linking, disable by removing the link |
| *.wants folders under /etc/systemd/system | Link to unit files | systemctl enable creates these links |
| /var/log/containers on Kubernetes nodes | Link to log files under /var/log/pods | Log agents read pod logs through these links |

---

## 6. Shaurya's Release Switch

Here is the design Shaurya rolled out the week after the incident. Each release gets its own folder under `releases/`. Files that must survive releases, such as `.env` and user uploads, live in `shared/` and are linked into each release. The service always runs from `/var/www/app/current`, which is just a symlink.

![Release flow in two rows. Top row from left to right: unpack the build into a new release folder, link shared files such as .env and uploads, then make a temporary link called current.tmp pointing to the new release. Bottom row: rename over current using mv -T, which is atomic, highlighted in yellow, then restart the service so the new code is live, shown in black.](../images/linux-symbolic-links/1796020847995-875800546.png)

*The old release is never touched, so going back is just another rename.*

```bash
#!/usr/bin/env bash
set -euo pipefail

APP_DIR=/var/www/app
STAMP=$(date +%Y-%m-%d-%H%M)
RELEASE="releases/$STAMP"

cd "$APP_DIR"
mkdir -p "$RELEASE"
tar -xzf /tmp/build.tar.gz -C "$RELEASE"
ln -s "$APP_DIR/shared/.env" "$RELEASE/.env"
ln -s "$APP_DIR/shared/uploads" "$RELEASE/uploads"

ln -sfn "$RELEASE" current.tmp
mv -T current.tmp current
sudo systemctl restart quiz-api
readlink current
```

*deploy.sh: build the new release fully on the side, then switch with a single rename.*

The key lines are the last few. Instead of editing `current` in place, the script builds a new link called `current.tmp` and renames it over `current`. A rename inside one file system is atomic: any program that looks at `current` sees either the old target or the new one, never a missing link. `mv -T` is needed because without it, `mv` would follow `current` into the old release directory and drop `current.tmp` inside it.

Rollback is now the same two lines pointing at the previous folder:

```bash
cd /var/www/app
ln -sfn releases/2026-11-29-1840 current.tmp
mv -T current.tmp current
sudo systemctl restart quiz-api
```

> 💡 **What changed**
> 
> Shaurya stopped changing files that were in use. New code is unpacked next to the old code, checked, and then a single rename moves the pointer. A half copied release can no longer reach users, and the previous release is always one rename away.

A running process keeps the files it already opened, so the old code keeps serving until the restart. That is why the switch is followed by `systemctl restart`. Capistrano and Deployer use this same releases plus current pattern.

---

## 7. Symlink, Hard Link or Copy

The next topic covers hard links in depth, but this quick comparison helps you pick the right one.

|  | Symbolic link | Hard link | Copy |
|---|---|---|---|
| What it points to | A path | The same inode as the original | Nothing, it is separate data |
| Works across file systems | Yes | No | Yes |
| Can point to a directory | Yes | No | Yes, with cp -r |
| If the original is deleted | Link breaks | Data still reachable | Copy is unaffected |
| Extra disk space | A few bytes or none | None | Full size again |
| Shown by ls -l as | l at the start and an arrow | Normal file, link count above 1 | Normal file |

Copy tools also treat links differently. `cp` follows a link and copies the target's content unless you add `-P` or use `-a`. `rsync -a` and `tar` keep links as links by default.

---

## 8. Common Myths

**✅ Pros**

- Reality: a symlink stores only a path, so deleting the link never deletes the target.
- Reality: the lrwxrwxrwx on a link means nothing; the target's own permissions decide access.
- Reality: a symlink can point across disks, partitions and mounts without any problem.
- Reality: renaming a new link over the old one switches releases with no gap.

**❌ Cons**

- Myth: running rm on a link also deletes the real file.
- Myth: links with 777 permissions are a security hole.
- Myth: symlinks only work inside the same partition.
- Myth: switching a symlink during a deploy always leaves a moment of downtime.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Swapping target and link name | ln creates a link in the wrong place or fails with File exists | Remember: target first, link name second |
| Relative target typed from your home folder | The link points to a path relative to its own folder and breaks | Use an absolute path or ln -sr |
| ln -sf on a directory link without -n | A new link appears inside the old release | Use ln -sfn, or a temp link plus mv -T |
| rm -r current/ with a trailing slash | rm follows the link and can wipe the real release contents | Run rm current or unlink current, no slash |
| Deleting a target and leaving its link | nginx -t or the app fails on a dangling link | Run find with -xtype l after cleanups |

---

## 10. Interview Questions on This Topic

Links come up early in Linux rounds, often as a warm up before a deployment question.

| Question | What a strong answer includes |
|---|---|
| Soft link versus hard link? | Path versus inode, directories and file systems, what happens on delete |
| What happens when the target is deleted? | The link stays but is dangling; opening it gives No such file or directory |
| How do you find broken links? | find PATH -xtype l, then remove them with rm or unlink |
| Why are link permissions always 777? | Linux ignores them; access depends on the target |
| How would you build a zero downtime switch? | Release folders, a current link, temp link plus atomic mv -T, restart |

#### A weak answer and a strong one

> A soft link is like a shortcut and a hard link is like a copy of the file.

> A symbolic link is a small file that stores a path, so it can cross file systems and point to directories, but it breaks if the target is deleted. A hard link is another name for the same inode, so the data survives until the last name is gone. In my last role I used a current symlink over release folders and switched it with a temp link and mv -T, which made rollback a ten second job.

The weak answer calls a hard link a copy, which is wrong. The strong one explains the mechanism and ends with real use.

---

## 11. Try This Today

This takes about 15 minutes on WSL, a Multipass VM or a free tier Ubuntu instance.

1. Make a practice tree: `mkdir -p ~/lab/releases/v1 ~/lab/releases/v2`, then put a different `index.html` in each.
2. Inside `~/lab`, run `ln -s releases/v1 current` and check it with `ls -l` and `cat current/index.html`.
3. Switch the safe way: `ln -sfn releases/v2 current.tmp && mv -T current.tmp current`, then read the file again.
4. Break a link on purpose: run `ln -s releases/v1 old`, delete the target with `rm -r releases/v1`, then find the dangling link with `find ~/lab -xtype l`.
5. Run `readlink -f "$(command -v python3)"` and `ls -l /etc/localtime` to see links your own system relies on.

---

## 12. Key Takeaways

- A symlink is a small file that stores a path; the kernel follows it whenever a program opens the link.
- ln -s takes the target first and the link name second; relative targets resolve from the link's own folder.
- readlink, readlink -f, stat and find -xtype l tell you where links point and which ones are broken.
- Deleting a link never deletes its target, and link permissions are ignored.
- Release folders plus a current link switched with mv -T give atomic deploys and ten second rollbacks.
- Next up is **Hard Links**, which explains inodes, link counts and why a hard link keeps data alive after the original name is gone.
