# Root User

*Linux › Users & Groups*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-root-user

Inaya joined a logistics company in Pune as its second DevOps engineer. The company ran its order tracking platform on 9 Ubuntu servers rented from a hosting provider, set up years earlier by an outside vendor. On day one, a teammate shared a sticky note in the team chat: the root password. All 6 engineers logged in as root, with that same password, on every server.

Two weeks later, at 7:10 PM on a Friday, the tracking site went down for 25 minutes. Around 3,200 delivery drivers could not mark parcels as delivered. Someone had edited the nginx config and reloaded it, but every log line just said `root`. Nobody knew who had made the change or why. While digging, Inaya also noticed something worse: the SSH journal showed 41,286 failed password attempts for root in the last 7 days, from bots all over the internet. The root account was the front door, and the key was on a sticky note.

![Map of this topic. In the centre is Root User. Around it are six parts: UID 0, why the kernel trusts it. Who am I, using id, whoami and the hash prompt. Becoming root with su, sudo -i and sudo. Locking it down with passwd -l and PermitRootLogin. Root in containers with USER and runAsNonRoot. And interview questions, what they really ask.](../images/linux-root-user/1796021230407-286415606.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Root User Actually Is

> 💡 **In one line**
> 
> The root user is the Linux superuser, the account with user ID 0, which the kernel lets read, change or kill almost anything on the system without the normal permission checks.

Every Linux system has exactly one built in superuser called **root**. It is created when the system is installed, its home directory is `/root` (not `/home/root`), and it is the owner of most system files under `/etc`, `/usr` and `/boot`.

Root can install packages, edit any config, read any file, change any password, kill any process and bind to ports below 1024. That is exactly why you need it, and exactly why it is dangerous. A typo as a normal user usually ends in *Permission denied*. The same typo as root usually just runs.

> Root is not a person on your team. It is a level of power you borrow for one command and then give back.

---

## 2. How Linux Decides Root Is Root

The name `root` means nothing to the kernel. What matters is the number. The kernel only sees user IDs, and any process whose **effective UID is 0** gets superuser treatment. The name comes from the first line of `/etc/passwd`.

```bash
head -1 /etc/passwd
```

*The first entry in `/etc/passwd`. The third field is the UID.*

```plaintext
root:x:0:0:root:/root:/bin/bash
```

When a process tries to open a file, the kernel checks the effective UID first. For UID 0 it skips the read and write permission bits. For everyone else it compares the owner, group and other bits you learned in the permissions topics.

![Permission check flow from top to bottom. A process asks to open /etc/shadow for reading. A yellow decision asks: is the effective UID 0? If yes, the black root path box says permission bits are skipped. If no, the normal path box says check owner, group and other, which leads to a final box: do the bits allow it, allowed or Permission denied.](../images/linux-root-user/1796021231143-659680941.png)

*The kernel looks at the UID number, not the account name.*

Two details trip people up. First, if someone adds a second account with UID 0, that account is root too, whatever its name. Attackers love this trick, so auditors check for it. Second, root is powerful but not magic: files with the immutable flag (`chattr +i`) refuse changes until the flag is removed, a read only mount stays read only, and security modules like SELinux can still block root actions.

```bash
awk -F: '$3 == 0 {print $1}' /etc/passwd
```

*List every account with UID 0. On a healthy server this prints only root.*

```plaintext
root
```

---

## 3. Checking Who You Are

Before running anything risky, know which user you are. These commands answer that in a second. The outputs are from an Ubuntu 24.04 server; your names and numbers will differ.

```bash
whoami
id
```

*`whoami` prints the effective user. `id` prints the UID, primary group and all groups.*

```plaintext
inaya
uid=1001(inaya) gid=1001(inaya) groups=1001(inaya),27(sudo)
```

Membership of the `sudo` group (on RHEL, Rocky and Amazon Linux it is `wheel`) is what lets Inaya borrow root power. Now compare the same commands inside a root shell.

```plaintext
root@web-01:~# whoami
root
root@web-01:~# id
uid=0(root) gid=0(root) groups=0(root)
```

Notice the prompt. A normal user's prompt ends in `$`, and root's ends in `#`. Train your eyes to look at that last character before pressing Enter. Many engineers also colour the root prompt red for this reason.

---

## 4. Becoming Root: su, sudo -i and sudo

There are three common ways to get root power. They look similar but behave very differently.

| Command | Whose password | What you get | Audit trail |
|---|---|---|---|
| `su -` | Root's password | A full root login shell | Only that someone became root |
| `sudo -i` | Your own password | A full root login shell | Who started the shell, not each command |
| `sudo command` | Your own password | Root for one command only | Who ran exactly which command, and when |
| `sudo -u postgres psql` | Your own password | Runs as another user, not root | Logged the same way |

On Ubuntu the root password is locked by default, so `su -` fails even with a correct guess.

```plaintext
inaya@web-01:~$ su -
Password:
su: Authentication failure
```

The better path is `sudo` for single commands. The sudoers file decides who may run what, the user types their own password, and every command is logged with their name.

![Flow of a sudo command in two rows. Top row: log in as inaya with an own SSH key, then run sudo systemctl reload nginx, then the yellow sudoers check asks whether inaya is allowed. Bottom row: a password prompt for inaya's own password, then the yellow step runs as UID 0 for only that one command, then the black final box says it is logged with who, when and what.](../images/linux-root-user/1796021231782-950375923.png)

*sudo hands out root power one command at a time, with a name attached.*

```bash
sudo journalctl _COMM=sudo --since today | tail -2
```

*Read today's sudo log lines from the systemd journal.*

```plaintext
Nov 28 19:04:11 web-01 sudo[23145]:    inaya : TTY=pts/0 ; PWD=/home/inaya ; USER=root ; COMMAND=/usr/bin/vim /etc/nginx/nginx.conf
Nov 28 19:05:02 web-01 sudo[23190]:    inaya : TTY=pts/0 ; PWD=/home/inaya ; USER=root ; COMMAND=/usr/sbin/nginx -t
```

This is the line Inaya's team never had. It names the person, the directory and the full command.

---

## 5. Locking Down Root on a Server

Hardening root comes down to two things: nobody logs in as root over the network, and nobody needs the root password day to day. Here are the commands, step by step.

#### Check and lock the root password

```bash
sudo passwd -S root
sudo passwd -l root
```

*`passwd -S` shows the password status. `passwd -l` locks it so password logins as root stop working.*

```plaintext
root P 2024-03-14 0 99999 7 -1
passwd: password expiry information changed.
```

The second field changes from `P` (usable password) to `L` (locked). Locking the password does not stop `sudo`, because sudo checks the user's own password, not root's.

#### Stop root SSH logins

Ubuntu 24.04 reads drop in files from `/etc/ssh/sshd_config.d/`, and for most settings the first value sshd reads wins, so a file named with a low number takes priority.

```bash
sudo tee /etc/ssh/sshd_config.d/10-no-root.conf > /dev/null <<'CONF'
PermitRootLogin no
PasswordAuthentication no
CONF
sudo sshd -t
sudo sshd -T | grep -i '^permitrootlogin'
sudo systemctl reload ssh
```

*Write the drop in, test the config with `sshd -t`, confirm the effective value with `sshd -T`, then reload. On RHEL family servers the service is `sshd`.*

```plaintext
permitrootlogin no
```

`sshd -t` prints nothing when the config is valid. Now a login attempt as root from a laptop fails straight away:

```plaintext
$ ssh root@10.20.1.11
root@10.20.1.11: Permission denied (publickey).
```

> **Note**
> 
> Always keep your current SSH session open while you change SSH settings, and test from a second terminal. If you lock yourself out, the open session is your way back in. On cloud servers the provider's serial console is the last resort.

#### A quick audit script

```bash
#!/usr/bin/env bash
set -euo pipefail

echo "Accounts with UID 0:"
awk -F: '$3 == 0 { print "  " $1 }' /etc/passwd

echo "Root password status:"
sudo passwd -S root

echo "Root SSH login setting:"
sudo sshd -T | grep -i '^permitrootlogin'

echo "Recent root logins:"
last -n 5 root
```

*`root-audit.sh`: four checks every server should pass.*

```plaintext
Accounts with UID 0:
  root
Root password status:
root L 2026-11-28 0 99999 7 -1
Root SSH login setting:
permitrootlogin no
Recent root logins:

wtmp begins Sat Nov  1 09:12:44 2026
```

---

## 6. Root in Containers and Kubernetes

By default a Docker container runs its main process as root, UID 0. It is isolated by namespaces, but if an attacker escapes the container through a kernel or runtime bug, being root makes the damage far worse. The fix is simple: run as a normal user.

```dockerfile
FROM node:22-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev
COPY . .
USER 1000:1000
EXPOSE 3000
CMD ["node", "server.js"]
```

*`USER 1000:1000` switches to the built in `node` user by number. The app listens on 3000, which needs no root.*

Kubernetes can enforce this. With `runAsNonRoot: true`, the kubelet refuses to start a container that would run as UID 0.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: tracking-api
spec:
  replicas: 2
  selector:
    matchLabels:
      app: tracking-api
  template:
    metadata:
      labels:
        app: tracking-api
    spec:
      securityContext:
        runAsNonRoot: true
        runAsUser: 1000
        runAsGroup: 1000
      containers:
        - name: api
          image: registry.example.com/tracking-api:1.4.2
          ports:
            - containerPort: 3000
          securityContext:
            allowPrivilegeEscalation: false
            capabilities:
              drop: ["ALL"]
```

*Pod level settings force a non root UID; container level settings block privilege escalation and drop all Linux capabilities.*

Use a numeric UID. If an image says `USER node` and the pod only sets `runAsNonRoot: true`, the kubelet cannot prove the name maps to a non zero UID, so the pod fails with *CreateContainerConfigError*. OpenShift goes a step further: its default `restricted-v2` security context constraint runs containers with an arbitrary high UID, so images built to need root simply fail there.

---

## 7. Inaya's Servers, Fixed Properly

Inaya did not try to fix everything in one evening. Over one week, with the team lead's approval, the rollout went like this:

1. **Personal accounts:** created one account per engineer with `useradd -m -s /bin/bash` and their own SSH public key.
2. **sudo access:** added the 6 engineers to the `sudo` group, so every root action carries a name.
3. **Test first:** each engineer logged in with their own account and ran `sudo -l` before anything changed.
4. **Close the front door:** pushed the `10-no-root.conf` drop in to all 9 servers and reloaded ssh, keeping a second session open each time.
5. **Lock the password:** ran `passwd -l root` and deleted the sticky note message from the chat.
6. **Audit weekly:** added `root-audit.sh` to the weekly checklist.

The next month the same kind of nginx mistake happened. This time `journalctl _COMM=sudo` showed the exact command and the engineer's name within a minute, the config was reverted in 4 minutes, and the conversation was about fixing the review process, not guessing. The bots kept knocking, but every root attempt was now refused before any password was checked, so the 41,286 guesses a week turned from a real risk into harmless noise.

> 💡 **What changed**
> 
> Root still exists on every server and still has full power. What changed is that nobody uses it directly any more. People borrow its power through sudo, one command at a time, with their name on every line of the log.

---

## 8. Common Myths

**✅ Pros**

- Reality: root is just UID 0, and any account with UID 0 has the same power.
- Reality: sudo gives the same power with a name and a log attached to every command.
- Reality: root can still be stopped by SELinux, read only mounts and immutable files.
- Reality: containers run as root by default unless the image or pod says otherwise.

**❌ Cons**

- Myth: only the account literally named root is the superuser.
- Myth: logging in as root directly is faster and just as safe.
- Myth: root can never be blocked from doing anything.
- Myth: containers are isolated, so running them as root does not matter.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sharing one root password in a team | No audit trail and no way to revoke one person | Personal accounts plus sudo |
| Staying in a root shell all day | A stray rm or chmod hits system files | Use sudo per command and exit root shells quickly |
| Changing SSH settings with one session open | A typo locks everyone out | Run sshd -t and keep a second session open |
| Leaving PermitRootLogin yes | Bots brute force root around the clock | Set PermitRootLogin no and use keys |
| Building images without a USER line | The app runs as UID 0 in production | Add a numeric USER and set runAsNonRoot |
| Confusing Linux root with the AWS root user | Wrong fixes in the wrong place | Linux root is UID 0 on a server; AWS root is the account owner login |

---

## 10. Interview Questions on This Topic

Root comes up in Linux, security and Kubernetes rounds, often as a scenario.

| Question | What a strong answer includes |
|---|---|
| What makes a user root? | UID 0, the kernel checks the number, not the name |
| su vs sudo? | Whose password, full shell vs one command, and the audit trail |
| How do you disable root SSH login? | PermitRootLogin no, sshd -t, reload, keep a session open |
| How do you find hidden superusers? | awk on /etc/passwd for UID 0 accounts |
| Why run containers as non root? | Smaller blast radius on escape, USER in the image, runAsNonRoot in the pod |

#### A weak answer and a strong one

> Root is the admin user. I disable it because it is not secure.

> Root is any account with UID 0, and the kernel skips normal permission checks for it. On servers I keep root but never log in as it: PermitRootLogin no in an sshd drop in, the root password locked, and engineers using sudo so every command is logged with their name. In containers I set a numeric USER and runAsNonRoot. At my last job this let us trace a broken nginx change to the exact command in a minute.

The strong answer explains why root is special, gives the exact settings and ties them to a real result.

---

## 11. Try This Today

Use a free local VM or a free tier Ubuntu instance, never a shared work server. About 20 minutes.

- **Know yourself:** run `whoami`, `id` and `sudo -l`, then `sudo -i` and run `id` again. Watch the prompt change from $ to #, then type `exit`.
- **Find superusers:** run the awk command from section 2 and confirm only root has UID 0.
- **Read the log:** run `sudo journalctl _COMM=sudo --since today` and find your own commands.
- **Harden SSH:** add the `10-no-root.conf` drop in, run `sudo sshd -t`, reload ssh, and try `ssh root@localhost` from a second terminal.

---

## 12. Key Takeaways

- Root is the superuser with UID 0, and the kernel trusts the number, not the name.
- Root skips normal permission checks, so mistakes as root are rarely blocked.
- Use sudo for single commands so every root action has a name in the log.
- On servers, set PermitRootLogin no, lock the root password and audit for extra UID 0 accounts.
- Containers run as root by default; set a numeric USER and runAsNonRoot.
- Next up is **Processes**, which explains what a running program really is in Linux and how to see what every process on a server is doing.
