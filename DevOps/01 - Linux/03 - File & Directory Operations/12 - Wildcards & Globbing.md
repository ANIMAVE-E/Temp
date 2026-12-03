# Wildcards & Globbing

*Linux › File & Directory Operations*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-wildcards-globbing

Sara was a DevOps engineer at an edtech company in Hyderabad. Every night a cron job compressed the quiz attempt exports from the previous day with one simple line: `gzip /data/exports/attempts-*.csv`. It had worked for 18 months, and nobody had looked at it since the day it was written.

Then one Thursday the monitoring dashboard showed the export disk at 91% and climbing. Sara opened the cron log and found the same line repeated for six nights: `bash: /usr/bin/gzip: Argument list too long`. The folder had grown to 214,000 files, and that innocent star had been turning into a command line longer than Linux allows. Nothing had been compressed for almost a week, and 120 GB of raw CSV files were sitting there. To fix it properly, Sara first had to understand who actually reads that star.

![Map of this topic. At the top is Wildcards and Globbing in a black box. Below it six parts in two rows: the core wildcards, star, question mark and square brackets. How the shell expands, before the command runs. Brace expansion, similar but different. Quoting, stopping expansion. Edge cases, hidden files and no matches. And interview questions, what they really ask.](../images/linux-wildcards-globbing/1796020995154-665527478.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Globbing Actually Is

> 💡 **In one line**
> 
> Globbing is the shell replacing a pattern with wildcards, such as *.log, by the list of matching file names before the command ever runs, so the command receives real names and never sees the pattern.

The name comes from an early Unix program called `glob`, short for global, that did this job before it was built into shells. Today **bash**, the default shell on most Linux servers, does it itself. The wildcards are simple: `*`, `?` and `[...]`. What trips people up is not the symbols but the timing: expansion happens in the shell, against the current directory, before your command starts.

This is why `rm *.log` works even though `rm` has no idea what a star means. bash turned it into `rm app.log error.log` first.

> The command never sees your wildcard. The shell already spent it.

---

## 2. The Core Wildcards

The examples in this lesson use a small practice folder. On an Ubuntu 24.04 cloud server, where the default locale is C.UTF-8, the files list like this.

```bash
ls -1A ~/lab
```

```plaintext
.env
README.md
app-2026-11-28.log
app-2026-11-29.log
app-2026-11-30.log
app.log
backup-1.tar.gz
backup-12.tar.gz
backup-2.tar.gz
config.yaml
config.yml
error.log
notes.txt
```

| Pattern | Matches | Example in ~/lab | Result |
|---|---|---|---|
| * | Any number of characters, including none | echo *.log | the four app logs and error.log |
| ? | Exactly one character | echo backup-?.tar.gz | backup-1.tar.gz backup-2.tar.gz |
| [abc] | One character from the set | echo [ab]* | every app and backup file |
| [0-9] | One character in the range | echo backup-[0-9][0-9].tar.gz | backup-12.tar.gz |
| [!a-z] | One character NOT in the set | echo [!a-z]* | README.md |
| [[:digit:]] | One character of a named class | echo backup-[[:digit:]].tar.gz | backup-1.tar.gz backup-2.tar.gz |

`echo` is the safest way to test a pattern. It just prints what the shell expanded, so you can check before running `rm` or `mv`.

```bash
echo *.log
echo app-2026-11-2?.log
echo config.y*ml
```

```plaintext
app-2026-11-28.log app-2026-11-29.log app-2026-11-30.log app.log error.log
app-2026-11-28.log app-2026-11-29.log
config.yaml config.yml
```

Notice the order: `backup-12` sorts before `backup-2`. Matches are sorted as text, character by character, not as numbers. Named classes such as `[[:digit:]]`, `[[:upper:]]` and `[[:space:]]` are safer than ranges in scripts that may run under different locales.

---

## 3. How the Shell Expands a Glob

![How the shell expands a glob, in two rows. Top row: you type gzip star dot csv, the shell scans the folder's names, and the matches are found and sorted by locale. Bottom row: the pattern is replaced so the command becomes gzip a.csv b.csv, the kernel starts gzip with that list, and gzip never sees the star.](../images/linux-wildcards-globbing/1796020995802-458641751.png)

*Expansion happens in the shell. The program only receives the finished list of names.*

Because the shell builds the whole list first, two limits appear. The list is matched only against names in the directory you point at, and the finished command line has a maximum size. On Linux you can check that size.

```bash
getconf ARG_MAX
```

```plaintext
2097152
```

That is about 2 MB for all arguments and environment variables together. Sara's 214,000 file names, each around 40 characters with the folder path, needed well over 8 MB. The kernel refused to start gzip, and bash reported `Argument list too long`. Shell builtins such as `echo`, `printf` and `for` loops do not start a new program, so they do not hit this limit.

---

## 4. Brace Expansion Is Not Globbing

Braces look like wildcards but work in a completely different way. Brace expansion *generates* words whether or not any files exist. Globbing only *matches* files that already exist.

```bash
echo app-2026-11-{28..30}.log
mkdir -p logs/{nginx,app,db}
cp config.yaml{,.bak}
echo *.{yaml,yml}
```

*Generate three names, create three folders, copy config.yaml to config.yaml.bak, then combine braces with a glob.*

```plaintext
app-2026-11-28.log app-2026-11-29.log app-2026-11-30.log
config.yaml config.yml
```

The `mkdir` and `cp` lines print nothing when they succeed. The last line shows the order of work: bash expands braces first into `*.yaml *.yml`, then globs each one. In bash, `{01..12}` also keeps the leading zero, which is handy for month folders.

---

## 5. Hidden Files, No Matches and Other Edge Cases

bash has a few switches, set with `shopt`, that change how globs behave. Knowing the defaults explains most surprises.

| Situation | Default behaviour | Option that changes it |
|---|---|---|
| Hidden files like .env | * does not match names starting with a dot | shopt -s dotglob |
| Pattern matches nothing | Pattern is left as literal text | shopt -s nullglob (becomes empty) or failglob (error) |
| Matching in subfolders | ** acts like a plain * | shopt -s globstar makes ** recursive |
| Exclude a pattern | Not available | shopt -s extglob enables !(*.log) and friends |
| Case | *.LOG does not match app.log | shopt -s nocaseglob |

```bash
echo *.txt *.csv
shopt -s nullglob
echo *.csv
shopt -u nullglob
shopt -s failglob
echo *.csv
```

*The same missing pattern under the default, nullglob and failglob.*

```plaintext
notes.txt *.csv

bash: no match: *.csv
```

The default is the dangerous one in scripts. If no CSV exists, a loop like `for f in *.csv` runs once with the literal string `*.csv`, and the next command fails on a file that does not exist. Put `shopt -s nullglob` near the top of any script that loops over a glob.

```bash
echo .*
shopt -s extglob
echo !(*.log)
```

```plaintext
.env
README.md backup-1.tar.gz backup-12.tar.gz backup-2.tar.gz config.yaml config.yml notes.txt
```

In bash 5.2, the version on Ubuntu 24.04, `.*` no longer matches `.` and `..`. Older bash versions do include them, which is why older guides warn never to run `rm -rf .*`.

---

## 6. Quoting: When You Do Not Want Expansion

Many tools take a pattern of their own: `find -name`, `locate`, `grep` and `aws s3 cp --exclude`. They need the star itself, so you must stop the shell from using it first.

![Decision flow for a pattern on the command line. First question: is it inside quotes? If yes, it is passed as is, and tools like find, grep and locate receive it. If no, second question: does any file match? If yes, the shell swaps in the matching names. If no, it stays as literal text unless nullglob is on.](../images/linux-wildcards-globbing/1796020996396-244636283.png)

*Quotes decide who gets the wildcard: the shell or the command.*

```bash
find . -name *.log
```

*Unquoted: the shell expands *.log in the current folder first.*

On Ubuntu 24.04 with GNU findutils, inside `~/lab`, this fails with:

```plaintext
find: paths must precede expression: `app-2026-11-29.log'
find: possible unquoted pattern after predicate `-name'?
```

find received `-name app-2026-11-28.log app-2026-11-29.log ...` and did not know what to do with the second name. Run from a folder with no .log files, the same command would quietly work, which makes this bug hide in scripts for months.

```bash
find . -name '*.log'
echo "*.log" '*.log' \*.log
```

*Single quotes, double quotes and a backslash all stop glob expansion.*

```plaintext
./app-2026-11-30.log
./app-2026-11-28.log
./app.log
./error.log
./app-2026-11-29.log
*.log *.log *.log
```

find prints in directory order, not sorted, so your order may differ. Double quotes still allow `$variables` to expand, while single quotes stop everything.

---

## 7. Sara's Export Folder, Fixed Properly

Here is how Sara turned a fragile one liner into a job that cannot hit the argument limit.

1. **Confirm the cause:** `find /data/exports -maxdepth 1 -name 'attempts-*.csv' | wc -l` returned 214396.
2. **Stop the shell from expanding:** move the pattern into `find -name` with quotes, so find does the matching itself.
3. **Batch the work:** `-exec gzip -- {} +` passes as many names as fit in each gzip run, and find starts more runs as needed.
4. **Skip files still being written:** `-mtime +0` only picks files last changed more than 24 hours ago.
5. **Make empty folders safe:** `shopt -s nullglob` means the count at the end is zero, not a literal pattern, when nothing matches.
6. **Verify:** run once by hand, watch `df -h /data`, then put it back in cron.

```bash
#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob

export_dir="/data/exports"

find "$export_dir" -maxdepth 1 -type f -name 'attempts-*.csv' -mtime +0 -exec gzip -- {} +

left=( "$export_dir"/attempts-*.csv )
printf 'csv files left uncompressed: %d\n' "${#left[@]}"
```

*compress-exports.sh. The array line is a glob too, but it stays inside bash, so no argument limit applies.*

The first manual run printed this; the 7 files left were from the last 24 hours. The disk went from 91% to 23% over the next half hour as gzip worked through the backlog.

```plaintext
csv files left uncompressed: 7
```

> 💡 **What changed**
> 
> The pattern did not change, only who handles it. Sara stopped asking the shell to build one enormous command line and let find match names and batch them safely. Quoting the pattern is what made that possible.

---

## 8. Common Myths

**✅ Pros**

- Reality: the shell expands wildcards; rm, ls and gzip only receive the final list of names.
- Reality: globs and regular expressions are different languages. In a glob, a dot is just a dot.
- Reality: * skips hidden files unless the pattern starts with a dot or dotglob is set.
- Reality: a pattern with no match is passed through as literal text by default.

**❌ Cons**

- Myth: every Linux command understands * by itself.
- Myth: *.log in the shell means the same as .*\.log in grep.
- Myth: rm * removes every file in the folder, including dotfiles.
- Myth: if nothing matches, the command just receives nothing.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Unquoted pattern in find -name | Works in one folder, fails or misses files in another | Always write find -name '*.log' |
| Looping over a glob with no matches | The loop runs once with the literal pattern | Add shopt -s nullglob in scripts |
| Running rm with a new pattern blind | Deletes more than you meant | Run echo with the same pattern first |
| Globbing huge folders into one command | Argument list too long, job fails silently | Use find with -exec ... + or a for loop |
| Expecting numeric sort | backup-12 comes before backup-2 | Name files with leading zeros, or sort -V |
| File names starting with a dash | rm * treats -rf.txt as an option | Use rm -- * or rm ./* |

---

## 10. Interview Questions on This Topic

Globbing questions test whether you understand what the shell does before a command runs.

| Question | What a strong answer includes |
|---|---|
| Who expands * in rm *.log? | The shell, before rm starts; rm receives a list of names |
| Glob versus regex? | Different syntax; * means any characters in a glob but repeat the previous item in regex |
| Why quote the pattern in find -name? | So find gets the pattern instead of names expanded in the current folder |
| What causes Argument list too long? | The expanded list passes the ARG_MAX limit; use find -exec + or xargs |
| What do nullglob and dotglob do? | nullglob turns no match into nothing; dotglob lets * match hidden files |

#### A weak answer and a strong one

> The star is a wildcard that rm uses to delete all matching files.

> The shell expands the star before rm runs, matching names in the current directory and sorting them, so rm just gets a list. That is why find needs the pattern quoted, and why a huge folder can hit Argument list too long. I fixed exactly that on a nightly gzip job by moving the pattern into find -name with -exec gzip {} +, and I add shopt -s nullglob to scripts so an empty folder does not pass a literal star.

The strong answer explains the timing, connects it to two real failures and shows the fix.

---

## 11. Try This Today

About 15 minutes on WSL, a Multipass VM or a free tier Ubuntu instance.

- **Build the lab:** `mkdir ~/lab && cd ~/lab && touch .env app.log error.log backup-{1,2,12}.tar.gz config.yaml config.yml notes.txt README.md`.
- **Test patterns:** try every row of the table in section 2 with `echo` before using `ls`.
- **Break find on purpose:** run `find . -name *.log` in `~/lab`, read the error, then add quotes.
- **See the no match trap:** run `for f in *.csv; do echo "got $f"; done`, then again after `shopt -s nullglob`.
- **Hit the limit safely:** in a new folder run `seq -f 'file-%g.txt' 200000 | xargs touch`, where xargs splits the names into safe batches, then `ls file-*` and compare with `find . -name 'file-*' | wc -l`. Delete the folder afterwards with `rm -r` on the folder itself.

---

## 12. Key Takeaways

- The shell expands *, ? and [...] into matching file names before the command starts.
- Quote patterns that belong to another tool, such as find -name, grep and locate.
- Brace expansion generates words even when no files exist; globs only match existing files.
- By default * skips hidden files and an unmatched pattern stays literal; dotglob and nullglob change that.
- Very large expansions hit ARG_MAX, so use find with -exec ... + for big folders.
- Next up is **Permission Bits (rwx)**, which explains what the letters at the start of every ls -l line mean and who is allowed to read, write or run a file.
