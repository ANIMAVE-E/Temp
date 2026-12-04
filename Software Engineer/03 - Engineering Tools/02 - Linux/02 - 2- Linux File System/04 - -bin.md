# /bin

*Linux › 2: Linux File System*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/bin

You type `ls` and something lists your files. But `ls` is not built into the shell. It is a program sitting on disk.

`/bin` is where those programs live.

---

## 1. Binary Means Program

The name is short for binaries. A binary is a compiled program that the machine can run directly.

Almost every basic command you know is a file in here.

```bash
ls /bin | head    # look at what is available
which ls          # find out where a command actually lives
```

---

## 2. How the Shell Finds Them

You never type `/bin/ls`. You type `ls` and it works. That is because of a variable called `PATH`.

![The shell searching PATH to find the program you named](../images/bin/1785520099429-542719662.png)

`PATH` holds a list of directories. The shell walks that list in order and runs the first match it finds.

```bash
echo $PATH   # the list of directories that get searched
```

> **Why this matters**
> 
> If a command reports 'command not found' the program may well be installed. It just is not in a directory listed in PATH. This is the single most common cause of that error.

---

## 3. A Real-Life Analogy

A workshop keeps its most used tools on a rack by the door.

Hammer, screwdriver, tape measure. Nothing specialised. Just the things you reach for constantly and cannot work without.

`/bin` is that rack. Specialist tools are stored deeper in the building at `/usr/bin`.

---

## 4. /bin and /sbin

![Everyday commands in /bin and administrative tools in /sbin](../images/bin/1785520099429-594338998.png)

`/sbin` holds system binaries. Tools for formatting disks, configuring networks and shutting the machine down.

Anyone can run things from `/bin`. Things in `/sbin` generally need root, because they change the machine rather than your files.

---

## 5. The Modern Merge

Historically `/bin` held commands needed to boot and repair a broken system. `/usr/bin` held everything else. This mattered when `/usr` lived on a separate disk mounted later during boot.

Disks are large now and that split earns nothing. Most distributions merged them. On a current Ubuntu, `/bin` is a link pointing at `/usr/bin`.

```bash
ls -ld /bin   # on many systems this shows a symlink to usr/bin
```

You will still see both paths written everywhere. They usually mean the same place now.

---

## 6. Do Not Put Your Own Programs Here

`/bin` belongs to the package manager. Copy a file in by hand and the next system update may overwrite or remove it.

Software you install yourself belongs in `/usr/local/bin`. It is already in `PATH` and nothing manages it but you.

---

