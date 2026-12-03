# sort

*Linux › Text Processing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-sort

Joseph was a DevOps engineer at a video streaming startup in Kochi. At 1 AM on a Saturday an alert fired: the 500 GB `/data` volume on the upload server was 97% full. Creators uploaded raw videos there before transcoding, and if the disk filled, uploads would fail. Joseph logged in, ran `du -sh /data/* | sort -r | head -5`, and the first line said `9.8G /data/transcode-tmp`.

It looked like the biggest folder, so Joseph cleared it, watched usage drop to 95% and went back to sleep. At 3 AM the disk hit 100%. Uploads failed for 40 minutes, and about 6,000 creators saw an error screen before the on call lead found the real culprit: `/data/old-renditions` at 212 GB. It had been in the du output all along, at the very bottom of the list.

Nothing was wrong with du. The problem was one missing letter in the sort command. By the end of this lesson you will know exactly which letter and why.

![Map of this topic. A black header node labelled sort points to six parts in a dashed box. Text vs numbers, the default, -n and -r, in yellow. Big files, with -S, -T, --parallel and -o, in yellow. Sorting by column with -t and -k. sort at work, Joseph's full disk. Sizes and versions with -h and -V. Interview questions, what they really ask, in grey.](../images/linux-sort/1796022163889-686727081.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What sort Actually Is

> 💡 **In one line**
> 
> sort is the Linux command that reads lines from files or a pipe and prints them in order, as text by default, or as numbers, human readable sizes or version numbers, optionally by a chosen column, and it can handle files far larger than RAM.

`sort` is part of GNU coreutils on Linux, so it is on every server and CI runner. It is rarely used alone. Most of the time it sits in the middle of a pipeline: something produces lines, sort orders them, and `head`, `tail` or `uniq` picks out what matters.

> Every "top 10" question in operations, top IPs, biggest folders, slowest endpoints, ends with sort.

---

## 2. How sort Compares Lines

For every pair of lines, sort makes the same few decisions. Knowing them explains almost every surprising result.

![How sort decides order. First row: input lines from files or a pipe, then pick the key with -t and -k or use the whole line, then the compare rule, highlighted in yellow: text, -n, -h or -V. Second row: direction, where -r reverses the order, then break ties by comparing the whole line unless -s is given, and finally a black node for sorted output to the screen, a pipe or an -o file.](../images/linux-sort/1796022164695-636467754.png)

*Key, rule, direction, tie break. Every sort option changes one of these steps.*

- **Key:** the whole line by default, or a column chosen with `-k`, using the separator from `-t`.
- **Rule:** text order by default. `-n` for numbers, `-h` for sizes like 9.8G, `-V` for versions.
- **Direction:** ascending by default, descending with `-r`.
- **Ties:** when keys are equal, GNU sort compares the whole lines as a last resort. `-s` keeps tied lines in their input order instead.

Text order also depends on the locale. With `LC_ALL=C`, sort compares raw bytes, so all capital letters come before lower case ones. In a locale such as `en_US.UTF-8` it uses dictionary style rules. Scripts that must give the same order everywhere often set `LC_ALL=C`, which is also noticeably faster.

---

## 3. Your First sort Commands

The outputs below come from small sample files; on GNU sort in an Ubuntu 24.04 shell you get the same order.

```bash
printf '10\n9\n100\n2\n' > n.txt
sort n.txt | tr '\n' ' '; echo
sort -n n.txt | tr '\n' ' '; echo
sort -nr n.txt | tr '\n' ' '; echo
```

*The same four numbers, sorted as text, as numbers, and as numbers in reverse.*

```plaintext
10 100 2 9 
2 9 10 100 
100 10 9 2 
```

As text, "10" and "100" come before "2" because sort compares character by character and "1" is smaller than "2". Only `-n` reads the whole number. This is the single most common sort mistake.

```bash
printf 'Zeta\napple\nBanana\n' > case.txt
LC_ALL=C sort case.txt | tr '\n' ' '; echo
sort -f case.txt | tr '\n' ' '; echo
```

*`-f` folds case so upper and lower case letters sort together.*

```plaintext
Banana Zeta apple 
apple Banana Zeta 
```

---

## 4. Sorting by Column with -t and -k

Real data has columns. `-t` sets the field separator and `-k` picks the key. By default fields are separated by runs of blanks, which suits command output.

#### Processes by memory

```bash
ps -eo pid,rss,comm --no-headers | sort -k2,2nr | head -3
```

*`-k2,2nr` means: key starts and ends at field 2, compare as a number, reverse. RSS is in KB.*

```plaintext
   1432 1229384 java
   2210  402112 nginx
    721   24512 containerd
```

*From an Ubuntu 24.04 app server; your processes will differ.*

#### Users by UID

```bash
sort -t: -k3,3n /etc/passwd | cut -d: -f1,3 | head -3
```

```plaintext
root:0
daemon:1
bin:2
```

#### Several keys at once

```bash
sort -t, -k2,2 -k3,3nr deploys.csv
```

*deploys.csv holds service, environment and deploy time in seconds. Sort by environment, then by slowest deploy first.*

```plaintext
worker,prod,630
api,prod,412
web,prod,188
api,staging,140
worker,staging,95
```

> **Note**
> 
> Always write the end of the key. `-k2` means "from field 2 to the end of the line", so later fields silently join the comparison. `-k2,2` means field 2 only.

---

## 5. Sizes and Versions: -h and -V

Here is Joseph's 1 AM command again, on a copy of that night's du output.

```bash
du -sh /data/* | sort -r
```

*Reverse text order. Looks reasonable, is completely wrong.*

```plaintext
9.8G	/data/transcode-tmp
88G	/data/uploads
61G	/data/thumbnails
512M	/data/cache
4.0K	/data/README
212G	/data/old-renditions
```

As text, "9" is bigger than "8", "6", "5", "4" and "2", so 9.8G wins and 212G lands at the bottom. The missing letter was `h`. `-h` understands the K, M, G and T suffixes that `du -h` and `ls -lh` print.

```bash
du -sh /data/* | sort -rh | head -5
```

```plaintext
212G	/data/old-renditions
88G	/data/uploads
61G	/data/thumbnails
9.8G	/data/transcode-tmp
512M	/data/cache
```

Version numbers have the same trap. As text, `v1.10.0` sorts before `v1.2.3`. `-V` compares each number part as a number, which is what you want for release tags, kernel versions and package versions.

```bash
git tag | sort -V | tail -3
```

*The latest three release tags in true version order, a common step in release scripts.*

```plaintext
v1.9.12
v1.10.0
v1.10.2
```

---

## 6. Uniqueness, Checks and Very Large Files

| Option | What it does | Example |
|---|---|---|
| -u | Keeps one line per unique key | `sort -t, -k2,2 -u` gives one line per environment |
| -c | Checks if input is already sorted, prints the first disorder | `sort -c n.txt` exits 1 if not sorted |
| -o FILE | Writes output to a file, safe even if it is the input | `sort -o list.txt list.txt` |
| -S SIZE | Memory buffer for sorting | `-S 2G` |
| -T DIR | Directory for temporary files | `-T /data/tmp` |
| --parallel=N | Number of sorting threads | `--parallel=4` |
| -m | Merges files that are already sorted | `sort -m a.sorted b.sorted` |

```bash
sort -c n.txt; echo "exit $?"
```

```plaintext
sort: n.txt:3: disorder: 100
exit 1
```

sort does not need the whole file in RAM. When the input is larger than its buffer, it sorts one chunk at a time, writes each sorted chunk to a temporary file, then merges them. Those temporary files go to `$TMPDIR`, or `/tmp` if that is not set.

![How sort handles a file bigger than memory. First row: a big input such as a 40 GB CDN log, then read a chunk sized by the -S buffer, then sort it in memory with threads set by --parallel, in yellow. Second row: write the sorted chunk as a temp run into the -T directory, then merge all runs into one ordered stream, in yellow, and finally a black node for the sorted output written with -o.](../images/linux-sort/1796022165279-531387987.png)

*An external merge sort. Disk space in the temp directory matters as much as RAM.*

This is why sorting a 40 GB log on a server with an 8 GB root disk fails with `No space left on device`: the temp files filled `/tmp`. Point `-T` at a volume with room.

```bash
LC_ALL=C sort -S 2G -T /data/tmp --parallel=4 -o cdn-sorted.log cdn.log
```

*Byte order for speed, a 2 GB buffer, temp files on the big data volume and four threads.*

---

## 7. Joseph's Full Disk, Replayed Properly

After the incident Joseph wrote a short runbook and a script, so the next person on call would not repeat the mistake.

1. **Confirm the alert:** `df -h /data` shows how full the volume really is.
2. **Measure one level down:** `du -xh --max-depth=1 /data`, where `-x` stays on this file system.
3. **Order by real size:** pipe into `sort -rh` and keep the top lines with `head`.
4. **Drill into the winner:** repeat on the biggest folder until the cause is clear.
5. **Fix the cause:** add a lifecycle rule or cleanup job, not just a one time delete.

```bash
#!/usr/bin/env bash
set -euo pipefail

target="${1:-/data}"

df -h "$target"
echo
sudo du -xh --max-depth=1 "$target" 2>/dev/null | sort -rh | head -n 6
```

*disk-top.sh: the first two minutes of any disk full alert.*

```plaintext
Filesystem      Size  Used Avail Use% Mounted on
/dev/nvme1n1    492G  478G   14G  98% /data

478G	/data
212G	/data/old-renditions
107G	/data/originals
88G	/data/uploads
61G	/data/thumbnails
9.8G	/data/transcode-tmp
```

*A run on the upload server the following week; the first line is the total for /data itself.*

The real fix took ten minutes. Old renditions older than 30 days were already in S3, so Joseph removed them from the server and added a nightly cleanup. Disk usage dropped to 54%, and the 1 AM alert has not fired since.

> 💡 **What changed**
> 
> du was right both times. The difference was telling sort what kind of values it was ordering. Text, numbers, sizes and versions each need their own rule, and choosing the wrong one gives an answer that looks believable and is wrong.

---

## 8. Common Myths

**✅ Pros**

- Reality: plain sort compares text, so numbers and sizes need -n or -h.
- Reality: sort spills to temp files, so files bigger than RAM work fine.
- Reality: sort -u is fine for whole lines, and uniq adds counts with -c.

**❌ Cons**

- Myth: sort is smart enough to notice numbers and order them correctly.
- Myth: you cannot sort a file larger than the server's memory.
- Myth: sort -u and uniq are exactly the same tool, so one is pointless.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| sort -r on du -h output | 9.8G ranks above 212G | Use sort -rh |
| Sorting numbers without -n | 10 and 100 come before 2 | Add -n, or -k2,2n for a column |
| Writing -k2 instead of -k2,2 | Later fields join the key | Always close the key range |
| sort file > file | The shell empties the file before sort reads it | Use sort -o file file |
| Sorting huge files with a small /tmp | No space left on device midway | Use -T on a large volume |
| Assuming the same order on every machine | Locales change text order | Set LC_ALL=C in scripts |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why does sort put 10 before 2? | Default is text order; use -n for numbers |
| Sort du -h output by size? | sort -rh, because -h reads K, M, G and T suffixes |
| Sort a CSV by the third column? | -t, -k3,3 with n if numeric, and why the end of the key matters |
| How does sort handle a 50 GB file? | External merge sort, temp files in -T, buffer with -S, --parallel |
| sort -u or sort \| uniq? | Same for whole lines; uniq -c counts, -u can be unique by key |

#### A weak answer and a strong one

> sort sorts a file alphabetically, and -r reverses it.

> sort orders lines by a key, the whole line or a column chosen with -t and -k, using a rule: text by default, -n for numbers, -h for sizes and -V for versions, with -r to reverse. Text order depends on the locale, so I set LC_ALL=C in scripts. For files bigger than RAM, sort writes sorted chunks to temp files and merges them, so I point -T at a large volume. I once saw an on call engineer clean the wrong folder because du -sh piped to sort -r put 9.8G above 212G; sort -rh fixes that.

The strong answer explains the key and rule model, covers big files and gives a real failure that the right flag prevents.

---

## 11. Try This Today

About 15 minutes on WSL, a free Multipass VM or a free tier cloud instance.

- **Text vs numbers:** run the n.txt example from section 3 with and without `-n`.
- **Biggest folders:** run `sudo du -xh --max-depth=1 /var | sort -r`, then `sort -rh`, and compare the top line.
- **Columns:** run `sort -t: -k3,3n /etc/passwd | tail -3` to find the users with the highest UIDs.
- **Versions:** run `printf 'v1.10.0\nv1.2.3\nv1.9.12\n' | sort`, then add `-V`.

---

## 12. Key Takeaways

- sort orders lines by a key and a rule; the default rule is text, not numbers.
- Use -n for numbers, -h for du and ls sizes, -V for versions and -r to reverse.
- Pick columns with -t and -k, and always close the range like -k2,2.
- Use -o to write back to the same file, and LC_ALL=C for fast, stable byte order in scripts.
- Big files are fine: sort merges temp files, so give -T a volume with space.
- Next up is **uniq**, which removes or counts repeated neighbouring lines, and together with sort answers most top N questions in a single pipeline.
