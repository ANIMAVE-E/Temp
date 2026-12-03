# Permission Bits (rwx)

*Linux › File Permissions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-permission-bits-rwx

Veer was a junior SRE at a healthtech startup in Jaipur. On a Tuesday morning the marketing team was about to send an SMS to 40,000 patients with a link to a new clinic booking page. Veer had built the static site, copied it to the web server under `/home/veer/clinic-site`, pointed nginx at that folder and reloaded. Every file was there. Then the SMS went out, and every visitor got a plain white page that said **403 Forbidden**.

For 25 minutes Veer tried everything: reloading nginx, copying the files again, checking the domain. Finally, in panic, Veer ran `sudo chmod -R 777 /home/veer`. The page loaded instantly. The relief lasted until the security review the next morning, when the team lead opened the server, saw every file in Veer's home directory writable by every user, and asked a simple question: which one permission bit was actually missing? Veer could not answer. This lesson is that answer.

![Map of this topic. At the top is Permission Bits rwx in a black box. Below it six parts in two rows: reading ls -l, the ten characters. Files versus directories, same letters with a new meaning. Who gets which set, owner, group and others. Octal numbers such as 644, 755 and 600. Tracing a 403, namei -l on the path. And interview questions, what they really ask.](../images/linux-permission-bits-rwx/1796021144381-351564225.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Permission Bits Actually Are

> 💡 **In one line**
> 
> Every file and directory on Linux carries nine permission bits, read, write and execute for three classes of user (the owner, the group and everyone else), and the kernel checks them on every single access.

Linux is a multi user system. Even a server that only you log into has dozens of users: `root`, `www-data` for nginx, `postgres`, `systemd-network` and more. Every running process belongs to one of those users, and every file has an owner and a group. Permission bits are the rules that decide what each process may do with each file.

The three letters are **r** for read, **w** for write and **x** for execute. They are stored in the file's inode, next to its owner and size, and you see them at the start of every `ls -l` line.

> Most "Permission denied" errors are one missing letter on one part of the path.

---

## 2. Reading ls -l: The Ten Characters

```bash
ls -l ~/deploy.sh
```

```plaintext
-rwxr-x--- 1 veer devops 1843 Nov 30 10:20 /home/veer/deploy.sh
```

The first ten characters split into four parts: one for the type, then three groups of three.

![Decoding the string -rwxr-x---, in two rows. Top row: the first character, a dash, means a regular file. Then rwx means the owner, veer, has all three permissions. Then r-x means the group, devops, can read and run. Bottom row: three dashes mean others get nothing at all. Together that is octal 750: 7, then 5, then 0.](../images/linux-permission-bits-rwx/1796021145110-102840492.png)

*Type, then owner, group and others. A dash means that permission is off.*

| First character | Type | Where you meet it |
|---|---|---|
| - | Regular file | Scripts, configs, logs |
| d | Directory | /etc, /home/veer |
| l | Symbolic link | /etc/nginx/sites-enabled/default |
| c | Character device | /dev/null, /dev/tty |
| b | Block device | /dev/nvme0n1, /dev/sda |
| s, p | Socket, named pipe | /run/docker.sock |

Here are some real files on an Ubuntu 24.04 server. Your sizes and dates will differ.

```bash
ls -ld /etc/passwd /etc/shadow /home/veer /tmp
```

*-d shows the directory itself instead of its contents.*

```plaintext
-rw-r--r--  1 root root   1923 Nov 12 14:05 /etc/passwd
-rw-r-----  1 root shadow 1047 Nov 12 14:05 /etc/shadow
drwxr-x---  6 veer veer   4096 Nov 30 09:41 /home/veer
drwxrwxrwt 12 root root   4096 Nov 30 10:15 /tmp
```

- **/etc/passwd:** everyone can read the list of users, only root can change it.
- **/etc/shadow:** the password hashes. Root reads and writes, the shadow group reads, others get nothing.
- **/home/veer:** a directory. Veer has everything, the veer group can list and enter, others are locked out. Ubuntu has created home directories like this, mode 750, since release 21.04.
- **/tmp:** everyone can write. The final `t` is the sticky bit, which you will meet in a later topic.

---

## 3. Same Letters, Different Meaning: Files vs Directories

This is the part that catches almost everyone. A directory is just a special file that holds a list of names, so r, w and x mean something different on it.

| Bit | On a file | On a directory |
|---|---|---|
| r | Read the contents: cat, cp, open in an editor | List the names inside: ls |
| w | Change the contents: edit, append, truncate | Create, delete or rename entries (needs x too) |
| x | Run it as a program or script | Enter it and reach anything inside by name |

Three results follow from this table, and each one shows up in real incidents.

- **x on a directory is the key:** without it, nothing below that directory can be reached, whatever the files' own bits say. This is exactly what broke Veer's site.
- **Deleting is a directory permission:** you can delete a file you cannot even read, as long as you have w and x on the folder that holds it.
- **r without x is odd:** you can see names with `ls` but cannot open the files or see their details. `ls -l` prints question marks.

> **Note**
> 
> Scripts need both r and x for normal users, because the interpreter has to read the file. Compiled programs only need x.

---

## 4. Who Gets Which Set: The Check Order

The kernel does not add the three sets together. It picks exactly one set, in a fixed order, and uses only that.

![The permission check order, top to bottom. A process opens a file. First question: is the process root? If yes, read and write are allowed and the bits are mostly skipped. If no: does its user own the file? If yes, the owner bits only are used and the check stops there. If no: is it in the file's group? If yes, group bits only. If no, the others bits are used.](../images/linux-permission-bits-rwx/1796021145758-684287540.png)

*Exactly one set of three bits applies, chosen in this order.*

Two surprises come from this order. First, an owner can have *fewer* rights than everyone else. A file with mode `----r--r--` can be read by every user except its owner, because the owner match stops the check before others is ever looked at. Second, root skips read and write checks, but to run a file root still needs at least one x bit set somewhere.

```bash
id www-data
```

*Which user and groups does nginx run as on Ubuntu?*

```plaintext
uid=33(www-data) gid=33(www-data) groups=33(www-data)
```

www-data does not own Veer's files and is not in the veer group, so for every file and directory in `/home/veer` it gets the **others** bits. That single fact explains the 403.

---

## 5. Octal: Turning rwx Into Numbers

Each set of three bits is also written as one digit from 0 to 7: **r = 4**, **w = 2**, **x = 1**, added together. `rwx` is 4 + 2 + 1 = 7, `r-x` is 5 and `r--` is 4.

| Mode | Letters | Typical use |
|---|---|---|
| 644 | rw-r--r-- | Normal files: web pages, most configs |
| 755 | rwxr-xr-x | Directories and scripts everyone may run |
| 640 | rw-r----- | Configs with secrets that one group reads |
| 600 | rw------- | SSH private keys, .env files, kubeconfig |
| 700 | rwx------ | ~/.ssh and other private directories |
| 777 | rwxrwxrwx | Almost never correct on a server |

```bash
stat -c '%A %a %U:%G %n' /etc/passwd /etc/shadow /home/veer
```

*%A prints the letters, %a the octal number, %U and %G the owner and group.*

```plaintext
-rw-r--r-- 644 root:root /etc/passwd
-rw-r----- 640 root:shadow /etc/shadow
drwxr-x--- 750 veer:veer /home/veer
```

You will set these numbers with `chmod` in the next topic. For now, practise reading them until `750` instantly means "owner everything, group read and enter, others nothing".

---

## 6. Veer's 403, Traced and Fixed Properly

Here is how the team lead walked Veer through it the next morning, after putting `/home/veer` back to its original mode. First, confirm what nginx sees.

```bash
curl -I http://clinic.example.in/
sudo tail -n 1 /var/log/nginx/error.log
```

```plaintext
HTTP/1.1 403 Forbidden
Server: nginx/1.24.0 (Ubuntu)

2026/11/30 10:42:13 [error] 2141#2141: *37 "/home/veer/clinic-site/index.html" is forbidden (13: Permission denied), client: 10.0.1.25, server: clinic.example.in, request: "GET / HTTP/1.1", host: "clinic.example.in"
```

Error 13 is the kernel saying no. Now check every directory on the path, not just the file. `namei -l` prints the permissions of each part.

```bash
namei -l /home/veer/clinic-site/index.html
```

```plaintext
f: /home/veer/clinic-site/index.html
drwxr-xr-x root root /
drwxr-xr-x root root home
drwxr-x--- veer veer veer
drwxrwxr-x veer veer clinic-site
-rw-rw-r-- veer veer index.html
```

The file was readable by others (`r--` at the end). The folder was fine too. But `/home/veer` ends in `---`, so www-data had no x and could not even step into it. One missing bit on one directory.

```bash
sudo -u www-data cat /home/veer/clinic-site/index.html
```

*Test as the real service user instead of guessing.*

```plaintext
cat: /home/veer/clinic-site/index.html: Permission denied
```

1. **Keep home private:** `/home/veer` stays at 750, because nothing in a personal home folder should be served to the internet.
2. **Put the site where web content belongs:** `sudo cp -r /home/veer/clinic-site /var/www/clinic`. Because root makes the copy with its default settings, the new folders come out as 755 and the files as 644, owned by root.
3. **Point nginx at it:** change `root` in the site config to `/var/www/clinic`, then `sudo nginx -t && sudo systemctl reload nginx`.
4. **Verify the whole path:** `namei -l /var/www/clinic/index.html` shows `r-x` for others on every directory and `r--` on the file.
5. **Verify as the service:** `curl -I` now returns `HTTP/1.1 200 OK`.

> 💡 **What changed**
> 
> The fix was not more permission, it was the right permission in the right place. 777 gave every user write access to hundreds of files to solve a problem that needed one x bit for others on one directory. Reading the path with namei -l found it in under a minute.

---

## 7. Common Myths

**✅ Pros**

- Reality: the kernel uses exactly one set: owner, group or others, chosen in that order.
- Reality: deleting a file needs w and x on its directory, not w on the file.
- Reality: a file's own bits do not help if any directory above it lacks x.
- Reality: 777 hides the real problem and lets any user or compromised service change your files.

**❌ Cons**

- Myth: if others can read a file, the owner surely can too.
- Myth: a read only file cannot be deleted.
- Myth: if the file is 644, every user can read it.
- Myth: chmod 777 is a quick, harmless fix for Permission denied.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Checking only the file | A directory above it blocks access | Run namei -l on the full path |
| Fixing with chmod -R 777 | Every user can change or replace your files | Find the one missing bit and set only that |
| Testing as yourself or root | It works for you but not for the service | Test with sudo -u www-data or the real user |
| Serving a site from a home folder | Home is 750 on Ubuntu, so the web server cannot enter | Use /var/www or /srv for shared content |
| Private key left at 644 | ssh refuses: UNPROTECTED PRIVATE KEY FILE | Keep private keys at 600 and ~/.ssh at 700 |
| Forgetting x on a script | bash: ./deploy.sh: Permission denied | Give the script r and x for whoever runs it |

---

## 9. Interview Questions on This Topic

Permission questions are a favourite because a short answer quickly shows whether someone has debugged a real server.

| Question | What a strong answer includes |
|---|---|
| Explain -rwxr-x--- | Type, then owner, group and others; octal 750 |
| What does x mean on a directory? | Permission to enter and reach entries by name; without it nothing inside is reachable |
| Can you delete a file you cannot write? | Yes, deletion depends on w and x on the parent directory |
| Owner has r--, others have rw-. Can the owner write? | No, the owner set is chosen first and the check stops there |
| nginx returns 403 but the file is 644. Why? | A parent directory lacks x for the nginx user; check with namei -l |

#### A weak answer and a strong one

> rwx means read, write and execute, and if you get Permission denied you can fix it with chmod 777.

> Each file has r, w and x for the owner, the group and others, and the kernel picks exactly one of those sets in that order. On a directory, x means you can enter it, so a 644 file is still unreachable if any parent directory lacks x for that user. When nginx gave a 403 on our clinic site, namei -l showed /home/veer at 750, so www-data could not enter it. We moved the site to /var/www with 755 directories and 644 files instead of opening everything with 777.

The strong answer explains the check order, the directory meaning of x and a real way to find the missing bit.

---

## 10. Try This Today

About 15 minutes on WSL, a Multipass VM or a free tier Ubuntu instance.

- **Read real files:** run `ls -ld /etc/passwd /etc/shadow /tmp ~` and say each mode aloud in letters and in octal.
- **Compare with stat:** run `stat -c '%A %a %U:%G %n'` on the same paths and check your octal guesses.
- **Trace a path:** run `namei -l /etc/ssh/sshd_config` and spot which classes can reach it.
- **Break and test:** create `mkdir ~/permlab && echo hello > ~/permlab/note.txt`, then run `sudo -u www-data cat ~/permlab/note.txt` (install nginx first, or use the `nobody` user). Read the error, then explain which directory blocked it.
- **Bonus:** write down the exact single bit that would fix it. You will set it with chmod in the next topic.

---

## 11. Key Takeaways

- Every file has nine permission bits: r, w and x for the owner, the group and others, shown after the type character in ls -l.
- On a directory, r lists names, w changes entries and x lets you enter; a missing x blocks everything below it.
- The kernel uses exactly one set of bits, owner first, then group, then others; root skips read and write checks.
- Octal adds r = 4, w = 2 and x = 1, so 644, 755, 640 and 600 cover most real files.
- For Permission denied, trace the whole path with namei -l and test as the real service user, never reach for 777.
- Next up is **chmod**, which shows how to change these bits safely with both symbolic modes like u+x and octal modes like 640.
