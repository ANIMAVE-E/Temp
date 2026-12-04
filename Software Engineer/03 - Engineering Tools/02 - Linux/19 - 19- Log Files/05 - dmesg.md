# dmesg

*Linux › 19: Log Files*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/dmesg

`dmesg` prints the kernel's ring buffer. It is where hardware, driver and low level system messages appear.

---

## 1. Kernel Messages

![dmesg reading the kernel ring buffer](../images/dmesg/1785570109823-720402285.png)

```bash
dmesg                # may need sudo on some systems
dmesg -T             # human readable timestamps
dmesg -w             # follow live
dmesg | tail -30
```

Always use `-T`. The default timestamps are seconds since boot, which nobody can convert in their head.

---

## 2. What Turns Up Here

- A USB device being plugged in or removed.
- Disk errors and file systems being remounted read only.
- The out of memory killer choosing a process to terminate.
- Network interfaces coming up or losing link.
- Driver failures and firmware problems.

```bash
sudo dmesg -T | grep -i error
sudo dmesg -T | grep -i "out of memory"
sudo dmesg -T | grep -iE 'sda|nvme|ata'
```

---

## 3. A Real-Life Analogy

The engine warning lights rather than the trip computer.

It reports what the machinery itself is saying. Nothing about your applications appears here, and everything about the hardware they run on does.

---

## 4. Finding a Device You Just Plugged In

```bash
dmesg -w
# now plug in the USB stick
[  842.113] usb 1-2: new high-speed USB device
[  842.290] sd 2:0:0:0: [sdb] Attached SCSI removable disk
```

This tells you the device name reliably. Guessing that a new disk is `/dev/sdb` and being wrong is how people format the wrong drive.

---

## 5. Why a Process Vanished

```bash
sudo dmesg -T | grep -i "killed process"
[Fri Aug  1 09:44:12 2026] Out of memory: Killed process 4821 (node)
```

When a process disappears with nothing in its own log, this is usually the answer. The kernel ran out of memory and chose something to terminate.

Nothing in the application log will mention it, because the application was not given the chance to write anything.

---

## 6. It Is a Ring Buffer

The buffer has a fixed size and old messages are overwritten by new ones. On a chatty machine, something from last week is gone.

```bash
sudo dmesg -T > /tmp/dmesg-$(date +%F).txt
journalctl -k --since yesterday      # the journal keeps kernel messages too
```

`journalctl -k` shows the same kernel messages from the journal, which is persistent. That is the better place to look for anything historic.

---

## 7. Permission

```bash
dmesg
dmesg: read kernel buffer failed: Operation not permitted

sudo dmesg
```

Many distributions now restrict this to root, since kernel messages can reveal addresses and hardware detail useful to an attacker.

---

