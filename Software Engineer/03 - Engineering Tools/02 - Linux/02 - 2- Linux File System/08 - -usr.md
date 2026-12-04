# /usr

*Linux › 2: Linux File System*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/usr

`/usr` is the largest directory on a typical Linux system. Nearly everything you install ends up inside it.

The name misleads people constantly. It has nothing to do with users.

---

## 1. Not User Files

It stands for Unix System Resources. Personal files live in `/home`. `/usr` holds the software and supporting data that make the system useful.

![The main subdirectories of /usr](../images/usr/1785520099973-710333081.png)

| Location | What it holds |
|---|---|
| /usr/bin | The bulk of installed programs |
| /usr/sbin | Administrative programs |
| /usr/lib | Shared libraries those programs need |
| /usr/share | Data that is not code such as icons and manual pages |
| /usr/local | Software you installed by hand |

---

## 2. A Real-Life Analogy

A hospital has an emergency room and the rest of the hospital.

The emergency room keeps only what is needed to stabilise someone immediately. Everything else, the wards and labs and pharmacy, is the far larger part where most of the work happens.

`/bin` is the emergency room. `/usr` is the rest of the hospital.

---

## 3. The Rule for Installing Things

This is the practical takeaway from the whole topic.

![Package manager software in /usr/bin and hand-installed software in /usr/local/bin](../images/usr/1785520099973-198602601.png)

Anything installed by `apt` or `dnf` goes into `/usr/bin`. That directory is owned by the package manager and it will overwrite what it finds there.

Anything you compile or download yourself belongs in `/usr/local/bin`. It is already in `PATH` and no update will touch it.

> **Rule of thumb**
> 
> If a package manager put it there then leave it alone. If you put it there yourself then it belongs under /usr/local. Mixing the two is how systems end up with a program that mysteriously reverts after every update.

---

## 4. It Can Be Read Only

Nothing under `/usr` needs to change while the system runs. Programs are read and executed but not written to.

That allows something useful. On locked down systems, on embedded devices and on many containers, `/usr` is mounted read only. Nothing can quietly modify a system binary because the file system itself refuses the write.

---

## 5. Where Manual Pages Live

Every time you run `man ls` you are reading a file from `/usr/share/man`.

```bash
man ls            # read the manual
ls /usr/share/man # the pages themselves
```

`/usr/share` is architecture independent by design. The same icons and manuals and documentation work on any processor, so distributions can ship one copy for all of them.

---

## 6. Why It Is So Big

Run `du -sh /usr` and expect several gigabytes.

It holds every program plus every shared library plus all the documentation and icons and translations. That is not waste. Shared libraries are the reason a hundred programs can use the same code without a hundred copies of it on disk.

---

