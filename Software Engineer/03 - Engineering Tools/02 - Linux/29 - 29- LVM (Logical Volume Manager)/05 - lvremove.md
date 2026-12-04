# lvremove

*Linux › 29: LVM (Logical Volume Manager)*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/lvremove

`lvremove` deletes a logical volume and everything on it. There is no undo.

---

## 1. Removing

![Removing a volume returning its space and destroying its data](../images/lvremove/1785571499209-560392348.png)

```bash
sudo umount /data
sudo lvremove /dev/myvg/data
Do you really want to remove active logical volume myvg/data? [y/n]: y
```

It asks for confirmation, which is one of the few LVM commands that does. Unmount first or it refuses.

---

## 2. A Real-Life Analogy

Demolishing a room rather than moving its wall.

The space returns to the pool and everything that was in the room is gone with it.

---

## 3. Before You Do

```bash
sudo lvs                     # confirm the exact name
lsblk                        # confirm what is mounted where
df -h /data                  # confirm you have the right volume
# take a backup
```

The name in `lvs` and the mount point in `df` should agree with what you intend to remove. Checking both takes seconds.

---

## 4. Remove From fstab Too

```bash
sudo nano /etc/fstab      # delete the line for this volume
```

Leaving a stale `fstab` entry means the next boot tries to mount a volume that no longer exists. Depending on the options, that can stop the boot entirely.

This is a genuinely common way to make a machine unbootable long after the actual change.

---

## 5. Snapshots Are Removed the Same Way

```bash
sudo lvremove /dev/myvg/data-snap
```

Snapshots consume space and slow writes to the origin volume while they exist. Removing them promptly after a backup is part of the routine.

```bash
sudo lvs -o +origin,snap_percent
```

That shows which volumes are snapshots and how full each one is.

---

## 6. Forcing It

```bash
sudo lvremove -f /dev/myvg/data
```

`-f` skips the confirmation. Reasonable in a tested script and a poor idea when typing by hand, since the prompt is the last chance to notice a wrong name.

---

## 7. Reclaiming the Space

```bash
sudo lvremove /dev/myvg/old
sudo vgs                             # VFree has grown
sudo lvextend -r -l +100%FREE /dev/myvg/data
```

Space from a removed volume goes back to the group and can be given to another volume immediately. That reallocation is exactly what LVM exists for.

---

