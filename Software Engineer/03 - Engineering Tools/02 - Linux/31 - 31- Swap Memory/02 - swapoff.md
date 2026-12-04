# swapoff

*Linux › 31: Swap Memory*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/swapoff

`swapoff` deactivates swap. It moves everything back into RAM first, which is what makes it slow and occasionally dangerous.

---

## 1. Turning It Off

```bash
sudo swapoff /swapfile
sudo swapoff -a          # everything
free -h                  # swap now shows zero
```

The command does not return until every page has been read back into memory.

---

## 2. It Needs Free RAM

![swapoff requiring enough free memory to bring pages back](../images/swapoff/1785571499210-363685792.png)

```bash
free -h
Swap:  4.0Gi  3.2Gi  800Mi
```

With 3.2 GB in swap, `swapoff` needs 3.2 GB of free RAM to bring it back. If there is not enough, the command fails or the kernel starts killing processes.

Always check `free -h` first. This is the one genuinely risky thing about the command.

---

## 3. A Real-Life Analogy

Closing the overflow storage room.

Everything in it has to come back to the office first. If there is no space on the shelves, the move cannot happen.

---

## 4. Why You Would

- Resizing or replacing a swap file.
- Moving swap to a faster disk.
- Benchmarking without swap in the way.
- A database or latency sensitive service where swapping is worse than failing.

---

## 5. Resizing a Swap File

```bash
sudo swapoff /swapfile
sudo rm /swapfile
sudo fallocate -l 8G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
```

Swap files cannot be resized in place. The sequence is remove and recreate, and `chmod 600` matters because `mkswap` warns about insecure permissions.

---

## 6. Disabling It Permanently

```bash
sudo swapoff -a
sudo nano /etc/fstab      # comment out the swap line
```

Kubernetes historically required swap to be off, which is why this appears in a lot of container documentation.

On a general server, disabling swap means the out of memory killer acts sooner. That is a deliberate trade and not automatically an improvement.

---

## 7. When It Hangs

```bash
sudo swapoff -a &
watch free -h
```

On a machine with several gigabytes in swap this can take many minutes and the machine is slow throughout.

It is not stuck. Watching `free -h` shows the swap figure falling, which confirms it is working.

---

