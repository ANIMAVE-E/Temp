# Filesystem Hierarchy Standard (FHS)

*Linux › File System*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-filesystem-hierarchy-standard-fhs

Ayaan was the only backend engineer who also handled servers at a delivery startup in Pune. The rider app API ran on four Ubuntu servers on AWS, and the deploy script was simple: copy the jar, the config file and a start script into `/home/ayaan/rider-app`, then run it with nohup. Logs went into the same folder. It worked for eight months, so nobody questioned it.

Then the company moved everyone to single sign on, and the security team removed the old personal Linux accounts with `userdel -r`. The `-r` flag deletes the home directory too. In one evening the jar, the config and 3 GB of logs vanished from all four servers. The API was down for 35 minutes at peak hour, around 1,800 orders were delayed and 9,000 riders saw a spinning screen. The security team had done nothing wrong. The app was simply living in a place where no application belongs.

Linux has an agreed answer to the question "where should this file go?". It is called the Filesystem Hierarchy Standard, and once Ayaan learned it, the same deploy became boring and safe.

![Map of this topic. A black header node, Filesystem Hierarchy Standard, points to a dashed box with six parts. Top row: What FHS is, one shared map of the root directory, in yellow. Top level folders such as /etc, /var, /usr and /opt, in white. Where files belong, static or variable, in white. Bottom row: Hands on tour with ls, man hier and du, in yellow. Ayaan's app layout, no more deploys into /home, in white. Interview questions, what they really ask, in grey.](../images/linux-filesystem-hierarchy-standard-fhs/1796020712162-363109225.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the FHS Actually Is

> 💡 **In one line**
> 
> The Filesystem Hierarchy Standard (FHS) is a published specification that says which directories exist under / on a Linux system and what kind of files belong in each one, so every distribution, package and engineer puts things in predictable places.

The standard is maintained under the Linux Foundation. The current version is **FHS 3.0**, released in 2015. It grew out of older Unix conventions, so a lot of it will feel familiar if you have used macOS or BSD.

Linux has a single directory tree that starts at `/`, called the root directory. There are no drive letters like `C:` or `D:`. A second disk, a network share or a USB stick is attached somewhere inside that one tree. The FHS is the map of that tree.

Distributions follow it closely but not perfectly. Ubuntu, Debian, RHEL, Fedora and Amazon Linux all agree on the important parts, and the `hier` manual page on each system describes its own layout.

> If you know the FHS, you can log in to a server you have never seen and still guess where the config, the logs and the data are.

---

## 2. Why a DevOps Engineer Needs This

Almost every DevOps task touches a path. Knowing the layout turns guessing into knowing.

- **Debugging:** logs are under `/var/log`, configs under `/etc`. You go straight there instead of searching the whole disk.
- **Backups:** you back up `/etc`, `/var/lib` and `/home`. You do not need `/usr`, because packages can be reinstalled.
- **Disk planning:** `/var` grows, `/usr` mostly does not. Teams often give `/var` or `/var/lib/docker` its own volume.
- **Containers:** Docker images follow the same layout, and volumes are usually mounted at FHS paths like `/var/lib/postgresql/data`.
- **Packaging and automation:** Ansible roles, Dockerfiles and systemd units all expect files in standard places.

---

## 3. The Top Level Directories at a Glance

You will explore several of these in detail in the next topics. For now, here is the whole map in one table.

| Directory | What belongs there | Example you will meet |
|---|---|---|
| /etc | System and application configuration, mostly text files | /etc/nginx/nginx.conf, /etc/hosts |
| /usr | Installed programs, libraries and shared data, read only in normal use | /usr/bin/python3, /usr/lib, /usr/share/doc |
| /usr/local | Software you install by hand, outside the package manager | /usr/local/bin/terraform |
| /opt | Self contained add on software packages | /opt/rider-app, /opt/google/chrome |
| /var | Data that changes while the system runs | /var/log, /var/lib/mysql, /var/cache/apt |
| /home | Personal files of human users | /home/ayaan |
| /root | Home directory of the root user | /root/.bashrc |
| /boot | Kernel and boot loader files | /boot/vmlinuz, /boot/grub |
| /dev | Device files created by the kernel | /dev/nvme0n1, /dev/null |
| /proc and /sys | Virtual files that show kernel and process information | /proc/cpuinfo, /sys/class/net |
| /run | Runtime data such as PID files and sockets, cleared at boot | /run/nginx.pid, /run/docker.sock |
| /tmp | Temporary files, often cleared at reboot | /tmp/build-1234 |
| /srv | Data served by this system | /srv/ftp, /srv/www |
| /mnt and /media | Mount points for temporary or removable storage | /mnt/backup, /media/usb |

> **Note**
> 
> `/proc`, `/sys` and `/dev` do not live on your disk. The kernel creates their contents in memory, which is why `ls -l /proc` shows file sizes of zero.

---

## 4. How the FHS Decides Where a File Belongs

The standard sorts files on two simple questions. The first is whether a file is **static** (binaries, libraries, docs that only change when you install or upgrade) or **variable** (logs, databases, queues, caches). The second is whether it is **shareable** between machines or **unshareable** because it belongs to this one host.

|  | Shareable | Unshareable |
|---|---|---|
| Static | /usr, /opt | /etc, /boot |
| Variable | /var/mail, /var/spool/news | /var/run, /var/lock |

That grid explains a lot. `/usr` is static and shareable, so in theory it can be mounted read only, even from another machine. `/etc` is static but unshareable, because each server has its own hostname, users and network settings. `/var` exists so that everything that changes is kept away from `/usr`.

In practice you need a shorter version for daily work. When you add a new file to a server, walk through this:

![Decision diagram for placing a file. A black node, a new file to place, asks what kind it is. Three branches: config you edit goes to /etc/app-name, in yellow. Changes while running goes under /var. Program or library goes to /usr or /opt. From the /var branch three more nodes: logs go to /var/log/app-name, state and data go to /var/lib/app-name, and files that can be gone after reboot go to /run or /tmp, in grey.](../images/linux-filesystem-hierarchy-standard-fhs/1796020712947-185467104.png)

*Config to /etc, code to /usr or /opt, anything that changes to /var.*

---

## 5. A Hands On Tour of a Real Server

The outputs below are from an Ubuntu 24.04 server on AWS. Your dates and sizes will differ, and an Amazon Linux or RHEL machine will show a slightly different list.

#### List the top level

```bash
ls /
```

*Every path on the system starts somewhere in this list.*

```plaintext
bin                boot  etc   lib                lib64       media  opt   root  sbin                snap  sys  usr
bin.usr-is-merged  dev   home  lib.usr-is-merged  lost+found  mnt    proc  run   sbin.usr-is-merged  srv   tmp  var
```

`lost+found` is created by the ext4 file system for recovered fragments after a disk check. `snap` is Ubuntu specific and holds snap packages. The `*.usr-is-merged` folders are markers left by the /usr merge, explained in the next section.

#### Read the local documentation

```bash
man 7 hier
```

*The `hier` page describes the layout your distribution actually uses. Press q to quit.*

#### Find what is eating the disk, one level deep

```bash
sudo du -xh --max-depth=1 / 2>/dev/null | sort -h | tail -6
```

*`-x` stays on the root file system and skips /proc and other mounts. `sort -h` understands sizes like 2.3G.*

This is what Ayaan saw on one server the morning before the incident. A folder of logs and jars under /home was the biggest thing on the machine, which should have been a warning sign.

```plaintext
24M	/etc
96M	/opt
1.1G	/var
2.3G	/usr
5.2G	/home
8.9G	/
```

#### Check which directories are separate mounts

```bash
findmnt -D -t ext4,xfs,vfat
```

*`findmnt` shows which parts of the tree come from which disk or partition, with size and usage.*

```plaintext
SOURCE          FSTYPE   SIZE  USED  AVAIL USE% TARGET
/dev/nvme0n1p1  ext4    19.3G  8.9G  10.4G  46% /
/dev/nvme0n1p16 ext4   880.4M 91.2M 727.6M  10% /boot
/dev/nvme0n1p15 vfat   104.3M  6.1M  98.2M   6% /boot/efi
```

---

## 6. The /usr Merge and Distribution Differences

Older Unix systems split programs between `/bin` (needed to boot) and `/usr/bin` (everything else), because `/usr` was often on a second disk that mounted later. That reason disappeared years ago. Modern distributions have **merged** them: `/bin`, `/sbin` and `/lib` are now symbolic links into `/usr`.

```bash
ls -l / | grep '^l'
```

*Lines starting with `l` are symbolic links.*

```plaintext
lrwxrwxrwx   1 root root     7 Apr 22  2024 bin -> usr/bin
lrwxrwxrwx   1 root root     7 Apr 22  2024 lib -> usr/lib
lrwxrwxrwx   1 root root     9 Apr 22  2024 lib64 -> usr/lib64
lrwxrwxrwx   1 root root     8 Apr 22  2024 sbin -> usr/sbin
```

So `/bin/ls` and `/usr/bin/ls` are the same file. Scripts that use `#!/bin/bash` keep working, and that is the whole point of the links.

| Distribution | /usr merged? | Notes you will notice |
|---|---|---|
| Ubuntu 24.04 LTS | Yes | Adds snap under /snap, uses apt |
| Debian 12 | Yes | Merged layout is required from this release |
| RHEL 9 and Rocky Linux 9 | Yes | Merged since RHEL 7, uses dnf |
| Amazon Linux 2023 | Yes | Fedora based, root file system is XFS by default |
| Fedora | Yes | Merged since Fedora 17 |

---

## 7. Laying Out Your Own App the FHS Way

Here is how Ayaan rebuilt the rider app deploy. Each part of the app goes to the place the FHS reserves for it, and systemd runs it as a dedicated system user who has no home directory at all.

![Flow of the rider app on a server, in two rows. Top row from left to right: 1, systemd starts it, from the unit in /etc/systemd/system. 2, code runs from /opt/rider-app/current. 3, it reads config from /etc/rider-app, in yellow. Bottom row: 4, it writes state to /var/lib/rider-app, in yellow. 5, it writes logs to /var/log/rider-app, in black as the final step.](../images/linux-filesystem-hierarchy-standard-fhs/1796020713601-11652522.png)

*Code, config, state and logs each live in their own standard place.*

#### The systemd unit

```plaintext
[Unit]
Description=Rider app API
After=network-online.target
Wants=network-online.target

[Service]
User=rider-app
Group=rider-app
ExecStart=/usr/bin/java -jar /opt/rider-app/current/rider-app.jar --spring.config.location=file:/etc/rider-app/application.yml
StateDirectory=rider-app
LogsDirectory=rider-app
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

*Saved as `/etc/systemd/system/rider-app.service`. `StateDirectory` and `LogsDirectory` make systemd create /var/lib/rider-app and /var/log/rider-app owned by the service user.*

#### The install script

```bash
#!/usr/bin/env bash
set -euo pipefail

APP=rider-app
VERSION=${1:?usage: install.sh VERSION}

id -u "$APP" >/dev/null 2>&1 || sudo useradd --system --no-create-home --shell /usr/sbin/nologin "$APP"
sudo install -d -m 0755 "/opt/$APP/$VERSION"
sudo install -m 0644 "$APP-$VERSION.jar" "/opt/$APP/$VERSION/$APP.jar"
sudo ln -sfn "/opt/$APP/$VERSION" "/opt/$APP/current"
sudo install -d -m 0750 -g "$APP" "/etc/$APP"
[ -f "/etc/$APP/application.yml" ] || sudo install -m 0640 -g "$APP" application.yml "/etc/$APP/application.yml"
sudo install -m 0644 "$APP.service" "/etc/systemd/system/$APP.service"
sudo systemctl daemon-reload
sudo systemctl enable --now "$APP"
```

*Each version gets its own folder under /opt and the `current` link points at the live one, so a rollback is one `ln -sfn`. The config is copied only once, so a redeploy never overwrites local edits.*

```bash
ls -ld /opt/rider-app/current /etc/rider-app /var/lib/rider-app /var/log/rider-app
```

```plaintext
drwxr-x--- 2 root      rider-app 4096 Nov 25 14:31 /etc/rider-app
lrwxrwxrwx 1 root      root        20 Nov 25 14:31 /opt/rider-app/current -> /opt/rider-app/2.4.1
drwxr-xr-x 2 rider-app rider-app 4096 Nov 25 14:31 /var/lib/rider-app
drwxr-xr-x 2 rider-app rider-app 4096 Nov 25 14:31 /var/log/rider-app
```

> 💡 **What changed**
> 
> Ayaan used the same jar and the same four servers. The only change was where things lived. Now a user account can be removed, a home directory wiped or a person can leave the company, and the app does not notice. Anyone on the team can find the config in /etc/rider-app and the logs in /var/log/rider-app without asking.

---

## 8. Common Myths

**✅ Pros**

- Reality: the layout follows clear rules, config in /etc, code in /usr or /opt, changing data in /var.
- Reality: every major distribution follows the FHS for the important directories.
- Reality: /bin is now a link to /usr/bin on most modern systems, so both paths work.
- Reality: containers use the same tree, so the knowledge carries straight into Docker and Kubernetes.

**❌ Cons**

- Myth: Linux folders are random names you just have to memorise.
- Myth: every distribution has a totally different layout.
- Myth: /bin and /usr/bin are always two separate places with different programs.
- Myth: FHS only matters for old bare metal servers, not containers.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying apps into /home/username | The app breaks when the user account is removed | Put code in /opt or /usr/local and run as a system user |
| Writing logs next to the code | Logs fill the disk and get lost on redeploy | Write to /var/log/app-name and rotate them |
| Editing files in /usr/lib by hand | The next package upgrade silently overwrites your change | Put overrides in /etc, which packages treat as yours |
| Storing important data in /tmp | It is cleaned at reboot or by a timer | Keep state in /var/lib/app-name |
| Backing up only /home | Configs and databases are missing after a restore | Back up /etc, /var/lib and /home together |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to check whether you have actually worked on servers or only on laptops.

| Question | What a strong answer includes |
|---|---|
| What is the FHS? | A Linux Foundation standard, version 3.0, that defines the directory tree under / and what goes where |
| Where do you look for an app's config and logs? | /etc for config, /var/log for logs, /var/lib for state |
| Difference between /usr/local and /opt? | /usr/local spreads hand installed software into bin and lib; /opt keeps each package in its own folder |
| Why is /var often a separate volume? | It grows with logs and data, so filling it should not fill the root file system |
| Why is /bin a symlink on new systems? | The /usr merge, since /usr no longer needs to be a separate later mount |

#### A weak answer and a strong one

> FHS is the folder structure of Linux. It has folders like bin, etc and var.

> FHS is the Filesystem Hierarchy Standard, now at version 3.0 under the Linux Foundation. It separates static files like programs in /usr from variable data in /var, and host specific config in /etc. When I deploy an app I put the code in /opt, config in /etc, state in /var/lib and logs in /var/log, and run it as a system user. We once lost an app that lived in a home directory when the account was deleted, and that layout fixed it for good.

The second answer names the standard correctly, explains the reasoning behind the layout and shows it applied to a real deploy.

---

## 11. Try This Today

Spend 20 minutes on any Linux machine: WSL on Windows, a Multipass VM on a Mac, or a free tier Ubuntu instance on AWS.

1. Run `ls /` and write one line for each directory saying what you think it holds.
2. Open `man 7 hier` and correct your notes.
3. Run `ls -l / | grep '^l'` and check whether your system has the /usr merge.
4. Run `sudo du -xh --max-depth=1 / 2>/dev/null | sort -h` and find the three biggest directories.
5. Pick one installed service, such as ssh, and find its config in /etc, its program with `command -v sshd` and its logs with `journalctl -u ssh`.

---

## 12. Key Takeaways

- The FHS is the agreed map of the single Linux directory tree that starts at /.
- Config lives in /etc, programs in /usr or /opt, and anything that changes while running lives in /var.
- Logs go to /var/log, application state to /var/lib, and short lived runtime files to /run or /tmp.
- On modern distributions /bin, /sbin and /lib are symbolic links into /usr.
- Never deploy an application into a user's home directory; run it as a system user from standard paths.
- Next up is **Root Directory**, which looks closely at / itself, how disks attach to it and what happens when it fills up.
