# chgrp

*Linux › 5: File Permissions*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/chgrp

`chgrp` changes a file's group. Everything it does can also be done with `chown`, so the reason to learn it is really the reason groups exist at all.

---

## 1. Changing the Group

```bash
chgrp devs report.txt          # set the group
chgrp -R devs project/         # the whole tree
```

`chown :devs report.txt` does exactly the same thing. `chgrp` is the older and more readable form when the group is all you are changing.

---

## 2. Why Groups Exist

![Two users sharing access to a file through a common group](../images/chgrp/1785567216065-909154058.png)

Permissions have three audiences and only three. Owner is one person and others is everybody. Without groups there would be no way to share a file with four colleagues and nobody else.

A group is a named set of users. Put the right people in it, set the file's group, and give the group the access you want.

---

## 3. A Real-Life Analogy

A door with a keycard reader.

You do not program every individual card. You create a permission called engineering, add people to it, and the door checks for that. Someone joining the team gets the permission and does not need every door changed.

---

## 4. Setting Up Shared Access

```bash
sudo groupadd devs
sudo usermod -aG devs asha
sudo usermod -aG devs ravi
sudo chgrp -R devs /srv/project
sudo chmod -R 770 /srv/project
```

Create the group, add the people, set the folder's group, then give the group full access and others none. Both users can now work in there and nobody else can enter.

> **Log out and back in**
> 
> Group membership is read when you log in. After usermod the user's existing sessions still have the old groups. Run the id command to check what is actually in effect.

---

## 5. You Must Be In the Group

A normal user can change a file's group only if they own the file and are a member of the target group.

Assigning a file to a group you do not belong to would let you grant access you do not have. Root has no such limit.

---

## 6. The setgid Bit

There is one problem with the setup above. New files created inside the shared folder get the creator's own group and not `devs`, so they are not shared.

```bash
sudo chmod g+s /srv/project
```

The setgid bit on a directory makes everything created inside it inherit the directory's group. It turns a one time fix into a rule that keeps holding, and any genuinely shared folder should have it.

---

