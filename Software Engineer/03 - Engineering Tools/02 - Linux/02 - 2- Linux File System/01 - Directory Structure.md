# Directory Structure

*Linux › 2: Linux File System*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/directory-structure

Open a fresh Linux install and run `ls /`. You get about twenty folders with short cryptic names. None of them say Documents or Program Files.

It looks arbitrary. It is not. Every one of those folders holds a specific kind of thing and the layout is the same on every distribution.

---

## 1. One Tree and Only One

Linux has no drive letters. There is no C: and no D:. Everything hangs off a single directory called `/` and that is the top of the world.

![The Linux file system as one tree growing from the root directory](../images/directory-structure/1785520099426-676660763.png)

Your files, the system's programs, its configuration and even your USB stick all live somewhere inside that one tree.

---

## 2. How This Differs From Windows

Windows gives each disk its own letter and its own tree. Plug in a drive and you get E: with a separate root.

![Windows drive letters against the single Linux tree](../images/directory-structure/1785520099428-411921777.png)

Linux does the opposite. A new disk gets attached to a folder inside the existing tree. That act is called mounting.

![A USB stick mounted into the existing tree at /media/usb](../images/directory-structure/1785520099429-620305580.png)

So a path never tells you which physical disk something is on. That is deliberate. You can move data to a bigger disk and every path keeps working.

> **Definition**
> 
> Mounting is attaching a storage device to a directory in the file system tree. After a disk is mounted at /media/usb reading that directory reads the device. Unmounting detaches it again.

---

## 3. A Real-Life Analogy

Think of a large office building with one entrance.

Reception is on the ground floor. Accounts is on the second. Storage is in the basement. You never say which wall a room is built into. You say the floor and the room number and anyone can find it.

The tree works the same way. `/etc/hosts` is a location and not a disk.

---

## 4. The Folders You Will Actually Meet

| Directory | What lives there |
|---|---|
| /bin | Essential commands like ls and cp |
| /etc | System configuration files |
| /home | One folder per user for personal files |
| /var | Data that grows such as logs |
| /usr | Most installed software |
| /tmp | Scratch files that get cleared |
| /dev | Devices represented as files |
| /proc | Live kernel and process information |
| /boot | The kernel and boot loader |

The next several topics take these one at a time. For now just notice that each has one clear job.

---

## 5. Why It Is Standard

This layout has a written specification called the Filesystem Hierarchy Standard. Distributions follow it.

That is why you can log into a stranger's server and know where the config lives. It is why a script written for Ubuntu usually runs on Debian. The agreement is worth more than any single clever design.

---

## 6. Absolute and Relative Paths

A path that starts with `/` begins at the root and always means the same file.

A path that does not start with `/` begins wherever you currently are. Move somewhere else and it points at something different.

![An absolute path always resolving the same way while a relative path depends on where you stand](../images/directory-structure/1785520099429-67824992.png)

```bash
cd /etc          # absolute, works from anywhere
cd ..            # relative, go up one level
cd ../var/log    # relative, depends on where you started
```

Use absolute paths in scripts. A script does not know where someone will run it from.

---

## 7. Everything Is a File

This is the idea that ties the tree together. Your disk is a file in `/dev`. A running process is a folder in `/proc`. Even a keyboard is a file.

Because of that, the same handful of commands work on all of them. You will see how far this goes when we reach `/dev` and `/proc`.

---

