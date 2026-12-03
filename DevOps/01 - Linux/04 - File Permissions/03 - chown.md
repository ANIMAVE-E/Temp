# chown

*Linux › File Permissions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-chown

Yuvan worked on the platform team of a food delivery startup in Hyderabad. On a Tuesday night the team moved the restaurant image store from an old server to a new 200 GB EBS volume. Yuvan copied 42 GB of menu photos with `sudo cp -r`, pointed the Node.js app at the new path, checked that old photos loaded and logged off at 11:30 PM feeling good.

At 10 AM the support queue exploded. Restaurant owners in three cities could not upload new dish photos, and about 2,300 uploads had failed since the morning rush. The app logs were full of `EACCES: permission denied`. A teammate suggested `chmod -R 777` on the folder and moving on. Yuvan had just finished the chmod lesson and knew that was the wrong fix. The files were readable, so the mode was not the real problem. The real question was who owned them.

![Map of this topic. A black header node reads chown and points to a dashed box with six parts: Owner and group, who a file belongs to. The syntax, user, user:group and :group. Who may run it, root and group rules. UIDs, not names, the numbers stored on disk. Containers and pods, COPY --chown and fsGroup. And interview questions, what they really ask.](../images/linux-chown/1796020806096-840435337.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What chown Actually Does

> 💡 **In one line**
> 
> chown (change owner) sets which user owns a file or directory, and optionally which group it belongs to, so the kernel knows whose permission bits apply.

Permission bits from chmod only mean something when you know who the owner and group are. A file with mode 755 is writable by its owner, and if the owner is `root` while your app runs as `app`, the app cannot write it. That was Yuvan's exact situation: `cp` run with sudo creates every copy as root.

On an Ubuntu 24.04 server the output looks like this; your names and dates will differ.

```bash
ls -ld /srv/uploads
ls -l /srv/uploads | head -3
id app
```

*`ls -l` shows owner then group. `id` shows a user's UID, main group and extra groups.*

```plaintext
drwxr-xr-x 214 root root 12288 Nov 25 23:14 /srv/uploads
total 4120
drwxr-xr-x 2 root root 36864 Nov 25 23:02 r10432
drwxr-xr-x 2 root root 20480 Nov 25 23:03 r10433
uid=1001(app) gid=1001(app) groups=1001(app),33(www-data)
```

Every directory is `root root` with 755. The app user is neither root nor in the root group, so it falls into others and gets `r-x`: it can read photos but cannot create new ones.

---

## 2. The chown Syntax

chown takes an owner, an optional group after a colon, and one or more paths.

```bash
sudo chown app report.csv
sudo chown app:www-data report.csv
sudo chown :www-data report.csv
sudo chown app: report.csv
sudo chown -v app:www-data report.csv
```

*Change the owner. Change owner and group. Change only the group. Change the owner and set the group to that user's login group. `-v` prints what happened.*

```plaintext
ownership of 'report.csv' retained as app:www-data
```

The last line says *retained* because the second command had already set the same owner and group. On a file that really changes, GNU chown prints `changed ownership of 'report.csv' from root:root to app:www-data`.

| Form | Owner changes | Group changes | Example |
|---|---|---|---|
| user | Yes | No | chown app file |
| user:group | Yes | Yes, to group | chown app:www-data file |
| :group | No | Yes, to group | chown :www-data file |
| user: | Yes | Yes, to user's login group | chown app: file |
| UID:GID | Yes | Yes | chown 1001:33 file |

`chown :group` does the same job as `chgrp`, which has its own topic next.

---

## 3. Who Is Allowed to Run chown

Ownership is a security boundary, so Linux is strict about it.

![Flow in two rows. First row: a chown request for a new owner or group. Next, running as root? If yes, any user and any group is allowed, highlighted in yellow. Next, do you own the file? If so you may change only the group. Second row: are you a member of that group? If yes, the group changes. A black box ends the flow: anything else gives Operation not permitted.](../images/linux-chown/1796020807471-193101380.png)

*Only root can give a file away. An owner can only move it between groups they belong to.*

```bash
chown yuvan /srv/uploads/r10432/thali.jpg
```

*Run as a normal user, without sudo.*

```plaintext
chown: changing ownership of '/srv/uploads/r10432/thali.jpg': Operation not permitted
```

Normal users cannot give files away, even files they own. If they could, anyone could dodge disk quotas or plant files that look like someone else made them. Technically root has this power through the `CAP_CHOWN` capability, which matters later when containers drop capabilities.

> **Note**
> 
> On Linux, changing the owner of an executable usually clears its setuid and setgid bits. If a binary needs them, set them again with chmod after chown.

---

## 4. Recursive Changes and Safer Flags

`-R` walks the whole tree. It is what Yuvan needed, and also the flag that causes the biggest accidents.

```bash
sudo chown -R app:www-data /srv/uploads
sudo chown -R --from=root:root app:www-data /srv/uploads
sudo chown --reference=/srv/uploads /srv/uploads-new
sudo chown -h app:app /srv/current
```

*Plain recursive change. `--from` only touches files currently owned by root:root. `--reference` copies owner and group from another path. `-h` changes a symlink itself instead of its target.*

- **-c:** like -v but only reports real changes, so the output stays useful on 60,000 files.
- **--from=OWNER:GROUP:** a safety filter. Files owned by anyone else are left alone.
- **--preserve-root:** refuses to run recursively on `/`. Unlike rm, chown does not do this by default, so add it in scripts.
- **-R does not follow symlinks:** by default it changes the links it meets, not what they point to.

A classic disaster is a stray space: `sudo chown -R app /srv /uploads` changes the whole of `/srv`. Always run `ls -ld` on the exact path first.

---

## 5. UIDs, Not Names

Here is the idea that unlocks most ownership bugs. The disk does not store the word `app`. It stores a number, the UID, and a GID for the group. Names are looked up when you run `ls`.

![A yellow box shows the file inode on disk, which stores uid 1001 and gid 33. Below it two lookups side by side: /etc/passwd says 1001 is app, and /etc/group says 33 is www-data. A black box at the bottom shows that ls -l prints app www-data.](../images/linux-chown/1796020806925-179795483.png)

*Files store numbers. Names come from /etc/passwd and /etc/group on the machine reading them.*

```bash
ls -ln /srv/uploads | head -3
ls -ln /srv/pgdata
```

*`-n` shows raw numbers instead of names. The second directory is a Postgres container's data folder mounted from the host.*

```plaintext
total 4120
drwxrwsr-x 2 1001 33 36864 Nov 25 23:02 r10432
drwxrwsr-x 2 1001 33 20480 Nov 25 23:03 r10433
drwx------ 19 999 999 4096 Nov 30 10:12 /srv/pgdata
```

The official Debian based Postgres image runs as UID 999 inside the container, so its files show up on the host as 999, whatever that number means there. Copy files between servers where `app` is 1001 on one and 1002 on the other, and ownership silently points at the wrong account.

> 💡 **Why containers make this matter more**
> 
> A container has its own /etc/passwd but shares the host's file system numbers on mounted volumes. When a container fails with permission denied on a volume, compare UIDs with ls -n on both sides. Names will mislead you; numbers will not.

---

## 6. Ownership in Images and Pods

#### Set ownership while building the image

```dockerfile
FROM node:22-alpine
WORKDIR /app
COPY --chown=1000:1000 package*.json ./
RUN npm ci --omit=dev
COPY --chown=1000:1000 . .
USER 1000:1000
CMD ["node", "server.js"]
```

*In the official Node images the `node` user is UID 1000. `COPY --chown` sets ownership in the same layer, so you avoid a slow `RUN chown -R` that copies every file into a new layer.*

Numeric IDs in `USER` are a good habit. Kubernetes can then verify that the container does not run as root when `runAsNonRoot` is set.

#### Let Kubernetes fix volume ownership

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: uploads-worker
spec:
  securityContext:
    runAsUser: 10001
    runAsGroup: 10001
    fsGroup: 10001
    fsGroupChangePolicy: OnRootMismatch
  containers:
    - name: worker
      image: ghcr.io/example/uploads-worker:1.4.2
      volumeMounts:
        - name: uploads
          mountPath: /srv/uploads
  volumes:
    - name: uploads
      persistentVolumeClaim:
        claimName: uploads-pvc
```

*`fsGroup` makes the kubelet give the volume's files group 10001, for volume types that support it. `OnRootMismatch` skips the slow recursive change when the top folder is already right.*

Without `fsGroup`, a fresh volume is often owned by root, and a non root container cannot write to it. This is one of the most common pod startup failures.

---

## 7. Yuvan's Upload Outage, Fixed Properly

Here is how Yuvan fixed the photo store in about ten minutes instead of opening it to everyone.

1. **Read the error:** `EACCES` on write while reads work points at ownership or mode, not a missing file.
2. **Check who:** `ls -ld /srv/uploads` showed root root, and `id app` showed the app user is not root.
3. **Count the damage:** `find /srv/uploads ! -user app | wc -l` found 61,842 entries.
4. **Change ownership:** `chown -R app:www-data` on the upload folder only.
5. **Keep the group on new files:** setgid on directories with mode 2775 so new folders inherit www-data.
6. **Prevent it:** future copies use `rsync -a` run as the app user, or a chown step in the migration runbook.

```bash
#!/usr/bin/env bash
set -euo pipefail

UPLOAD_DIR="${1:-/srv/uploads}"
APP_USER="app"
APP_GROUP="www-data"

echo "Not owned by $APP_USER: $(find "$UPLOAD_DIR" ! -user "$APP_USER" | wc -l)"
chown -R "$APP_USER:$APP_GROUP" "$UPLOAD_DIR"
find "$UPLOAD_DIR" -type d -exec chmod 2775 {} +
echo "Not owned by $APP_USER: $(find "$UPLOAD_DIR" ! -user "$APP_USER" | wc -l)"
stat -c '%U:%G %a %n' "$UPLOAD_DIR"
```

*fix-uploads.sh, run with `sudo bash fix-uploads.sh /srv/uploads`.*

```plaintext
Not owned by app: 61842
Not owned by app: 0
app:www-data 2775 /srv/uploads
```

Uploads started working the moment the script finished. By lunch the 2,300 failed photos had been uploaded again, and nothing on the server had been made world writable.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: if reads work and writes fail, check the owner first; a mode change to 777 only hides it.
- Reality: files store UIDs and GIDs, so the same name can mean different owners on two servers.
- Reality: only root can give a file to another user, even if you own it.
- Reality: COPY --chown or fsGroup handles ownership without an extra recursive chown.

**❌ Cons**

- Myth: permission denied always means chmod is needed.
- Myth: ownership is stored as the user's name.
- Myth: owning a file lets you hand it to a teammate.
- Myth: every container image needs RUN chown -R at the end.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying data with sudo cp -r | Every copy is owned by root | Copy as the app user or chown after |
| chown -R with a stray space in the path | A whole parent tree changes owner | Check with ls -ld, then use tab completion |
| RUN chown -R in a Dockerfile | Image doubles in size and builds slowly | Use COPY --chown |
| Trusting names across servers | Files point at the wrong account | Compare UIDs with ls -n and id |
| chown on an executable with setuid | The setuid bit is cleared | Reapply it with chmod u+s if needed |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do chown app:www-data and chown app: differ? | First sets a named group, second sets the user's login group |
| Can a normal user chown a file to someone else? | No, it needs root or CAP_CHOWN; owners can only change group to their own groups |
| Why does a container get permission denied on a volume? | UID mismatch between container user and file owner, fixed with fsGroup or chown |
| How do you find files not owned by the app user? | find with ! -user, then a targeted chown -R |
| Why use COPY --chown? | Sets ownership in the same layer and avoids a large extra chown layer |

#### A weak answer and a strong one

> chown changes the owner of a file. If something does not work I run chown -R root on it.

> chown sets the user and group that own a file, and only root can give a file away. Files store numeric UIDs, so I check ls -n and id when containers or migrations break. In a recent outage a sudo copy left 60,000 upload files owned by root; I fixed it with chown -R app:www-data on that folder and setgid on the directories, and we added a chown step to the runbook.

The strong answer covers the rule, the numbers underneath and a real fix with scope kept tight.

---

## 10. Try This Today

Use WSL, a Multipass VM or a free tier Ubuntu instance. It takes about 15 minutes.

- **Create a user:** `sudo useradd -m demo`, then `id demo` and note the UID.
- **Break it:** `sudo mkdir /srv/lab && sudo -u demo touch /srv/lab/a.txt` and read the error.
- **Fix it:** `sudo chown -R demo: /srv/lab` and run the touch again.
- **See numbers:** compare `ls -l /srv/lab` with `ls -ln /srv/lab`.
- **Try as a normal user:** `chown root /srv/lab/a.txt` without sudo and read the message. Clean up with `sudo userdel -r demo`.

---

## 11. Key Takeaways

- chown sets the owning user and, after a colon, the owning group.
- Only root can give a file to another user; owners can only switch to their own groups.
- Files store UIDs and GIDs, so check ls -n when names look wrong or containers fail.
- Keep recursive changes narrow, and use --from, -c and ls -ld to stay safe.
- In images use COPY --chown, and in pods use fsGroup, instead of a blanket chown -R.
- Next up is **chgrp**, which changes only the group and is the cleanest way to share files across a team.
