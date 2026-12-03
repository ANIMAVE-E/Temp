# Hard Links

*Linux › File System*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-hard-links

Navya was a DevOps engineer at a logistics company in Hyderabad that generated GST invoices for about 3,000 transport partners. Every invoice was a PDF on a 500 GB volume mounted at `/srv`, and the folder had grown to 118 GB. Finance wanted 30 days of nightly backups, so that any invoice deleted by mistake could be restored as it was on any given day.

The first version of the backup job was simple: copy the whole folder to a 2 TB backup volume every night at 1 AM, into a folder named after the date. On day 17 the job failed with `No space left on device`. Seventeen full copies of 118 GB had filled the disk, even though fewer than 2 GB of invoices changed on a normal day. The storage bill was heading towards ₹15,000 a month for what was mostly the same files saved again and again. The answer was already built into the Linux file system: hard links.

![Map of this topic. A black header node, Hard Links, points to a dashed box with six parts. What a hard link is, another name for the same inode. Inodes and names, where data really lives. Rules and limits, no directories and same disk only. Link count, when data is really freed. Snapshot backups, Navya's 2 TB problem. And interview questions, what they really ask.](../images/linux-hard-links/1796020842844-584647278.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Hard Link Is

> 💡 **In one line**
> 
> A hard link is an extra name for the same file: a second directory entry that points to the same inode, so both names share exactly the same data, owner and permissions, and neither one is the original.

In the last topic you saw that a symbolic link stores a path. A hard link is different in kind. It does not point to another name at all. It points directly at the file's inode, the record that holds the file's details and the location of its data. Two hard links to one file are equal partners. Edit the content through one name and the other name shows the change instantly, because there is only one set of bytes.

> A symlink points to a name. A hard link is a name.

---

## 2. Inodes and Names

To understand hard links you need one idea about Linux file systems such as ext4 and XFS. A file is really two separate things.

- **The inode:** a numbered record with the owner, permissions, size, timestamps, link count and the location of the data blocks. It has no file name in it.
- **The directory entry:** a line inside a directory that says "this name maps to inode number N". That is all a file name is.

Every normal file starts life with one directory entry, so its link count is 1. A hard link simply adds another directory entry that maps a new name to the same inode number.

![Two names, one file. Two white nodes at the top, name one invoices/2026-11/INV-58213.pdf and name two archive/INV-58213.pdf, both point down to one yellow node, inode 1835121, which holds the owner, mode, size and a link count of 2. The inode points down to a black node, data blocks, the 248 KB of PDF bytes.](../images/linux-hard-links/1796020843673-688112991.png)

*Both names are equal. The inode and the data exist only once.*

You can see inode numbers with `ls -i` and check how many inodes a file system has left with `df -i`. A hard link uses no new inode and no new data block, which is exactly why it is so cheap.

---

## 3. Creating Hard Links with ln

The command is plain `ln` with no `-s`. As with symlinks, the existing file comes first and the new name second. The outputs below are from an Ubuntu 24.04 server where `/srv` is an ext4 volume; your numbers will differ.

```bash
cd /srv
ln invoices/2026-11/INV-58213.pdf archive/INV-58213.pdf
ls -li archive/INV-58213.pdf invoices/2026-11/INV-58213.pdf
```

*Create a second name for the invoice, then list both names with their inode numbers.*

```plaintext
1835121 -rw-r--r-- 2 billing billing 248311 Nov 30 09:41 archive/INV-58213.pdf
1835121 -rw-r--r-- 2 billing billing 248311 Nov 30 09:41 invoices/2026-11/INV-58213.pdf
```

Three things prove these are the same file. The first column, the inode number, is identical. The third column, the link count, is now 2 on both lines. And there is no `l` and no arrow, because neither name is a link in the symlink sense. Both are ordinary files.

```bash
stat -c '%i %h %s %n' invoices/2026-11/INV-58213.pdf
```

*`%i` is the inode, `%h` the hard link count, `%s` the size in bytes and `%n` the name.*

```plaintext
1835121 2 248311 invoices/2026-11/INV-58213.pdf
```

---

## 4. Link Count and When Data Is Really Deleted

This is the part interviewers love. `rm` does not delete a file. It removes one directory entry and lowers the link count by one. The kernel frees the inode and its data blocks only when two things are both true: the link count has reached zero and no running process still has the file open.

```bash
rm invoices/2026-11/INV-58213.pdf
ls -li archive/INV-58213.pdf
```

```plaintext
1835121 -rw-r--r-- 1 billing billing 248311 Nov 30 09:41 archive/INV-58213.pdf
```

The invoice survives under its other name with a link count of 1. Nothing was copied and nothing was lost. The same rule explains a classic incident: someone deletes a 20 GB log that a process still has open, and `df` shows no space freed. `lsof +L1` lists open files whose link count is already zero, which finds the culprit quickly.

#### Directories have link counts too

```bash
mkdir -p demo/a demo/b
ls -ld demo
```

```plaintext
drwxrwxr-x 4 ubuntu ubuntu 4096 Nov 30 10:02 demo
```

On ext4 a new directory starts at 2: its name in the parent and its own `.` entry. Each subdirectory adds one more through its `..` entry. Two subdirectories give 4. Only the file system creates these links. You cannot.

---

## 5. Finding Hard Links

Since no name is special, you find hard links by inode, not by an arrow.

```bash
find /srv -xdev -samefile /srv/archive/INV-58190.pdf
find /srv -xdev -type f -links +1 | head -3
```

*`-samefile` lists every name for this inode. `-links +1` lists files with more than one name. `-xdev` keeps find on one file system, where inode numbers are unique.*

```plaintext
/srv/archive/INV-58190.pdf
/srv/invoices/2026-11/INV-58190.pdf
/srv/archive/INV-58190.pdf
/srv/archive/INV-58177.pdf
/srv/archive/INV-58164.pdf
```

`find /srv -xdev -inum 1835342` does the same job when you only know the number. Also remember that `du` counts each inode once per run. That is why `du -sh` on a folder full of hard links can report far less than adding up every file size by hand.

---

## 6. Rules, Limits and How They Compare with Symlinks

Hard links have two firm limits, and both come from how inodes work.

```bash
ln /srv/invoices/2026-11/INV-58213.pdf /home/ubuntu/INV-58213.pdf
ln /srv/invoices /srv/invoices-link
```

*Here `/srv` is a separate EBS volume and `/home` is on the root disk.*

```plaintext
ln: failed to create hard link '/home/ubuntu/INV-58213.pdf' => '/srv/invoices/2026-11/INV-58213.pdf': Invalid cross-device link
ln: /srv/invoices: hard link not allowed for directory
```

- **Same file system only:** inode numbers are unique only inside one file system, so a name on another disk cannot point to them.
- **No directories:** a directory with two parents could create loops that break tools like find and fsck, so Linux refuses.
- **Protected hard links:** with `fs.protected_hardlinks = 1`, the default on most distributions, you cannot hard link a file you neither own nor can read and write.

|  | Hard link | Symbolic link |
|---|---|---|
| Points to | The inode directly | A path, as text |
| Across file systems | No | Yes |
| To directories | No | Yes |
| If the other name is deleted | Data stays reachable | Link breaks |
| Extra inode used | No | Yes, a small one |
| Spotting it in ls -l | Link count above 1 | l at the start and an arrow |

---

## 7. Navya's Snapshot Backups

Navya replaced the nightly full copy with **hard link snapshots**. Each night `rsync` builds a complete new folder, but for every file that has not changed since yesterday, it creates a hard link to yesterday's copy instead of writing the data again. Every snapshot looks like a full backup, yet only new or changed invoices take up space.

![How a hard link snapshot is built, from top to bottom. The source folder /srv/invoices goes into rsync with --link-dest, highlighted in yellow, which compares each file with yesterday's snapshot. It splits into two paths: an unchanged file becomes a hard link with no new data, and a new or changed file is copied fresh. Both paths meet in a black node, today's snapshot, a full tree at a small cost.](../images/linux-hard-links/1796020844239-280532763.png)

*Unchanged files cost nothing. Only the day's changes use new space.*

```bash
#!/usr/bin/env bash
set -euo pipefail

SRC=/srv/invoices/
DEST=/backup/invoices
TODAY=$(date +%F)

mkdir -p "$DEST"
if [ -d "$DEST/latest" ]; then
  rsync -a --delete --link-dest="$DEST/latest" "$SRC" "$DEST/$TODAY"
else
  rsync -a --delete "$SRC" "$DEST/$TODAY"
fi
ln -sfn "$TODAY" "$DEST/latest"
rm -rf "${DEST:?}/$(date -d '31 days ago' +%F)"
```

*snapshot.sh: one full looking snapshot per night, linked against the previous one, keeping 30 days.*

`--link-dest` tells rsync where yesterday's snapshot lives. The `latest` symlink from the previous topic always points at the newest folder. The last line deletes the snapshot from 31 days ago. Deleting it only lowers link counts, so files still used by newer snapshots stay safe.

```bash
du -sh /backup/invoices/2026-11-29 /backup/invoices/2026-11-30
du -sh /backup/invoices
```

*Run on the backup server after 30 nights.*

```plaintext
118G	/backup/invoices/2026-11-29
1.3G	/backup/invoices/2026-11-30
152G	/backup/invoices
```

The second line is not a mistake. `du` already counted the shared inodes under the first folder, so it shows only what the newer snapshot added. Thirty days of complete backups now fit in 152 GB instead of more than 3.5 TB, and restoring one invoice is a plain `cp` from the right date folder.

> 💡 **Why this worked**
> 
> Navya did not compress anything or buy a smarter tool. Most files never change, and a hard link lets many snapshots share one copy of each unchanged file while each snapshot still looks complete on its own.

> **Note**
> 
> Hard link snapshots live on the same disk, so they protect against mistakes like deleted or overwritten files, not against losing the disk. Navya also syncs the newest snapshot to S3 every night for that.

---

## 8. Common Myths

**✅ Pros**

- Reality: after ln, both names are equal and neither is the original.
- Reality: a hard link uses no extra data blocks, only one more directory entry.
- Reality: rm removes a name; data is freed only when the count hits zero and nothing holds it open.
- Reality: editing through either name changes the one shared file.

**❌ Cons**

- Myth: one name is the real file and the other is a pointer to it.
- Myth: a hard link is a copy that doubles the disk usage.
- Myth: rm always frees the disk space straight away.
- Myth: changing the file through one name leaves the other name untouched.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hard linking across disks | ln fails with Invalid cross-device link | Use a symlink, or keep both names on one file system |
| Editing a file inside a snapshot | Every snapshot sharing that inode changes too | Treat snapshots as read only; restore with cp |
| Using sed -i on one name | sed writes a new file, so the names now differ | Know which tools replace files and check with ls -i |
| Adding up file sizes by hand | Shared data is counted many times | Use du, which counts each inode once per run |
| Calling snapshots a full backup | A dead disk takes every snapshot with it | Also copy data to another disk or to S3 |

---

## 10. Interview Questions on This Topic

Hard links are a favourite follow up right after the symlink question.

| Question | What a strong answer includes |
|---|---|
| Hard link versus soft link? | Inode versus path, file system and directory limits, behaviour on delete |
| What is the link count in ls -l? | Number of directory entries pointing to the inode |
| Why can you not hard link a directory? | Loops would break tree walking tools; only the file system makes . and .. |
| Deleted a big file but df shows no space freed? | A process still holds it open; find it with lsof +L1, then restart or truncate |
| How do incremental snapshots save space? | rsync --link-dest hard links unchanged files to the previous snapshot |

#### A weak answer and a strong one

> A hard link is a copy of the file, and a soft link is a shortcut.

> A hard link is a second directory entry for the same inode, so both names share the data and the link count goes up. The data is freed only when the count is zero and no process has it open. Hard links cannot cross file systems or point to directories. I used them with rsync --link-dest to keep 30 days of invoice snapshots in 152 GB instead of more than 3.5 TB.

The weak answer repeats the most common wrong idea. The strong one explains inodes, the deletion rule and the limits, then backs it with a real number.

---

## 11. Try This Today

About 15 minutes on WSL, a Multipass VM or a free tier Ubuntu instance.

1. Run `echo v1 > a.txt`, then `ln a.txt b.txt` and `ls -li a.txt b.txt`. Check the inode numbers and link count.
2. Run `echo v2 >> b.txt` and then `cat a.txt`. Both lines appear, because there is one file.
3. Delete `a.txt` and confirm `b.txt` still works with a link count of 1.
4. Try `ln /etc /tmp/etc-link` and read the error.
5. Make two snapshots of a small folder with `rsync -a --link-dest`, then compare `du -sh` on each snapshot and on both together.

---

## 12. Key Takeaways

- A hard link is another directory entry for the same inode; all names are equal.
- rm lowers the link count, and data is freed only at zero with no open handles.
- Hard links cannot cross file systems or point to directories.
- ls -li, stat, find -samefile and find -links +1 reveal hard links by inode.
- rsync --link-dest builds full looking snapshots where unchanged files cost nothing.
- Next up is **ls**, which goes deep into the command you have used all along, with the flags for sorting, sizes, inodes and hidden files.
