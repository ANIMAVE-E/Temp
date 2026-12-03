# chgrp

*Linux › File Permissions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-chgrp

Tara was a data engineer at an insurance analytics firm in Chennai. Six analysts shared one Linux server where nightly jobs dropped claim reports into `/srv/reports`, and the analysts cleaned and edited them before quarter end. On the Monday of closing week, nobody could edit anybody else's files. Each of the 340 reports could only be changed by the person who created it.

The team lead asked IT to give all six analysts sudo. Security refused, rightly. For two days the analysts emailed 120 MB CSV files to each other, made copies of copies, and lost an afternoon arguing over which version was final. Tara looked at one file with `ls -l` and saw `tara tara`. The file belonged to Tara's personal group, not to the team. One small command and one special bit would fix it for good.

![Map of this topic. A black header node reads chgrp and points to a dashed box with six parts: Group ownership, one group per file. Creating groups with groupadd and usermod -aG. Syntax and rules, -R, -c and who may run it. The setgid trick, new files keep the group. Groups at work, docker.sock and Ansible. And interview questions, what they really ask.](../images/linux-chgrp/1796020944891-763647809.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What chgrp Actually Does

> 💡 **In one line**
> 
> chgrp (change group) sets which group a file or directory belongs to, so that every member of that group gets the group permission bits.

Every file has exactly one owning user and one owning group. Groups are how Linux shares files between people without making them public. If a file is `rw-rw-r--` and its group is `analytics`, every member of analytics can edit it while everyone else can only read.

On Ubuntu and most modern distributions, each user gets a personal group with the same name, called a user private group. So by default, files Tara creates belong to group `tara`, which only Tara is in. On Tara's Ubuntu 24.04 server it looked like this; your names and dates will differ.

```bash
ls -l /srv/reports | head -4
id arjun
```

*The fourth column of `ls -l` is the group. `id` shows which groups a user is in.*

```plaintext
total 1385472
-rw-rw-r-- 1 tara  tara  118204416 Nov 24 18:40 claims_q3_south.csv
-rw-rw-r-- 1 arjun arjun  96731136 Nov 24 19:05 claims_q3_west.csv
-rw-rw-r-- 1 neha  neha   41287680 Nov 25 09:12 summary_draft.xlsx
uid=1002(arjun) gid=1002(arjun) groups=1002(arjun)
```

Arjun is not in group `tara`, so for Tara's file Arjun falls into others and gets `r--`. The group write bit is there, but it is useless because the group is wrong.

---

## 2. Groups First: Creating and Joining

chgrp only helps if the right group exists and the right people are in it.

```bash
sudo groupadd analytics
sudo usermod -aG analytics tara
sudo usermod -aG analytics arjun
getent group analytics
```

*`groupadd` creates the group. `usermod -aG` appends a user to it. `getent group` lists members.*

```plaintext
analytics:x:1007:tara,arjun
```

> **Note**
> 
> Never forget the -a. usermod -G analytics arjun without -a replaces all of Arjun's extra groups with just analytics, which can silently remove sudo or docker access.

> 💡 **Why it still says permission denied**
> 
> Group membership is read when you log in. After usermod, id arjun shows the new group because it reads the user database, but Arjun's open SSH session still runs with the old list. Log out and back in, or run newgrp analytics in that shell.

---

## 3. chgrp Syntax and Flags

```bash
sudo chgrp analytics claims_q3_south.csv
sudo chgrp -R analytics /srv/reports
sudo chgrp -c -R analytics /srv/reports
sudo chgrp --reference=/srv/reports /srv/archive
sudo chgrp -h analytics /srv/reports/latest
```

*One file. A whole tree. Report only real changes. Copy the group from another path. Change a symlink itself, not its target.*

`-c` prints one line per file that actually changed, so on a second run it prints nothing. On the first run the output looks like this:

```plaintext
changed group of '/srv/reports/claims_q3_west.csv' from arjun to analytics
changed group of '/srv/reports/summary_draft.xlsx' from neha to analytics
```

| Task | chgrp | chown equivalent |
|---|---|---|
| Change group of one file | chgrp analytics f | chown :analytics f |
| Change group recursively | chgrp -R analytics dir | chown -R :analytics dir |
| Change owner and group | Not possible | chown tara:analytics f |
| Use a numeric GID | chgrp 1007 f | chown :1007 f |
| Copy from another file | chgrp --reference=a b | chown --reference=a b |

Both work. Many engineers prefer chgrp in scripts because the intent is obvious: only the group changes, and a typo cannot hand the file to a different user.

---

## 4. Who Can Change a Group

The rules are looser than for chown, but not open. Root can set any group. The file's owner can set the group only to a group the owner is a member of. Nobody else can change it at all.

```bash
chgrp analytics claims_q3_south.csv
chgrp finance claims_q3_south.csv
chgrp qa claims_q3_south.csv
```

*Run by Tara, without sudo. Tara owns the file and is in analytics, but not in finance, and qa does not exist.*

```plaintext
chgrp: changing group of 'claims_q3_south.csv': Operation not permitted
chgrp: invalid group: 'qa'
```

The first command succeeds quietly. The second fails because Tara is not in finance. The third fails before touching the file because the group name does not exist. That owner rule is why analysts on the team can fix their own files once they are in the group, without anyone needing sudo.

---

## 5. The setgid Directory Trick

chgrp fixes the files that exist today. Tomorrow's nightly job will create new files owned by its own group, and the problem returns. The fix is the setgid bit on the directory.

![A black box shows the directory /srv/reports with group analytics. Below it two cases side by side: mode 775 without setgid, where a new file Tara creates gets group tara. And mode 2775 with setgid, highlighted in yellow, where the new file gets group analytics. A black box at the bottom says that with setgid the whole team can edit.](../images/linux-chgrp/1796020945620-910149628.png)

*With setgid on the directory, new files take the directory's group instead of the creator's personal group.*

```bash
sudo chmod 2775 /srv/reports
ls -ld /srv/reports
touch /srv/reports/test.csv
ls -l /srv/reports/test.csv
```

```plaintext
drwxrwsr-x 2 root analytics 4096 Nov 30 09:20 /srv/reports
-rw-rw-r-- 1 tara analytics 0 Nov 30 09:21 /srv/reports/test.csv
```

The `s` in the group slot is setgid. New subdirectories inherit the setgid bit too, so the rule spreads down the tree. Whether new files get group write depends on the creator's umask, which is the very next topic.

---

## 6. Groups in Real DevOps Work

#### The docker group

```bash
ls -l /var/run/docker.sock
sudo usermod -aG docker jenkins
sudo systemctl restart jenkins
```

*The Docker socket belongs to group docker with mode 660. Adding a CI user to that group lets its jobs run docker commands. Restart the service so it picks up the new group.*

```plaintext
srw-rw---- 1 root docker 0 Nov 30 08:01 /var/run/docker.sock
```

Do not chgrp the socket to some other group to make an error go away. Membership of the docker group is effectively root on that host, so add only users who truly need it.

#### Audit groups before you change them

```bash
find /srv/reports ! -group analytics -printf '%g %p\n' | head -3
sudo find / -xdev -nogroup 2>/dev/null | head -3
```

*The first line lists files outside the team group with their current group. The second finds orphaned files whose GID no longer matches any group, which happens after `groupdel`.*

```plaintext
tara /srv/reports/claims_q3_south.csv
arjun /srv/reports/claims_q3_west.csv
neha /srv/reports/summary_draft.xlsx
/home/olduser/notes.txt
/srv/archive/2024
```

Orphaned files show a bare number in the group column of `ls -l`. If a new group is later created and happens to get that same GID, its members silently gain access to those files. Run a quick chgrp on orphans before reusing IDs. `-xdev` keeps find on one file system so it does not crawl network mounts or `/proc`.

#### Declare it in Ansible

```yaml
- name: Shared reports folder
  hosts: reports
  become: true
  tasks:
    - name: Create the team group
      ansible.builtin.group:
        name: analytics
        state: present

    - name: Add analysts to the group
      ansible.builtin.user:
        name: "{{ item }}"
        groups: analytics
        append: true
      loop:
        - tara
        - arjun
        - neha

    - name: Create the shared folder
      ansible.builtin.file:
        path: /srv/reports
        state: directory
        owner: root
        group: analytics
        mode: "2775"
```

*`append: true` is the Ansible version of `-a`. Without it the user module replaces the user's other groups.*

---

## 7. Tara's Shared Folder, Fixed Properly

Here is how Tara fixed the folder in about 15 minutes, with no sudo for the analysts.

![Fix flow in two rows. First row: groupadd analytics creates one team group. Then usermod -aG adds each analyst. Then, highlighted in yellow, log in again so membership loads. Second row: chgrp -R analytics fixes existing files, highlighted in yellow. Then chmod 2775 on directories handles future files. A black box ends the flow: a shared folder everyone can edit.](../images/linux-chgrp/1796020946246-895707107.png)

*Create the group, add people, fix existing files with chgrp, and protect future files with setgid.*

1. **Create the group** and add all six analysts with `usermod -aG analytics`.
2. **Ask everyone to reconnect** so their SSH sessions load the new group.
3. **Fix existing files** with `chgrp -R analytics /srv/reports`.
4. **Fix future files** with mode 2775 on every directory.
5. **Give the group write** on existing files with `chmod g+rw`.
6. **Make it permanent** by moving the same steps into the team's Ansible playbook.

```bash
#!/usr/bin/env bash
set -euo pipefail

SHARE="${1:-/srv/reports}"
TEAM="analytics"

echo "Wrong group before: $(find "$SHARE" ! -group "$TEAM" | wc -l)"
chgrp -R "$TEAM" "$SHARE"
find "$SHARE" -type d -exec chmod 2775 {} +
find "$SHARE" -type f -exec chmod g+rw {} +
echo "Wrong group after: $(find "$SHARE" ! -group "$TEAM" | wc -l)"
ls -ld "$SHARE"
```

*fix-share.sh, run with `sudo bash fix-share.sh /srv/reports`.*

```plaintext
Wrong group before: 353
Wrong group after: 0
drwxrwsr-x 14 root analytics 4096 Nov 30 09:34 /srv/reports
```

The count was 353 because it included the folder itself and its 12 subfolders as well as the 340 reports. That evening the nightly job wrote 22 new reports, every one of them in group analytics. The analysts stopped emailing CSV files, and quarter end closed a day early.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: a shared group plus setgid lets a team share files with no sudo at all.
- Reality: an owner can chgrp a file to any group the owner belongs to.
- Reality: chgrp fixes today's files; setgid on the directory fixes tomorrow's.
- Reality: new group membership applies only to new login sessions.

**❌ Cons**

- Myth: sharing files between users needs sudo or 777.
- Myth: only root can change a file's group.
- Myth: one chgrp -R fixes the folder forever.
- Myth: usermod -aG takes effect instantly in open terminals.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| usermod -G without -a | User loses all other groups, even sudo | Always use usermod -aG |
| chgrp -R but no setgid | New files land in personal groups again | chmod 2775 on directories |
| Testing in the same SSH session | Still permission denied after joining | Log in again or run newgrp |
| Right group, no group write bit | Members can read but not edit | chmod g+rw on the files |
| Adding everyone to the docker group | Many people get root level access | Add only service accounts that need it |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| chgrp vs chown :group? | Same result; chgrp only touches the group, so it is safer in scripts |
| Can a non root user run chgrp? | Yes, if they own the file and belong to the target group |
| Why do new files keep landing in the wrong group? | User private groups; fix with setgid on the directory |
| User added to a group still gets denied. Why? | Session started before the change; log in again or newgrp |
| Why is the docker group sensitive? | Access to docker.sock is effectively root on the host |

#### A weak answer and a strong one

> chgrp changes the group. If people cannot share files I would give them sudo.

> chgrp sets a file's group, and owners can use it for any group they belong to. For a shared folder I create a team group, add people with usermod -aG, run chgrp -R on the folder and set 2775 on directories so new files inherit the group. I once fixed 340 locked reports that way, with no sudo for anyone, and put the steps in Ansible.

The strong answer covers the rule, the setgid follow up and the login gotcha, then backs it with a real result.

---

## 10. Try This Today

Use WSL, a Multipass VM or a free tier Ubuntu instance. It takes about 20 minutes.

- **Set up:** `sudo groupadd lab && sudo useradd -m ana && sudo useradd -m ravi`, then add both with `sudo usermod -aG lab ana` and the same for ravi.
- **Make the folder:** `sudo mkdir /srv/lab && sudo chgrp lab /srv/lab && sudo chmod 2775 /srv/lab`.
- **Test:** `sudo -u ana touch /srv/lab/a.txt`, then `ls -l /srv/lab` and check the group is lab.
- **Break it:** remove setgid with `sudo chmod g-s /srv/lab`, create another file as ravi and compare groups.
- **Clean up:** `sudo userdel -r ana; sudo userdel -r ravi; sudo groupdel lab; sudo rm -r /srv/lab`.

---

## 11. Key Takeaways

- chgrp changes only a file's group, which decides who gets the group permission bits.
- Root can set any group; an owner can set only groups the owner belongs to.
- Create team groups with groupadd and add people with usermod -aG, never -G alone.
- New membership needs a fresh login, so test in a new session.
- Pair chgrp -R with setgid (2775) on directories so future files keep the team group.
- Next up is **umask**, which decides the default permissions every new file and directory starts with.
