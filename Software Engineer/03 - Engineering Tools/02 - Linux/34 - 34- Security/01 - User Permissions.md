# User Permissions

*Linux › 34: Security*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/user-permissions

Most security on a Linux system comes down to who can do what. Getting permissions right prevents both attacks and accidents.

---

## 1. Least Privilege

![Minimum access limiting the damage from both mistakes and breaches](../images/user-permissions/1785571019827-330179952.png)

Give every account and every service the minimum access it needs to work. Nothing more.

This is not only about attackers. A service confined to its own directory cannot delete somebody else's data by accident either.

---

## 2. Do Not Log In as root

![Working as root against using sudo deliberately](../images/user-permissions/1785571500385-801546816.png)

```bash
# in /etc/ssh/sshd_config
PermitRootLogin no

sudo systemctl restart sshd
```

Working as root means every command runs unchecked and nothing records who did what.

`sudo` adds a deliberate step and writes every invocation to the authentication log. On a shared server that record is the difference between an incident and a mystery.

---

## 3. A Real-Life Analogy

A master key against the keys you actually need.

The master key opens everything, which is convenient right up until it is lost. Carrying only what your job requires limits what any single mistake can reach.

---

## 4. Scoped sudo

```bash
sudo visudo

# only these commands, no password
deploy ALL=(ALL) NOPASSWD: /bin/systemctl restart myapp
backup ALL=(ALL) NOPASSWD: /usr/local/bin/backup.sh
```

Full `sudo` is rarely necessary. A deployment account that can restart one service and nothing else is far safer and just as useful.

Always edit with `visudo`. It validates the file before saving, and a syntax error in `sudoers` can lock everyone out of administration.

---

## 5. Service Accounts

```bash
sudo useradd -r -s /usr/sbin/nologin myapp
sudo chown -R myapp:myapp /opt/myapp
```

Every service should run as its own user with no login shell. If the service is compromised, the attacker has that user's access and not root's.

---

## 6. Audit What Exists

```bash
awk -F: '$3 == 0 {print $1}' /etc/passwd       # any account with uid 0
getent group sudo                              # who can use sudo
sudo find / -perm -4000 -type f 2>/dev/null    # setuid programs
sudo find / -perm -002 -type f 2>/dev/null | head   # world writable files
```

Only `root` should have uid 0. A second account with uid 0 is either a mistake or a backdoor, and both need attention.

---

## 7. Groups for Shared Work

```bash
sudo groupadd devs
sudo usermod -aG devs asha
sudo chgrp -R devs /srv/project
sudo chmod -R 2770 /srv/project
```

The leading 2 sets the setgid bit so new files inherit the group. Without it the shared folder works today and stops working as soon as somebody creates a file.

---

