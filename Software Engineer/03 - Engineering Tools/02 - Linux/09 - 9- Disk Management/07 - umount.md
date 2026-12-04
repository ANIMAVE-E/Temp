# umount

*Linux › 9: Disk Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/umount

`umount` detaches a mounted file system. Note the spelling. There is no n after the u and everyone types it wrong at first.

---

## 1. Detaching

```bash
sudo umount /media/data       # by mount point
sudo umount /dev/sdb1         # by device
```

Either works. The mount point is usually clearer, because a device can in principle be mounted in more than one place.

---

## 2. Why You Must Unmount

Linux buffers writes in memory and flushes them later. A file you saved a second ago may not be on the disk yet.

Unmounting forces those writes out and marks the file system clean. Pulling a USB stick without it is how you end up with a corrupt file or a lost directory.

---

## 3. A Real-Life Analogy

Closing a document before closing the laptop.

The work you typed is in memory. Shutting the lid and hoping is not the same as saving. Unmounting is the save.

---

## 4. Target Is Busy

![umount refusing while something still has the file system open](../images/umount/1785568290010-48408785.png)

```bash
umount: /media/data: target is busy.
```

Something is using it. The usual culprit is a shell whose current directory is inside the mount, and very often that shell is yours.

```bash
cd ~                        # get out of it
lsof +f -- /media/data      # what has it open
fuser -vm /media/data       # same question, different tool
```

Check your own terminal first. It is the answer more often than not.

---

## 5. When It Will Not Let Go

```bash
sudo fuser -km /media/data    # kill whatever is using it
sudo umount -l /media/data    # lazy unmount
```

`fuser -km` kills processes. Read the list with `-vm` before you do that, because it can be a service you did not expect.

A lazy unmount detaches the file system from the tree straight away and finishes cleaning up when the last user lets go. It is a way out of a stuck NFS mount and not something to use routinely.

---

## 6. The Safe Sequence

```bash
sync                       # flush pending writes
sudo umount /media/usb     # detach
# now it is safe to physically remove
```

`sync` is not strictly required, since `umount` flushes anyway. It costs nothing and it is a reasonable habit before removing anything.

---

