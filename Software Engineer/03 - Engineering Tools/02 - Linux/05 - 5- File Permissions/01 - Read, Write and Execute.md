# Read, Write and Execute

*Linux › 5: File Permissions*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/read-write-and-execute

Every file on a Linux system carries a set of rules about who may do what with it. Those rules are checked by the kernel on every single access.

This is the topic that explains most of the times Linux tells you no.

---

## 1. Three Permissions

![What read write and execute allow on a file](../images/read-write-and-execute/1785567216064-721043423.png)

- **r** lets you read the contents.
- **w** lets you change the contents.
- **x** lets you run it as a program.

That third one is worth pausing on. Linux does not decide what is runnable from the file name. A file is executable because someone set `x` on it, not because it ends in `.sh`.

---

## 2. Three Audiences

![Owner group and others as the three audiences for every file](../images/read-write-and-execute/1785567216062-293845152.png)

The three permissions are set separately for three categories of person.

- **Owner** is the user who owns the file.
- **Group** is everyone in the file's group.
- **Others** is everybody else on the system.

Three permissions across three audiences gives nine settings, which is exactly what `ls -l` shows you.

---

## 3. Reading the String

```bash
ls -l notes.txt
-rw-r--r-- 1 asha devs 2048 Aug 1 10:30 notes.txt
```

Break `-rw-r--r--` into four pieces.

| Piece | Means |
|---|---|
| - | File type. A dash is a regular file and d is a directory |
| rw- | Owner may read and write but not execute |
| r-- | Group may only read |
| r-- | Others may only read |

A dash in any position means that permission is not granted. The positions never move, so `r-x` always means read and execute without write.

---

## 4. A Real-Life Analogy

A shared office document.

The author can rewrite it. Their team can read it. Everyone else in the building can also read it but nobody outside the team may change a word. The document did not become secret. Different people simply have different rights to it.

---

## 5. Directories Work Differently

The same three letters mean something else on a directory, and this trips up almost everyone.

![How read write and execute apply to a directory](../images/read-write-and-execute/1785567216065-307020633.png)

| Permission | On a directory |
|---|---|
| r | You can list the names inside |
| w | You can create rename and delete entries |
| x | You can enter it and reach things inside |

The important consequence is that `x` is required to use a directory at all. A directory with `r` but no `x` lets you see the names and not open any of them.

> **The one that surprises people**
> 
> Deleting a file needs write permission on the directory and not on the file. You can delete a file you have no right to read as long as you can write to the folder holding it.

---

## 6. Only the First Match Counts

The kernel checks in order. Are you the owner? If yes it uses the owner permissions and stops. Are you in the group? If yes it uses group permissions and stops. Otherwise it uses others.

So an owner with `r--` cannot write to their own file even if the group has `rw-` and they are in that group. The owner rule matched first and the check ended there.

---

## 7. root Ignores All of It

The root user bypasses these checks entirely. That is what makes root dangerous and it is why `sudo` fixes so many permission errors.

It also means permissions are not protection against an administrator. They protect users from each other and from their own mistakes.

---

