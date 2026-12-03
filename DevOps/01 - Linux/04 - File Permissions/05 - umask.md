# umask

*Linux › File Permissions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-umask

Laksh was the only DevOps engineer at a direct to consumer clothing brand in Pune. The storefront ran on two Ubuntu servers behind a load balancer, and a small Bash script called `deploy.sh` unpacked every new release into `/var/www/shop`, where nginx served about 3,400 static files: product images, CSS and JavaScript bundles. Deploys took under a minute and nobody thought about them.

After a security review, a teammate added one line to the top of the script: `umask 077`. The goal was sensible. The release also wrote a `.env` file with payment keys, and the reviewer wanted it private. The next deploy went out at 7:40 PM, right in the evening sale. Within seconds the pages rendered by the Node app came out with no styles and no photos, and nginx logged thousands of *403 Forbidden* errors. For 25 minutes customers saw unstyled pages with no product photos, and the team later estimated about ₹4 lakh in missed orders.

Nothing in the code had changed. The files were all there. They simply had the wrong permissions, because one small setting decides the permissions of every new file a process creates. That setting is the **umask**, and by the end of this topic Laksh's deploy will be both secure and working.

![Map of this topic. At the top is umask in a black box. Below it, inside a dashed box, are six parts: the mask idea, the bits it takes away. The real math, clear bits and never subtract. Read and set it, umask and umask -S. Where it comes from, login.defs, shells and systemd. Laksh's broken deploy, 3,400 files nginx could not read. And interview questions, what they really ask.](../images/linux-umask/1796020677947-555898377.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What umask Actually Is

> 💡 **In one line**
> 
> umask is a per process setting that lists the permission bits Linux must remove from every new file and directory that process creates, so new files start with safe permissions without anyone running chmod.

When a program creates a file, it asks the kernel for a mode. Tools like `touch`, editors and `tar` usually ask for `0666` (read and write for everyone) on files and `0777` on directories. The kernel then removes every bit that is switched on in the process umask. Whatever survives becomes the real permission.

Three facts carry most of the weight:

- **It is a mask:** it only takes bits away. It can never add a permission that the program did not ask for.
- **It is per process:** every process has its own umask, and child processes inherit it from their parent.
- **It is only for new files:** changing the umask never touches files that already exist. For those you use `chmod`.

That is why new regular files are not executable by default. The program never asked for the execute bit.

---

## 2. The Math: Clearing Bits, Not Subtracting

Each digit in a umask matches one digit in a permission: owner, group and others. A 1 bit in the mask means "remove this permission". The kernel computes `requested AND NOT umask`.

![How a umask of 0022 shapes new files and directories. A new file where the program asks for 0666 and a new directory where the program asks for 0777 both pass through the umask 0022 box, highlighted in yellow, which clears write for group and others. The results are a file created as 0644, rw-r--r--, and a directory created as 0755, rwxr-xr-x.](../images/linux-umask/1796020679078-780857822.png)

*The same mask gives different results for files and directories because they start from different requests.*

With the common umask `0022`, files become `0644` and directories become `0755`. Here are the values you will meet at work:

| umask | New file | New directory | Where you see it |
|---|---|---|---|
| 0022 | 644 rw-r--r-- | 755 rwxr-xr-x | Root shells and the default for systemd services |
| 0002 | 664 rw-rw-r-- | 775 rwxrwxr-x | Normal users on Ubuntu and RHEL with user private groups |
| 0027 | 640 rw-r----- | 750 rwxr-x--- | App servers where only one group should read files |
| 0007 | 660 rw-rw---- | 770 rwxrwx--- | Shared team folders, nothing for others |
| 0077 | 600 rw------- | 700 rwx------ | Private keys, secrets, personal home folders |

#### Why subtraction gives wrong answers

Beginners often say "666 minus 022 is 644". It works for 022 by luck. Try a umask of `0033`. Subtraction says 666 minus 033 is 633. The real answer is `644`, because the umask can only clear bits that are set. The group digit 6 is `rw-` and the mask 3 is `-wx`. Clearing write leaves `r--`, which is 4. The execute bit was never there, so there is nothing to clear.

```bash
umask 0033
touch test.txt
stat -c '%a %n' test.txt
```

*`stat -c '%a'` prints the mode in octal, which makes checking umask results quick.*

```plaintext
644 test.txt
```

---

## 3. Reading and Setting umask

`umask` is a shell builtin, not a separate program. It has to be, because it changes the shell's own process. The outputs below are from an Ubuntu 24.04 server; your user names will differ.

```bash
umask
umask -S
```

*Plain `umask` prints the octal mask. `-S` prints the permissions that will be kept, in symbolic form.*

```plaintext
0002
u=rwx,g=rwx,o=rx
```

This is a normal login user. Ubuntu gives normal users `0002` because each user has a private group with the same name, so group write is harmless. Switch to root and you see the stricter value:

```bash
sudo -i
umask
umask -S
```

```plaintext
0022
u=rwx,g=rx,o=rx
```

#### Changing it for the current shell

```bash
umask 027
mkdir reports
touch reports/daily.csv
ls -ld reports reports/daily.csv
```

*Octal form. The new mask applies only to this shell and anything it starts.*

```plaintext
drwxr-x--- 2 laksh laksh 4096 Nov 18 19:52 reports
-rw-r----- 1 laksh laksh    0 Nov 18 19:52 reports/daily.csv
```

```bash
umask u=rwx,g=rx,o=
```

*Symbolic form. Here you list what to keep, and the shell works out the mask. This sets 0027.*

A change made with `umask` in a terminal disappears when you log out. To make it stick for one user, put the line in `~/.bashrc` or `~/.profile`.

---

## 4. Where the Default umask Comes From

Since the umask is inherited, the value you see is decided by the chain of processes that started your shell.

![Where a process gets its umask. First row from left to right: systemd, where services get 0022. sshd and pam_umask, which read /etc/login.defs. Your shell, highlighted in yellow, where the profile may override it. Second row: child processes such as tar, git and cp inherit it, and new files, shown in black, have the mask bits removed.](../images/linux-umask/1796020679638-57242665.png)

*Each process passes its umask to the processes it starts, unless something sets a new one on the way.*

- **/etc/login.defs:** the `UMASK` line sets the system wide default for login sessions. On Ubuntu it is `022`, and with `USERGROUPS_ENAB yes` normal users get the group bits relaxed to `002`.
- **pam_umask:** the PAM module that applies that value when you log in through SSH or a console. On Ubuntu it is listed in `/etc/pam.d/common-session`.
- **Shell start up files:** `/etc/profile`, `~/.profile` and `~/.bashrc` can run their own `umask` command and win, because they run later.
- **systemd services:** a service does not log in, so it never reads login.defs. It uses `UMask=` from its unit file, and the default for system services is `0022`.
- **sudo:** by default sudo runs commands with the union of your umask and `0022`, so a command under sudo is never less strict than either.

```bash
grep -E '^(UMASK|USERGROUPS_ENAB)' /etc/login.defs
pgrep -o nginx
grep Umask /proc/1187/status
```

*The last line reads the umask of a running process straight from the kernel. Use the PID that `pgrep` printed.*

```plaintext
UMASK		022
USERGROUPS_ENAB yes
1187
Umask:	0022
```

> **Note**
> 
> Containers follow the same rule. A process inside a Docker container usually starts with 0022 from the runtime. If your image needs a different value, set it in the entrypoint script, because the Dockerfile has no umask instruction.

---

## 5. umask in Scripts and Services

Most production files are not created by a human typing in a terminal. They come from deploy scripts, cron jobs and services, so that is where umask matters most.

#### Setting it for a systemd service

```bash
sudo systemctl edit invoice-worker
```

*Opens a drop in override file for the service in your editor.*

```plaintext
[Service]
UMask=0027
```

*The override content. Every file this service creates will now be 640 and every directory 750.*

```bash
sudo systemctl restart invoice-worker
systemctl show -p UMask invoice-worker
```

```plaintext
UMask=0027
```

#### Explicit modes beat clever masks

The umask is a safe baseline for everything. For the few files that must be stricter, such as secrets and keys, set the mode explicitly when you create them. Tools like `install -m` and `mkdir -m` set the exact mode you give them, so the umask does not decide the result.

```bash
install -m 600 /etc/shop/env.production /var/www/shop/current/.env
mkdir -m 700 /home/deploy/backups
```

*Both commands create the target with exactly the mode you ask for.*

---

## 6. Laksh's Deploy, Fixed Properly

Back to the evening sale. Laksh looked at one image file on the server and saw the problem in seconds.

```bash
ls -l /var/www/shop/current/static/css/main.css
```

```plaintext
-rw------- 1 deploy deploy 48213 Nov 18 19:40 /var/www/shop/current/static/css/main.css
```

The script ran as the `deploy` user with `umask 077`. When a normal user extracts an archive, GNU tar applies the umask to every file. So all 3,400 files became `600` and every directory `700`. nginx workers run as `www-data`, which could not read a single one. The fix took four steps.

1. **Stop the bleeding:** fix the live release with `find`, directories to 750 and files to 640.
2. **Give nginx group access:** `sudo usermod -aG deploy www-data`, then restart nginx so the workers pick up the new group.
3. **Use a sane mask:** change the script to `umask 027`, so files are readable by the owner and group only.
4. **Lock down the secret explicitly:** write the `.env` file with `install -m 600` instead of relying on the mask.
5. **Verify as the real reader:** test file access as `www-data` before calling it done.

```bash
sudo find /var/www/shop/current/ -type d -exec chmod 750 {} +
sudo find /var/www/shop/current/ -type f -exec chmod 640 {} +
sudo usermod -aG deploy www-data
sudo systemctl restart nginx
sudo -u www-data test -r /var/www/shop/current/static/css/main.css && echo readable
```

*The trailing slash makes find follow the `current` symlink into the real release folder.*

```plaintext
readable
```

The new deploy script keeps the security goal and drops the outage:

```bash
#!/usr/bin/env bash
set -euo pipefail
umask 027
release="/var/www/shop/releases/$(date +%Y%m%d%H%M%S)"
mkdir -p "$release"
tar -xzf /tmp/shop-build.tar.gz -C "$release"
install -m 600 /etc/shop/env.production "$release/.env"
ln -sfn "$release" /var/www/shop/current
echo "deployed $release"
```

*deploy.sh after the fix. Static files come out as 640, readable by the deploy group that now includes www-data. The secret stays at 600.*

> 💡 **What changed**
> 
> The teammate was right that the secret needed protecting. The mistake was using a process wide mask to protect one file. A good umask is the safe default for everything, and explicit modes handle the exceptions.

---

## 7. Common Myths

**✅ Pros**

- Reality: umask only removes bits, so it can never make a file more open than the program asked for.
- Reality: changing umask affects only files created after the change.
- Reality: services ignore your shell settings and use their own UMask from systemd.
- Reality: the result comes from clearing bits, which only matches subtraction for some values.

**❌ Cons**

- Myth: setting umask 000 makes new files executable.
- Myth: running umask 077 secures files that already exist.
- Myth: adding umask to ~/.bashrc changes it for every service on the server.
- Myth: you can always find the result by subtracting the umask from 666.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting umask 077 in a deploy script | Web servers and other readers lose access to every new file | Use 027 with a shared group and set strict modes only on secrets |
| Subtracting digits to find the result | Wrong answers for masks like 033 or 011 | Clear bits: requested AND NOT umask |
| Expecting umask to fix old files | Existing files keep their old permissions | Use chmod or find with chmod for files already created |
| Setting umask in ~/.bashrc for a service | The service never reads it and keeps 0022 | Set UMask= in the systemd unit or a drop in |
| Using 000 to fix access problems | Every new file becomes world writable | Fix ownership and groups, then keep a safe mask |

---

## 9. Interview Questions on This Topic

umask comes up as a quick Linux check, often with a tricky calculation.

| Question | What a strong answer includes |
|---|---|
| What is umask? | Per process mask of bits removed from new files and directories, inherited by children |
| With umask 022, what are new file and directory modes? | 644 and 755, because files start from 666 and directories from 777 |
| What does umask 033 give for a new file? | 644, not 633, because bits are cleared rather than subtracted |
| Why are new files not executable by default? | Programs request 666 for files, so execute was never asked for |
| How do you set umask for a service? | UMask= in the systemd unit, checked with systemctl show or /proc/PID/status |

#### A weak answer and a strong one

> umask is the default permission for files. You subtract it from 777 to get the permission.

> umask is a per process mask of permission bits that the kernel removes from every new file and directory. Programs usually request 666 for files and 777 for directories, so 022 gives 644 and 755. It clears bits, so 033 gives 644, not 633. It is inherited, so services get it from systemd UMask, not from my bashrc. I once fixed a deploy where umask 077 made 3,400 static files unreadable to nginx; we moved to 027 with a shared group and set the secret file explicitly to 600.

The strong answer gets the math right, explains inheritance and ends with a real incident.

---

## 10. Try This Today

This takes about 15 minutes on WSL, a Multipass VM or a free tier Ubuntu instance.

- **Check your starting point:** run `umask` and `umask -S` as your normal user and again after `sudo -i`. Note why they differ.
- **Predict, then test:** for masks 022, 027, 077 and 033, write down the file and directory modes you expect, then set each one, create a file and a folder, and check with `stat -c '%a %n'`.
- **Inspect a service:** run `grep Umask /proc/$(pgrep -o sshd)/status` and compare it with your shell.
- **Break and fix:** create a folder of files with `umask 077`, then make it readable for a group using `find` with `chmod`.

---

## 11. Key Takeaways

- umask lists the permission bits removed from every new file and directory a process creates.
- Files usually start from 666 and directories from 777, so 022 gives 644 and 755.
- The result comes from clearing bits, not subtraction, so 033 still gives 644 for files.
- umask is per process and inherited; services use systemd UMask, logins use login.defs and pam_umask.
- Use a sensible mask as the baseline and explicit modes with install -m for secrets.
- Next up is **SUID**, which explains how programs like passwd run with their owner's privileges and why that bit needs careful auditing.
