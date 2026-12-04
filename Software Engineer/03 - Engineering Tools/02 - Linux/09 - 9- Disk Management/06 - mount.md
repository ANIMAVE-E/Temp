# mount

*Linux › 9: Disk Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/mount

A partition with a file system on it is still not reachable. `mount` attaches it to a directory so it becomes part of the tree.

---

## 1. Attaching a Device

![A partition attached to a directory and becoming part of the tree](../images/mount/1785568290010-102616610.png)

```bash
sudo mkdir -p /media/data
sudo mount /dev/sdb1 /media/data
ls /media/data
```

After that, reading `/media/data` reads the device. The directory is called the mount point and it must exist beforehand.

---

## 2. A Real-Life Analogy

Connecting a new wing to a building with a corridor.

The wing already existed. It was just unreachable. Building the corridor does not change the wing, it makes it part of the same building.

---

## 3. Seeing What Is Mounted

```bash
mount                # everything, including a lot of noise
findmnt              # the same as a readable tree
findmnt /media/data  # just this one
mount | column -t    # aligned columns
```

`findmnt` is much easier to read than bare `mount`, which lists dozens of virtual file systems you did not ask about.

---

## 4. Mounting Hides What Was There

![Existing files in a directory hidden while something is mounted over it](../images/mount/1785568290010-265965023.png)

If the mount point already contained files, they disappear from view while the mount is active.

They are not deleted. Unmount and they come back. But the space they occupy is still used, which explains the occasional case of a disk that is full with no visible cause.

---

## 5. Options

```bash
sudo mount -o ro /dev/sdb1 /media/data      # read only
sudo mount -o noexec,nosuid /dev/sdb1 /media/data
sudo mount -t ext4 /dev/sdb1 /media/data   # state the type explicitly
```

`ro` is the right choice when investigating a suspect disk. Nothing you do can make the problem worse.

`noexec` stops anything on that device being run as a program, which is sensible for a USB stick or a data volume.

---

## 6. Making It Survive a Reboot

A mount made this way is gone after a restart. To make it permanent it goes in `/etc/fstab`.

![A device name that can change against a UUID that does not](../images/mount/1785568290806-388663312.png)

```bash
sudo blkid /dev/sdb1        # get the UUID
sudo nano /etc/fstab
UUID=a1b2c3d4  /media/data  ext4  defaults  0  2
sudo mount -a               # test it without rebooting
```

Use the UUID and not `/dev/sdb1`. Device names depend on detection order and can change when hardware is added.

> **Always test with mount -a**
> 
> A mistake in fstab can stop the machine booting. Running mount -a applies the file immediately and shows you the error while you still have a working system to fix it in.

---

