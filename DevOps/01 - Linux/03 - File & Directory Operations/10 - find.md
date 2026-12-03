# find

*Linux › File & Directory Operations*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-find

Anvi was an SRE at an online furniture store in Bengaluru. Every product photo that sellers uploaded landed on one media server with a 1 TB volume, and an image resize service turned each upload into six sizes. On a Monday morning the disk alert fired at 93%. At the rate sellers were uploading before a festive sale, it would be full in about two days, and a full disk meant broken product pages for around 40,000 shoppers an hour.

Anvi's first attempt went badly. `find / -name *.part` printed an error about paths, then the fixed version spent 35 minutes crawling `/proc` and a mounted NFS backup share, burying the useful lines under hundreds of *Permission denied* messages. When the list finally arrived, `rm $(find ...)` failed with *Argument list too long*. The answer was one well written `find` command. This lesson builds it step by step.

![Map of this topic. A black header node labelled find points to a dashed box with six parts. What find does, walks a tree and tests each file. Actions, delete, exec and print0. Tests you use daily, name, type, size and age. Anvi's cleanup, 212 GB back in minutes. Combining tests, and, or, not and prune. And interview questions, what they really ask.](../images/linux-find/1796021007943-81281990.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What find Actually Does

> 💡 **In one line**
> 
> `find` walks a directory tree from the paths you give it, checks every file and folder against your tests, and runs an action, such as printing, deleting or running a command, on each one that matches.

`find` comes from GNU findutils, which is installed on every mainstream Linux distribution. Unlike `ls`, it goes into every subfolder, and unlike `locate`, it reads the live file system, so its answers are always current. It can match on name, type, size, age, owner and permissions, which makes it the main tool for cleanup jobs, audits and incident debugging.

> ls tells you what is in a folder. find tells you what is anywhere under it, and can do something about it.

---

## 2. How a find Command Is Built

The shape is always the same: `find [starting paths] [expression]`. The expression is a chain of tests and actions that find evaluates for every entry, from left to right.

![How find works, from top to bottom. A start path, find /srv/media. Walk the tree and visit every file and folder. Run tests left to right, such as type f, name and mmin, highlighted in yellow. If a test fails, skip this entry, shown in grey, and later tests never run. If all tests pass, run the action, print by default, shown in black. Both paths lead to the next entry, and find repeats until the whole tree is done.](../images/linux-find/1796021008573-766277013.png)

*Tests run left to right and stop at the first one that fails, so order affects both speed and safety.*

```bash
find /srv/media -type f -name '*.part' -mmin +120
```

*Start at /srv/media, keep regular files, whose names end in .part, last modified more than 120 minutes ago. With no action given, find prints each path.*

Because tests stop at the first failure, put cheap tests like `-type` and `-name` before expensive ones like `-exec`. And always quote patterns. Without quotes, the shell expands `*.log` in your current folder before find ever sees it.

```bash
ls
find /var/log -name *.log
```

Run in a folder that holds `a.log` and `b.log`, GNU findutils 4.9 on Ubuntu 24.04 prints:

```plaintext
a.log  b.log
find: paths must precede expression: `b.log'
find: possible unquoted pattern after predicate `-name'?
```

---

## 3. Tests You Use Every Day

| Test | Matches | Example |
|---|---|---|
| -name / -iname | File name pattern, case sensitive or not | -name '*.conf' |
| -type | f file, d directory, l symlink | -type d |
| -size | Size with c, k, M, G units; + means more | -size +500M |
| -mtime / -mmin | Modified days or minutes ago | -mtime +7, -mmin -30 |
| -newer | Modified after a reference file | -newer deploy.marker |
| -user / -nouser | Owner, or no valid owner at all | -user jenkins |
| -perm | Permission bits | -perm -4000 |
| -empty | Empty files or folders | -type d -empty |
| -maxdepth / -mindepth | Limits how deep find goes | -maxdepth 1 |
| -xdev | Stays on one file system | find / -xdev |

Two number rules catch everyone. `+7` means more than, `-7` means less than, and plain `7` means exactly. Also, find rounds before comparing: `-mtime +7` means more than 7 whole days, so in practice 8 days or older, and `-size -1M` matches only empty files because every non empty file rounds up to at least 1M. Use `-mmin` or `c` for bytes when precision matters.

```bash
find /srv/media -xdev -type f -size +500M -exec ls -lh {} +
```

On Anvi's server the output looked like this; your files will differ.

```plaintext
-rw-r--r-- 1 media media 1.9G Nov 12 03:14 /srv/media/exports/catalog-full-2026-11-12.zip
-rw-r--r-- 1 media media 1.9G Nov 19 03:15 /srv/media/exports/catalog-full-2026-11-19.zip
-rw-r--r-- 1 media media 742M Nov 30 09:02 /srv/media/videos/sofa-ar-demo.mp4
```

---

## 4. Combining Tests

Tests placed side by side are joined with AND. Use `-o` for OR, `!` for NOT, and escaped parentheses to group.

```bash
find /var/log \( -name '*.gz' -o -name '*.old' \) -mtime +30 -print
find /srv/media -type f ! -name '*.jpg'
find /srv/app -path /srv/app/node_modules -prune -o -type f -name '*.js' -print
```

*The parentheses make OR apply only to the names. The last line uses `-prune` to skip node_modules entirely instead of walking it and filtering later.*

- **Why the explicit -print:** with `-o` in the expression, an implicit print would also print the pruned folder. Adding `-print` to the right branch prints only what you want.
- **Escaping:** `\(` and `\)` are escaped so bash passes them to find instead of treating them as shell syntax.
- **Global options:** `-maxdepth` and `-xdev` apply to the whole search, so put them right after the paths. GNU find warns if they come later.

---

## 5. Actions: Doing Something With the Results

| Action | What it does | Watch out for |
|---|---|---|
| -print | Prints each path (the default) | Names with spaces or newlines break pipes |
| -print0 | Prints paths ending in a null byte | Pair with xargs -0 |
| -delete | Deletes matches; implies depth first order | Must be last, or it deletes too much |
| -exec cmd {} \; | Runs cmd once per file | Slow on thousands of files |
| -exec cmd {} + | Runs cmd with many files at once | {} must be the last argument |
| -ok cmd {} \; | Like -exec but asks first | Interactive only, not for cron |
| -printf | Custom output like size and time | GNU only, not on macOS |

```bash
find . -name '*.log' -exec grep -l 'OutOfMemoryError' {} +
find /srv/media -xdev -type f -name '*.part' -mmin +120 -print0 | xargs -0 rm -f --
```

*The first lists log files that mention an OOM error. The second shows the safe pipe pattern: null separated names survive spaces, quotes and newlines.*

> **Note**
> 
> `-delete` acts at the moment find reaches it. `find . -delete -name '*.tmp'` deletes everything under the current folder before the name test is even checked. Always test with `-print` first, then swap in `-delete` at the very end.

This is also why `rm $(find ...)` failed for Anvi. The shell built one giant command line from 48,000 paths, hit the kernel's argument size limit, and refused with *Argument list too long*. `-delete`, `-exec ... +` and `xargs` all avoid that limit.

---

## 6. Speed, Noise and Security Audits

- **Stay on one disk:** `-xdev` stops find from wandering into `/proc`, NFS shares or attached volumes. This alone cut Anvi's search from 35 minutes to under 2.
- **Hide permission noise:** `2>/dev/null` drops error messages, but only after you know they are just permission errors.
- **Start narrow:** search `/srv/media`, not `/`, whenever you know roughly where the files live.

Security teams use find every week. These are the classic audit checks on a server.

```bash
sudo find / -xdev -type f -perm -4000 -printf '%m %u %p\n' 2>/dev/null
sudo find / -xdev -type f -perm -o+w 2>/dev/null
sudo find /home /srv -nouser
```

*Setuid programs, world writable files, and files whose owner account no longer exists, such as leftovers from a deleted user.*

```plaintext
4755 root /usr/bin/passwd
4755 root /usr/bin/sudo
4755 root /usr/bin/su
4755 root /usr/bin/mount
4755 root /usr/bin/chsh
```

A new setuid binary in that list that you did not install is a red flag worth investigating straight away.

> 💡 **Think of find as a loop**
> 
> Every find command is a loop over files with an if condition and an action inside. Once you read it that way, the order of tests, the placement of -delete and the role of -prune all make sense.

---

## 7. Anvi's Cleanup, Done Properly

![Anvi's cleanup in two rows. Top row from left to right: measure with df minus h and du. Find big files with size plus 500M. Find leftovers, part files older than 2 hours, in yellow. Bottom row: count and size them with printf and awk. Delete with delete as the last action, in yellow. Verify with df minus h showing 74%, in black.](../images/linux-find/1796021009231-268048355.png)

*Measure, find, count, delete, verify. The same shape works for almost any cleanup.*

1. **Measure:** `sudo du -xh --max-depth=1 /srv/media | sort -h | tail -4` showed `/srv/media/tmp` holding far more than it should.
2. **Check big files:** the `-size +500M` search found only weekly exports, which were expected.
3. **Find leftovers:** the resize service left `.part` files whenever a job crashed. Anything older than 2 hours was dead.
4. **Count and size:** before deleting, measure what will go.
5. **Delete:** the same command with `-delete` at the end.
6. **Verify and automate:** check `df -h`, then run the cleanup from cron every hour.

```bash
find /srv/media -xdev -type f -name '*.part' -mmin +120 | wc -l
find /srv/media -xdev -type f -name '*.part' -mmin +120 -printf '%s\n' | awk '{s+=$1} END {printf "%.1f GB\n", s/1e9}'
```

```plaintext
48213
212.4 GB
```

```bash
#!/usr/bin/env bash
set -euo pipefail

ROOT="${MEDIA_ROOT:?MEDIA_ROOT is not set}"
AGE_MIN="${AGE_MIN:-120}"

count=$(find "$ROOT" -xdev -type f -name '*.part' -mmin +"$AGE_MIN" -print -delete | wc -l)
echo "$(date -Is) removed $count partial uploads older than $AGE_MIN minutes from $ROOT"
df -h "$ROOT"
```

*clean-parts.sh passes ShellCheck. It prints and deletes in one pass, so the count matches exactly what was removed.*

```plaintext
2026-11-30T11:42:07+05:30 removed 48213 partial uploads older than 120 minutes from /srv/media
Filesystem      Size  Used Avail Use% Mounted on
/dev/nvme1n1    1.0T  755G  269G  74% /srv/media
```

df counts in GiB, so 212.4 GB shows up as about 197G freed. The whole fix took six minutes, the festive sale went through without a single broken image, and the hourly cron job has kept `/srv/media` clean since.

---

## 8. Common Myths

**✅ Pros**

- Reality: find reads the live file system, so results are always current.
- Reality: -mtime +7 means 8 days or older because find rounds to whole days.
- Reality: -exec with + batches files and is close to xargs in speed.
- Reality: -delete is safe when it is the last item and tested with -print first.

**❌ Cons**

- Myth: find and locate give the same answers.
- Myth: -mtime +7 means anything older than 7 days, to the minute.
- Myth: -exec is always slow, so you must pipe to xargs.
- Myth: -delete is too dangerous to ever use.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Unquoted patterns like -name *.log | The shell expands them first, giving errors or wrong matches | Quote: -name '*.log' |
| Putting -delete before tests | Deletes everything under the path | Test with -print, put -delete last |
| rm $(find ...) | Argument list too long, and spaces split names | Use -delete, -exec {} + or -print0 with xargs -0 |
| Searching from / without -xdev | Crawls /proc and network mounts for ages | Start narrow and add -xdev |
| Using -size -1M for small files | Matches only empty files due to rounding | Use -size -1024k or bytes with c |
| Forgetting -type f | Matches folders too, and -delete fails on non empty ones | Add -type f for file cleanups |

---

## 10. Interview Questions on This Topic

find appears in almost every Linux round, usually as a practical task rather than a definition.

| Question | What a strong answer includes |
|---|---|
| Delete logs older than 30 days | find /var/log -type f -name '*.log' -mtime +30 -delete, tested with -print first |
| Difference between -exec {} \; and -exec {} +? | One process per file versus batches of files |
| How do you handle file names with spaces? | -print0 with xargs -0, or -exec |
| find versus locate? | Live walk versus a prebuilt database that can be stale |
| How do you find setuid files? | find / -xdev -type f -perm -4000 |

#### A weak answer and a strong one

> I would use find with -name and pipe it to rm.

> I would first preview with find /srv/media -xdev -type f -name '*.part' -mmin +120 and count the results. Then I would add -delete as the last action, or use -print0 with xargs -0 if another command needs the files. That avoids argument list limits and breaking on spaces. On a media server I freed 212 GB this way and moved the command into an hourly cron job.

The strong answer shows a safe order of operations, names the real failure modes and ends with a measured result.

---

## 11. Try This Today

Use WSL, a Multipass VM or a free tier Ubuntu instance.

- **Build a lab:** `mkdir -p ~/findlab/{a,b,node_modules} && cd ~/findlab && touch a/x.log b/y.log 'b/my file.part' node_modules/z.js && touch -d '3 hours ago' 'b/my file.part'`
- **Practise tests:** find all .log files, then only files older than 2 hours with `-mmin +120`.
- **Practise prune:** list every file except those in node_modules using `-prune -o ... -print`.
- **Practise safe deletes:** delete the .part file with `-print0 | xargs -0 rm --` and confirm the space in its name did not break anything.
- **Audit:** run the setuid search on your machine and look up any binary you do not recognise.

---

## 12. Key Takeaways

- find walks a tree and runs your tests left to right on every entry, stopping at the first failed test.
- Quote patterns, put global options like -xdev and -maxdepth first, and start from the narrowest path.
- Remember the rounding rules: -mtime +7 means 8 days or older, and -size -1M matches only empty files.
- Preview with -print, then use -delete last, -exec {} + or -print0 with xargs -0, never rm $(find).
- find is also an audit tool for setuid, world writable and orphaned files.
- Next up is **locate**, which searches a prebuilt index of file names in milliseconds, and the trade offs that come with that speed.
