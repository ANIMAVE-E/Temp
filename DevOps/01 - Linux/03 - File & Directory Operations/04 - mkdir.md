# mkdir

*Linux › File & Directory Operations*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-mkdir

Riya was eight months into a DevOps role at a healthtech startup in Chennai that booked doctor appointments for clinics across Tamil Nadu. The nightly PostgreSQL backup had always written to `/backups/2026-11-21` style folders. One Friday, Riya tidied the script so Postgres and Redis dumps would sit in separate subfolders, and changed one line to `mkdir /backups/$(date +%F)/postgres`.

The date folder did not exist yet, so `mkdir` failed every night with *No such file or directory*. `pg_dump` then failed too, and cron sent all output to `/dev/null`. Nobody noticed for nine days. Then an analyst ran a bad `DELETE` that removed 3,200 appointment rows, and the newest usable backup was nine days old. The support team spent two days rebuilding bookings from SMS logs. The missing piece was two characters: `-p`.

![Map of this topic. A black header node labelled mkdir points to six parts in a dashed box. What mkdir does, creates directories, in yellow. The options that matter, -p, -m and -v, in yellow. Permissions, umask and ownership. When mkdir fails, the errors you will see. Scripts and automation, locks, Ansible and Dockerfiles. Interview questions, what they really ask, in grey.](../images/linux-mkdir/1796021114862-288502625.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What mkdir Actually Does

> 💡 **In one line**
> 
> `mkdir` (make directory) creates one or more new directories, and with `-p` it also creates any missing parent directories and stays quiet if the directory already exists.

Under the hood, `mkdir` is a small program from GNU coreutils that calls the `mkdir()` system call for each directory. The kernel checks that the parent exists, that you have write and execute permission on it, and that nothing with that name is already there. If all three are true, the directory is created with an owner, a group and permission bits.

```bash
mkdir reports
ls -ld reports
```

*Create a directory in the current folder and look at it. Output from an Ubuntu 24.04 server as root, where the umask is 022; your user, group and time will differ.*

```plaintext
drwxr-xr-x 2 root root 4096 Nov 30 10:12 reports
```

The leading `d` marks a directory, and the link count of 2 comes from the entry in the parent plus the `.` entry inside the new directory. You can pass several names at once: `mkdir logs tmp cache` creates three siblings in one command.

---

## 2. The Options That Matter

| Option | What it does | When to use it |
|---|---|---|
| `-p`, `--parents` | Creates missing parents; no error if the directory exists | Almost always in scripts and automation |
| `-m MODE`, `--mode` | Sets permission bits on the new directory, like 700 or 750 | Folders holding secrets or backups |
| `-v`, `--verbose` | Prints a line for every directory it creates | Runbooks and debugging, so you see what changed |
| `-Z` | Sets the default SELinux context on the new directory | RHEL family systems with SELinux enforcing |

`-p` deserves special attention. Without it, `mkdir` creates exactly one level and fails if that level already exists. With it, `mkdir` becomes **idempotent**: running it once or fifty times leaves the system in the same state. That is the property every automation tool wants.

![How mkdir -p works. You run mkdir -p /backups/2026-11-30/postgres. mkdir walks the path one component at a time, highlighted in yellow. /backups already exists, so it is skipped, shown in grey. 2026-11-30 is missing, so mkdir() creates it. postgres is missing, so mkdir() creates it. All three lead to the black final node: exit status 0, the whole tree is ready.](../images/linux-mkdir/1796021115630-586954247.png)

*-p turns a single directory call into a walk down the whole path, creating only what is missing.*

---

## 3. Creating Whole Trees at Once

Real deployments need several directories together. Bash brace expansion, which happens in the shell before `mkdir` even starts, lets you describe the tree in one line. Here is a typical layout for an app called shop:

```bash
sudo mkdir -pv /srv/shop/{releases,shared/{logs,uploads},config}
```

*The shell expands this into four paths: /srv/shop/releases, /srv/shop/shared/logs, /srv/shop/shared/uploads and /srv/shop/config.*

```plaintext
mkdir: created directory '/srv/shop'
mkdir: created directory '/srv/shop/releases'
mkdir: created directory '/srv/shop/shared'
mkdir: created directory '/srv/shop/shared/logs'
mkdir: created directory '/srv/shop/shared/uploads'
mkdir: created directory '/srv/shop/config'
```

Check the result with `tree` (install it with `sudo apt install tree` if it is missing):

```bash
tree /srv/shop
```

```plaintext
/srv/shop
├── config
├── releases
└── shared
    ├── logs
    └── uploads

5 directories, 0 files
```

> **Note**
> 
> Brace expansion is a bash feature, not a mkdir feature. Do not put spaces inside the braces, and remember that a plain sh script such as one run by dash on Ubuntu will not expand them.

---

## 4. Permissions and Ownership of New Directories

A new directory starts from mode 777 and the kernel removes the bits in your **umask**. With the common umask of 022, you get 755: the owner can do everything, everyone else can list and enter. The owner is the user who ran `mkdir`, which is why directories created with `sudo` belong to root.

```bash
umask
mkdir -m 700 secrets
mkdir -p -m 700 vault/keys
ls -ld secrets vault vault/keys
```

```plaintext
0022
drwx------ 2 root root 4096 Nov 30 10:20 secrets
drwxr-xr-x 3 root root 4096 Nov 30 10:20 vault
drwx------ 2 root root 4096 Nov 30 10:20 vault/keys
```

Look closely at `vault`. With `-p`, the `-m` mode applies only to the last directory. Parents created on the way get the normal umask based mode. If every level must be private, set `umask 077` before running `mkdir -p`, or fix the parents afterwards with `chmod`.

For ownership, either run `chown` after creating the directory, or use `install -d -o deploy -g deploy -m 750 /srv/shop/releases`, which creates the directory and sets owner, group and mode in one command.

---

## 5. When mkdir Fails

These are the GNU coreutils messages on Ubuntu 24.04, run as a normal user. Each failure returns exit status 1.

```bash
mkdir /backups/2026-11-30/postgres
mkdir /opt/payments
mkdir reports
echo $?
```

```plaintext
mkdir: cannot create directory ‘/backups/2026-11-30/postgres’: No such file or directory
mkdir: cannot create directory ‘/opt/payments’: Permission denied
mkdir: cannot create directory ‘reports’: File exists
1
```

| Message | What it means | Usual fix |
|---|---|---|
| No such file or directory | A parent in the path is missing | Add -p |
| Permission denied | No write or execute permission on the parent | Use sudo, or create it somewhere you own |
| File exists | Something with that name is already there | Use -p if a directory is fine, or pick a new name |
| No space left on device | The file system has no free blocks or inodes | Check df -h and df -i |
| Read-only file system | The mount is read only, often after disk errors | Check mount and dmesg |

---

## 6. mkdir in Scripts and Automation

#### Temporary working directories

Never hard code `/tmp/build` in scripts; two runs will collide. `mktemp -d` creates a new private directory with a random name and prints its path.

```bash
#!/usr/bin/env bash
set -euo pipefail

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
echo "working in $work"
```

```plaintext
working in /tmp/tmp.k3VqX9cR2T
```

#### mkdir as a lock

Creating a directory is **atomic**: if two processes try at the same moment, the kernel lets exactly one succeed and the other gets *File exists*. That makes `mkdir` a simple, portable lock for cron jobs that must never overlap.

![mkdir as a lock. Cron starts backup.sh, maybe twice at once. Each run tries to mkdir the lock directory, which is atomic in the kernel, highlighted in yellow. If the directory is created, this run wins and takes the backup. If mkdir reports File exists, another run is active, so this one exits quietly, shown in grey. The winning run ends with a trap on EXIT where rmdir removes the lock, shown in black.](../images/linux-mkdir/1796021116486-264035774.png)

*Only one process can create the same directory. Everyone else gets File exists.*

#### In a Dockerfile

```dockerfile
FROM python:3.12-slim
RUN mkdir -p /app/data /app/logs \
    && useradd --system --uid 10001 appuser \
    && chown -R appuser:appuser /app
WORKDIR /app
COPY --chown=appuser:appuser . .
USER 10001
CMD ["python", "main.py"]
```

*Create the folders and hand them to a non root user in one layer. hadolint reports no issues on it.*

#### In Ansible

Configuration management tools wrap the same idea. The `ansible.builtin.file` module with `state: directory` creates missing parents like `mkdir -p`, sets owner and mode, and changes nothing on the next run.

```yaml
---
- name: Prepare backup directories
  hosts: dbservers
  become: true
  tasks:
    - name: Create the backup root
      ansible.builtin.file:
        path: /backups
        state: directory
        owner: postgres
        group: postgres
        mode: "0700"

    - name: Create the release tree
      ansible.builtin.file:
        path: "{{ item }}"
        state: directory
        owner: deploy
        group: deploy
        mode: "0755"
      loop:
        - /srv/shop/releases
        - /srv/shop/shared/logs
        - /srv/shop/shared/uploads
```

*Passes ansible-playbook --syntax-check and yamllint.*

---

## 7. Riya's Backup Job, Fixed Properly

After the restore, Riya rewrote the job with a short checklist the team now uses for every cron script.

1. **Create the whole path:** `mkdir -p`, so a missing date folder is never an error.
2. **Fail loudly:** `set -euo pipefail`, and cron output goes to a log file, not `/dev/null`.
3. **Keep backups private:** `umask 077` before `mkdir -p`, so every new level is 700.
4. **Never overlap:** take a `mkdir` lock in `/run/lock` and remove it in a trap.
5. **Alert on silence:** a monitoring check fails if no dump newer than 26 hours exists.

```bash
#!/usr/bin/env bash
set -euo pipefail

lock="/run/lock/pg-backup.lock"
dest="/backups/$(date +%F)/postgres"

if ! mkdir "$lock" 2>/dev/null; then
  echo "backup already running, exiting" >&2
  exit 0
fi
trap 'rmdir "$lock"' EXIT

umask 077
mkdir -p "$dest"
pg_dump -Fc -f "$dest/appointments.dump" appointments
ls -ld "/backups/$(date +%F)" "$dest"
```

*backup.sh, run from the postgres user's crontab. ShellCheck reports no issues on it.*

```plaintext
drwx------ 3 postgres postgres 4096 Nov 30 01:00 /backups/2026-11-30
drwx------ 2 postgres postgres 4096 Nov 30 01:00 /backups/2026-11-30/postgres
```

Three weeks later a clinic asked for a record deleted the previous evening. Riya restored it from that night's dump in 12 minutes, and the alert has stayed green every morning since.

> 💡 **What changed**
> 
> Riya stopped thinking of mkdir as a throwaway setup line. In automation, creating a directory is a state you declare: the path must exist, with this owner and this mode, every time the job runs. -p, umask and a check after the fact turn that into something you can trust.

---

## 8. Common Myths

**✅ Pros**

- Reality: -p makes mkdir safe to repeat, which is why scripts should use it.
- Reality: with -p, -m sets the mode only on the last directory in the path.
- Reality: mkdir is atomic, so it works as a simple lock between processes.
- Reality: brace expansion is done by bash, so it fails in plain sh scripts.

**❌ Cons**

- Myth: mkdir -p is only a shortcut for nested folders.
- Myth: mkdir -p -m 700 makes every level private.
- Myth: you need a special tool to stop two cron runs overlapping.
- Myth: mkdir itself understands {a,b} patterns.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| mkdir without -p in scripts | Fails on a missing parent or an existing folder | Use mkdir -p |
| Creating app folders with sudo and stopping there | The app user cannot write; root owns the folder | chown, or install -d -o user -g group |
| Trusting -m on nested paths | Parents stay 755 and expose names | Set umask 077 or chmod parents |
| Hard coded /tmp paths | Parallel runs clash and leak data | Use mktemp -d with a cleanup trap |
| Hiding cron output | A failing mkdir goes unnoticed for days | Log output and alert on missing results |

---

## 10. Interview Questions on This Topic

Interviewers like `mkdir` because a simple command opens up idempotency, permissions and concurrency.

| Question | What a strong answer includes |
|---|---|
| What does mkdir -p do? | Creates missing parents and does not fail if the directory exists, so it is idempotent |
| What permissions does a new directory get? | 777 minus the umask, so 755 with umask 022; owner is the creating user |
| Why does mkdir -p -m 700 a/b leave a at 755? | -m applies only to the final directory; parents use the umask |
| How do you stop a cron job from overlapping? | An atomic mkdir lock or flock, removed in a trap |
| How do you create a directory in Ansible? | file module with state: directory, owner, group and mode |

#### A weak answer and a strong one

> mkdir creates a folder, and -p creates the parent folders too.

> mkdir calls the mkdir() system call, and the new directory gets 777 minus the umask. In scripts I always use -p, because it creates missing parents and does not fail when the folder exists, so the script is idempotent. I set umask 077 when every level must be private, since -m only applies to the last one. I once traced nine days of missing backups to a mkdir without -p, so now our cron scripts use set -e and alert when no fresh dump exists.

The strong answer covers the mechanism, the idempotency reason for `-p`, a subtle permission trap and a real failure the candidate fixed.

---

## 11. Try This Today

About 15 minutes on WSL, Multipass or a free tier Ubuntu instance.

- **Build a tree:** run `mkdir -pv ~/lab/shop/{releases,shared/{logs,uploads},config}` and count the lines it prints.
- **Repeat it:** run the same command again and notice it prints nothing and returns 0. Then try plain `mkdir ~/lab/shop` and read the error.
- **Check modes:** run `mkdir -p -m 700 ~/lab/vault/keys`, then `ls -ld ~/lab/vault ~/lab/vault/keys`, and explain the difference.
- **Try the lock:** in two terminals run `mkdir /tmp/demo.lock && echo got it` and see which one wins, then `rmdir /tmp/demo.lock`.

---

## 12. Key Takeaways

- `mkdir` creates directories; new ones get 777 minus your umask and are owned by whoever ran it.
- `-p` creates missing parents and makes the command idempotent, so use it in every script.
- With `-p`, `-m` affects only the last directory; use `umask` for every level.
- `mkdir` is atomic, which makes it a simple lock for cron jobs.
- Ansible's file module and a Dockerfile `RUN mkdir -p` plus `chown` are the automation versions of the same idea.
- Next up is **rmdir**, which removes directories safely by refusing to delete any that are not empty.
