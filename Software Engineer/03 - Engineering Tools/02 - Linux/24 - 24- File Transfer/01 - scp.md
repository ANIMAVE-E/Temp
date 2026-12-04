# scp

*Linux › 24: File Transfer*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/scp-file-transfer

An earlier module covered `scp` as part of SSH. This one is about choosing it, and when one of the alternatives is better.

---

## 1. Where It Fits

![Choosing a transfer tool by what you are actually doing](../images/scp-file-transfer/1785570757646-888599161.png)

`scp` is the right answer for one file or one folder, moved once, over a connection you already have.

```bash
scp report.pdf server:/tmp/
scp server:/var/log/app.log ./
scp -r site/ server:/var/www/
```

---

## 2. Why It Is Simple

There is nothing to install and nothing to configure. If `ssh` to a host works, `scp` to it works with the same key and the same config entry.

```bash
scp file.txt prod:/tmp/     # uses your ~/.ssh/config
```

---

## 3. A Real-Life Analogy

Handing something over during a conversation you were already having.

No separate arrangement and no extra trip. It works because the channel was already open.

---

## 4. Where It Falls Down

- It copies everything every time, even files that have not changed.
- An interrupted transfer starts from the beginning.
- There is no useful progress output for a large directory.
- It cannot exclude files.

All four of those are reasons to use `rsync` instead, which is the next topic.

---

## 5. Compression Helps

```bash
scp -C large.sql server:/tmp/
```

`-C` compresses in transit. On text or SQL over a slow link the difference is large, and on already compressed files it achieves nothing and costs CPU.

---

## 6. Preserving Attributes

```bash
scp -p script.sh server:/opt/
scp -rp site/ server:/var/www/
```

Without `-p` the copy arrives with a new timestamp and default permissions. For a script that needs to stay executable, that matters.

---

## 7. In a Script

```bash
scp -q -o BatchMode=yes backup.tar.gz server:/backups/ || {
    echo "Transfer failed" >&2
    exit 1
}
```

`BatchMode=yes` stops it prompting for a password. Without it, an unattended job with a broken key hangs forever waiting for input nobody will give.

---

