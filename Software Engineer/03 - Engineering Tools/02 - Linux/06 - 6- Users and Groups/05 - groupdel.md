# groupdel

*Linux › 6: Users and Groups*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/groupdel

`groupdel` removes a group. It is a short topic with one important refusal.

---

## 1. Removing a Group

```bash
sudo groupdel devs
```

The group disappears from `/etc/group`. Users who were secondary members simply lose that membership.

---

## 2. It Will Not Remove a Primary Group

![groupdel refusing while the group is somebody's primary group](../images/groupdel/1785567364966-950337669.png)

```bash
groupdel: cannot remove the primary group of user 'asha'
```

Every user must have a primary group. Removing it would leave an account pointing at a group that does not exist, so the command refuses.

```bash
sudo usermod -g newgroup asha    # give them a different primary first
sudo groupdel devs
```

---

## 3. A Real-Life Analogy

Closing a department while people are still assigned to it.

You cannot simply delete it from the org chart. Everyone in it has to be moved somewhere first, otherwise you have staff reporting to something that no longer exists.

---

## 4. Files Keep the Old Group Id

Deleting a group does not change any file. Files that belonged to it now show a bare number where the group name used to be.

```bash
sudo find / -group 1002 2>/dev/null     # find them by id
sudo find / -nogroup 2>/dev/null        # or find all orphaned files
```

As with user ids, the number gets reused. A future group created with the same id inherits access to every one of those files.

---

## 5. Check Before Deleting

```bash
getent group devs           # who is in it
sudo find / -group devs 2>/dev/null | head
```

Two commands and both are quick. One tells you who loses access and the other tells you which files are affected.

---

## 6. Leave System Groups Alone

Groups like `sudo`, `adm`, `docker` and `www-data` are used by the system and by services.

Removing one does not throw an error at the time. It breaks something later, and the connection between the two is not obvious when you are debugging it a week afterwards.

---

