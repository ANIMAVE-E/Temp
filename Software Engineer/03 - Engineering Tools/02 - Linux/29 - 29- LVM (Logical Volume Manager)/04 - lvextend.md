# lvextend

*Linux › 29: LVM (Logical Volume Manager)*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/lvextend

`lvextend` grows a logical volume. It is the reason to use LVM in the first place.

---

## 1. Two Steps Not One

![Adding a disk then extending the group the volume and the file system](../images/lvextend/1785571019570-432963350.png)

```bash
sudo lvextend -L +50G /dev/myvg/data
sudo resize2fs /dev/myvg/data              # ext4
sudo xfs_growfs /data                      # xfs
```

Growing the volume gives it more blocks. The file system inside still thinks it is the old size until you grow that too.

Forgetting the second command is the most common LVM confusion. `lvs` shows the new size and `df` does not.

---

## 2. Doing Both at Once

```bash
sudo lvextend -r -L +50G /dev/myvg/data
sudo lvextend -r -l +100%FREE /dev/myvg/data
```

`-r` resizes the file system as part of the same command. It works out which file system is in use and calls the right tool.

This is the form to use. It removes the possibility of doing half the job.

---

## 3. A Real-Life Analogy

Moving a wall and then laying the extra flooring.

The room is bigger the moment the wall moves. It is not usable until the floor covers the new space.

---

## 4. The Full Sequence

```bash
df -h /data                          # 100% full
sudo vgs                             # is there free space

# if not, add a disk
sudo pvcreate /dev/sdd
sudo vgextend myvg /dev/sdd

sudo lvextend -r -l +100%FREE /dev/myvg/data
df -h /data                          # more space, no downtime
```

The whole operation runs on a mounted, live file system. Applications keep working throughout.

---

## 5. Growing Is Safe Shrinking Is Not

```bash
sudo lvreduce -r -L -20G /dev/myvg/data     # risky
```

Growing an ext4 or xfs file system online is a well trodden operation. Shrinking requires unmounting, and XFS cannot shrink at all.

Back up before shrinking anything. Getting the order wrong, shrinking the volume before the file system, destroys data immediately.

---

## 6. Sizes Are Absolute or Relative

```bash
sudo lvextend -L 200G /dev/myvg/data      # set the total to 200G
sudo lvextend -L +50G /dev/myvg/data      # add 50G to whatever it is
```

The plus sign is the difference and it is easy to miss. Without it you are stating the final size, and asking for less than the current size is a shrink.

---

## 7. On a Cloud Disk

```bash
# after growing the volume in the cloud console
sudo growpart /dev/sda 2                  # grow the partition
sudo pvresize /dev/sda2                   # tell LVM about it
sudo lvextend -r -l +100%FREE /dev/myvg/root
```

A cloud provider growing the underlying disk is only the first step. The partition, the physical volume, the logical volume and the file system all need to be told, in that order.

---

