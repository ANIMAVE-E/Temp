# SGID

*Linux › File Permissions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-sgid

Rehan was a DevOps engineer at an edtech company in Noida that ran coaching centres in eleven cities. Six data analysts shared one Ubuntu server, and they all worked in a folder called `/srv/analytics`. Every night at 1 AM an ETL job, running as the `etl` user, rebuilt a file called `daily_fees.csv` and a mailer used it to send fee reminders to parents.

The folder had a quiet problem. Each file was owned by the group of whoever created it, so a file made by Ankit belonged to the group `ankit`. Colleagues could read it but not change it. Rehan was getting about 40 small tickets a month that all said the same thing: "Permission denied, please run chown on my file." Then one night Ankit regenerated `daily_fees.csv` by hand for a quick check, the ETL job could not overwrite it, and 18,000 parents did not get their reminder. The finance team noticed two days later when collections dropped.

The fix was not another chown. It was one special permission bit on the folder, set together with the right umask. That bit is **SGID**, and it also explains how a few system programs do their job without full root.

![Map of this topic. At the top is SGID in a black box. Below it, inside a dashed box, are six parts: the special bit, group power for files. SGID on programs, crontab and chage. SGID on directories, new files inherit the group. Shared team folders, chmod 2770 and umask. Rehan's failed job, 18,000 missed reminders. And interview questions, what they really ask.](../images/linux-sgid/1796020981491-523955045.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What SGID Actually Is

> 💡 **In one line**
> 
> SGID (set group ID) is a special permission bit that does two jobs: on an executable it makes the program run with the file's group as its effective group, and on a directory it makes every new file and subdirectory inside take the directory's group.

SGID is the group cousin of SUID, which the previous topic covered. Where SUID swaps the effective *user*, SGID swaps the effective *group*. That makes it narrower and usually safer: a program gets access to whatever one group can touch, not everything root can touch.

In daily DevOps work the directory meaning matters far more. Shared folders for teams, deploy users, web servers and batch jobs all depend on files landing in the right group automatically.

|  | SUID | SGID on a file | SGID on a directory |
|---|---|---|---|
| Octal digit | 4000 | 2000 | 2000 |
| Shown in ls | s in the owner execute slot | s in the group execute slot | s in the group execute slot |
| Effect | Program runs as the file owner | Program runs with the file's group | New items inherit the directory group |
| Typical use | passwd, sudo | crontab, chage | Shared team and app folders |

---

## 2. SGID on Programs

A few system tools need to write files that belong to a special group, but they do not need full root. SGID gives them exactly that group. The outputs below are from an Ubuntu 24.04 server; sizes and dates will differ.

```bash
ls -l /usr/bin/crontab
ls -ld /var/spool/cron/crontabs
```

```plaintext
-rwxr-sr-x 1 root crontab 39664 Mar 31  2024 /usr/bin/crontab
drwx-wx--T 2 root crontab 4096 Nov 20 01:00 /var/spool/cron/crontabs
```

The `s` in the group execute slot of `crontab` is SGID. The spool folder lets the `crontab` group write into it, and nobody else can even list it. So when any user runs `crontab -e`, the program saves their crontab with the group's rights and never becomes root.

![How SGID lets crontab work without root. First row from left to right: rehan runs crontab -e. The /usr/bin/crontab binary, highlighted in yellow, has SGID with group crontab. The process, also yellow, runs with effective group crontab. Second row: the spool folder is writable by group crontab, and the crontab is saved in black, with no root needed.](../images/linux-sgid/1796020983018-797840606.png)

*The program borrows one group's access, which is much smaller than borrowing root.*

You can list SGID programs the same way as SUID ones:

```bash
sudo find / -xdev -type f -perm -2000 2>/dev/null | sort
```

*`-perm -2000` matches files with the SGID bit.*

```plaintext
/usr/bin/chage
/usr/bin/crontab
/usr/bin/expiry
/usr/sbin/unix_chkpwd
```

`chage`, `expiry` and `unix_chkpwd` belong to the `shadow` group so they can read password ageing data. Treat a new SGID program the way you treat a new SUID one: compare it with a baseline and ask why it is there.

---

## 3. SGID on Directories

Without SGID, a new file gets the **primary group of the user who creates it**. On Ubuntu and RHEL every user has a private group with their own name, so files scatter across groups like `ankit`, `meera` and `etl`. With SGID on the directory, the kernel gives every new file the directory's group instead.

![How an SGID directory sets the group of a new file, from top to bottom. ankit creates a file, with primary group ankit. The directory /srv/analytics, highlighted in yellow, is drwxrws--- with group analytics. The kernel applies SGID and sets the file group to analytics, also yellow. The file fees.csv is -rw-rw-r-- owned by ankit with group analytics. At the bottom in black, the whole team can edit it, meera, etl and the rest.](../images/linux-sgid/1796020982316-364153572.png)

*SGID fixes the group. The umask then decides whether that group can write.*

Three details make this work in practice:

- **New subdirectories inherit SGID too:** so the rule carries down the whole tree automatically.
- **Only new items are affected:** files that existed before you set the bit keep their old group until you run `chgrp`.
- **Moved files keep their group:** `mv` within the same filesystem keeps the original group, while `cp` creates a new file that inherits the directory group.

---

## 4. Setting and Reading SGID

```bash
sudo chmod g+s /srv/analytics
sudo chmod 2770 /srv/analytics
ls -ld /srv/analytics
```

*Symbolic and octal forms. The leading 2 is SGID.*

```plaintext
drwxrws--- 2 root analytics 4096 Nov 20 10:12 /srv/analytics
```

As with SUID, a capital `S` means the bit is set but group execute is missing. On a directory that means group members cannot even enter it, so it nearly always signals a mistake.

#### A GNU chmod surprise

On directories, GNU `chmod` keeps the SGID bit when you give a plain three digit mode. `chmod 770 dir` leaves SGID on. To remove it, be explicit:

```bash
sudo chmod g-s /srv/old-share
sudo chmod 00770 /srv/old-share
```

*Either form clears SGID on a directory. The extra leading zero is what tells GNU chmod to clear it.*

---

## 5. Building a Shared Team Folder

This is the pattern Rehan used, and it is the standard way to build a shared folder on any Linux server.

1. **Create one group for the team:** `sudo groupadd analytics`.
2. **Add every member, including service users:** `sudo usermod -aG analytics ankit`, and the same for the rest and for `etl`.
3. **Give the folder to the group:** `sudo chgrp -R analytics /srv/analytics`.
4. **Set SGID on every directory:** so new files and folders inherit the group.
5. **Give the group read and write on existing files:** using `find` with `chmod`.
6. **Check the umask of everyone who writes there:** group write must survive the mask.

```bash
sudo groupadd analytics
for u in ankit meera tanvi joel farah kabir etl; do sudo usermod -aG analytics "$u"; done
sudo chgrp -R analytics /srv/analytics
sudo find /srv/analytics -type d -exec chmod 2770 {} +
sudo find /srv/analytics -type f -exec chmod 660 {} +
```

*Users pick up the new group at their next login. Services pick it up on restart.*

Now a file made by Ankit lands in the right group, and a new folder carries the bit forward:

```bash
touch /srv/analytics/fees.csv
mkdir /srv/analytics/2026-11
ls -ld /srv/analytics/fees.csv /srv/analytics/2026-11
```

```plaintext
drwxrwsr-x 2 ankit analytics 4096 Nov 20 10:20 /srv/analytics/2026-11
-rw-rw-r-- 1 ankit analytics    0 Nov 20 10:20 /srv/analytics/fees.csv
```

The group write bit is there because Ubuntu gives normal users a umask of `0002`. Others get read on the file, but the parent folder is `2770`, so nobody outside the group can reach it anyway.

> **Note**
> 
> Kubernetes uses the same idea. When a pod sets `fsGroup` in its security context, the kubelet changes supported volumes to that group and sets the SGID bit on their directories, so every file the containers write lands in one shared group.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: report-writer
spec:
  securityContext:
    runAsUser: 1000
    runAsGroup: 1000
    fsGroup: 2000
  containers:
    - name: writer
      image: busybox:1.36
      command: ["sh", "-c", "touch /data/out.csv && ls -ln /data/out.csv && sleep 3600"]
      volumeMounts:
        - name: data
          mountPath: /data
  volumes:
    - name: data
      emptyDir: {}
```

*The container user's primary group is 1000, yet the file gets group 2000 from fsGroup.*

```plaintext
-rw-r--r--    1 1000     2000             0 Nov 20 10:30 /data/out.csv
```

*Output of kubectl logs report-writer on a test cluster; the date will differ.*

---

## 6. Rehan's Folder, Fixed Properly

After the steps above, the analysts were happy. The ETL job ran fine that night, but the next morning Meera could not edit the fresh `daily_fees.csv`. The job writes a temporary file and renames it over the old one, so every run creates a brand new file. Rehan checked it:

```bash
ls -l /srv/analytics/daily_fees.csv
systemctl show -p UMask etl-nightly
```

```plaintext
-rw-r----- 1 etl analytics 2481904 Nov 21 01:00 /srv/analytics/daily_fees.csv
UMask=0027
```

SGID had done its part: the group was `analytics`. But the service ran with `UMask=0027` from an old hardening change, so group write was removed and the analysts could not touch the file. SGID chooses the group; the umask decides what that group may do. Rehan changed the service umask with a drop in:

```bash
sudo systemctl edit etl-nightly
```

*Opens a drop in override for the service.*

```plaintext
[Service]
UMask=0007
```

*Group members get read and write, others get nothing.*

```bash
sudo systemctl restart etl-nightly
sudo chmod 660 /srv/analytics/daily_fees.csv
```

From the next night every file in the folder came out as `rw-rw----` with group `analytics`, whoever created it. The chown tickets stopped, and the reminders went out on time for all 18,000 parents.

> 💡 **What changed**
> 
> Rehan stopped fixing files one by one and fixed the place where files are born. SGID makes the group correct automatically, and a matching umask makes the group useful. Together they replace dozens of manual chown commands.

---

## 7. Common Myths

**✅ Pros**

- Reality: SGID only sets the group; the creator's umask still decides the group permissions.
- Reality: existing files keep their old group until you run chgrp.
- Reality: on directories SGID never raises privileges; it only chooses the group of new items.
- Reality: plain chmod 770 keeps SGID on a directory with GNU chmod; use g-s to clear it.

**❌ Cons**

- Myth: SGID on a folder gives the group write access to every new file.
- Myth: setting SGID fixes the group of files already in the folder.
- Myth: SGID on a directory is as risky as SUID root.
- Myth: running chmod 770 on a directory always clears its SGID bit.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Setting SGID only on the top folder of an old tree | Existing subfolders do not have it, so files there keep scattering | Run find with -type d and chmod 2770 on the whole tree |
| Forgetting the umask of writers | Files land in the right group but without group write | Use umask 0002 or 0007 for people and UMask= for services |
| Using mv to bring files in | Moved files keep their old group | Use cp, or run chgrp after moving |
| Adding a user to the group and testing in the same session | The new group is not active yet | Log out and back in, or restart the service |
| Using chmod 777 to fix a shared folder | Everyone on the server can change or delete files | Use a team group, SGID and 2770 |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is SGID? | Runs a program with the file's group; on directories new items inherit the group |
| How do you build a shared team folder? | Team group, chgrp, chmod 2770, and a umask that keeps group write |
| How does SGID show in ls? | s in the group execute slot, S if group execute is missing |
| Does SGID change existing files? | No, only new ones; fix old files with chgrp and chmod |
| Why is crontab SGID? | It writes to a spool folder owned by group crontab without needing root |

#### A weak answer and a strong one

> SGID is like SUID but for groups. It is used for shared folders.

> SGID does two things. On an executable like crontab it makes the program run with the file's group, so it can write the crontab spool without root. On a directory it makes new files and subdirectories inherit the directory group, and subdirectories inherit the bit. I used it with chmod 2770 for a shared analytics folder, but the ETL service still wrote files without group write because its UMask was 0027, so I set it to 0007. SGID picks the group, the umask picks the permissions.

The strong answer covers both meanings, shows a real setup and catches the umask detail that trips most people.

---

## 10. Try This Today

This takes about 20 minutes on a free tier Ubuntu instance, WSL or a Multipass VM.

- **Create two users and a group:** `sudo useradd -m alpha`, `sudo useradd -m beta`, `sudo groupadd team`, then add both users to `team`.
- **Build the folder:** create `/srv/team`, give it group `team` and mode `2770`.
- **Test it:** use `sudo -iu alpha` to create a file and a folder there, then `sudo -iu beta` to edit the file. Check groups with `ls -l`.
- **Break it on purpose:** remove the bit with `chmod g-s`, create another file and compare its group.

---

## 11. Key Takeaways

- SGID on an executable runs it with the file's group; on a directory, new items inherit the directory group.
- It shows as s in the group execute slot and is set with chmod g+s or a leading 2, such as 2770.
- New subdirectories inherit SGID, but existing files and moved files keep their old group.
- SGID chooses the group; the umask of people and services decides whether that group can write.
- Kubernetes fsGroup uses the same mechanism for shared pod volumes.
- Next up is **Sticky Bit**, which stops users in a shared folder like /tmp from deleting each other's files.
