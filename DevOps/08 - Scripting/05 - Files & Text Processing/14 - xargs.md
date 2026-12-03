# xargs

*Scripting › Files & Text Processing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-xargs

Kian was a DevOps engineer at a logistics company in Pune that moved parcels for about 300 online sellers. A reporting server wrote one small CSV file for every delivery route, every hour, into `/data/exports`. Nobody had cleaned that folder in months. One Monday at 9:40 AM the 500 GB disk crossed 96%, and the finance team's morning reports started failing.

Kian tried the obvious line, `rm /data/exports/*.csv`, and Bash answered with `Argument list too long`. There were 1.8 lakh files. A `for` loop that ran `gzip` on one file at a time worked, but it crawled along for 70 minutes. A quick `find | xargs rm` attempt then threw errors about a file called `Mumbai`, because one seller's export was named `Mumbai Hub.csv`. Reports stayed broken for most of the morning. That afternoon Kian decided to learn `xargs` properly instead of guessing.

![Map of this topic. A black header node named xargs points to a dashed box with six parts in two rows of three. Top row: why xargs exists, Argument list too long, in yellow, how input is split with blanks, quotes and -0, in white, and batches and placeholders with -n, -L and -I {}, in white. Bottom row: running in parallel with -P and exit codes, in yellow, safety first with -t, -p, -r and echo, in white, and Kian's fix and interview questions, in grey.](../images/scripting-xargs/1796027320459-624518175.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What xargs Does

> 💡 **In one line**
> 
> `xargs` reads items from standard input, packs them into argument lists, and runs a command with those arguments, as few times as possible, so that output from one tool becomes arguments for another.

Most commands like `rm`, `gzip`, `chmod` and `docker rm` do not read file names from a pipe. They want them as arguments. `xargs` is the bridge. It ships with GNU findutils on Ubuntu, RHEL and Amazon Linux. macOS and Alpine ship smaller versions, so GNU flags such as `-d` and `-a` may be missing there.

```bash
find /data/exports -name '*.csv' -mtime +2 | xargs gzip
```

*find prints paths, one per line. xargs collects them and runs gzip with hundreds of paths at a time.*

If you give no command, GNU `xargs` runs `echo`. That makes `xargs` on its own a handy way to see exactly what it would build.

| Approach | How many processes | Handles odd file names | Good for |
|---|---|---|---|
| for f in $(ls ...) | One per file | No, breaks on spaces | Nothing serious; avoid it |
| while IFS= read -r f | One per file, or none if built in | Yes with care | Per file logic with if and case |
| find -exec cmd {} + | Few, in batches | Yes | Simple actions straight from find |
| find -print0 \| xargs -0 cmd | Few, in batches | Yes | Batches, parallel runs, input from any tool |

---

## 2. Why xargs Exists: Argument list too long

When you type `rm *.csv`, the shell expands the glob into every matching name before `rm` even starts. The kernel limits how many bytes of arguments and environment a new program can receive. On most Linux servers that limit is 2 MB. With 1.8 lakh paths of around 30 bytes each, Kian's command asked for more than 5 MB.

```bash
getconf ARG_MAX
rm /data/exports/*.csv
```

*getconf shows the limit in bytes. The rm line is the one that failed.*

```plaintext
2097152
-bash: /usr/bin/rm: Argument list too long
```

The error comes from the kernel refusing to start `rm`, not from `rm` itself. GNU `xargs` knows this limit and keeps every batch safely under it. You can ask it what it will use. On an Ubuntu 24.04 server the output looks like this; your numbers will differ slightly.

```bash
xargs --show-limits < /dev/null
```

```plaintext
Your environment variables take up 2304 bytes
POSIX upper limit on argument length (this system): 2092800
POSIX smallest allowable upper limit on argument length (all systems): 4096
Maximum length of command we could actually use: 2090496
Size of command buffer we are actually using: 131072
Maximum parallelism (--max-procs must be no greater): 2147483647
```

Notice the last but one line. By default GNU `xargs` builds commands of up to 128 KB, far below the kernel limit. For short file names that still means a few thousand files per run, which is why a single `xargs gzip` starts only a few dozen processes where a loop would start 1.8 lakh.

---

## 3. How xargs Splits Its Input

This is where most xargs bugs come from. By default, `xargs` splits input on any blank, meaning spaces, tabs and newlines, and it also treats single quotes, double quotes and backslashes as special.

![How xargs splits input, from top to bottom. A black node, paths on stdin, one of them named Mumbai Hub.csv, feeds two branches. On the left, default mode in white splits on spaces and newlines, which gives two arguments, Mumbai and Hub.csv, in grey, and then rm fails or removes the wrong file, in white. On the right, -0 mode in yellow splits only on NUL bytes, which gives one argument, Mumbai Hub.csv kept whole, in yellow, and then a batch is built, gzip file1 file2 up to file500, in black.](../images/scripting-xargs/1796027321412-873786495.png)

*Default splitting breaks names with spaces. NUL separated input keeps every name whole.*

```bash
printf '%s\n' 'Mumbai Hub.csv' 'pune.csv' | xargs -n 1 echo arg:
```

*Two file names, one per line, and xargs runs echo once per argument.*

```plaintext
arg: Mumbai
arg: Hub.csv
arg: pune.csv
```

The fix is to separate names with the NUL byte, the one character a Linux file name can never contain. `find -print0` writes NUL separated paths and `xargs -0` reads them.

```bash
printf '%s\0' 'Mumbai Hub.csv' 'pune.csv' | xargs -0 -n 1 echo arg:
```

```plaintext
arg: Mumbai Hub.csv
arg: pune.csv
```

Quotes cause the other classic failure. A file called `Kian's notes.txt` stops GNU `xargs` cold:

```plaintext
xargs: unmatched single quote; by default quotes are special to xargs unless you use the -0 option
```

- **-0 or --null:** items end at a NUL byte. Pair it with `find -print0`, `grep -lZ`, `git ls-files -z` or `printf '%s\0'`.
- **-d '\n':** GNU only. Items end at a newline, and spaces and quotes are ordinary characters. Useful when a tool can only print one item per line.
- **-a file:** GNU only. Read items from a file instead of standard input.

---

## 4. Batches and Placeholders: -n, -L and -I

Without options, `xargs` packs as many items as fit into each command. Three flags change that.

```bash
seq 1 7 | xargs -n 3 echo batch:
```

*-n 3 puts at most three items in each command.*

```plaintext
batch: 1 2 3
batch: 4 5 6
batch: 7
```

| Flag | What it does | Typical use |
|---|---|---|
| -n N | At most N items per command | Keep batches small for APIs that accept a limited list |
| -L N | At most N input lines per command | Each line holds a full set of arguments |
| -I {} | Runs once per line and puts the line wherever {} appears | The item must sit in the middle of a command |

`-I` is the one people reach for when the item cannot go at the end. Here it renames every log file, keeping the original name inside the new one.

```bash
find /var/log/app -maxdepth 1 -name '*.log' -print0 | xargs -0 -I {} mv {} {}.old
```

*With -I, each item replaces every {} in the command.*

> **Note**
> 
> `-I` runs one process per item, so it loses the batching speed that makes `xargs` fast. Use it only when the placeholder is really needed, and prefer plain batches for commands like `rm`, `gzip` and `chmod` that accept many files.

---

## 5. Running in Parallel With -P

By default `xargs` runs one command at a time. `-P N` keeps up to N commands running at once. Combined with `-n`, which decides the size of each piece of work, it turns a single core job into one that uses every core.

![Parallel run in two rows. Top row, left to right: a black node, 1.8 lakh paths NUL separated from find, goes to a yellow node, xargs -0 -n 500 -P 4 cuts 360 batches, then to a white node, four slots busy at any moment. Bottom row, left to right: four gzip processes with 500 files each, in white, then one batch finishes and the next one starts, in white, then a black node, xargs exits with 0, or 123 on any failure.](../images/scripting-xargs/1796027322305-270401957.png)

*xargs keeps four gzip processes busy until all 360 batches are done.*

```bash
time (find /data/exports -type f -name '*.csv' -print0 | xargs -0 -r -n 500 -P 4 gzip)
echo "exit code: $?"
```

*Compress in batches of 500 files with four gzip processes running together.*

On Kian's 4 vCPU server the result looked like this; your timings will differ.

```plaintext
real	11m42.318s
user	38m10.552s
sys	2m03.114s
exit code: 0
```

The *user* time is more than three times the *real* time because four cores worked together. `-P "$(nproc)"` matches the number of CPUs. For disk heavy work, more processes than cores rarely helps and can make things slower.

| Exit code | Meaning in GNU xargs |
|---|---|
| 0 | Every command succeeded |
| 123 | At least one command exited with a status from 1 to 125 |
| 124 | A command exited with 255, so xargs stopped |
| 125 | A command was killed by a signal |
| 126 | The command was found but could not be run |
| 127 | The command was not found |

With `-P`, output lines from different processes can mix, and batches finish in no fixed order.

---

## 6. Safety First: -t, -p, -r and the echo Dry Run

`xargs` often feeds destructive commands, so build the habit of looking before you leap.

- **echo dry run:** put `echo` before the real command. You see every command that would run, and nothing happens.
- **-t:** prints each command to standard error just before running it. Great in cron logs.
- **-p:** prints each command and asks for `y` before running it. Good for a handful of risky actions.
- **-r or --no-run-if-empty:** GNU `xargs` runs the command once even when input is empty. `-r` skips it.

```bash
printf '%s\n' web-01 web-02 web-03 | xargs -I {} echo ssh {} sudo systemctl restart nginx
```

*A dry run. Remove echo only after the printed commands look right.*

```plaintext
ssh web-01 sudo systemctl restart nginx
ssh web-02 sudo systemctl restart nginx
ssh web-03 sudo systemctl restart nginx
```

Daily DevOps work is full of xargs one liners. A few that are safe because of `-r`:

```bash
docker ps -aq --filter status=exited | xargs -r -t docker rm
kubectl get pods -n staging --field-selector=status.phase=Failed -o name | xargs -r kubectl delete -n staging
git ls-files -z '*.sh' | xargs -0 -r shellcheck
```

*Remove stopped containers, clean failed pods, and lint every shell script tracked in a repository.*

---

## 7. Kian's Cleanup, Done Properly

Here is how Kian rebuilt the cleanup so the disk never filled again.

1. **Check the size of the problem:** `find /data/exports -type f -name '*.csv' | wc -l` printed 180214.
2. **Dry run first:** the same pipeline with `echo` in front of `gzip` printed the batches without touching a single file.
3. **Compress in parallel:** CSV files older than two days were compressed with four gzip processes in under 12 minutes.
4. **Delete old archives:** compressed files older than 30 days were removed in batches.
5. **Schedule it:** the script below runs from cron at 2 AM every night and logs disk usage before and after.

```bash
#!/usr/bin/env bash
set -euo pipefail

export_dir="/data/exports"
log_file="/var/log/export-cleanup.log"

usage() {
  df -h --output=pcent "$export_dir" | tail -1 | tr -d ' '
}

echo "$(date '+%F %T') start, disk at $(usage)" >> "$log_file"

find "$export_dir" -type f -name '*.csv' -mtime +2 -print0 \
  | xargs -0 -r -n 500 -P "$(nproc)" gzip

find "$export_dir" -type f -name '*.csv.gz' -mtime +30 -print0 \
  | xargs -0 -r rm -f

echo "$(date '+%F %T') done, disk at $(usage)" >> "$log_file"
```

*export-cleanup.sh. gzip keeps the original modification time on the .gz file, so the 30 day rule still counts from when the CSV was written.*

The first night's run wrote this to the log file:

```plaintext
2026-11-24 02:00:01 start, disk at 96%
2026-11-24 02:11:49 done, disk at 41%
```

> 💡 **What changed**
> 
> The commands were never the problem. Kian learned three rules: let xargs build batches instead of the shell, separate names with NUL bytes, and add `-r` plus a dry run before anything destructive. The finance reports have not failed since.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: xargs keeps each command under the kernel limit, so it works for lakhs of files.
- Reality: with -print0 and -0, names with spaces, quotes and even newlines are safe.
- Reality: find -exec with + also batches; xargs adds parallel runs and input from any tool.
- Reality: more parallel processes help only until the CPU or disk is saturated.

**❌ Cons**

- Myth: xargs is only a workaround for very old Unix systems.
- Myth: piping file names into xargs is always unsafe.
- Myth: find -exec and xargs are the same thing, so learning one is enough.
- Myth: a bigger -P value always makes the job finish faster.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Piping ls into xargs | Names with spaces split into wrong arguments | Use find -print0 with xargs -0 |
| Using -0 on only one side | All input becomes one giant item or splits wrongly | Pair -print0, -z or -Z with -0 every time |
| Forgetting -r in cron jobs | The command runs once with no arguments and errors | Add -r to every GNU xargs in scripts |
| Using -I for everything | One process per item, as slow as a loop | Use plain batches unless the item sits mid command |
| Setting -P 50 on a 2 core box | Disk thrashing and jumbled output | Start with nproc and measure with time |
| Skipping the dry run | Wrong files deleted or wrong servers restarted | Put echo first or use -t and -p |

---

## 10. Interview Questions on This Topic

xargs comes up in Linux and scripting rounds, usually right after a question on `find`.

| Question | What a strong answer includes |
|---|---|
| Why does rm *.log fail with Argument list too long? | Shell glob expansion, the kernel ARG_MAX limit, and fixing it with find plus xargs or -exec + |
| How do you handle file names with spaces? | find -print0 with xargs -0, and why NUL is the only safe separator |
| xargs or find -exec? | Both batch with +; xargs adds -P, -n and input from any command |
| What does -I {} cost you? | One process per item, so no batching |
| What does exit code 123 mean? | At least one of the commands xargs ran failed |

#### A weak answer and a strong one

> xargs takes the output of one command and passes it to another command.

> xargs turns standard input into argument lists and runs a command in batches that stay under the kernel's ARG_MAX limit, which is how you get past Argument list too long. In scripts I always use find -print0 with xargs -0 -r so spaces in names and empty input cannot hurt. With -n and -P I compressed 1.8 lakh CSV files on four cores in under 12 minutes instead of 70, and I check for exit code 123 to catch any failed batch.

The second answer explains why xargs exists, shows the safe pattern, and ends with a measured result.

---

## 11. Try This Today

Reproduce Kian's problem on a free Linux box in about 15 minutes: WSL on Windows, Multipass on a Mac, or a free tier Ubuntu instance.

- **Create the mess:** `mkdir -p ~/xlab && cd ~/xlab && seq -f 'file %g.txt' 1 200000 | xargs -d '\n' touch` makes 2 lakh files, each with a space in its name.
- **Hit the limit:** run `rm ./*.txt` and read the error.
- **See the split bug:** run `find . -name '*.txt' | head -3 | xargs -n 1 echo rm` and notice each name broken in two.
- **Fix it safely:** run `find . -name '*.txt' -print0 | xargs -0 -r -n 1000 rm`, then `ls | wc -l` should print 0.
- **Compare speed:** recreate the files and time `-P 1` against `-P "$(nproc)"` with a gzip job.

---

## 12. Key Takeaways

- xargs turns standard input into arguments and runs a command in batches, staying under the kernel's ARG_MAX limit.
- Default splitting breaks on spaces and quotes; find -print0 with xargs -0 keeps every name whole.
- -n sets batch size, -L works by lines, and -I {} places the item anywhere at the cost of one process per item.
- -P runs batches in parallel; check exit code 123 and keep output from different jobs apart.
- Use -r, -t and an echo dry run before any destructive command.
- Next up is **Process Management**, which shows how to start, inspect, prioritise and stop the processes your scripts create.
