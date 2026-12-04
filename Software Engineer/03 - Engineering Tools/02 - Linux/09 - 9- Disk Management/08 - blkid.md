# blkid

*Linux › 9: Disk Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/blkid

`blkid` reports the UUID, label and file system type of block devices. Its main job is giving you the identifier that belongs in `/etc/fstab`.

---

## 1. What It Prints

```bash
sudo blkid
/dev/sda1: UUID="A1B2-C3D4" TYPE="vfat" PARTLABEL="EFI"
/dev/sda2: UUID="f7a2b1c3-..." TYPE="ext4"
/dev/sdb1: LABEL="backup" UUID="9d8c7b6a-..." TYPE="ext4"
```

Each line is a device with its identifiers. The UUID is generated when the file system is created and does not change.

---

## 2. Why Device Names Are Not Enough

![A device name that can change against a UUID that does not](../images/blkid/1785568290806-388663312.png)

`/dev/sdb` is assigned in the order the kernel finds disks. Add a drive, change a cable, boot with a USB stick plugged in, and what was `sdb` is now `sdc`.

An `/etc/fstab` written with device names then mounts the wrong disk, or fails to mount and drops the machine into emergency mode at boot.

---

## 3. A Real-Life Analogy

Identifying someone by where they are sitting against by their name.

Third seat from the door works until somebody moves. The name keeps working regardless of the seating.

---

## 4. The fstab Workflow

```bash
sudo blkid /dev/sdb1
/dev/sdb1: UUID="9d8c7b6a-1234-5678-9abc-def012345678" TYPE="ext4"

# add to /etc/fstab
UUID=9d8c7b6a-1234-5678-9abc-def012345678  /media/backup  ext4  defaults  0  2

sudo mount -a    # test it
```

Copy the UUID exactly. A single wrong character means the mount fails, and depending on the options that can stop the boot.

---

## 5. Labels Are Easier to Read

```bash
sudo e2label /dev/sdb1 backup     # set a label on ext4
sudo blkid /dev/sdb1              # confirm it
```

A label is a name you choose. In `fstab` you can then write `LABEL=backup` instead of a long UUID.

Labels are more readable and slightly less safe, because two disks can carry the same label and then the wrong one may be mounted. UUIDs are unique by construction.

---

## 6. Related Commands

```bash
lsblk -f                  # the same information as a tree
findmnt --real            # what is mounted right now
sudo blkid -p /dev/sdb1   # probe the device directly, ignoring the cache
```

`lsblk -f` is usually nicer to read. `blkid` is the one to use in scripts, because its output is easy to parse and it accepts a single device argument cleanly.

```bash
UUID=$(sudo blkid -s UUID -o value /dev/sdb1)
echo "UUID=$UUID /media/backup ext4 defaults 0 2" | sudo tee -a /etc/fstab
```

---

