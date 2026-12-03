# cut

*Linux › Text Processing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-cut

Fatima was a platform engineer at a health insurance company in Pune. Every morning a partner bank dropped a settlement file on the company's SFTP server: about 9.4 million rows, 14 columns separated by pipes, roughly 2.1 GB. The finance team needed only three of those columns, the policy number, the amount and the status, to reconcile payments before 11 AM.

The extraction ran as a Python script someone had written years ago. It read the whole file into memory, took 11 minutes on a good day, and on the last Friday of the month it was killed by the out of memory killer on its 4 GB VM because the file had grown to 3.4 GB. Finance missed the cutoff, and around 1,800 policy payments showed as pending to customers for a full day. Fatima was asked to make sure it never happened again.

![Map of this topic. A black header node labelled cut points to six parts in a dashed box. Fields with -d and -f, one delimiter, pick columns, in yellow. cut or awk, picking the right tool, in yellow. Characters and bytes, -c and -b positions. cut at work, Fatima's settlement file. Options and traps, -s, spaces and complement. Interview questions, what they really ask, in grey.](../images/linux-cut/1796021996245-922341590.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What cut Actually Is

> 💡 **In one line**
> 
> cut is a small Linux command that prints selected parts of every input line, either fields split on a single delimiter character, or fixed character or byte positions, and it streams through files of any size using almost no memory.

`cut` is part of GNU coreutils, so it is on every Linux server, every CI runner and most container images that include a shell. It reads a line, keeps the pieces you asked for, writes them out and forgets the line. That is why it can chew through a 3 GB file on a small VM without blinking.

It does exactly one job. There are no conditions, no maths and no reordering. That limit is also its strength: a `cut` command is short, fast and easy for the next engineer to read.

> If awk is a pocket knife, cut is a pair of scissors. Fewer tricks, but nothing is quicker for a straight line.

---

## 2. How cut Picks Pieces

cut has three modes, and you must choose exactly one of them in each command.

![How cut works, from top to bottom. One input line, for example policy|amount|status, goes to a yellow decision node asking which mode. With -d and -f it takes fields split on one delimiter. With -c it takes character positions like 1-16. With -b it takes raw byte positions. All three paths lead to a black node: the selected pieces, always in input order.](../images/linux-cut/1796021997004-829338492.png)

*One mode per command. Whatever you pick, the output keeps the order the pieces had in the line.*

- **-f with -d:** fields. `-d` sets the delimiter, which must be one character and defaults to a tab.
- **-c:** character positions, such as the first 16 characters of a log line.
- **-b:** byte positions, useful for fixed width binary friendly formats.

Every list you give takes the same forms: `3` for one item, `1,3,5` for several, `2-4` for a range, `5-` for the fifth to the end and `-3` for the first three.

---

## 3. Cutting Fields with -d and -f

This is how cut is used most of the time. The outputs below are from an Ubuntu 24.04 server; your lines will differ.

#### User names and home directories

```bash
cut -d: -f1,6 /etc/passwd | head -3
```

*Fields 1 and 6 of `/etc/passwd` are the user name and the home directory. The delimiter stays a colon in the output.*

```plaintext
root:/root
daemon:/usr/sbin
bin:/bin
```

#### Columns from a pipe separated file

```bash
head -n 1 settlement_20261127.txt | tr '|' '\n' | cat -n | sed -n '2p;7p;11p'
```

*Before cutting, find the column numbers. This prints the header one name per line with its number, then shows lines 2, 7 and 11.*

```plaintext
     2	policy_no
     7	amount
    11	status
```

```bash
cut -d'|' -f2,7,11 settlement_20261127.txt | head -4
```

*Quote the pipe character, otherwise the shell treats it as a pipeline.*

```plaintext
policy_no|amount|status
POL-4471203|18450.00|SETTLED
POL-4471988|2399.00|PENDING
POL-4472015|12000.00|FAILED
```

#### Pod names without the prefix

```bash
kubectl get pods -o name | cut -d/ -f2
```

*`-o name` prints `pod/NAME`. Cutting on the slash leaves just the name, ready to loop over.*

```plaintext
api-7d9f8c6b5-k2x4p
worker-5c7d9-qq8zt
```

#### Keys in an env file, without the secrets

```bash
cut -d= -f1 -s .env
```

*Prints only the variable names, safe to paste in a ticket. `-s` skips lines with no equals sign, such as comments.*

```plaintext
DB_HOST
DB_URL
```

> **Note**
> 
> Use `-f2-`, not `-f2`, when you want the value after the first equals sign. A URL like `postgres://app@db:5432/app?ssl=true&x=1` contains more equals signs, and `-f2` would chop it.

---

## 4. Cutting Characters and Bytes

Many logs start with a fixed width timestamp, and that is perfect for `-c`. Here is a quick count of errors per minute from an application log.

```bash
grep ERROR app.log | cut -c1-16 | uniq -c
```

*Characters 1 to 16 are `YYYY-MM-DD HH:MM`. The log is already in time order, so `uniq -c` can count neighbours without a sort.*

```plaintext
   3 2026-11-27 02:14
   1 2026-11-27 02:15
```

`-b` selects bytes. For plain ASCII text, one character is one byte, so `-c` and `-b` give the same result. GNU cut has long treated `-c` the same as `-b`, so on many systems text in Hindi or with emoji can be split in the middle of a character. For multibyte text, use awk or Python instead.

---

## 5. Options and the Space Trap

| Option | What it does | Example |
|---|---|---|
| -d | Sets the single character delimiter (tab by default) | `-d,` or `-d'\|'` |
| -f | Selects fields | `-f1,3` or `-f2-` |
| -c / -b | Selects characters or bytes | `-c1-16` |
| -s | Skips lines that have no delimiter at all | `cut -d= -f1 -s .env` |
| --complement | Prints everything except the selection (GNU) | `cut -d'\|' -f3 --complement` |
| --output-delimiter | Uses a different delimiter in the output (GNU) | `--output-delimiter=','` |

`--complement` is handy for privacy: dropping field 3, the customer name, before a file leaves the finance team keeps personal data out of places it should not be. Both GNU options are missing from the BSD cut on macOS, so test them on Linux.

#### The space trap

Commands like `ps` and `df` line up columns with several spaces. cut treats every single space as a delimiter, so the empty strings between spaces count as fields.

```bash
ps aux | head -2 | cut -d' ' -f2
ps aux | head -2 | tr -s ' ' | cut -d' ' -f2
```

*The first prints empty lines. `tr -s ' '` squeezes runs of spaces into one, after which cut works.*

```plaintext


PID
1
```

*The first two lines are blank output from the first command. The last two come from the fixed one.*

Two more limits surprise people. `-d', '` fails because the delimiter must be one character, and GNU cut stops with `cut: the delimiter must be a single character`. And `-f3,1` prints field 1 before field 3, because cut always keeps input order.

---

## 6. cut or awk?

cut and awk overlap, and choosing well keeps scripts clear. This decision path covers almost every case.

![Choosing a tool. A yellow decision asks whether there is one single character delimiter. If yes, a second yellow decision asks whether you need conditions or maths: no leads to a black node, use cut, fastest and simplest; yes leads to use awk, for patterns, sums and reordering. If the columns are separated by runs of spaces, squeeze first with tr -s, or use awk. If the data is quoted CSV, use a CSV aware tool such as the Python csv module, shown in grey.](../images/linux-cut/1796021997618-736502590.png)

*cut wins when the delimiter is clean and you only need to pick columns.*

| Need | cut | awk |
|---|---|---|
| Pick columns 2, 7 and 11 | `cut -d'\|' -f2,7,11` | `awk -F'\|' '{ print $2, $7, $11 }'` |
| Print the last column | Not possible directly | `print $NF` |
| Columns in a new order | Not possible | `print $3, $1` |
| Only rows where status is FAILED | Needs grep first | `$11 == "FAILED"` |
| Columns split by many spaces | Needs tr -s first | Works by default |
| Speed on a huge file | Very fast | Fast |

---

## 7. Fatima's Fix, Done Properly

Fatima replaced the old Python job with a short shell script and a cron entry. The plan took one afternoon.

1. **Find the columns:** print the header with numbers, as in section 3, and confirm 2, 7 and 11.
2. **Guard against changes:** check the header first, so a new column from the bank stops the job loudly instead of producing wrong data.
3. **Extract:** cut the three fields and write commas in the output for the finance tool.
4. **Verify:** compare line counts of the input and output with `wc -l`.
5. **Schedule:** run it from cron at 7 AM, well before the 11 AM cutoff.

```bash
#!/usr/bin/env bash
set -euo pipefail

in_file="$1"
out_file="${in_file%.txt}.recon.csv"

header=$(head -n 1 "$in_file" | cut -d'|' -f2,7,11)
if [[ "$header" != "policy_no|amount|status" ]]; then
  echo "unexpected columns: $header" >&2
  exit 1
fi

cut -d'|' -f2,7,11 --output-delimiter=',' "$in_file" > "$out_file"
wc -l "$out_file"
```

*settle-extract.sh: checks the header, extracts three columns as CSV and prints the line count.*

```bash
time ./settle-extract.sh /data/sftp/settlement_20261128.txt
```

```plaintext
9412207 /data/sftp/settlement_20261128.recon.csv

real	0m18.406s
user	0m12.951s
sys	0m2.817s
```

*On the same 4 GB VM; timings depend on disk speed.*

The job dropped from 11 minutes to under 20 seconds, and memory use stayed flat at a few megabytes even when the month end file passed 3 GB. Two weeks later the bank added a new column without notice. The header check failed at 7 AM, Fatima got the alert, updated the field numbers in five minutes, and finance never noticed.

> 💡 **What changed**
> 
> The data and the VM were the same. The old script loaded the whole file; cut streams it one line at a time. Picking the simplest tool that fits, and adding one guard for the thing most likely to change, made the job both faster and safer.

---

## 8. Common Myths

**✅ Pros**

- Reality: cut streams line by line, so file size barely affects memory.
- Reality: for plain column picking, cut is usually as fast as or faster than awk.
- Reality: -s and --complement make it useful for real privacy and cleanup jobs.

**❌ Cons**

- Myth: big files need a big machine or a database to extract columns.
- Myth: awk is always the better choice, so cut is not worth learning.
- Myth: cut is a toy that only works on /etc/passwd examples.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using -d' ' on ps or df output | Empty fields and blank output | Squeeze with tr -s ' ' or use awk |
| Passing a multi character delimiter | GNU cut exits with an error | Use awk -F or replace the delimiter first |
| Expecting -f3,1 to reorder | Fields come out in input order | Use awk to print in a new order |
| Leaving the pipe unquoted | The shell starts a pipeline instead | Write -d'\|' |
| Using -f2 for values with = or : | Values are chopped at the next delimiter | Use -f2- to keep the rest of the line |
| Trusting column numbers forever | A new upstream column silently shifts data | Check the header before cutting |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does cut do? | Selects fields, characters or bytes from each line, streaming |
| Default delimiter for -f? | Tab, and -d must be a single character |
| Why does cut -d' ' fail on ps output? | Runs of spaces create empty fields; use tr -s or awk |
| Can cut reorder columns? | No, output keeps input order; awk can reorder |
| What does -s do? | Skips lines without the delimiter instead of printing them whole |

#### A weak answer and a strong one

> cut is used to cut a file into parts.

> cut prints chosen parts of each line: fields with -d and -f, or positions with -c and -b. The delimiter is one character and defaults to tab, and the output keeps input order. I use it when the delimiter is clean, like cut -d: -f1 /etc/passwd, and switch to awk for conditions, reordering or space aligned output. I once replaced an 11 minute Python job on a 2 GB pipe separated file with cut, and it ran in under 20 seconds.

The strong answer covers all three modes, names the real limits and ends with a measured result.

---

## 11. Try This Today

About 15 minutes on WSL, a free Multipass VM or a free tier cloud instance.

- **Users:** run `cut -d: -f1,7 /etc/passwd` and spot which accounts have a real shell.
- **Build a file:** run `printf 'id|name|city\n1|Asha|Pune\n2|Dev|Indore\n' > t.txt`, then try `cut -d'|' -f2`, `-f1,3` and `-f2-`.
- **GNU options:** run `cut -d'|' -f2 --complement t.txt` and `cut -d'|' -f1,3 --output-delimiter=',' t.txt`.
- **The trap:** compare `df | cut -d' ' -f1,5` with `df | tr -s ' ' | cut -d' ' -f1,5`.

---

## 12. Key Takeaways

- cut prints selected fields (-d and -f), characters (-c) or bytes (-b) from every line.
- The delimiter is a single character and defaults to tab; ranges like 2- and -3 save typing.
- Output always keeps input order, and runs of spaces need tr -s or awk.
- -s skips lines without the delimiter, and GNU adds --complement and --output-delimiter.
- cut streams files, so even multi GB exports need only a few megabytes of memory.
- Next up is **sort**, which orders lines by text, number or a chosen column, and pairs with cut and uniq in almost every log pipeline.
