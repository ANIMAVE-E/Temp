# rsync

*Linux › 24: File Transfer*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/rsync

`rsync` synchronises directories. It copies only what changed, which makes it the right tool for anything you transfer more than once.

---

## 1. Only the Differences

![scp copying everything against rsync copying only changes](../images/rsync/1785570537669-184704681.png)

```bash
rsync -avz project/ server:/opt/project/
```

The first run copies everything. The second run copies almost nothing, because it compares what is already there.

On a large directory where a few files changed, this turns twenty minutes into two seconds.

---

## 2. The Flags You Always Use

| Flag | Does |
|---|---|
| -a | Archive that preserves permissions times links and recurses |
| -v | Verbose list what is transferred |
| -z | Compress in transit |
| -P | Show progress and allow resuming |
| --delete | Remove files on the destination that are gone from the source |

```bash
rsync -avzP source/ dest/
```

`-avzP` is the combination most people type without thinking. It is a sensible default for almost any transfer.

---

## 3. The Trailing Slash Matters

![The trailing slash deciding whether the folder itself is copied](../images/rsync/1785570537669-927283070.png)

```bash
rsync -av src/ dest/     # contents of src go into dest
rsync -av src dest/      # dest/src is created
```

This is the single most common `rsync` mistake. One character decides whether you get `dest/file.txt` or `dest/src/file.txt`.

> **Always dry run first**
> 
> rsync -avn shows exactly what would happen without transferring anything. On a command with --delete this is not optional because the wrong slash can delete the entire destination.

---

## 4. A Real-Life Analogy

Updating a shelf against replacing it.

You compare what is there with what should be there and change only the difference. Emptying the shelf and refilling it gives the same result and takes all afternoon.

---

## 5. Mirroring Exactly

```bash
rsync -avn --delete source/ backup/     # dry run first
rsync -av --delete source/ backup/      # then for real
```

`--delete` makes the destination match the source exactly, including removing files. It is what you want for a mirror and it is genuinely dangerous with a typo.

---

## 6. Excluding Things

```bash
rsync -avz --exclude='node_modules' --exclude='*.log' \
      --exclude='.git' project/ server:/opt/project/

rsync -avz --exclude-from=.rsyncignore project/ server:/opt/
```

Excluding dependency folders often reduces a transfer by ninety percent. Putting the list in a file keeps the command readable.

---

## 7. Over SSH and With Bandwidth Limits

```bash
rsync -avz -e "ssh -p 2222" src/ server:/dest/
rsync -avz --bwlimit=1000 src/ server:/dest/     # 1 MB per second
rsync -avz --partial --append-verify huge.iso server:/tmp/
```

`--bwlimit` stops a backup saturating the link during working hours. `--partial` keeps what transferred so a retry resumes rather than restarts.

---

