# /proc

*Linux › 2: Linux File System*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/proc

`/proc` is the strangest directory on the system. Nothing in it exists on any disk.

It is the kernel presenting its own internal state as if it were a folder full of text files.

---

## 1. A Window Into the Kernel

Every file here is generated the instant you read it. Nothing is stored. The kernel answers the question at the moment you ask.

![The kernel exposing live internal state through /proc](../images/proc/1785520297363-661855434.png)

```bash
cat /proc/cpuinfo    # your processor
cat /proc/meminfo    # memory usage right now
cat /proc/uptime     # seconds since boot
```

Read `/proc/uptime` twice and you get two different answers. It is a live reading rather than a file.

---

## 2. A Real-Life Analogy

A car dashboard.

The speedometer is not storing your speed anywhere. It shows what is true right now. Look again in ten seconds and the number has changed, because it was always a reading and never a record.

`/proc` is the dashboard for the kernel.

---

## 3. One Folder Per Process

Every running process gets a numbered folder here, named after its process id.

![A numbered folder in /proc holding live details of one process](../images/proc/1785520297363-829617248.png)

```bash
ls /proc | head -20              # numbers are process ids
cat /proc/1/cmdline              # what started process 1
ls /proc/$$/fd                   # files your own shell has open
```

`$$` is your shell's own process id. That last command lists every file it currently has open.

---

## 4. This Is Where the Tools Get Their Data

`ps`, `top`, `free` and `htop` do not have magical access to the kernel.

They read `/proc` and format what they find. That is genuinely all they do. Knowing this makes those tools far less mysterious, and it means you can get the same information yourself when no tool is installed.

---

## 5. Some of It Can Be Written

Reading `/proc` reports state. Writing to parts of it changes kernel behaviour immediately.

```bash
cat /proc/sys/net/ipv4/ip_forward           # is packet forwarding on
echo 1 | sudo tee /proc/sys/net/ipv4/ip_forward   # turn it on now
```

Changes made this way are lost on reboot. To make them permanent you put them in `/etc/sysctl.conf` instead, which is the configuration file that gets applied at boot.

---

## 6. /proc and /sys

You will see a sibling directory called `/sys` and wonder what the difference is.

`/proc` came first and holds process information plus a lot of miscellaneous kernel data. `/sys` was added later specifically for devices and drivers, with a cleaner and more consistent layout. New kernel features tend to appear in `/sys`.

---

