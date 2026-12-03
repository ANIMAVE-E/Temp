# find

*Scripting › Files & Text Processing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-find

Ahana was a platform engineer at a health tech startup in Chennai, looking after the Jenkins server that built every app for 40 developers. At 3:05 PM on a Tuesday, builds started failing with `No space left on device`. The 500 GB disk was at 100%. Releases for two hospital clients were due that evening.

Ahana knew the space was eaten by old build artifacts, but they were scattered across 300 job folders, thousands of builds deep. The first hour went in running `du` folder by folder and deleting things by hand, which freed only 30 GB and nearly removed a release bundle that a client still needed. Builds stayed red for almost two hours. That evening Ahana sat down to learn `find` properly.

![Map of this topic. A black header node named find points to a dashed box with six parts in two rows of three. Top row: how find thinks with paths, tests and actions, in yellow, everyday tests by name, type, size and age, in white, and combining tests with AND, OR, NOT and brackets, in white. Bottom row: acting on results with -delete and -exec, in yellow, skipping and safety with -prune, -xdev and dry runs, in white, and Ahana's fix and interviews, in grey.](../images/scripting-find/1796026379104-277821582.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What find Does

> 💡 **In one line**
> 
> `find` walks a directory tree, checks every file and folder against the tests you give it, such as name, type, size or age, and runs an action like printing or deleting on each one that passes.

`find` comes from GNU findutils on Ubuntu, Debian, RHEL and Amazon Linux. Alpine containers ship a smaller BusyBox version and macOS ships a BSD version, so a few GNU extras like `-printf` may be missing there.

Every find command has the same shape: where to start, then an expression.

```bash
find /var/lib/jenkins/jobs -type f -name '*.tar.gz' -mtime +14 -print
```

*Start at the jobs folder. Keep regular files whose name ends in .tar.gz and that were last changed more than 14 days ago. Print each path.*

- **Starting points:** one or more folders. If you leave them out, GNU find uses the current folder.
- **Tests:** questions that are true or false for each file, like `-name`, `-type`, `-size` and `-mtime`.
- **Actions:** things to do with a match, like `-print`, `-delete` or `-exec`. If you give no action, find prints the matches.
- **Operators:** join tests together. Placing two tests side by side means AND.

| Tool | How it works | Good for |
|---|---|---|
| find | Walks the real tree every time | Exact, current results with size, age and actions |
| locate / plocate | Searches a database updated daily | Very fast name lookups, may be out of date |
| fd | Modern find, respects .gitignore | Searching code on a laptop; not installed by default |
| ls -R or Bash ** globs | Lists or expands paths in the shell | Small trees; no size or age tests |

---

## 2. The Everyday Tests

| Test | Meaning | Example |
|---|---|---|
| -name 'pattern' | File name matches a glob, case sensitive | -name '*.log' |
| -iname 'pattern' | Same, ignoring case | -iname 'readme*' |
| -type f / d / l | Regular file, directory or symlink | -type d |
| -size +N / -N | Bigger or smaller than N units (c, k, M, G) | -size +1G |
| -mtime +N / -N | Content changed more or less than N days ago | -mtime +14 |
| -mmin -N | Content changed within the last N minutes | -mmin -30 |
| -newer file | Changed more recently than another file | -newer /tmp/deploy.stamp |
| -user name | Owned by a user | -user jenkins |
| -perm -mode | Has at least these permission bits | -perm -o=w |
| -empty | Empty file or empty directory | -type d -empty |
| -path 'pattern' | Whole path matches a glob | -path '*/archive/*' |
| -maxdepth N | Go at most N levels down | -maxdepth 2 |

Three details catch almost everyone:

- **Quote your patterns:** write `-name '*.log'`, not `-name *.log`. Without quotes, the shell expands the star in your current folder first, and find receives the wrong names or a syntax error.
- **Days are whole days:** `-mtime +14` compares the file's age in full 24 hour periods, rounded down. A file 14 days and 20 hours old counts as 14, which is not more than 14, so in practice `+14` means at least 15 days old.
- **Sizes round up:** `-size -1M` looks like "under 1 MiB", but find rounds each size up to whole MiB, so only empty files match. For small limits use `-size -1024k`.

Here is Ahana's first useful command, finding the biggest old files on the disk:

```bash
sudo find /var/lib/jenkins -xdev -type f -size +1G -mtime +14 -exec du -h {} + | sort -rh | head -n 5
```

On the build server the output looked like this; your paths and sizes will differ:

```plaintext
4.6G	/var/lib/jenkins/jobs/patient-app-android/builds/1184/archive/app-release-bundle.tar.gz
4.6G	/var/lib/jenkins/jobs/patient-app-android/builds/1179/archive/app-release-bundle.tar.gz
3.9G	/var/lib/jenkins/jobs/lab-portal/builds/862/archive/dist.zip
3.1G	/var/lib/jenkins/workspace/billing-api/core.21877
2.8G	/var/lib/jenkins/jobs/ehr-sync/builds/540/archive/ehr-sync-image.tar.gz
```

---

## 3. How find Evaluates an Expression

find reads your expression from left to right for every single file. As soon as one test is false, it stops checking that file and moves on. This short circuit explains both the speed and the biggest danger of find.

![Flow starting from a black node: find walks the tree one file at a time. First test, -type f, is it a regular file. If false, skip this file, shown in grey, and later tests never run. If true, the next test, -name star dot tar dot gz, does the name match. If false, skip. If true, the next test, -mtime +14, older than 14 days. If false, skip. If true, the action runs, -print or -delete, shown in yellow.](../images/scripting-find/1796026380573-875397529.png)

*Each file goes through the tests in order. The first false ends its journey.*

Because actions are just part of the expression, their position matters. Put `-delete` first and it runs before any test gets a chance to say no.

```bash
find /data/tmp -name '*.tmp' -delete
find /data/tmp -delete -name '*.tmp'
```

*The first line deletes only .tmp files. The second deletes everything under /data/tmp, because -delete runs on every file before -name is checked.*

> **Note**
> 
> Always run the command with `-print` first, read the list, and only then swap `-print` for `-delete` in the same position. The find manual itself warns about putting -delete first.

---

## 4. Combining Tests With AND, OR and NOT

Tests side by side are joined with AND. For OR use `-o`, for NOT use `!` or `-not`, and group with escaped brackets `\(` and `\)`, with spaces around them.

```bash
find . -type f \( -name '*.zip' -o -name '*.tar.gz' \) -mtime +14 -print
find /etc -type f ! -user root -print
find /var/log -type f -name '*.log' -o -name '*.gz' -print
```

*The first finds old archives of either kind. The second finds files under /etc not owned by root. The third is a trap, explained below.*

AND binds tighter than OR, so the third line really means: (regular file AND name is *.log) OR (name is *.gz AND print). Only the .gz files are printed, and directories named something.gz would match too. Wrap the OR part in brackets and the problem goes away.

---

## 5. Acting on What You Find

| Action | What it does | When to use it |
|---|---|---|
| -print | Prints the path with a newline | Default, and for dry runs |
| -print0 | Prints the path ending in a null byte | Feeding names safely into xargs -0 |
| -delete | Deletes the match (files or empty folders) | Cleanups, after a dry run |
| -exec cmd {} \; | Runs cmd once per file | Commands that take one file at a time |
| -exec cmd {} + | Runs cmd with many files at once | Most cases: rm, chmod, du, gzip |
| -execdir cmd {} + | Like -exec but runs inside the file's folder | Safer when paths may be tampered with |
| -ok cmd {} \; | Asks yes or no before each run | Careful one off changes |
| -printf 'format' | Custom output: size, date, path (GNU only) | Reports and totals |

The `{}` is replaced with the path of the match. The two endings of -exec behave very differently, and the difference shows up on big trees.

![Flow starting from a black node: 3,000 matching files found by one find run. It splits two ways. Left path: -exec rm with braces and backslash semicolon runs one command per file, which means 3,000 rm processes started one by one, shown in grey, and ends at slow on big trees because process start cost adds up. Right path, in yellow: -exec rm with braces and plus puts many files in each command, which means a handful of rm runs with long argument lists, and ends in black at the same result, much faster, use this by default.](../images/scripting-find/1796026381481-422900890.png)

*Same files, same command. The plus ending starts far fewer processes.*

Compressing old logs is a good example. Each `gzip` run can take many files, so the plus form is right:

```bash
sudo find /var/log/app -type f -name '*.log' -mtime +7 -exec gzip {} +
find /srv/www -type d -exec chmod 755 {} +
find /srv/www -type f -exec chmod 644 {} +
```

*Compress week old logs, then set the usual web permissions on folders and files.*

---

## 6. Skipping Folders and Staying Safe

#### Skipping a folder with -prune

To search a project but ignore `node_modules` or `.git`, use `-prune`. It tells find not to go inside a folder. The pattern reads: if this is the folder to skip, prune it, otherwise check the rest.

```bash
find . \( -name node_modules -o -name .git \) -prune -o -type f -name '*.js' -print
```

*The final `-print` is needed. Without it, find would also print the pruned folder names.*

#### Guard rails worth using

- **-xdev:** stay on the starting file system. A cleanup under `/` will not wander into a mounted NFS share or a backup disk.
- **-maxdepth N:** limit how deep find goes. Put it right after the starting paths, because GNU find warns if it comes after tests.
- **2>/dev/null:** hide `Permission denied` noise when you search as a normal user.
- **Absolute, specific paths:** never run a delete from a variable that might be empty. `find "$dir" -delete` with an empty `$dir` fails, but `find $dir/ -delete` unquoted and empty becomes `find / -delete`.

---

## 7. Ahana's Cleanup, Done Properly

Here is the script Ahana wrote that evening. It looks only at old archives and core dumps under the jobs and workspace folders, reports the count and total size, and deletes only when called with `--delete`. Build folders a client still needs are marked with an empty `keep.flag` file, and the script prunes those folders.

```bash
#!/usr/bin/env bash
set -euo pipefail

roots=(/var/lib/jenkins/jobs /var/lib/jenkins/workspace)
days=14
mode=${1:-dry-run}

find_old() {
  find "${roots[@]}" -xdev \
    -type d -exec test -e '{}/keep.flag' ';' -prune -o \
    -type f \( -name '*.tar.gz' -o -name '*.zip' -o -name 'core.*' \) \
    -mtime +"$days" "$@"
}

count=$(find_old -print | wc -l)
gib=$(find_old -printf '%s\n' | awk '{s += $1} END {printf "%.1f", s / 1024 / 1024 / 1024}')
printf 'found %d files, %s GiB\n' "$count" "$gib"

if [[ "$mode" == "--delete" ]]; then
  find_old -exec rm -f -- {} +
  echo "deleted"
else
  echo "dry run only, pass --delete to remove them"
fi
```

*jenkins_cleanup.sh. The same `find_old` function feeds the dry run, the size report and the delete, so they can never disagree.*

Notice the delete uses `-exec rm`, not `-delete`. This is deliberate. `-delete` quietly turns on `-depth`, which makes find visit a folder's contents before the folder itself, and with `-depth` on, `-prune` does nothing. A `-delete` version would have wiped the protected builds that the dry run had skipped.

The first run, without arguments, printed this:

```plaintext
found 186 files, 212.4 GiB
dry run only, pass --delete to remove them
```

Ahana also read the full list of paths, confirmed no protected build was in it, and ran the script with `--delete`. The disk dropped from 100% to 58% in about 40 seconds. The script now runs every night at 2 AM from cron.

> 💡 **What really fixed it**
> 
> The tool was never the hard part. What changed was the habit: build the exact selection with find, look at it, measure it, then act on that same selection. A find command you have read is safe; one you have not read is a guess.

---

## 8. Common Myths

**✅ Pros**

- Reality: find only prints by default; it deletes only when you add -delete or an -exec rm.
- Reality: the order of tests and actions changes the result, because find reads left to right.
- Reality: -exec with a plus ending batches files and is much faster than one run per file.
- Reality: -mtime +14 in practice means at least 15 days old, because days are rounded down.

**❌ Cons**

- Myth: find is dangerous by itself.
- Myth: you can write the tests in any order.
- Myth: -exec always runs the command once per file.
- Myth: -mtime +14 matches anything older than exactly 14 days.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Unquoted -name *.log | The shell expands the star first | Always quote: -name '*.log' |
| -delete placed before the tests | Everything under the path is deleted | Dry run with -print, keep -delete last |
| OR without brackets | Only half the expression gets the action | Use \( a -o b \) |
| No -xdev on a cleanup from / | find walks mounted shares and backups | Add -xdev or narrow the path |
| Piping find into rm with spaces in names | Names split and wrong files break | Use -delete, -exec, or -print0 with xargs -0 |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Find files over 1 GB older than 7 days | find PATH -type f -size +1G -mtime +7, with quotes and -xdev |
| Difference between -exec {} \; and {} +? | One process per file versus batches of files |
| How do you skip node_modules? | -prune with -o, and the final -print |
| Why did find delete too much? | -delete before the tests, or OR without brackets |
| find versus locate? | Live walk versus a daily database, accuracy versus speed |
| How do you handle spaces in names? | -print0 with xargs -0, or let find run the command itself |

#### A weak answer and a strong one

> find is used to search for files by name, like find . -name test.

> find walks a tree and evaluates tests left to right with short circuit logic, so I quote patterns, group ORs in brackets and always keep -delete at the end after a -print dry run. For actions I prefer -exec with a plus because it batches files. On our Jenkins server I wrote a find based cleanup with -xdev, -prune for protected builds and a dry run mode, and it freed 212 GB in under a minute.

---

## 11. Try This Today

Any Linux shell works: WSL, Multipass or a free tier Ubuntu instance. It takes about 15 minutes and touches only a practice folder.

1. Make a playground: `mkdir -p lab/{app,logs,node_modules} && cd lab`.
2. Create files: `touch app/a.js app/b.js node_modules/x.js "logs/old one.log" logs/new.log`.
3. Age one file: `touch -d '20 days ago' "logs/old one.log"`.
4. Run `find . -name '*.log' -mtime +14 -print` and confirm only the old file shows, space and all.
5. Run the prune command from section 6 and check that `node_modules/x.js` is not listed.
6. Swap `-print` for `-delete` in step 4, run it, then list the logs folder. Finally clean up with `cd .. && rm -r lab`.

---

## 12. Key Takeaways

- find walks a tree and checks every entry against tests like -name, -type, -size and -mtime.
- It reads the expression left to right and stops at the first false test, so order matters.
- Quote patterns, wrap OR in brackets and keep -delete last, after a -print dry run.
- Prefer -exec {} + over {} \; and use -xdev and -prune to stay in the right places.
- -mtime counts whole days and -size rounds up, so check the edges.
- Next up is **xargs**, which takes a list of names from find or any other command and turns it into arguments for another command, safely and in batches.
