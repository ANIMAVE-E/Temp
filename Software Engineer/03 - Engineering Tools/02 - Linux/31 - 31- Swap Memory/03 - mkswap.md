# mkswap

*Linux › 31: Swap Memory*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/mkswap

`mkswap` formats a file or partition as swap space. It is the step between creating the space and turning it on.

---

## 1. The Three Steps

![Creating space formatting it as swap then activating it](../images/mkswap/1785571019571-887409210.png)

```bash
sudo fallocate -l 4G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
```

Create, permission, format, activate. Skipping the `chmod` produces a warning and leaves memory contents readable by any user.

---

## 2. A Real-Life Analogy

Fitting out a room before it can be used for storage.

The empty room existed. Shelving and labelling it is what makes it usable, and only then does anything get put in.

---

## 3. Swap File or Partition

|  | File | Partition |
|---|---|---|
| Resizing | Easy recreate it | Requires repartitioning |
| Creating later | Any time | Needs free disk space |
| Performance | Effectively the same | Marginally better |
| Hibernation | Possible but fiddly | Straightforward |

Swap files used to be slower. On modern kernels and file systems the difference is negligible, and the flexibility is worth more.

---

## 4. Making It Permanent

```bash
sudo swapon --show
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
sudo swapon -a      # test the fstab entry
```

Test with `swapon -a` before rebooting. A malformed `fstab` line can stop the boot, and finding out at reboot time is worse.

---

## 5. Using a UUID

```bash
sudo mkswap /dev/sdb2
mkswap: /dev/sdb2: UUID=1a2b3c4d-...

# in fstab
UUID=1a2b3c4d-... none swap sw 0 0
```

For a swap partition, use the UUID rather than the device name. Device names change when disks are added and the wrong device being formatted as swap destroys it.

---

## 6. Do Not Use fallocate on Btrfs

```bash
sudo dd if=/dev/zero of=/swapfile bs=1M count=4096
# or on btrfs
sudo btrfs filesystem mkswapfile --size 4g /swapfile
```

`fallocate` creates a sparse file, which some file systems cannot use for swap. Btrfs in particular needs its own command, and `dd` is the portable fallback.

---

## 7. Checking It Worked

```bash
swapon --show
NAME       TYPE  SIZE USED PRIO
/swapfile  file    4G   0B   -2

free -h
```

Size and priority appear immediately. `USED` at zero on a healthy machine is exactly what you want to see.

---

