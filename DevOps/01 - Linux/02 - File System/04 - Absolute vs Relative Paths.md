# Absolute vs Relative Paths

*Linux › File System*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-absolute-vs-relative-paths

Kiara was eight months into a DevOps role at a logistics startup in Pune that handled about 40,000 shipments a day. One of the first jobs given to Kiara was a nightly backup of the orders data on the main server. Kiara wrote a short script, put it in `/opt/shipfast/scripts`, ran it by hand from that folder, saw a neat 3 GB archive appear in `/opt/shipfast/backups`, and added it to cron for 1:00 AM. Job done.

Eleven days later a support engineer ran a bad update and wiped the status of 1,800 orders. Everyone turned to the backups. The folder had exactly one archive, the one from Kiara's manual test. For ten nights cron had run the script, and for ten nights it had failed quietly. The script worked perfectly from its own folder and failed from everywhere else. The reason was two characters at the start of a path: `..`. The team rebuilt the orders from courier partner exports over a long weekend, and Kiara learned the difference between absolute and relative paths the hard way.

![Map of this topic. A black header node reads Absolute vs Relative Paths and points to a dashed box with six parts. Two kinds of path, starts with a slash or not, in yellow. Where paths break, cron, systemd and scripts, in yellow. How Linux resolves them, from root or from the current working directory. Scripts that never break, Kiara's backup fix. Moving around, pwd, cd, dot, dot dot and tilde. And in grey, interview questions, what they really ask.](../images/linux-absolute-vs-relative-paths/1796020678946-877133071.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Two Ways to Name a File

> 💡 **In one line**
> 
> An absolute path starts with / and names a file from the root of the file system, so it means the same thing everywhere, while a relative path does not start with / and is read from the current working directory of whichever process uses it.

Every file on a Linux system sits somewhere in one big tree that starts at `/`. There are two ways to tell a program where a file is.

- **Absolute path:** the full address from the root, like `/opt/shipfast/data/orders` or `/etc/nginx/nginx.conf`. It always starts with a slash.
- **Relative path:** directions from where you are standing right now, like `data/orders`, `./backup.sh` or `../logs/app.log`. It never starts with a slash.

Think of an absolute path as a full postal address with PIN code, and a relative path as "second lane on the left, third house". The second one is shorter and perfectly fine, as long as everyone agrees on where they are starting from. Kiara's script assumed a starting point that cron never used.

---

## 2. How Linux Resolves a Path

Every process on Linux has a **current working directory**, usually shortened to cwd. When a program passes a path to the kernel, the kernel looks only at the first character.

![How the kernel resolves a path, from top to bottom. A black node: a program gets a path, through open, cd, ls or tar. A yellow question: is the first character a slash. If yes, it is absolute and the walk starts at the root. If no, it is relative and the walk starts at the process current working directory. Both lead to: walk each part, where dot stays in place and dot dot goes up one level. The result, in black, is one real location such as /opt/shipfast/data/orders.](../images/linux-absolute-vs-relative-paths/1796020679561-822186766.png)

*The only thing that decides the starting point is the first character of the path.*

After picking a starting point, the kernel walks the path one part at a time, separated by slashes. Three special names help with that walk.

| Name | Meaning | Example from /opt/shipfast/scripts |
|---|---|---|
| . | This directory | ./backup.sh is /opt/shipfast/scripts/backup.sh |
| .. | The parent directory | ../data is /opt/shipfast/data |
| ~ | Home directory, expanded by the shell, not the kernel | ~/notes.txt is /home/kiara/notes.txt |
| / | The root, only when it is the first character | /var/log is the same from anywhere |

The parent of `/` is `/` itself, so `cd /../../..` just leaves you at the root. Also note that `~` is a shell feature. The kernel has never heard of it, which matters later.

---

## 3. Moving Around: pwd, cd and Friends

These are the commands you will type hundreds of times a week. The output below is from an Ubuntu 24.04 lab server where the user is `kiara`; your names will differ.

```bash
pwd
cd /var/log
pwd
cd ..
pwd
cd -
cd ~
pwd
```

*`pwd` prints the working directory. `cd -` jumps back to the previous directory and prints it.*

```plaintext
/home/kiara
/var/log
/var
/var/log
/home/kiara
```

- **cd with no argument:** takes you home, the same as `cd ~`.
- **cd ~deploy:** goes to the home directory of the user `deploy`.
- **cd -:** toggles between the last two directories, handy when you jump between `/etc/nginx` and `/var/log/nginx`.

#### Why ./ is needed to run a script

If you type `backup.sh`, bash does not look in the current directory. It searches the folders listed in `$PATH`, and the current directory is not in that list on purpose, so nobody can drop a fake `ls` into `/tmp` and trick you. Typing `./backup.sh` gives a relative path, so bash runs exactly that file.

#### Turning a relative path into an absolute one

```bash
cd /opt/shipfast/scripts
realpath ../data/orders
readlink -f ./backup.sh
```

*`realpath` and `readlink -f` print the full absolute path, resolving dot, dot dot and symbolic links.*

```plaintext
/opt/shipfast/data/orders
/opt/shipfast/scripts/backup.sh
```

---

## 4. Absolute vs Relative at a Glance

|  | Absolute path | Relative path |
|---|---|---|
| Starts with | / | Anything else: a name, . or .. |
| Depends on the working directory | No | Yes, completely |
| Example | /var/log/nginx/access.log | nginx/access.log (from /var/log) |
| Good for | cron, systemd units, config files, docs | Files inside a project, repo or archive |
| Breaks when | The folder moves to a new location | The program starts from a different directory |
| Typical length | Longer | Shorter |

Neither one is "better". Relative paths are the right choice inside a Git repository, where the whole tree moves together, or inside a Dockerfile after `WORKDIR`. Absolute paths are the right choice whenever something else decides where your program starts.

---

## 5. Where Relative Paths Break

A relative path is only as reliable as the working directory. In an interactive shell you control that. In automation, something else does.

| Who starts your program | Working directory it gets |
|---|---|
| You, in a terminal | Wherever you were when you typed the command |
| cron | The home directory of the user that owns the crontab |
| A systemd system service | / unless the unit sets WorkingDirectory= |
| A CI job in GitHub Actions | The checked out repository, usually |
| A Docker container | The image WORKDIR, or / if none is set |
| Another script | Whatever directory that script was in at the time |

Here is exactly what happened to Kiara. The crontab belonged to the `deploy` user, whose home is `/home/deploy`. The script contained `tar -czf ../backups/orders-$(date +%F).tar.gz ../data/orders`.

![How Kiara's cron job failed, in two rows. First row: cron at 1:00 AM runs backup.sh. The working directory is /home/deploy, highlighted in yellow. The script uses the relative path ../data/orders. Second row: the kernel resolves it to /home/data/orders, highlighted in yellow. The final black node: the path does not exist, tar fails and no backup is written.](../images/linux-absolute-vs-relative-paths/1796020680203-543895211.png)

*Same script, different starting directory, completely different file.*

From `/opt/shipfast/scripts`, `../data/orders` means `/opt/shipfast/data/orders`. From `/home/deploy`, the same text means `/home/data/orders`, which does not exist. Running the old script from the home directory shows the error cron had been hiding. The output below is from GNU tar on Ubuntu 24.04.

```plaintext
tar (child): ../backups/orders-2026-11-27.tar.gz: Cannot open: No such file or directory
tar (child): Error is not recoverable: exiting now
tar: ../data/orders: Cannot stat: No such file or directory
tar: Child returned status 2
tar: Error is not recoverable: exiting now
```

cron tried to mail this output to the local mailbox of `deploy`, which nobody read. To see where a running process really is, look at its cwd link in `/proc`.

```bash
pgrep -f backup.sh
pwdx 2381
ls -l /proc/2381/cwd
```

```plaintext
2381
2381: /home/deploy
lrwxrwxrwx 1 deploy deploy 0 Nov 27 01:00 /proc/2381/cwd -> /home/deploy
```

---

## 6. Writing Scripts That Never Depend on Where They Start

There are two clean fixes, and good scripts use both: call the script by its absolute path, and make the script work out its own location instead of trusting the working directory.

```bash
#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$(dirname "$SCRIPT_DIR")"
BACKUP_DIR="$APP_DIR/backups"

mkdir -p "$BACKUP_DIR"
tar -czf "$BACKUP_DIR/orders-$(date +%F).tar.gz" -C "$APP_DIR/data" orders
echo "backup written to $BACKUP_DIR"
```

*/opt/shipfast/scripts/backup.sh, checked with shellcheck.*

- **BASH_SOURCE[0]:** the path used to run this script, which may itself be relative.
- **cd "$(dirname ...)" && pwd:** moves into the script folder inside a subshell and prints its absolute path, so `SCRIPT_DIR` becomes `/opt/shipfast/scripts` no matter where the caller was.
- **set -euo pipefail:** stops the script on the first error instead of carrying on with a broken path.
- **tar -C:** changes into the data folder before archiving, so names inside the archive stay relative, like `orders/1001.json`. That is a good use of relative paths, because the archive can be restored anywhere.

Then the crontab entry uses absolute paths for both the script and its log:

```plaintext
0 1 * * * /opt/shipfast/scripts/backup.sh >> /var/log/shipfast/backup.log 2>&1
```

*Added with crontab -e as the deploy user. cron also has a tiny PATH, usually /usr/bin:/bin, so absolute paths avoid that surprise too.*

For a systemd service, set the directory explicitly in the unit with `WorkingDirectory=/opt/shipfast` rather than relying on the default of `/`.

> **Note**
> 
> Tar removes a leading slash from member names and prints `Removing leading `/' from member names`. It does that on purpose, so extracting an archive never overwrites system files by absolute path. Using `-C` avoids the warning and keeps archives portable.

---

## 7. Kiara's Backup, Fixed Properly

Kiara spent one afternoon making sure this could never happen again. The whole change took under an hour.

1. **Reproduce the failure:** `cd ~ && /opt/shipfast/scripts/backup.sh` showed the same tar errors cron had been hiding.
2. **Fix the script:** replace every relative path with paths built from `SCRIPT_DIR`, and add `set -euo pipefail`.
3. **Test from a strange place:** `(cd / && /opt/shipfast/scripts/backup.sh)` wrote the archive to the right folder.
4. **Fix the crontab:** absolute path to the script, output appended to `/var/log/shipfast/backup.log`.
5. **Check the next morning:** `ls -lh /opt/shipfast/backups` showed a fresh 3.1 GB archive dated that night.
6. **Add an alert:** a monitoring check fails if the newest archive is older than 26 hours.

```plaintext
total 6.2G
-rw-r--r-- 1 deploy deploy 3.0G Nov 16 15:42 orders-2026-11-16.tar.gz
-rw-r--r-- 1 deploy deploy 3.1G Nov 28 01:04 orders-2026-11-28.tar.gz
```

> 💡 **What changed**
> 
> The tar command was always correct. What changed was where it started. Kiara now asks one question about every path in automation: who decides the working directory when this runs? If the answer is not "me, right now", the path becomes absolute or is built from the script's own location.

---

## 8. Common Myths

**✅ Pros**

- Reality: relative paths are right inside repos, archives and Dockerfiles, where the tree moves together.
- Reality: a relative path is read from the working directory of the process, not from where the script file lives.
- Reality: the shell expands ~, so inside quotes, config files and many programs it is just a character.
- Reality: absolute paths can still break if they hardcode one person's home, like /home/kiara.

**❌ Cons**

- Myth: absolute paths are always better, so never use relative ones.
- Myth: a script's relative paths start from the folder the script is in.
- Myth: ~ works everywhere a path is accepted.
- Myth: any path that starts with / is safe to share with the team.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Relative paths in cron jobs | cron starts in the user's home, so files are not found | Use absolute paths or build them from SCRIPT_DIR |
| cd /some/dir; rm -rf * | If cd fails, rm runs in the current directory | Use cd /some/dir \|\| exit, or set -e |
| Writing "~/backups" in quotes | The tilde is not expanded, a folder named ~ appears | Use "$HOME/backups" |
| Hardcoding /home/yourname | The script fails for every other user and server | Use $HOME or a path under /opt or /srv |
| Typing script.sh instead of ./script.sh | command not found, the cwd is not in PATH | Use ./script.sh or the absolute path |

---

## 10. Interview Questions on This Topic

Path questions look simple, which is why interviewers use them to see whether you have run real automation.

| Question | What a strong answer includes |
|---|---|
| Absolute vs relative path? | Starts with / or not, relative is read from the process cwd |
| Why did my script work by hand but fail in cron? | cron starts in the home directory with a small PATH, use absolute paths |
| How does a script find its own folder? | dirname of BASH_SOURCE[0], then cd and pwd, or realpath |
| What do . and .. and ~ mean? | Current dir, parent dir, home dir expanded by the shell |
| How do you see a running process's working directory? | pwdx PID or ls -l /proc/PID/cwd |

#### A weak answer and a strong one

> An absolute path is the full path and a relative path is a short path.

> An absolute path starts with a slash and is resolved from the root, so it means the same thing from anywhere. A relative path is resolved from the current working directory of the process using it. That is why scripts that work by hand fail in cron, which starts in the user's home. I fixed exactly that on a backup job by building paths from the script's own location with BASH_SOURCE and calling it from cron by absolute path.

The strong answer names the rule the kernel follows, gives the classic failure and ends with a real fix the candidate made.

---

## 11. Try This Today

This takes about 15 minutes on WSL, a Multipass VM or a free tier Ubuntu instance.

- **Build a tiny tree:** `mkdir -p /tmp/lab/app/scripts /tmp/lab/app/data/orders` and `echo 1001 > /tmp/lab/app/data/orders/1001.txt`.
- **Resolve paths:** `cd /tmp/lab/app/scripts`, then run `realpath ../data/orders`. Now run `cd /` and `realpath -m ../data/orders` and compare.
- **Break a script:** write a script in `scripts` that runs `ls ../data/orders`. Run it from its folder, then with `(cd / && /tmp/lab/app/scripts/yourscript.sh)`.
- **Fix it:** add the `SCRIPT_DIR` line from section 6 and run it from `/` again until it works from anywhere.

---

## 12. Key Takeaways

- An absolute path starts with / and means the same thing from every directory.
- A relative path is resolved from the working directory of the process using it, not from where the script lives.
- cron, systemd and containers decide the working directory for you, so automation needs absolute or self located paths.
- Build paths from `dirname "${BASH_SOURCE[0]}"` and call scripts from cron by their full path.
- realpath, readlink -f, pwdx and /proc/PID/cwd tell you exactly where a path or process points.
- Next up is **File Types**, which shows that Linux has seven kinds of files, from regular files and directories to devices, pipes and sockets.
