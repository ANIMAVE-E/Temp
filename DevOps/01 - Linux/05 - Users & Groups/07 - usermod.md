# usermod

*Linux › Users & Groups*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-usermod

Prisha was on call for a payments company in Gurugram that ran its card processing stack on 12 Ubuntu servers. At 11:05 PM on a Thursday, a settlement job hung and Prisha needed to restart a service. The SSH login worked. Then `sudo systemctl restart settlement` answered with a line Prisha had never seen on that fleet: *prisha is not in the sudoers file*.

Earlier that evening a teammate had given three engineers Docker access with a loop over all 12 servers running `sudo usermod -G docker` for each name. The command did add them to `docker`. It also silently removed them from `sudo` and `devops`, because `-G` without `-a` replaces the whole list. It took Prisha 35 minutes to get admin access back and finish the restart, while 4,000 merchant settlements waited. One missing letter caused all of it, and this topic is about the command behind it: `usermod`.

![Map of this topic. In the centre is usermod. Around it are six parts: what it changes, an existing account. The -G trap, always add -a. Rename, move and new UID with -l, -d -m and -u. Locking accounts with -L, -U and -e 1. Prisha's recovery on 12 servers after losing sudo. And interview questions, what they really ask.](../images/linux-usermod/1796021504293-792930294.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What usermod Does

> 💡 **In one line**
> 
> usermod changes an existing Linux user account, such as its groups, shell, home folder, name, UID, expiry date or lock state, by safely rewriting /etc/passwd, /etc/shadow, /etc/group and /etc/gshadow.

`useradd` creates an account. `usermod` changes one that already exists. It uses the same option letters wherever it can, so `-s` is the shell, `-c` the comment, `-u` the UID and `-e` the expiry date in both commands.

Like the other shadow tools, it needs root, locks the files while it works, and prints nothing on success. Before writing, it saves the previous version of each file as `/etc/passwd-`, `/etc/group-` and so on. Remember that detail; it matters in Prisha's recovery.

> Most usermod accidents are not about rare flags. They are about -G without -a.

---

## 2. The Group Flags and the -a Trap

There are two ways to give a user a supplementary group, and they behave very differently.

![Comparison under a black header showing Prisha before the change, in groups sudo and devops. Left branch, in grey: usermod -G docker replaces the whole list, and after it Prisha is in docker only and sudo is lost. Right branch, in yellow: usermod -aG docker appends to the list, and after it Prisha is in sudo, devops and docker, shown in black.](../images/linux-usermod/1796021505098-859581251.png)

*-G sets the exact list. -aG adds to it.*

```bash
id prisha
sudo usermod -G docker prisha
id prisha
```

*What the teammate's loop did on each server. The output below is from one of the Ubuntu 24.04 servers.*

```plaintext
uid=1002(prisha) gid=1002(prisha) groups=1002(prisha),27(sudo),2001(devops)
uid=1002(prisha) gid=1002(prisha) groups=1002(prisha),988(docker)
```

```bash
sudo usermod -aG sudo,devops,docker prisha
id prisha
```

*`-a` means append. It only works together with `-G`. The list is comma separated with no spaces.*

```plaintext
uid=1002(prisha) gid=1002(prisha) groups=1002(prisha),27(sudo),988(docker),2001(devops)
```

To take a user out of one group, use `sudo gpasswd -d prisha docker`. Newer shadow versions, including the one on Ubuntu 24.04, also accept `usermod -rG docker prisha`, but `gpasswd -d` works on every distribution, so it is the safer habit.

`-g` is a different flag: it changes the *primary* group stored in `/etc/passwd`. The old primary group is not added as a supplementary group, so think before using it.

> **Note**
> 
> Group changes apply to new sessions only. After any `-aG`, the user must log in again or restart the service that needs the new group.

---

## 3. Everyday Changes: Shell, Comment and Expiry

| Flag | Example | What it changes |
|---|---|---|
| -aG | -aG docker | Adds supplementary groups, keeps the rest |
| -G | -G docker,devops | Replaces the full supplementary list |
| -g | -g platform | Primary group in /etc/passwd |
| -s | -s /bin/bash | Login shell |
| -c | -c "Ravi Kumar, Platform" | Comment, or GECOS field |
| -e | -e 2027-06-30 | Account expiry date; -e "" removes it |
| -l | -l ravik | Login name |
| -d with -m | -d /home/ravik -m | Home path, and moves the files there |
| -u | -u 2205 | UID, and fixes ownership inside the home |
| -L and -U | -L | Locks or unlocks the password |

A typical clean up after the `useradd` trap from the last topic: a contractor got `/bin/sh` and no end date.

```bash
sudo usermod -s /bin/bash -c "Ravi Kumar, Platform" -e 2027-06-30 ravi
getent passwd ravi
sudo chage -l ravi | grep 'Account expires'
```

```plaintext
ravi:x:2105:2105:Ravi Kumar, Platform:/home/ravi:/bin/bash
Account expires						: Jun 30, 2027
```

Several flags can go in one command. `usermod` applies them together, so the account is never half changed.

---

## 4. Renaming a User and Moving the Home

A user called `ravi` asks to be `ravik` because a second Ravi joined. A rename touches three things: the login name, the matching private group and the home folder.

```bash
sudo usermod -l ravik ravi
sudo groupmod -n ravik ravi
sudo usermod -d /home/ravik -m ravik
getent passwd ravik
```

*`-l` renames the login only. `groupmod -n` renames the private group. `-d` with `-m` sets the new path and moves the contents.*

```plaintext
ravik:x:2105:2105:Ravi Kumar, Platform:/home/ravik:/bin/bash
```

The UID stays 2105, so every file the user owns stays theirs. If the user is logged in, usermod refuses, because moving a home or renaming under a running shell breaks things.

```plaintext
usermod: user ravi is currently used by process 41873
```

*What you see when the user still has a session. Ask them to log out, or end the session first.*

---

## 5. Changing a UID Safely

Sometimes UIDs must change, for example to match the shared UID list across servers. `usermod -u` updates `/etc/passwd` and re-owns files inside the home folder. Files anywhere else keep the old number and show up as orphans.

```bash
sudo usermod -u 2205 ravik
sudo find / -xdev -uid 2105 -ls 2>/dev/null | head -3
sudo find / -xdev -uid 2105 -exec chown -h 2205 {} +
```

*`-xdev` keeps find on one file system, so it does not crawl /proc or NFS mounts. `chown -h` changes symlinks themselves, not their targets.*

```plaintext
  1311842      4 drwxr-xr-x   3 2105     ravik        4096 Nov 18 14:02 /srv/reports
  1311850    112 -rw-r--r--   1 2105     ravik      113204 Nov 29 09:40 /srv/reports/daily.csv
  1048790      4 -rw-------   1 2105     crontab       210 Nov 12 18:21 /var/spool/cron/crontabs/ravik
```

The owner column shows the bare number 2105 because no account has that UID any more. After the `chown`, those files belong to ravik again. Do this when the user has no running processes, and run the same find on every mounted file system that matters.

---

## 6. Locking and Unlocking Accounts

When someone leaves or a key may have leaked, you often want to switch an account off without deleting it. This is where many people get a false sense of safety.

![Two ways to lock an account under a black header, shown as two columns. Left column: usermod -L puts an exclamation mark before the password hash, so password login is blocked, but SSH key login can still work, shown in grey. Right column: usermod -e 1, highlighted in yellow, expires the account, so the PAM account check refuses every login, and keys are blocked too, so the account is truly off, shown in black.](../images/linux-usermod/1796021505735-610340540.png)

*-L only blocks passwords. Expiring the account blocks keys too.*

```bash
sudo usermod -L -e 1 arjun
sudo grep '^arjun:' /etc/shadow | cut -c1-24
sudo chage -l arjun | grep 'Account expires'
```

*`-L` adds ! before the hash. `-e 1` sets the expiry to day 1, which is 2 January 1970, so the account is already expired.*

```plaintext
arjun:!$y$j9T$Qw8ZkJ2vLp
Account expires						: Jan 02, 1970
```

The usermod man page itself says that to lock the account and not only password access, you should also set the expiry to 1. With the default `UsePAM yes` on Ubuntu, sshd asks PAM about the account, PAM sees it is expired, and even a valid key is refused. To turn it back on:

```bash
sudo usermod -U -e "" arjun
```

*`-U` removes the ! and `-e ""` clears the expiry date.*

---

## 7. Prisha's Recovery, Done Properly

Prisha first needed admin rights back. The servers had the AWS Systems Manager agent installed, so a Session Manager session opened as `ssm-user`, which gets sudo rights by default. Then came the real question: which groups had each person lost?

```bash
sudo diff /etc/group- /etc/group
```

```plaintext
27c27
< docker:x:988:deploy,prisha,arjun
---
> docker:x:988:deploy,prisha,arjun,sana
39c39
< devops:x:2001:sana
---
> devops:x:2001:
```

The backup only showed the change made for `sana`, the last name in the loop. Each usermod run overwrites `/etc/group-`, so after three runs it holds just one step back. Prisha stopped trusting it and used the source of truth instead: the access list kept in Git.

```bash
#!/usr/bin/env bash
set -euo pipefail

list="${1:?usage: restore-groups.sh FILE}"

while IFS=: read -r user groups; do
  [[ -z "$user" || "$user" == \#* ]] && continue
  usermod -aG "$groups" "$user"
  echo "$user: $(id -nG "$user")"
done < "$list"
```

*restore-groups.sh: reads lines like `prisha:sudo,devops,docker` and appends the groups. It passes shellcheck.*

```plaintext
prisha: prisha sudo docker devops
arjun: arjun sudo docker devops
sana: sana docker devops
```

1. **Get back in:** a Session Manager session as ssm-user, not a reboot.
2. **Check the damage:** `id` for each of the three users on one server.
3. **Do not trust the one step backup:** compare it, but restore from the list in Git.
4. **Restore with -aG:** run restore-groups.sh as root on all 12 servers.
5. **Fresh sessions:** log out and back in, then `sudo -v` to confirm.
6. **Prevent it:** group changes now go through the Ansible user module with `append: true`.

> 💡 **What changed**
> 
> The tool was the same, but every group change now appends instead of replacing, and Git holds the real list of who belongs where. The settlement restart that took 35 minutes would now take two.

---

## 8. Common Myths

**✅ Pros**

- Reality: -G replaces the whole list; only -aG adds to it.
- Reality: -L blocks passwords only; add -e 1 to stop key logins too.
- Reality: -u re-owns files in the home only; find and chown the rest.
- Reality: usermod -l renames the login, not the group or home folder.

**❌ Cons**

- Myth: usermod -G docker just adds docker.
- Myth: usermod -L fully disables an account.
- Myth: changing a UID fixes every file the user owns.
- Myth: renaming a user renames everything about them.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| usermod -G without -a | User silently loses sudo and other groups | Always use -aG to add |
| Locking with -L only | SSH keys still let the person in | Use -L -e 1, and remove keys if needed |
| Changing a UID while logged in | usermod refuses, or files end up mixed | End sessions first, then find and chown |
| Using -d without -m | Path changes but files stay in the old folder | Pass -d NEWPATH -m together |
| Trusting /etc/group- after a loop | It holds only the state before the last run | Keep access lists in Git and restore from them |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you add a user to a group? | usermod -aG group user, and why -G alone is dangerous |
| User added to docker but still denied? | New sessions only; log in again or restart the service |
| How do you disable an account without deleting it? | usermod -L -e 1, plus checking authorized_keys |
| How do you rename a user fully? | usermod -l, groupmod -n, usermod -d -m |
| What happens to files when a UID changes? | Home re-owned; others need find -uid and chown |

#### A weak answer and a strong one

> usermod modifies users. To add a group I run usermod -G groupname user.

> usermod changes an existing account in passwd, shadow and group. For groups I always use -aG, because -G replaces the list and can drop sudo. To switch someone off I use -L with -e 1, since -L alone still allows SSH keys. When changing a UID I run find with -uid and chown for files outside the home. I once restored sudo on 12 servers after a -G loop, using our access list in Git.

The strong answer names the trap, gives safe patterns and backs them with a real incident.

---

## 11. Try This Today

Use a free Ubuntu VM, WSL or a free tier cloud instance. It takes about 15 minutes.

- **Set up:** `sudo useradd -m -s /bin/bash -G sudo,adm lab1`, then `id lab1`.
- **See the trap:** `sudo usermod -G users lab1`, then `id lab1` and notice sudo and adm are gone.
- **Fix it:** `sudo usermod -aG sudo,adm lab1` and check with `id`.
- **Lock properly:** `sudo usermod -L -e 1 lab1`, then `sudo chage -l lab1`; unlock with `sudo usermod -U -e "" lab1`.
- **Clean up:** `sudo userdel -r lab1`.

---

## 12. Key Takeaways

- usermod changes existing accounts and prints nothing on success.
- -G replaces the supplementary list; always use -aG to add a group.
- Rename with -l, groupmod -n and -d -m; change UIDs with -u plus find and chown.
- -L blocks passwords only; -L -e 1 switches the account off, keys included.
- Keep access lists in Git, because /etc/group- only holds one step back.
- Next up is **userdel**, which removes accounts for good, and shows how to clean up home folders, mail spools, cron jobs and leftover files safely.
