# File Permissions

*Scripting › Files & Text Processing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-file-permissions

Samar was the only DevOps engineer at an edtech company in Jaipur whose learning platform served about 2.1 lakh students. The main PostgreSQL database, around 38 GB, lived on an EC2 instance, and a bash script dumped it every night at 1:30 AM from cron. In October the team moved all server scripts into a Git repository so changes would be reviewed. A teammate added the backup script from a Windows laptop, Git recorded it as a normal file without the execute bit, and the deploy job checked it out on the server that way.

Cron tried to run the script every night and got `Permission denied`. The server had no mail setup, so cron quietly discarded the error. Six nights later a developer dropped the `quiz_attempts` table by mistake, and the newest backup was six days old. Teachers spent two days re-entering exam scores for about 14,000 students. Someone then ran `chmod -R 777 /opt/backup` to "fix permissions", and the next night's backup still failed, this time for the opposite reason. Samar sat down to learn what the nine letters in `ls -l` really meant.

![Map of this topic. A black header node named File Permissions points to a dashed box with six parts. Reading ls dash l, owner, group and other. chmod and chown, symbolic and octal. r, w and x meanings, files versus directories. Samar's backup fix, no more 777. umask and special bits, defaults, setuid and sticky. Interview questions, what they really ask.](../images/scripting-file-permissions/1796034518283-88843830.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What File Permissions Are

> 💡 **In one line**
> 
> Linux file permissions are three sets of read, write and execute bits, one for the file's owner, one for its group and one for everyone else, which the kernel checks every time a process tries to open, change or run a file.

Every file and directory on a Linux system has an **owner** (a user), a **group**, and a **mode**. The mode holds nine permission bits plus three special bits. When a process touches the file, the kernel looks at which user the process runs as, decides which of the three sets applies, and allows or refuses the action.

For a DevOps engineer this is daily work. Scripts must be executable, secrets must be readable by exactly one service account, shared deploy folders must let a team write without letting the world in, and tools like SSH and PostgreSQL refuse to use credential files that are too open.

> Permissions decide who can do what. Getting them wrong in either direction breaks something.

---

## 2. Reading ls -l

`ls -l` shows the mode, owner and group of each entry. On an Ubuntu 24.04 server the output looks like this; your sizes and dates will differ.

```bash
ls -l /opt/backup
ls -ld /opt/backup
```

```plaintext
total 4
-rw-r--r-- 1 root root 412 Nov  3 18:20 pg-backup.sh
drwxr-xr-x 2 root root 4096 Nov  3 18:20 /opt/backup
```

The first column has ten characters. The first is the type: `-` for a regular file, `d` for a directory, `l` for a symlink. The next nine are three groups of three.

| Characters | Applies to | In -rw-r--r-- | Meaning here |
|---|---|---|---|
| 2 to 4 | The owner (user) | rw- | root can read and write, not execute |
| 5 to 7 | The file's group | r-- | members of group root can only read |
| 8 to 10 | Everyone else (other) | r-- | any other user can only read |

That first line is exactly what Samar's server showed. No `x` anywhere, so nobody, not even cron, could execute the script directly. `stat` gives the same facts in octal, which is handy in scripts.

```bash
stat -c '%a %A %U:%G %n' /opt/backup/pg-backup.sh
```

```plaintext
644 -rw-r--r-- root:root /opt/backup/pg-backup.sh
```

---

## 3. What r, w and x Mean on Files and Directories

The same three letters mean different things on a file and on a directory. Most permission confusion comes from forgetting the directory column.

| Bit | On a file | On a directory |
|---|---|---|
| r (read) | Read the contents: cat, cp, source | List the names inside: ls |
| w (write) | Change the contents | Create, rename or delete entries inside it |
| x (execute) | Run it as a program or script | Enter it and reach files inside: cd, open by path |

Two results surprise people. Deleting a file needs `w` on the *directory*, not on the file. And to open `/opt/backup/.pgpass`, a user needs `x` on `/opt` and `/opt/backup` as well as `r` on the file.

The kernel picks exactly one of the three sets, in a fixed order. If you are the owner, only the owner bits count, even when the group or other bits would allow more.

![How the kernel picks which permission bits apply, from top to bottom. A process opens a file and its user and groups are known. First decision: is it running as root? If yes, the grey node says most checks are skipped, though executing still needs at least one x bit. If no, the next decision asks: is the process the owner of the file? If yes, the owner bits alone decide the answer. If no, the next decision asks: is the process in the file's group? If yes, the group bits alone decide. If no, the other bits decide.](../images/scripting-file-permissions/1796034519006-623552562.png)

*Only one set of bits is ever used. Owner first, then group, then other.*

> **Note**
> 
> This order explains an odd case: a file with mode 0077 can be read by everyone except its owner. Real systems may also use ACLs, which you can see with `getfacl`; a `+` at the end of the mode in `ls -l` means an ACL is present.

---

## 4. Changing Permissions with chmod

`chmod` accepts two styles. The **symbolic** style changes specific bits, and the **octal** style sets all of them at once. In octal, read is 4, write is 2 and execute is 1, added up per set.

```bash
chmod u+x deploy.sh
chmod g-w,o-rwx config.yaml
chmod 640 app.env
chmod -R u=rwX,g=rX,o= /srv/app
find /srv/app -type f -perm -0002
```

*`u`, `g`, `o` and `a` pick the sets. Capital `X` adds execute only to directories and to files that already have it. The `find` line lists world writable files.*

| Octal | Symbolic | Typical use |
|---|---|---|
| 755 | rwxr-xr-x | Public scripts and binaries, normal directories |
| 750 | rwxr-x--- | Scripts and directories for one service group |
| 700 | rwx------ | Private directories such as ~/.ssh |
| 644 | rw-r--r-- | Ordinary config and web files |
| 640 | rw-r----- | Config with secrets read by a service group |
| 600 | rw------- | Private keys, .pgpass, .env files |
| 777 | rwxrwxrwx | Almost never correct on a server |

---

## 5. Owners, Groups and umask

Permissions only make sense together with ownership. `chown` changes the owner and group, `chgrp` changes only the group, and both usually need `sudo`.

```bash
sudo chown root:pgbackup /opt/backup/pg-backup.sh
sudo chgrp deploy /srv/releases
id pgbackup
```

*The last line shows which groups an account belongs to.*

```plaintext
uid=998(pgbackup) gid=998(pgbackup) groups=998(pgbackup)
```

New files do not start with random modes. A program asks for 666 for files or 777 for directories, and the process's **umask** removes bits from that. A common default umask of 022 gives 644 files and 755 directories. A script that handles secrets can set its own umask at the top.

```bash
umask
umask 077
touch secret.txt
mkdir private
ls -ld secret.txt private
```

```plaintext
0022
drwx------ 2 samar samar 4096 Nov 30 10:12 private
-rw------- 1 samar samar    0 Nov 30 10:12 secret.txt
```

---

## 6. Special Bits: setuid, setgid and sticky

Three extra bits sit in front of the normal nine. You will mostly read them, rarely set them.

- **setuid (4000):** a program runs as its file owner. `/usr/bin/passwd` is setuid root so users can update their own password entry. Shows as `s` in the owner execute place: `-rwsr-xr-x`.
- **setgid (2000):** on a directory, new files inherit the directory's group. Perfect for a shared `/srv/releases` where a whole team deploys.
- **sticky (1000):** on a directory, only a file's owner can delete it, even if others can write there. `/tmp` shows it as `t`: `drwxrwxrwt`.

```bash
sudo chmod 2775 /srv/releases
ls -ld /tmp /srv/releases
sudo find / -xdev -perm -4000 -type f
```

*The last command lists setuid files, a standard step in a server security review.*

```plaintext
drwxrwsr-x  4 root deploy 4096 Nov 30 10:20 /srv/releases
drwxrwxrwt 14 root root   4096 Nov 30 10:18 /tmp
```

---

## 7. Samar's Backup, Fixed Properly

The `chmod -R 777` "fix" made the script executable, but it also made the PostgreSQL password file world readable. libpq, the client library `pg_dump` uses, refuses such a file. The next night's cron output, captured once Samar redirected it to a log, said:

```plaintext
WARNING: password file "/opt/backup/.pgpass" has group or world access; permissions should be u=rw (0600) or less
pg_dump: error: connection to server at "10.0.2.15", port 5432 failed: fe_sendauth: no password supplied
```

OpenSSH behaves the same way: a private key with mode 0644 triggers `WARNING: UNPROTECTED PRIVATE KEY FILE!` and the key is ignored. Tools that hold secrets punish loose permissions on purpose. Samar replaced 777 with least privilege in six steps.

1. Create a dedicated system account, `pgbackup`, with no login shell.
2. Make the directory and script owned by root, group `pgbackup`, mode 750, so the account can run but not edit them.
3. Give `.pgpass` to `pgbackup` with mode 600.
4. Create the dump directory with `install -d` so owner, group and mode are set in one step.
5. Set `umask 077` inside the script so every dump is private.
6. Store the execute bit in Git with `git update-index --chmod=+x` so the next checkout keeps it.

```bash
sudo useradd --system --user-group --shell /usr/sbin/nologin pgbackup
sudo chown -R root:pgbackup /opt/backup
sudo chmod 750 /opt/backup /opt/backup/pg-backup.sh
sudo chown pgbackup:pgbackup /opt/backup/.pgpass
sudo chmod 600 /opt/backup/.pgpass
sudo install -d -o pgbackup -g pgbackup -m 750 /var/backups/pg
stat -c '%a %U:%G %n' /opt/backup /opt/backup/pg-backup.sh /opt/backup/.pgpass /var/backups/pg
```

*Run once on the server. `stat` confirms the result.*

```plaintext
750 root:pgbackup /opt/backup
750 root:pgbackup /opt/backup/pg-backup.sh
600 pgbackup:pgbackup /opt/backup/.pgpass
750 pgbackup:pgbackup /var/backups/pg
```

```bash
#!/usr/bin/env bash
set -euo pipefail
umask 077

export PGPASSFILE=/opt/backup/.pgpass
out="/var/backups/pg/lms-$(date +%F).dump"

pg_dump -h 10.0.2.15 -U pgbackup -d lms -Fc -f "$out"
echo "wrote $out ($(du -h "$out" | cut -f1))"
```

*pg-backup.sh, run from `/etc/cron.d/pg-backup` as `30 1 * * * pgbackup /opt/backup/pg-backup.sh >> /var/log/pg-backup.log 2>&1`. On Ubuntu, cron ignores files in /etc/cron.d that are group or world writable, so keep that file at 644 and owned by root.*

![The nightly backup path with correct permissions, in two rows. First row: cron at 1:30 AM runs the job as the pgbackup user. The kernel lets it execute the script because the script is mode 750 with group pgbackup, highlighted in yellow. The script reads .pgpass, mode 600 and owned by pgbackup, also yellow. Second row: pg_dump writes the dump into a directory with mode 750, which needs write and execute for the owner. The black outcome: the dump is saved with mode 600 because the script sets umask 077.](../images/scripting-file-permissions/1796034519795-658028737.png)

*Each step needs one specific permission, and nothing more is granted.*

> 💡 **What changed**
> 
> 777 answered the question "how do I make the error go away?". Least privilege answered a better one: "which account needs which access to which file?". Once Samar wrote that down, the right modes followed, and the secrets became safer than before the incident.

The next morning `/var/log/pg-backup.log` showed `wrote /var/backups/pg/lms-2026-11-08.dump (6.4G)`, and a small alert now fires if no new dump appears by 3 AM.

---

## 8. Common Myths

**✅ Pros**

- Reality: 777 hides the real problem and often creates a new one.
- Reality: deleting a file depends on write permission on its directory.
- Reality: bash script.sh needs only read permission; ./script.sh needs execute.
- Reality: as the owner, only the owner bits count, even if other bits allow more.

**❌ Cons**

- Myth: when in doubt, chmod 777 fixes permission problems.
- Myth: a read only file cannot be deleted by anyone but root.
- Myth: a script without the x bit can never be run at all.
- Myth: a user gets whichever permission set is the most generous.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| chmod -R 777 to fix an error | Secrets become world readable and tools reject them | Find which user needs which bit and grant only that |
| Forgetting x on parent directories | Permission denied even though the file is readable | Check every directory on the path with namei -l |
| Committing scripts without the execute bit | Fresh checkouts cannot run them | git update-index --chmod=+x script.sh |
| Private keys with mode 644 | SSH ignores the key and login fails | chmod 600 the key and 700 the .ssh directory |
| Cron output sent nowhere | Failures stay silent for days | Redirect output to a log and alert on missing results |

---

## 10. Interview Questions on This Topic

Permissions show up in almost every Linux round, often as a "this script says Permission denied, what do you check?" scenario.

| Question | What a strong answer includes |
|---|---|
| What does chmod 750 mean? | Owner rwx, group r-x, other nothing; read 4, write 2, execute 1 |
| What does x mean on a directory? | Permission to enter it and reach files inside by path |
| Why might root fail to run a script? | Executing needs at least one x bit set, even for root, or a noexec mount |
| What is umask? | Bits removed from default modes; 022 gives 644 files and 755 directories |
| What are setuid, setgid and sticky? | Run as file owner, inherit group on directories, owner only deletes in shared dirs |

#### A weak answer and a strong one

> If a script gives Permission denied I would run chmod 777 on it so everyone can use it.

> I would check which user runs it, then look at the mode with stat and at every parent directory with namei -l. A script needs x to run directly, and the directories need x to be reached. I would grant only what that user needs, for example 750 with the service group, and keep secrets at 600. I once fixed a cron backup that failed because a Git checkout dropped the execute bit, and the first 777 attempt broke the .pgpass file.

The strong answer starts by finding out who is running the script, checks the whole path, and grants only what that user needs. It also shows the candidate has seen how 777 goes wrong in real life.

---

## 11. Try This Today

Use any Linux shell where you have sudo: WSL, a Multipass VM or a free tier cloud instance. It takes about 20 minutes.

1. Create `hello.sh` containing `echo hi`, run `./hello.sh` and read the error. Then run `bash hello.sh` and see it work.
2. Run `chmod u+x hello.sh` and try again. Check the mode with `stat -c '%a %A' hello.sh`.
3. Make a directory, put a file in it, run `chmod 600` on the directory and try `cat` on the file. Then try 700.
4. Run `umask 077`, create a file and confirm it gets mode 600.
5. Create a test user with `sudo useradd -m tester` and see which of your files `sudo -u tester cat` can read.
6. Run `sudo find / -xdev -perm -4000 -type f` and look up what two of the setuid programs do.

---

## 12. Key Takeaways

- Every file has an owner, a group and nine permission bits for owner, group and other.
- On directories, r lists names, w creates and deletes entries, and x lets you enter.
- The kernel uses exactly one set: owner first, then group, then other.
- Prefer least privilege modes like 750, 640 and 600; 777 is almost never right.
- umask sets defaults, and tools like SSH and libpq reject secrets that are too open.
- Next up is **grep**, which shows how to search inside files and logs quickly, the tool you reach for first when a script or service misbehaves.
