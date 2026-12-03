# Least Privilege Principle

*Linux › Security Basics*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-least-privilege-principle

Pari was the only DevOps engineer at a logistics startup in Pune that tracked about 40,000 parcels a day for small sellers. The shipment API ran on six Ubuntu servers, and to save time in the early days everything ran as root: the Node.js app, the deploy script, even the cron job that cleaned old labels. It worked, so nobody touched it.

Then one Monday the AWS bill alert fired. CPU on all six servers had been at 100% for two days. An old image resizing library in the upload feature had a remote code execution bug, and an attacker had used it to drop a crypto miner. Because the app ran as root, the attacker also added a cron job, put their own key in `/root/.ssh/authorized_keys` and replaced the `ps` binary so the miner stayed hidden. Pari spent 14 hours rebuilding every server from scratch, and the extra compute cost the company about ₹1.6 lakh.

The bug was in the library. The disaster was the privilege. Had the app run as a plain user that could write to one folder, the attacker would have got a tiny, boring shell. This lesson is about building servers that way.

![Map of this topic. A black header node, Least Privilege Principle, points to six parts. The core idea, only what the job needs, and systemd sandboxing with NoNewPrivileges and ProtectSystem are highlighted in yellow. Service accounts, nologin users per app. Auditing privilege with sudo -l, SUID and ps. Scoped sudo, exact commands in sudoers.d. And interview questions, blast radius answers, in grey.](../images/linux-least-privilege-principle/1796022538008-739435830.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Least Privilege Means

> 💡 **In one line**
> 
> The least privilege principle says every user, process and service should get only the permissions it needs to do its job, only for as long as it needs them, and nothing more.

Least privilege is not a tool you install. It is a habit applied at every layer: the account a service runs as, the files it can touch, the commands a human can run with `sudo`, and the kernel capabilities a process holds.

The goal is to shrink the **blast radius**. Bugs will happen. Passwords will leak. A contractor's laptop will get stolen. Least privilege decides whether that becomes a five minute fix or a 14 hour rebuild.

---

## 2. Why Root Is the Real Risk

Root (user ID 0) skips almost every permission check in the kernel. A root process can read every file, change every config, load kernel modules and hide itself.

![Decision diagram. A black node at the top says bug in image upload code, attacker can run commands. It splits two ways. On the left, app runs as root, full control of the server, leading to a grey node: server is lost, with cron jobs, SSH keys and a miner. On the right, app runs as shipapi, a nologin user with no sudo and no capabilities, leading to a yellow node: damage contained, only the uploads folder.](../images/linux-least-privilege-principle/1796022538672-41274917.png)

*Same bug, two very different days. The user the app runs as decides the blast radius.*

Check who your services run as right now. On an Ubuntu 24.04 server the output looks like this; your process IDs will differ.

```bash
ps -eo user,pid,comm --sort=user | grep -E 'node|nginx|postgres'
```

*`ps -eo` prints chosen columns. The first column is the user that owns each process.*

```plaintext
postgres    1187 postgres
root         904 nginx
root        1342 node
www-data     905 nginx
www-data     906 nginx
```

The nginx master runs as root, which is normal because it only opens ports and reads config; its workers run as `www-data`. The `node` process running as root is the problem, exactly the setup Pari had.

---

## 3. Service Accounts: One App, One User

Every long running service should have its own **system user** that cannot log in. If the app is hacked, the attacker becomes that user and inherits only its rights.

```bash
sudo useradd --system --no-create-home --shell /usr/sbin/nologin shipapi
sudo install -d -o shipapi -g shipapi -m 750 /var/lib/shipment-api
sudo chown -R root:shipapi /opt/shipment-api
sudo chmod -R u=rwX,g=rX,o= /opt/shipment-api
sudo install -d -o root -g shipapi -m 750 /etc/shipment-api
sudo install -o root -g shipapi -m 640 env.production /etc/shipment-api/env
```

*Create a system user that cannot log in, give it one writable data folder, and make the code and secrets readable but not writable by it.*

- **--system:** creates a user with a low UID (below 1000 on Ubuntu) meant for services.
- **--shell /usr/sbin/nologin:** any attempt to log in as this user is refused.
- **root:shipapi on the code:** root owns the files, so the app can read its code but cannot rewrite it. An attacker cannot plant a backdoor in `server.js`.
- **640 on the env file:** root can write, the shipapi group can read, nobody else can see the database password.

```bash
sudo ls -ld /opt/shipment-api /var/lib/shipment-api /etc/shipment-api/env
getent passwd shipapi
```

```plaintext
drwxr-x--- 5 root    shipapi 4096 Nov 30 10:12 /opt/shipment-api
drwxr-x--- 2 shipapi shipapi 4096 Nov 30 10:12 /var/lib/shipment-api
-rw-r----- 1 root    shipapi  412 Nov 30 10:13 /etc/shipment-api/env
shipapi:x:998:998::/home/shipapi:/usr/sbin/nologin
```

The home field still says `/home/shipapi`, but that folder was never created. That is fine for a service.

---

## 4. Scoped sudo: Exact Commands, Not ALL

Humans need least privilege too. The common shortcut is adding everyone to the `sudo` group, which on Ubuntu means full root. Ravi, one of the three developers, only ever restarts the API. Put a narrow rule in its own file under `/etc/sudoers.d/`.

```plaintext
Cmnd_Alias SHIPAPI_OPS = /usr/bin/systemctl restart shipment-api, /usr/bin/systemctl status shipment-api
%deployers ALL=(root) NOPASSWD: SHIPAPI_OPS
```

*Contents of /etc/sudoers.d/deployers. Members of the deployers group can run only these two commands as root.*

```bash
sudo visudo -cf /etc/sudoers.d/deployers
sudo chmod 440 /etc/sudoers.d/deployers
sudo -l -U ravi
```

*Always check syntax with visudo before relying on a sudoers file. A broken file can lock everyone out of sudo.*

```plaintext
/etc/sudoers.d/deployers: parsed OK
Matching Defaults entries for ravi on ship-api-01:
    env_reset, mail_badpass,
    secure_path=/usr/local/sbin\:/usr/local/bin\:/usr/sbin\:/usr/bin\:/sbin\:/bin\:/snap/bin,
    use_pty

User ravi may run the following commands on ship-api-01:
    (root) NOPASSWD: /usr/bin/systemctl restart shipment-api, /usr/bin/systemctl status shipment-api
```

Ravi also needs to read logs. That does not need sudo at all: `sudo usermod -aG systemd-journal ravi` lets Ravi run `journalctl -u shipment-api` as a normal user. Reading logs and controlling services are separate rights, so they are granted separately.

> **Note**
> 
> Never allow a command that can escape to a shell. Rules like sudo vim, sudo less, sudo find or sudo tar look harmless, but each one can start a root shell from inside. Allow the exact action, such as systemctl restart for one unit, instead of a general tool.

---

## 5. Sandboxing a Service With systemd

Running as a normal user is the first wall. systemd adds more with a few unit file lines and no code changes.

```plaintext
[Unit]
Description=Shipment API
After=network-online.target
Wants=network-online.target

[Service]
User=shipapi
Group=shipapi
WorkingDirectory=/opt/shipment-api
EnvironmentFile=/etc/shipment-api/env
ExecStart=/usr/bin/node /opt/shipment-api/server.js
AmbientCapabilities=CAP_NET_BIND_SERVICE
CapabilityBoundingSet=CAP_NET_BIND_SERVICE
NoNewPrivileges=yes
ProtectSystem=strict
ProtectHome=yes
PrivateTmp=yes
ReadWritePaths=/var/lib/shipment-api
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

*/etc/systemd/system/shipment-api.service with hardening options.*

| Option | What it does | What an attacker loses |
|---|---|---|
| User= and Group= | Runs the process as shipapi | Root powers |
| CapabilityBoundingSet=CAP_NET_BIND_SERVICE | Removes every capability except binding ports below 1024 | Raw sockets, changing file owners, loading modules |
| NoNewPrivileges=yes | Child processes can never gain more rights, even through SUID files | Using sudo or SUID binaries to climb up |
| ProtectSystem=strict | Mounts the whole file system read only for this service | Editing /etc, /usr or cron files |
| ReadWritePaths= | Punches one writable hole in the read only view | Everything except the data folder |
| ProtectHome=yes and PrivateTmp=yes | Hides /home and /root, gives a private /tmp | Reading SSH keys and other users' temp files |

Apply it and let systemd score the result. The last line of its long report is the summary.

```bash
sudo systemctl daemon-reload
sudo systemctl restart shipment-api
systemd-analyze security shipment-api.service | tail -1
```

```plaintext
→ Overall exposure level for shipment-api.service: 4.3 OK
```

Before the change the same check reported 9.6 UNSAFE, close to the worst score. Treat the number as a guide; what matters is that each option closes a real path.

---

## 6. Capabilities Instead of Root

Linux splits root's powers into about 40 **capabilities**. A program that needs one should get only that one, like a web server that must listen on port 80.

| Capability | What it allows | Typical user |
|---|---|---|
| CAP_NET_BIND_SERVICE | Bind to ports below 1024 | Web servers, API servers on port 80 |
| CAP_NET_RAW | Raw and packet sockets | ping, tcpdump |
| CAP_CHOWN | Change file owners | Backup and restore tools |
| CAP_SYS_ADMIN | A huge mix of admin actions | Almost never grant this; it is nearly root |

```bash
getcap /usr/bin/ping
grep Cap /proc/$(pgrep -f 'node /opt/shipment-api/server.js')/status
```

*`getcap` shows capabilities set on a file. The status file shows what a running process holds, as hexadecimal bitmasks.*

```plaintext
/usr/bin/ping cap_net_raw=ep
CapInh:	0000000000000400
CapPrm:	0000000000000400
CapEff:	0000000000000400
CapBnd:	0000000000000400
CapAmb:	0000000000000400
```

The value `0400` is bit 10, CAP_NET_BIND_SERVICE. Decode any mask with `capsh --decode=0000000000000400`.

---

## 7. Auditing Privilege on a Live Server

Least privilege drifts. A quick sudo rule added during an incident often stays forever. Run these checks every quarter.

```bash
getent group sudo
sudo grep -rhE '^[^#].*ALL' /etc/sudoers /etc/sudoers.d/
sudo find / -xdev -perm -4000 -type f 2>/dev/null
sudo sshd -T | grep -E 'permitrootlogin|passwordauthentication'
```

*Who has full sudo, which rules grant ALL, which files run with their owner's rights (SUID), and whether root can log in over SSH.*

```plaintext
sudo:x:27:ubuntu,pari
root	ALL=(ALL:ALL) ALL
%admin ALL=(ALL) ALL
%sudo	ALL=(ALL:ALL) ALL
%deployers ALL=(root) NOPASSWD: SHIPAPI_OPS
ubuntu ALL=(ALL) NOPASSWD:ALL
/usr/bin/passwd
/usr/bin/sudo
/usr/bin/su
/usr/bin/mount
/usr/bin/umount
/usr/bin/chsh
/usr/bin/chfn
/usr/bin/gpasswd
/usr/bin/newgrp
/usr/lib/openssh/ssh-keysign
/usr/lib/dbus-1.0/dbus-daemon-launch-helper
permitrootlogin no
passwordauthentication no
```

The `%deployers` line matches only because it contains the word ALL; it is still the narrow rule from section 4. The `ubuntu ... NOPASSWD:ALL` line comes from `/etc/sudoers.d/90-cloud-init-users`, which cloud-init writes on AWS Ubuntu images. It gives the default user passwordless root, so guard that key or remove the rule once named accounts exist.

The SUID list is typical for a fresh Ubuntu 24.04 cloud server; yours may show a few more, such as `fusermount3`. A SUID copy of `bash` in `/tmp` is a red flag.

---

## 8. Pari Rebuilds the Servers the Right Way

After the rebuild, Pari wrote a short checklist and baked it into the Ansible role for every new server. It took one afternoon. Every request now passes through several small walls, each enforced by the kernel.

![Layers of control in two rows. Top row from left to right: own SSH key with no root login; scoped sudo, in yellow, allowing one restart only; systemd runs the app as shipapi. This leads to the bottom row: one capability, in yellow, to bind port 80; file modes that allow writing to one folder only; and a black node, the kernel checks every system call.](../images/linux-least-privilege-principle/1796022539319-733437782.png)

*Each layer gives only what the next step needs. The kernel checks every one of them.*

1. **One user per service:** shipapi for the API, labelcron for the cleanup job, both with nologin shells.
2. **Code owned by root:** readable by the service group, never writable by it.
3. **One writable folder:** `/var/lib/shipment-api` through ReadWritePaths, everything else read only.
4. **No full sudo for deploys:** the CI user and the three developers get only restart, status and journalctl for their service.
5. **No root SSH:** `PermitRootLogin no` and key based login only, each person with their own key.
6. **Quarterly audit:** sudo rules, SUID files and `systemd-analyze security` scores reviewed and recorded.

Three months later a penetration test found the same kind of upload bug in a new endpoint. The testers got a shell as `shipapi` and could not read `/root`, write cron files, run `sudo` or change the app code. The report rated it medium instead of critical, and the fix shipped that evening.

> 💡 **What changed**
> 
> The code still had a bug, which is normal. What changed was that the bug landed inside a small box: one user, one folder, one capability. Least privilege does not prevent every attack. It makes most attacks small.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: running as root makes every bug a full server compromise.
- Reality: a scoped sudoers rule takes five minutes and visudo checks it for you.
- Reality: inside containers, a root process is still risky, so run images as a non root user too.
- Reality: least privilege also covers cloud IAM roles, database users and CI tokens.

**❌ Cons**

- Myth: it is our own server, so running apps as root is fine.
- Myth: limiting sudo slows the team down too much.
- Myth: containers are isolated, so root inside them does not matter.
- Myth: least privilege is only about Linux file permissions.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Adding every engineer to the sudo group | One leaked laptop key means full root on every server | Give each team a scoped rule in /etc/sudoers.d/ |
| chmod 777 to fix a permission error | Every user and every hacked service can change the file | Find the right owner and group, then use 640 or 750 |
| Allowing sudo vim or sudo less | Both can start a root shell from inside the editor | Allow the exact command the job needs |
| Sharing one deploy user for all apps | A hack in one app reaches every other app | One system user per service |
| Editing /etc/sudoers without visudo | A typo breaks sudo for everyone on the box | Use visudo, or visudo -cf on a sudoers.d file |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the least privilege principle? | Only the rights needed, only for as long as needed, to limit blast radius |
| How do you run a service without root? | System user with nologin, root owned code, User= in the unit, one writable path |
| How do you let a service bind port 80 as non root? | CAP_NET_BIND_SERVICE through AmbientCapabilities or setcap, or a reverse proxy |
| How do you give limited sudo? | A file in /etc/sudoers.d with exact commands, checked with visudo, verified with sudo -l |
| What does NoNewPrivileges do? | Stops the process and its children from gaining rights through SUID or file capabilities |

#### A weak answer and a strong one

> Least privilege means you should not give people admin access. We use strong passwords on our servers.

> Least privilege means every user and service gets only what its job needs, so a breach stays small. On Linux I run each service as its own nologin system user, keep the code owned by root, and use systemd options like NoNewPrivileges, ProtectSystem=strict and a single ReadWritePaths entry. For people, I write scoped rules in sudoers.d instead of full sudo, and I audit SUID files and sudo rules every quarter.

The strong answer explains the why, then shows real controls for services, files and people.

---

## 11. Try This Today

Use a free Ubuntu VM from Multipass, WSL or an AWS free tier instance. Allow about 30 minutes.

- **Create a service user:** run the `useradd --system` command from section 3 for a user called `demoapp`.
- **Run a tiny server as that user:** write a unit with `User=demoapp` and `ExecStart=/usr/bin/python3 -m http.server 8080`, then start it.
- **Prove the limits:** run `sudo -u demoapp touch /etc/test` and confirm it fails.
- **Harden and score it:** run `systemd-analyze security` before and after adding NoNewPrivileges, ProtectSystem=strict, ProtectHome and PrivateTmp, and note how the score drops.
- **Write one sudo rule:** allow a test user to run only `systemctl restart` for your unit, check it with `visudo -cf` and `sudo -l -U`.

---

## 12. Key Takeaways

- Least privilege means only the rights a job needs, for only as long as it needs them.
- Run every service as its own nologin system user, with code owned by root and one writable data folder.
- Give humans scoped sudo rules in /etc/sudoers.d, checked with visudo, instead of full root.
- Use capabilities like CAP_NET_BIND_SERVICE and systemd options like NoNewPrivileges and ProtectSystem=strict to shrink a service further.
- Audit sudo rules, SUID files and root SSH access regularly, because privilege drifts.
- Next up is **Disk Full**, which walks through finding and fixing a full disk on a live server, from df and du to deleted files that are still held open.
