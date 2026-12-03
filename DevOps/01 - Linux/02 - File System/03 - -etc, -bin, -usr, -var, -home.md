# /etc, /bin, /usr, /var, /home

*Linux › File System*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-etc-bin-usr-var-home

Atharv was the only infrastructure engineer at an insurance tech company in Noida. One Ubuntu server ran the internal claims portal: nginx in front, a Node.js app behind it, and PostgreSQL on the same machine. About 300 claims agents used it all day. There was a nightly backup job, and everyone felt safe.

On a Tuesday morning a kernel update went wrong and the root volume came back corrupted. Atharv restored the backup onto a fresh server and found that it contained only `/home`. The person who wrote the job years earlier had assumed "all our files are in home". The nginx site config and TLS certificate were in `/etc`. Fourteen cron jobs were in `/var/spool/cron`. The database was in `/var/lib/postgresql`. Rebuilding took six hours, the agents sat idle, and three days of claim notes were lost because the only database dump anyone could find was five days old.

The disk failure was bad luck. Not knowing what lives in which directory was not. This lesson walks through the five directories you will use most, so you always know where things are and which ones matter.

![Map of this topic. A black header node, /etc, /bin, /usr, /var, /home, points to a dashed box with six parts. Top row: /etc, config for everything, in yellow. /bin and /usr, programs and libraries, in white. /var, logs, data and caches, in white. Bottom row: /home, people and their keys, in white. What to back up, Atharv's lost server, in yellow. Interview questions, what they really ask, in grey.](../images/linux-etc-bin-usr-var-home/1796021033934-260518100.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. The Five Directories You Will Use Every Day

> 💡 **In one line**
> 
> `/etc` holds configuration, `/bin` and `/usr` hold the programs and libraries, `/var` holds everything that changes while the system runs, and `/home` holds the personal files of human users.

| Directory | Holds | Changes when | Rebuild from packages? |
|---|---|---|---|
| /etc | System and app configuration | You or a package edits config | No, it is your setup |
| /bin | User commands, now a link to /usr/bin | Packages install or upgrade | Yes |
| /usr | Programs, libraries, docs, shared data | Packages install or upgrade | Yes, except /usr/local |
| /var | Logs, databases, caches, queues, web files | Constantly, while services run | No for /var/lib and /var/www |
| /home | Users' files, shell settings, SSH keys | When people work | No |

The last column is the one Atharv wished someone had written down. Anything you can get back with `apt install` does not need a backup. Everything else does.

---

## 2. /etc: Where Configuration Lives

`/etc` is almost entirely small text files. Packages put their default config here, and you edit it to make the system yours. Some files you will open again and again:

| File or folder | What it controls |
|---|---|
| /etc/passwd and /etc/group | User and group accounts (passwords are hashed in /etc/shadow) |
| /etc/hosts and /etc/hostname | Local name lookups and the machine's name |
| /etc/fstab | Which disks mount where at boot |
| /etc/ssh/sshd_config | SSH server settings such as port and password login |
| /etc/systemd/system | Your own service units and overrides |
| /etc/nginx, /etc/postgresql | Per application config folders |
| /etc/cron.d, /etc/logrotate.d | Drop in folders for scheduled jobs and log rotation |

Folders ending in `.d` are **drop in** directories. Instead of editing one giant file, each package or each team adds its own small file there. That keeps your changes separate from the package defaults.

#### Who are the accounts on this server?

```bash
getent passwd atharv postgres www-data
```

*`getent` reads account entries, including from /etc/passwd. The fields are name, password placeholder, UID, GID, comment, home directory and shell.*

```plaintext
atharv:x:1001:1001:Atharv,,,:/home/atharv:/bin/bash
postgres:x:111:113:PostgreSQL administrator,,,:/var/lib/postgresql:/bin/bash
www-data:x:33:33:www-data:/var/www:/usr/sbin/nologin
```

Notice the home directories. Humans live in `/home`. Service accounts like `postgres` and `www-data` have homes under `/var`, right next to their data.

#### Which disks mount at boot?

```bash
grep -v '^#' /etc/fstab
```

*This output is from an Ubuntu 24.04 instance on AWS.*

```plaintext
LABEL=cloudimg-rootfs	/	 ext4	discard,commit=30,errors=remount-ro	0 1
LABEL=BOOT	/boot	ext4	defaults	0 2
LABEL=UEFI	/boot/efi	vfat	umask=0077	0 1
```

---

## 3. /bin and /usr: Where Programs Live

Historically `/bin` held the basic commands needed to boot and repair a system, and `/usr/bin` held everything else. On modern distributions `/bin` is just a symbolic link to `/usr/bin`, so in practice all programs live under `/usr`.

```bash
ls -l /bin
ls /usr
```

```plaintext
lrwxrwxrwx 1 root root 7 Apr 22  2024 /bin -> usr/bin
bin  games  include  lib  lib64  libexec  local  sbin  share  src
```

- **/usr/bin:** commands every user runs: `ls`, `grep`, `python3`, `psql`.
- **/usr/sbin:** administration commands, mostly for root: `nginx`, `useradd`, `sshd`.
- **/usr/lib:** shared libraries and internal files programs need, including systemd's packaged unit files.
- **/usr/share:** architecture independent data: man pages, docs, time zone data.
- **/usr/local:** software you install by hand, outside the package manager, such as `/usr/local/bin/terraform`. Package upgrades never touch it.

#### Where is a command, and which package owns it?

```bash
command -v nginx psql node
echo "$PATH"
dpkg -S /usr/bin/curl
```

*`command -v` shows the path the shell will run. `PATH` is the list of folders searched, in order. `dpkg -S` names the Debian or Ubuntu package that installed a file; on RHEL family systems use `rpm -qf`.*

```plaintext
/usr/sbin/nginx
/usr/bin/psql
/usr/bin/node
/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games:/usr/local/games:/snap/bin
curl: /usr/bin/curl
```

> **Note**
> 
> Because /usr/local comes before /usr in PATH, a hand installed tool in /usr/local/bin wins over the packaged one with the same name. That is useful on purpose and confusing by accident.

---

## 4. /var: Data That Changes

If something grows, shrinks or gets rewritten while services run, it belongs in `/var`. This is the directory that fills disks and the one you must back up carefully.

| Path | What lives there | Example |
|---|---|---|
| /var/log | Log files | /var/log/nginx/access.log, /var/log/syslog |
| /var/lib | Application state and databases | /var/lib/postgresql, /var/lib/docker |
| /var/cache | Data that can be downloaded or rebuilt again | /var/cache/apt/archives |
| /var/spool | Queued work waiting to be processed | /var/spool/cron/crontabs, mail queues |
| /var/www | Web content on Debian and Ubuntu | /var/www/claims |
| /var/tmp | Temporary files that should survive a reboot | Large build or editor recovery files |

```bash
sudo du -sh /var/* 2>/dev/null | sort -h | tail -5
journalctl --disk-usage
```

*The outputs are from Atharv's rebuilt server a month later; your sizes will differ.*

```plaintext
12M	/var/backups
96M	/var/cache
1.3G	/var/log
2.1G	/var/www
9.8G	/var/lib
Archived and active journals take up 1.1G in the file system.
```

Logs need rotation or they grow forever. Atharv's Node app writes to its own log folder, so it gets its own logrotate file:

```plaintext
/var/log/claims-app/*.log {
    daily
    rotate 14
    compress
    delaycompress
    missingok
    notifempty
    copytruncate
}
```

*Saved as `/etc/logrotate.d/claims-app`. Logs rotate daily, 14 old copies are kept and compressed, and `copytruncate` works for apps that keep the file open.*

---

## 5. /home: Where People Live

Every human account gets a folder under `/home`. It holds shell settings, history, personal scripts and, most importantly for DevOps, `~/.ssh/authorized_keys`, which decides who can log in as that user. New home directories are created from a template in `/etc/skel`.

```bash
ls -la /home/atharv
```

```plaintext
total 36
drwxr-x--- 5 atharv atharv 4096 Nov 27 18:02 .
drwxr-xr-x 4 root   root   4096 Nov 12 11:20 ..
-rw------- 1 atharv atharv 2214 Nov 27 18:05 .bash_history
-rw-r--r-- 1 atharv atharv  220 Mar 31  2024 .bash_logout
-rw-r--r-- 1 atharv atharv 3771 Mar 31  2024 .bashrc
drwx------ 2 atharv atharv 4096 Nov 12 11:20 .cache
-rw-r--r-- 1 atharv atharv  807 Mar 31  2024 .profile
drwx------ 2 atharv atharv 4096 Nov 12 11:21 .ssh
drwxrwxr-x 3 atharv atharv 4096 Nov 20 15:40 scripts
```

On Ubuntu 24.04 home directories are `drwxr-x---`, so other normal users cannot read them. The `.ssh` folder must stay private, or SSH will refuse to use the keys inside it.

> Home directories are for people. Services, deploys and data belong in /opt, /etc and /var.

---

## 6. How They Work Together: One Service, Many Folders

Take nginx on the claims server. One service touches three of these directories, and each part has a different backup answer.

![How nginx on the claims server spreads across directories. A black node, nginx on the claims server, one service in three places, has three children. /usr/sbin/nginx, the program, leads to a grey node: reinstall with apt, skip in the backup. /etc/nginx, config and site files, in yellow, leads to a yellow node: back up always, it cannot be rebuilt. /var, web files and logs, leads to a node: back up /var/www, logs are optional.](../images/linux-etc-bin-usr-var-home/1796021034593-784830132.png)

*The program can be reinstalled. The config and data cannot.*

| Part of nginx | Path | Back it up? |
|---|---|---|
| Program | /usr/sbin/nginx | No, apt reinstalls it |
| Main config and sites | /etc/nginx/nginx.conf, /etc/nginx/sites-available | Yes |
| TLS certificate and key | /etc/ssl or /etc/letsencrypt | Yes, and keep the key secret |
| Static web files | /var/www/claims | Yes |
| Access and error logs | /var/log/nginx | Optional, usually shipped to a log system instead |

---

## 7. What to Back Up, and the Script That Does It

Atharv rewrote the backup around the directory roles. It runs as root from cron every night and copies the result off the server.

![Nightly backup and restore flow in two rows. Top row from left to right: 1, cron at 1:30 AM from /etc/cron.d/backup. 2, tar the folders /etc, /home and /var/www, in yellow. 3, pg_dumpall writes the database to SQL, in yellow. Bottom row: 4, upload to S3, a copy off the server. 5, restore drill, a new server in 40 minutes, in black.](../images/linux-etc-bin-usr-var-home/1796021035193-512266997.png)

*Back up what cannot be rebuilt, then prove it by restoring.*

```bash
#!/usr/bin/env bash
set -euo pipefail

STAMP=$(date +%F)
DEST=/var/backups/nightly/$STAMP
mkdir -p "$DEST"

tar -czf "$DEST/etc.tar.gz" -C / etc
tar -czf "$DEST/home.tar.gz" -C / home
tar -czf "$DEST/var.tar.gz" -C / var/www var/spool/cron
sudo -u postgres pg_dumpall | gzip > "$DEST/postgres.sql.gz"
apt-mark showmanual > "$DEST/packages.txt"

aws s3 cp --recursive "$DEST" "s3://claims-backups/$(hostname)/$STAMP/"
find /var/backups/nightly -mindepth 1 -maxdepth 1 -type d -mtime +7 -exec rm -rf {} +
```

*Saved as `/usr/local/sbin/backup.sh`. The database is dumped with `pg_dumpall` instead of copying /var/lib/postgresql, because copying live database files gives an inconsistent backup. Local copies older than 7 days are removed.*

```plaintext
30 1 * * * root /usr/local/sbin/backup.sh
```

*Saved as `/etc/cron.d/backup`. Files in /etc/cron.d need the user field, here root.*

`packages.txt` lists every package installed on purpose, so a restore starts with `xargs -a packages.txt sudo apt-get install -y` and then puts `/etc`, `/home` and `/var/www` back before loading the SQL dump.

> 💡 **What changed**
> 
> A month later Atharv ran a restore drill on a fresh instance: packages, then /etc, /home and /var/www, then the database dump. The claims portal was answering in 40 minutes with yesterday's data, compared with six hours and three lost days the first time. The servers were the same. The difference was knowing what each directory is for.

---

## 8. Common Myths

**✅ Pros**

- Reality: most of what makes a server unique lives in /etc and /var/lib, not /home.
- Reality: on modern systems /bin is a link to /usr/bin, so both paths reach the same file.
- Reality: /usr comes back from packages, so backing it up wastes space and time.
- Reality: copying a live database folder gives a broken backup; use the database's dump tool.

**❌ Cons**

- Myth: backing up /home saves everything important.
- Myth: /bin and /usr/bin are separate places with different programs.
- Myth: a full backup must include every directory, including /usr.
- Myth: tar on /var/lib/postgresql while it runs is a good database backup.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Backing up only /home | Configs, certificates, cron jobs and databases are lost | Back up /etc, /home, /var/www, /var/spool/cron and a database dump |
| Editing package files in /usr/lib/systemd/system | An upgrade silently overwrites the change | Use systemctl edit, which writes to /etc/systemd/system |
| Installing tools by hand into /usr/bin | Conflicts with packages and breaks upgrades | Install hand built tools into /usr/local/bin |
| Never rotating logs in /var/log | /var fills the root disk | Add a file in /etc/logrotate.d |
| Loose permissions on ~/.ssh | SSH ignores the keys and logins fail | chmod 700 ~/.ssh and 600 ~/.ssh/authorized_keys |

---

## 10. Interview Questions on This Topic

These come up in Linux rounds and in system administration scenario questions.

| Question | What a strong answer includes |
|---|---|
| What is stored in /etc? | Host specific configuration as text files, with .d drop in folders |
| Difference between /usr/bin and /usr/sbin? | User commands versus administration commands mostly for root |
| Difference between /var/log and /var/lib? | Logs versus application state and databases |
| Why is /bin a symlink today? | The /usr merge put all programs under /usr |
| What would you back up on a web and database server? | /etc, /home, /var/www, cron spools, a database dump and the package list; not /usr |

#### A weak answer and a strong one

> I would back up the whole disk every night, so everything is covered.

> I back up what cannot be rebuilt: /etc for config and certificates, /home, /var/www and /var/spool/cron, plus a pg_dumpall of the database and apt-mark showmanual for the package list. I skip /usr because packages restore it. The copy goes to S3, and I test it with a restore drill, because a backup nobody has restored is only a hope.

The strong answer shows the candidate understands why each directory exists, and it ends with testing, which is what senior interviewers listen for.

---

## 11. Try This Today

On any Ubuntu machine, such as WSL, a Multipass VM or a free tier EC2 instance, spend 30 minutes on this.

1. Install nginx with `sudo apt install -y nginx`.
2. Find its program with `command -v nginx`, its config with `ls /etc/nginx` and its logs with `ls /var/log/nginx`.
3. Run `dpkg -L nginx-common | grep '^/etc'` to see which config files the package installed.
4. Run `getent passwd www-data` and note where its home directory is.
5. Save the backup script from Section 7 without the S3 line, run it with `sudo` into /var/backups/nightly, and check the files with `tar -tzf`.

---

## 12. Key Takeaways

- /etc is configuration, /usr (with /bin linked into it) is programs, /var is changing data, /home is people.
- Service accounts like postgres and www-data have their homes in /var, next to their data.
- /usr/local is where hand installed tools go, and it comes first in PATH.
- Back up /etc, /home, /var/www, cron spools and a database dump; reinstall /usr from packages.
- A backup only counts after you have restored it on a fresh server.
- Next up is **Absolute vs Relative Paths**, which explains how paths like /etc/nginx and ../logs are resolved and why scripts should use one over the other.
