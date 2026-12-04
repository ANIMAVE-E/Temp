# /tmp

*Linux › 2: Linux File System*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/tmp

Programs constantly need somewhere to put a file for a minute. A download in progress. A half rendered image. A lock file that says this job is already running.

`/tmp` is that scratch space and everyone on the machine shares it.

---

## 1. Temporary Means Temporary

Anything in `/tmp` can disappear. Most systems empty it on reboot. Many clear files older than a few days while running.

![A temporary file living in /tmp until the next reboot removes it](../images/tmp/1785520297362-588963965.png)

That is not a bug to work around. It is the entire point. Nothing has to remember to clean up because the system does it.

---

## 2. A Real-Life Analogy

A whiteboard in a meeting room.

Anyone can write on it. You use it to work something out. When the next meeting starts it gets wiped and nobody complains, because writing on a whiteboard was never a claim that the note would survive.

`/tmp` is the whiteboard. `/home` is your notebook.

---

## 3. Everyone Can Write Here

Unlike almost every other system directory, `/tmp` is writable by all users. It has to be, because every program needs scratch space.

```bash
ls -ld /tmp    # note the permissions and the trailing t
```

That opens an obvious hole. If anyone can write, can anyone delete somebody else's files?

---

## 4. The Sticky Bit

Linux closes that hole with a permission called the sticky bit. It is the `t` at the end of the permission string.

![The sticky bit letting everyone write while blocking deletion of other users' files](../images/tmp/1785520297362-38773521.png)

With it set, you may create files freely but you may only delete files you own. Without it, one careless `rm` could wipe out work belonging to every user on the machine.

> **Definition**
> 
> The sticky bit is a permission on a directory that restricts deletion to the owner of each file. It exists specifically for shared writable directories like /tmp.

---

## 5. /tmp and /var/tmp

| Directory | Cleared | Use it for |
|---|---|---|
| /tmp | Usually on every reboot | Short lived scratch files |
| /var/tmp | Only after a long period | Work that must survive a restart |

An installer that reboots halfway through uses `/var/tmp`. Anything shorter lived uses `/tmp`.

---

## 6. It Might Be RAM

On many modern systems `/tmp` is not on disk at all. It is a `tmpfs` file system that lives in memory.

That makes it very fast. It also means two things worth knowing. Files vanish on reboot with certainty rather than by policy. And a huge file written to `/tmp` consumes RAM, so writing a fifty gigabyte export there can starve the machine.

```bash
df -h /tmp    # if the type is tmpfs then /tmp is in memory
```

---

## 7. Never Store Anything Real Here

It sounds obvious and people still do it. A script writes its output to `/tmp`, everything works, and the result is gone after the weekend reboot.

If you would be annoyed to lose it then it does not belong in `/tmp`.

---

