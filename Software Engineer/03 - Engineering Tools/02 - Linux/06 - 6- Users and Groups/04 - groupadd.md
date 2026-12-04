# groupadd

*Linux › 6: Users and Groups*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/groupadd

Groups are how more than one person shares access to the same files. `groupadd` creates one.

---

## 1. Creating a Group

```bash
sudo groupadd devs
sudo groupadd -g 5000 deploy    # with a specific group id
```

The command adds a line to `/etc/group` and nothing else. A new group has no members and controls nothing until you use it.

---

## 2. Primary and Secondary

![A user with one primary group and several secondary groups](../images/groupadd/1785567364965-489749609.png)

Every user has exactly one primary group. Files they create get that group by default.

A user can also be in any number of secondary groups. Those grant access without changing what happens when they create something.

```bash
id asha
uid=1001(asha) gid=1001(asha) groups=1001(asha),1002(devs),999(docker)
```

The first group listed is primary. The rest are secondary.

---

## 3. A Real-Life Analogy

A department and a set of project teams.

You belong to one department, which is how you are filed. You also sit on three project teams, which is how you get into three different rooms. Both matter and they answer different questions.

---

## 4. Putting It to Work

```bash
sudo groupadd devs
sudo usermod -aG devs asha
sudo usermod -aG devs ravi
sudo chgrp -R devs /srv/project
sudo chmod -R 2770 /srv/project
```

That last number has four digits. The leading 2 is the setgid bit, which makes new files inside inherit the `devs` group instead of the creator's own.

Without it the folder works today and quietly stops working as soon as someone creates a new file in it.

---

## 5. System Groups

```bash
sudo groupadd -r appdata
```

`-r` creates a system group with a low id. The convention keeps service groups out of the number range used for people, which makes both easier to read in a listing.

---

## 6. Reading /etc/group

```bash
cat /etc/group | grep devs
devs:x:1002:asha,ravi
```

Name, an unused password field, the group id, then the secondary members.

Notice that a user whose primary group is `devs` would not appear in that member list. Their membership is recorded in `/etc/passwd` instead. That is why `id` is the reliable way to check and reading one file is not.

---

