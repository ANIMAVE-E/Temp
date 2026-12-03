# chmod

*Linux › File Permissions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-chmod

Mira was six months into a DevOps role at an edtech company in Pune. Results for a national mock test were due at 9 PM on a Sunday, and about 12,000 students were refreshing the page. At 8:52 PM the release pipeline failed with one line: `./deploy.sh: Permission denied`. A developer had edited the script on a Windows laptop, and the file had lost its execute bit on the way into Git.

A senior engineer on the call had a quick fix. They logged in to all four web servers and ran `sudo chmod -R 777 /var/www/app`. The deploy went through 40 minutes late, everyone went to sleep, and nobody thought about it again. Two weeks later a security scan flagged 18,240 world writable files, including the `.env` file holding the database password, readable by every user and process on those servers. Mira was asked to clean it up and to make sure it never happened again. Mira had used chmod before but never really understood it.

![Map of this topic. A black header node reads chmod and points to a dashed box with six parts: Permission bits, r, w and x for three groups. Symbolic mode, u+x, g-w and o=. Numeric mode, 755, 644 and 600. Recursive changes with -R, capital X and find. Special bits, setuid, setgid and sticky. And interview questions, what they really ask.](../images/linux-chmod/1796020659924-706662501.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What chmod Actually Does

> 💡 **In one line**
> 
> chmod (change mode) sets the read, write and execute permissions on a file or directory for three classes of users: the owner, the group and everyone else.

Every file on Linux carries a small set of permission bits stored in its inode. The kernel checks those bits every time a process tries to open, write or run the file. `chmod` is the command that changes them. Only the file's owner or root can run chmod on a file; anyone else gets `Operation not permitted`.

Before you change permissions, read them. On an Ubuntu 24.04 server the output looks like this; your dates and sizes will differ.

```bash
ls -l deploy.sh
stat -c '%a %A %U:%G %n' deploy.sh
```

*`ls -l` shows the mode as letters. `stat -c` prints the octal number, the letters, the owner and group, and the name.*

```plaintext
-rw-r--r-- 1 mira devops 1843 Nov 28 20:41 deploy.sh
644 -rw-r--r-- mira:devops deploy.sh
```

- **First character:** the file type: `-` for a regular file, `d` for a directory, `l` for a symlink.
- **Next three:** the owner's permissions, here `rw-`: read and write, no execute.
- **Next three:** the group's permissions, here `r--`: read only.
- **Last three:** everyone else, called others, also `r--`.

That missing `x` in the owner's slot is exactly why Mira's pipeline failed.

---

## 2. Symbolic Mode: Who, How and What

Symbolic mode is the readable way to change one thing without touching the rest. Each change has three parts: who (`u` user or owner, `g` group, `o` others, `a` all), an operator (`+` add, `-` remove, `=` set exactly) and the permissions (`r`, `w`, `x`).

```bash
chmod u+x deploy.sh
chmod g-w,o-rwx config.yml
chmod o= secrets.env
chmod a+r README.md
chmod -v u+x deploy.sh
```

*Add execute for the owner. Remove write from the group and everything from others in one go. Set others to nothing. Give read to all. `-v` prints what changed.*

```plaintext
mode of 'deploy.sh' retained as 0744 (rwxr--r--)
```

The last command printed *retained* because the first line had already added the execute bit. On a fresh 644 file, `chmod -v u+x` prints `mode of 'deploy.sh' changed from 0644 (rw-r--r--) to 0744 (rwxr--r--)`. Use `-c` instead of `-v` to print only real changes, which keeps output short on big trees.

> **Note**
> 
> chmod +x with no letter before the plus applies to everyone, filtered by your umask. With the usual umask of 022, that means execute for the owner, group and others. Write u+x when you mean only the owner.

---

## 3. Numeric Mode: 755, 644 and Friends

Numeric (octal) mode sets all nine bits at once. Each class gets one digit, built by adding read = 4, write = 2 and execute = 1.

![A black header reads chmod 754 deploy.sh. Below it, three boxes in a row: Owner gets 7, which is 4 plus 2 plus 1, so rwx, highlighted in yellow. Group gets 5, which is 4 plus 1, so r-x. Others get 4, which is r with dashes. A black box at the bottom shows what ls -l prints: -rwxr-xr--.](../images/linux-chmod/1796020660511-291893085.png)

*Each digit is the sum of read 4, write 2 and execute 1, for owner, group and others in that order.*

| Mode | Letters | Typical use |
|---|---|---|
| 755 | rwxr-xr-x | Directories and scripts everyone may run |
| 644 | rw-r--r-- | Normal files such as HTML, code and config |
| 600 | rw------- | SSH private keys, personal secrets |
| 640 | rw-r----- | App config the app's group must read |
| 700 | rwx------ | Private directories such as ~/.ssh |
| 400 | r-------- | Read only keys, such as AWS .pem files |
| 775 | rwxrwxr-x | Shared team directories |
| 777 | rwxrwxrwx | Almost never on a server |

Numeric mode replaces everything, so it is best when you know the exact final state. Symbolic mode is better when you want to change one bit and leave the rest alone.

---

## 4. How the Kernel Checks Permissions

When a process touches a file, the kernel picks exactly one class for it and checks only that class's bits. It does not add them up.

![Permission check flow in two rows. First row: a process runs ./deploy.sh as user mira in group devops. Next, is mira the owner? If yes, only the owner bits are used, highlighted in yellow. Next, is the process in the file's group? If yes, only the group bits are used. Second row: if neither, the other bits are used. Finally a black box asks whether the needed bit is set: allow, otherwise Permission denied.](../images/linux-chmod/1796020661165-118844017.png)

*The kernel picks one class, owner first, then group, then others, and checks only that class.*

> 💡 **Why this surprises people**
> 
> If a file is mode 074 and you own it, you cannot read it, even though your group and everyone else can. The owner class matched first, and the owner bits are empty. The kernel never falls through to the group bits.

Root is special. Root skips the read and write checks, but to run a regular file root still needs at least one execute bit set somewhere. On directories the three letters mean different things:

| Bit | On a file | On a directory |
|---|---|---|
| r | Read the contents | List the names inside (ls) |
| w | Change the contents | Create, delete or rename entries (needs x too) |
| x | Run it as a program | Enter it with cd and reach files inside |

This is why deleting a file depends on the directory's permissions, not the file's. A read only file in a directory you can write to can still be deleted.

---

## 5. Recursive Changes Without Breaking Things

`chmod -R` applies a mode to a directory and everything under it. It is also the flag behind most permission disasters, because files and directories usually need different modes.

```bash
sudo chmod -R u=rwX,go=rX /var/www/site
find /var/www/app -type f -perm -0002 | wc -l
```

*Capital `X` adds execute only to directories and to files that already have execute for someone. The `find` line counts world writable files.*

```plaintext
18240
```

Capital X is great on a clean tree. On Mira's servers it would not help, because after `777` every file already had execute, so X would keep it everywhere. The reliable fix is `find`, which treats files and directories separately:

```bash
sudo find /var/www/app -type d -exec chmod 755 {} +
sudo find /var/www/app -type f -exec chmod 644 {} +
```

*Directories get 755 so they can be entered. Files get 644. The `+` passes many paths to one chmod call, which is much faster than `\;` on 18,000 files.*

---

## 6. Special Bits: setuid, setgid and Sticky

A fourth octal digit, written in front, holds three special bits: setuid = 4, setgid = 2, sticky = 1.

```bash
ls -l /usr/bin/passwd
ls -ld /tmp
sudo chmod 2775 /srv/shared
ls -ld /srv/shared
```

*Look at the `s` and `t` letters in the output. On Ubuntu 24.04 it looks like this; sizes and dates will differ.*

```plaintext
-rwsr-xr-x 1 root root 64152 May 30  2024 /usr/bin/passwd
drwxrwxrwt 14 root root 4096 Nov 30 09:12 /tmp
drwxrwsr-x 2 mira devops 4096 Nov 30 09:15 /srv/shared
```

- **setuid (4, u+s):** a program runs with its owner's rights. `passwd` runs as root so it can update `/etc/shadow`. Linux ignores setuid on shell scripts.
- **setgid (2, g+s):** on a directory, new files inherit the directory's group. Perfect for shared team folders.
- **Sticky (1, +t):** on a directory, only a file's owner (or root) can delete it, even if others can write there. That is why `/tmp` is 1777.

A capital `S` or `T` means the special bit is set but the execute bit under it is not, which is usually a mistake.

---

## 7. chmod in Pipelines, Images and Playbooks

In DevOps you set permissions far more often in Git, Dockerfiles and Ansible than by hand on a server.

#### Git stores only the execute bit

```bash
git ls-files -s deploy.sh
git update-index --chmod=+x deploy.sh
git ls-files -s deploy.sh
```

*Git records each file as 100644 or 100755. Windows file systems have no execute bit, so set it in the index directly and commit.*

```plaintext
100644 8c1f4e2b7a90d3c5e61f2a4b9d07e3c18a5f6b21 0	deploy.sh
100755 8c1f4e2b7a90d3c5e61f2a4b9d07e3c18a5f6b21 0	deploy.sh
```

#### Set the mode while copying into an image

```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt
COPY --chmod=755 entrypoint.sh /usr/local/bin/entrypoint.sh
COPY --chmod=644 app.py ./
USER 10001
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
```

*`COPY --chmod` works with BuildKit, the default builder in current Docker. It avoids an extra `RUN chmod` layer.*

#### Declare modes in Ansible

```yaml
- name: Set safe permissions on the app
  hosts: web
  become: true
  tasks:
    - name: Make the deploy script executable
      ansible.builtin.file:
        path: /var/www/app/bin/deploy.sh
        mode: "0755"

    - name: Protect the env file
      ansible.builtin.file:
        path: /var/www/app/.env
        owner: deploy
        group: www-data
        mode: "0640"
```

*Always quote the mode with a leading zero. An unquoted 755 is read as the decimal number 755, which gives a strange mode.*

#### SSH keys must be private

```bash
ssh -i deploy-key.pem ubuntu@13.233.41.7
```

```plaintext
@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
@         WARNING: UNPROTECTED PRIVATE KEY FILE!          @
@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
Permissions 0644 for 'deploy-key.pem' are too open.
It is required that your private key files are NOT accessible by others.
This private key will be ignored.
Load key "deploy-key.pem": bad permissions
ubuntu@13.233.41.7: Permission denied (publickey).
```

The fix is `chmod 600 deploy-key.pem` (or 400), and `chmod 700 ~/.ssh` for the folder.

---

## 8. Mira's Release Night, Fixed Properly

Here is how Mira cleaned up the four servers and stopped the problem coming back.

1. **Read the error:** the GitHub Actions log showed `Permission denied` and `Process completed with exit code 126`, which means the file was found but could not be run.
2. **Fix the source:** `git ls-files -s deploy.sh` showed 100644, so Mira ran `git update-index --chmod=+x deploy.sh` and committed.
3. **Measure the damage:** `find -perm -0002` counted 18,240 world writable files on each server.
4. **Reset the tree:** directories to 755, files to 644, scripts in `bin/` to 755 and `.env` to 640.
5. **Rotate the secret:** the database password had been readable by everyone, so it was changed too.
6. **Make it permanent:** the same modes went into the Ansible playbook so every new server gets them.

```bash
#!/usr/bin/env bash
set -euo pipefail

APP_DIR="${1:-/var/www/app}"

find "$APP_DIR" -type d -exec chmod 755 {} +
find "$APP_DIR" -type f -exec chmod 644 {} +
find "$APP_DIR/bin" -type f -name '*.sh' -exec chmod 755 {} +
chmod 640 "$APP_DIR/.env"

echo "World writable files left: $(find "$APP_DIR" -perm -0002 -type f | wc -l)"
stat -c '%a %n' "$APP_DIR/bin/deploy.sh" "$APP_DIR/.env"
```

*fix-perms.sh, run with `sudo bash fix-perms.sh /var/www/app`. The order matters: files go to 644 first, then scripts get execute back.*

```plaintext
World writable files left: 0
755 /var/www/app/bin/deploy.sh
640 /var/www/app/.env
```

The next Sunday release ran at 8:55 PM and finished in four minutes. The security scan came back clean.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: 777 hides the real problem and opens the file to every user and process on the box.
- Reality: the kernel uses only one class, so an owner can be locked out while the group reads freely.
- Reality: deleting a file is controlled by the directory's w and x bits, not the file's.
- Reality: Git keeps the execute bit, so a script can be fixed once in the repo for every server.

**❌ Cons**

- Myth: chmod 777 is a harmless quick fix.
- Myth: permissions add up, so group access helps the owner too.
- Myth: a read only file cannot be deleted.
- Myth: file modes are a server thing and Git ignores them.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| chmod -R 755 on a whole app | Every file becomes executable | Use find with -type d and -type f |
| chmod -R 644 on a directory tree | Directories lose x and nobody can cd in | Give directories 755 or use capital X |
| SSH key left at 644 | ssh ignores the key and login fails | chmod 600 on the key, 700 on ~/.ssh |
| Unquoted mode: 755 in Ansible | Read as decimal, giving a wrong mode | Write mode: "0755" |
| Running chmod on a file you do not own | Operation not permitted | Use sudo, or fix ownership with chown |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does 750 mean? | Owner rwx, group r-x, others nothing, and where you would use it |
| Symbolic vs numeric mode? | Symbolic changes one bit; numeric sets all nine at once |
| What does x mean on a directory? | Permission to enter it and reach files inside |
| Why is /tmp 1777? | Everyone can write, but the sticky bit stops deleting others' files |
| A script fails with exit 126. Why? | Found but not executable: missing x bit, noexec mount or wrong interpreter |

#### A weak answer and a strong one

> If something gives Permission denied I just run chmod 777 on it and it works.

> I check the mode with stat first. Files usually get 644, directories 755, secrets 600 or 640. For a script that fails with exit 126, I add the execute bit with git update-index so the fix lives in the repo. I once cleaned up 18,000 world writable files with find, treating files and directories separately, and moved the modes into Ansible.

The strong answer shows the candidate reads before changing, knows sensible defaults and fixes the cause rather than the symptom.

---

## 11. Try This Today

Use WSL, a Multipass VM or a free tier Ubuntu instance. This takes about 15 minutes.

- **Create:** `mkdir lab && cd lab && printf '#!/bin/bash\necho hello\n' > hi.sh`, then run `./hi.sh` and read the error.
- **Fix it:** `chmod -v u+x hi.sh` and run it again.
- **Lock yourself out:** `chmod 074 hi.sh`, then try `cat hi.sh`. Explain why it fails, then restore it with `chmod 755 hi.sh`.
- **Directories:** `mkdir box && chmod 644 box`, then try `cd box`. Fix it with `chmod 755 box`.
- **Check:** run `stat -c '%a %A %n' *` and confirm every mode matches what you expect.

---

## 12. Key Takeaways

- chmod sets read, write and execute bits for the owner, the group and others.
- Symbolic mode (u+x, g-w, o=) changes one thing; numeric mode (755, 644, 600) sets everything at once.
- The kernel checks only one class: owner first, then group, then others.
- On directories, x means enter and w with x means create or delete entries.
- Use find to give files and directories different modes, and never fix errors with 777.
- Next up is **chown**, which changes who owns a file, the other half of every permission fix.
