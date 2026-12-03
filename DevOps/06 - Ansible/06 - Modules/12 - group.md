# group

*Ansible › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-group

Harsh was a DevOps engineer at a video streaming company in Mumbai. Fourteen EC2 workers transcoded uploaded videos into five resolutions, and all of them read and wrote to one shared Amazon EFS volume mounted at `/srv/media`. Each worker had been set up by hand over two years, and each one had a `media` group so the transcoder and the engineers could share files.

One Thursday night the queue stopped moving. By 7 AM, 2,300 transcode jobs had failed with *Permission denied*, and new episodes were six hours late for publishing. Harsh found the cause after an hour of staring at `ls -ln`. The `media` group was GID 1004 on nine workers and GID 1009 on the other five. A file written on worker 3 carried group 1004, and on worker 9 the number 1004 did not mean `media` at all. Linux stores numbers, not names, and the numbers did not agree. Harsh's fix was to make every group on every worker come from one place, with one fixed number, using Ansible's `group` module.

![Map of this topic. A black header node says The group module and points to six parts. What it is, groups and not members. Your first groups, fixed GIDs and system groups. Who is a member, user with groups and append. Access through groups, sudo and shared folders. Changing a GID and deleting groups. And interview questions, what they really ask.](../images/ansible-group/1796032203886-173308243.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the group Module Is

> 💡 **In one line**
> 
> `ansible.builtin.group` makes sure a Linux group exists or does not exist, with the GID you choose, by running `groupadd`, `groupmod` or `groupdel` only when the server does not already match.

A Linux group is a line in `/etc/group` such as `media:x:2101:harsh,tanvi`: a name, a password placeholder, a numeric GID and a member list. Files store only the GID. Permissions then decide what members of that group may do with a file or directory.

The module is small on purpose. It manages the group itself: its name, its GID and whether it is a system group. It does **not** manage who is in the group. Membership belongs to the `user` module you met in the last topic, through `groups` and `append`. Many beginners look for a `members` option here and do not find one.

---

## 2. Creating Your First Groups

```yaml
- name: Shared groups on transcode workers
  hosts: transcode
  become: true
  vars:
    team_groups:
      - name: devops
        gid: 2001
      - name: ops_sudo
        gid: 2002
      - name: media
        gid: 2101
  tasks:
    - name: Create team groups with fixed GIDs
      ansible.builtin.group:
        name: "{{ item.name }}"
        gid: "{{ item.gid }}"
        state: present
      loop: "{{ team_groups }}"
      loop_control:
        label: "{{ item.name }}"

    - name: Create a system group for the transcoder service
      ansible.builtin.group:
        name: transcoder
        system: true
        state: present

    - name: Add engineers to media without touching other groups
      ansible.builtin.user:
        name: "{{ item }}"
        groups: media
        append: true
      loop:
        - harsh
        - tanvi
```

*groups.yml. Groups are created first, then the user module adds members with append: true.*

- **gid:** pin it for every group that touches shared storage, NFS, EFS or container volumes. Harsh reserved 2000 and above for team groups and kept personal accounts below that.
- **system: true:** gives a low GID from the system range in `/etc/login.defs`. Use it for service groups that no human logs in with.
- **Order matters:** the user task fails with `Group media does not exist` if it runs before the group task.

Ad hoc, the same idea for one group on one host:

```bash
ansible transcode-03 -i inventory.ini -m ansible.builtin.group -a "name=media gid=2101 state=present" --become
```

On a fresh Ubuntu 24.04 worker the output looks like this; run it a second time and you get `SUCCESS` with `"changed": false`.

```plaintext
transcode-03 | CHANGED => {
    "changed": true,
    "gid": 2101,
    "name": "media",
    "state": "present",
    "system": false
}
```

---

## 3. Options and How group Compares With user

| Option | What it does | Notes |
|---|---|---|
| name | The group name | Required |
| state | present (default) or absent | absent runs groupdel |
| gid | The numeric group ID | Changing it later runs groupmod -g |
| system | Create in the system GID range | Only affects creation |
| force | Delete even if it is a user's primary group | Linux only; leaves that user with a dangling GID |
| local | Use lgroupadd style commands | For hosts with central auth like SSSD |
| non_unique | Allow a GID already used by another group | Almost never what you want |

| Task | Which module |
|---|---|
| Create the media group with GID 2101 | group |
| Put Harsh in media | user with groups and append: true |
| Remove Tanvi from media only | user with the full groups list and append: false |
| See who is in media | getent group media, or the getent module |

---

## 4. How the Module Decides What to Do

![How a group task runs, top to bottom. The group task says name media and gid 2101. The module looks up the group in the local group database. A yellow decision asks whether the group exists. If no, groupadd runs with the gid given. If yes, a second yellow decision asks whether it has the same GID. If yes, the result is ok with changed false. If no, groupmod -g runs, and files keep the old GID. Both groupadd and groupmod lead to a black result, changed true, with name and gid returned.](../images/ansible-group/1796032204624-473918108.png)

*The module only compares name and GID. Membership is never part of its check.*

When the GID differs, the module changes it with `groupmod -g`. That updates `/etc/group`, but files on disk still carry the old number. Section 7 shows how to deal with that. If the GID you ask for is already taken by another group, the task fails with an error like `groupadd: GID '2101' already exists`, which is exactly what you want: a loud failure instead of a silent clash.

---

## 5. Who Is a Member: The user Module's Job

After groups.yml runs, check membership on a worker with standard commands. On Ubuntu 24.04 the output looks like this:

```bash
getent group media
id harsh
```

```plaintext
media:x:2101:harsh,tanvi
uid=1201(harsh) gid=1201(harsh) groups=1201(harsh),2001(devops),2101(media)
```

- **Adding:** `user` with `groups: media` and `append: true` adds one group and keeps the rest.
- **Removing:** `user` with the full list and `append: false` drops any group not listed. Use it carefully.
- **New sessions only:** group changes apply at the next login. A user already logged in must log out and back in, or run `newgrp media`.

> **Note**
> 
> If a service such as the transcoder runs as a member of a group you just changed, restart the service. A running process keeps the group list it started with.

---

## 6. Access Through Groups: sudo and Shared Folders

Groups become useful when something checks them. The two most common checks are sudo rules and directory permissions.

```yaml
- name: Group based access on transcode workers
  hosts: transcode
  become: true
  tasks:
    - name: Shared media directory owned by the media group
      ansible.builtin.file:
        path: /srv/media
        state: directory
        owner: root
        group: media
        mode: "2775"

    - name: Let ops_sudo members use sudo
      ansible.builtin.copy:
        dest: /etc/sudoers.d/ops_sudo
        content: "%ops_sudo ALL=(ALL:ALL) ALL\n"
        owner: root
        group: root
        mode: "0440"
        validate: /usr/sbin/visudo -cf %s
```

*access.yml. The 2 in 2775 is the setgid bit; validate stops a broken sudoers file from ever being written.*

- **mode 2775:** owner and group can read, write and enter; the setgid bit makes new files inside inherit the `media` group instead of the creator's personal group.
- **%ops_sudo:** the percent sign means a group in sudoers. Granting sudo by group means adding or removing a person never touches this file.
- **validate:** the copy module runs `visudo -cf` on a temporary file first. A syntax error fails the task instead of locking everyone out of sudo.

![How a fixed GID makes shared storage work, in two rows. First row, left to right: Harsh on worker 3, in the media group. Harsh writes a file to /srv/media. The setgid folder means the file gets GID 2101, shown in yellow. Second row: the EFS volume stores 2101, shown in yellow. Worker 9 reads the file, and 2101 is media there too. Final black node: the job succeeds, with group read and write.](../images/ansible-group/1796032205486-595008945.png)

*Files carry a number. The group module makes that number mean the same group on every server.*

---

## 7. Changing a GID and Deleting Groups

Fixing Harsh's fleet meant moving `media` from 1004 and 1009 to 2101. The group task changed `/etc/group` on each worker. The files already on EFS still carried the old numbers, so they had to be regrouped once, from one worker.

```yaml
- name: Move old media files to the new GID
  hosts: transcode-01
  become: true
  vars:
    old_gids:
      - 1004
      - 1009
  tasks:
    - name: Regroup files that still carry an old GID
      ansible.builtin.command:
        cmd: find /srv/media -xdev -gid {{ item }} -print -exec chgrp -h media {} +
      register: regroup
      changed_when: regroup.stdout | length > 0
      loop: "{{ old_gids }}"
```

*regroup.yml. Runs on one host because the files live on the shared volume. It reports changed only when it found files.*

- **-xdev:** stays on the one file system so find does not wander into other mounts.
- **-h:** changes the group of symlinks themselves instead of their targets.
- **Deleting a group:** `state: absent` runs `groupdel`. It fails if the group is still some user's primary group. `force: true` deletes it anyway, but that user is left with a GID that has no name, so fix the user first.

---

## 8. Harsh's Fix, Step by Step

1. **Find the drift:** an ad hoc `getent group media` across all 14 workers showed two different GIDs in about ten seconds.
2. **Choose a range:** team groups from 2000 upward, written once in the inventory's group vars.
3. **Pause the queue:** transcoding stopped for a 25 minute window so no files were written during the change.
4. **Apply groups.yml:** the group module moved `media` to 2101 on every worker, and the transcoder service was restarted.
5. **Regroup once:** regroup.yml fixed about 41,000 old files on EFS from a single worker.
6. **Replay the failures:** the 2,300 failed jobs were requeued and finished before noon.

> 💡 **What changed**
> 
> Before, the meaning of GID 1004 depended on which worker you asked. After, every group on every worker comes from one file with one number, so a fifteenth worker built next month gets the same answer automatically.

---

## 9. Myths and Beginner Mistakes

#### Myth vs reality

**✅ Pros**

- Reality: the group module manages the group only; members come from the user module.
- Reality: files store GIDs, so names alone do not make shared storage work.
- Reality: groupmod changes the group entry, not the GID stored on existing files.
- Reality: group changes reach a user at the next login, not instantly.

**❌ Cons**

- Myth: the group module has a members option for adding people.
- Myth: a group with the same name on every server is the same group.
- Myth: changing a GID with Ansible fixes all existing files too.
- Myth: once you add someone to a group, their open session has access right away.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No gid on shared groups | Different numbers per server, Permission denied on shared files | Pin gid for every group used on shared storage |
| User task before group task | Group media does not exist | Create groups first |
| Editing /etc/sudoers by hand per server | One typo breaks sudo for everyone | Grant by group in sudoers.d with validate |
| force: true to delete a primary group | User left with a GID that has no name | Change the user's primary group first |
| Changing a GID and stopping there | Old files keep the old number | Regroup files with find and chgrp |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you add a user to a group in Ansible? | user module with groups and append: true, not the group module |
| Why pin GIDs? | Files store numbers; shared storage and containers need the same number everywhere |
| What happens to files when you change a GID? | They keep the old number; regroup with find and chgrp |
| How do you give a team sudo safely? | A group, a sudoers.d file with %group, validate with visudo -cf |
| When does system: true matter? | Service groups get a low GID from the system range at creation |

#### A weak answer and a strong one

> I use the group module to create the group and add the users to it.

> The group module only creates or removes the group and sets its GID, so I pin GIDs for anything on shared storage. Membership is the user module's job with groups and append true. If I ever change a GID, I regroup existing files with find and chgrp, and access like sudo goes through a sudoers.d file for the group, checked with visudo before it is written.

The strong answer knows the split between the two modules and the real cost of a GID change. That is what separates someone who has run this in production.

---

## 11. Try This Today

About 20 minutes on a free tier Ubuntu instance or a local VM.

- **Set up:** launch an Ubuntu 24.04 instance on the AWS free tier, or run `multipass launch --name lab`, and add it to an inventory as `transcode`.
- **Create:** create a test user with the user module, then run groups.yml and access.yml. Run them again and confirm nothing changes.
- **Check:** run `getent group media`, `id` for your user and `ls -ld /srv/media`.
- **Break it:** run `sudo groupmod -g 1500 media` by hand, rerun groups.yml, and watch the module put 2101 back.
- **Clean up:** delete the group with `state: absent` and remove the instance.

---

## 12. Key Takeaways

- `ansible.builtin.group` creates, changes and deletes groups; it does not manage members.
- Pin `gid` for any group used on shared storage, NFS, EFS or container volumes.
- Create groups before the user tasks that reference them, then add members with `append: true`.
- Changing a GID does not touch existing files; regroup them once with find and chgrp.
- Grant sudo by group in `/etc/sudoers.d` and always validate with `visudo -cf`.
- Next up is **git**, which shows how to clone and update application code on servers with the git module.
