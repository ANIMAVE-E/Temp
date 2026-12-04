# umask

*Linux › 5: File Permissions*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/umask

Create a file and it already has permissions you never set. Something chose them for you and that something is `umask`.

---

## 1. It Subtracts

![The default permissions minus the umask giving the final result](../images/umask/1785567216065-160753618.png)

Linux starts from a base. 666 for files and 777 for directories. The umask says which bits to take away.

```bash
umask         # show the current value, usually 0022
touch a.txt && ls -l a.txt    # 644
mkdir b && ls -ld b           # 755
```

With a umask of 022, files come out 644 and directories 755. That is where those two very familiar numbers come from.

---

## 2. Why Files Never Get x

The base for files is 666 and not 777. Execute is deliberately excluded.

A newly created file should not be runnable. If Linux handed out `x` by default, every downloaded file would be one click away from executing. You add `x` yourself when you mean it.

---

## 3. A Real-Life Analogy

A print shop with a house rule.

Every document is printed single sided unless you ask otherwise. Nobody decides that per job. It is the standing default and you override it when this particular job needs something else.

---

## 4. Changing It

```bash
umask 077     # files 600 and directories 700, nobody else sees anything
umask 002     # files 664 and directories 775, group can write
umask 022     # the usual default
```

A umask set in the terminal applies only to that session. To make it stick, put it in `~/.bashrc` for yourself or in `/etc/profile` for everyone.

---

## 5. When It Matters

- **077** on a machine holding sensitive data, so nothing is readable by other users by accident.
- **002** on a shared project server, so teammates can edit what you create.
- **022** everywhere else, which is why it is the default.

Services often set their own umask too. A web server creating files with the wrong permissions is usually a umask question and not a `chmod` one.

---

## 6. It Cannot Add

umask only removes permissions. It can never grant one that the base did not include.

So no umask will make new files executable. That is not a limitation to work around. It is the safety property that makes the whole mechanism trustworthy.

---

