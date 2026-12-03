# head

*Scripting › Files & Text Processing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-head

Rishi was a DevOps engineer at a B2B logistics platform in Hyderabad. Every morning at 5 AM, a cron job on an EC2 instance checked the CSV files that 64 courier partners dropped into an S3 synced folder overnight. The job had one simple goal: confirm that the first line of every file, the header, had the right column names before the billing import started at 6 AM. Together the files weighed about 320 GB, and the biggest ones were over 9 GB each.

The check had been written in a hurry two years earlier. To grab the first line, it used `awk 'NR==1'`, which looks harmless but reads every single line of the file before it finishes. So to look at 64 lines of text, the job read 320 GB from disk. It took 47 minutes on a good day, and on the last day of November it took 71 minutes because the disk was busy. Billing started late, invoices for 1,800 shippers went out three hours behind, and the finance lead asked why a header check needed an hour. Rishi rewrote the line with `head`, and the whole job dropped to under a second.

![Map of this topic. A black header node named head points to a dashed box with six parts in two rows of three. Top row: lines and bytes with -n and -c, in yellow, many files with headers, -q and -v, in white, and dropping the end with negative counts, in white. Bottom row: pipelines with early exit and SIGPIPE, in yellow, real scripts such as header checks, in white, and Rishi's fix and interviews, in grey.](../images/scripting-head/1796025721273-634978657.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What head Does

> 💡 **In one line**
> 
> `head` prints the beginning of a file or of its input stream, the first 10 lines by default, and then stops reading, so it costs the same on a 2 KB file and on a 20 GB file.

The command comes from GNU coreutils on almost every Linux server, including Ubuntu, Debian, RHEL, Rocky Linux and Amazon Linux. Alpine containers ship the BusyBox version and macOS ships a BSD version. The basic flags match everywhere; GNU only extras are pointed out below.

The key word in the definition is **stops**. Many tools that can show the first line, like `awk 'NR==1'` or `sed -n '1p'`, keep reading until the end of the file because their script might still match something later. `head` knows it only needs the start, so it reads a small block, prints what you asked for and exits. That single fact is what fixed Rishi's job.

```bash
head /var/log/nginx/access.log
```

*With no options, head prints the first 10 lines.*

---

## 2. Counting Lines and Bytes

Two options cover almost all daily use: `-n` counts lines and `-c` counts bytes.

```bash
head -n 3 /var/log/nginx/access.log
head -c 64 /etc/passwd; echo
```

*The first command prints three lines. The second prints exactly 64 bytes, and the extra `echo` adds a newline because the cut usually lands in the middle of a line.*

On an Ubuntu 24.04 web server the output looks like this; your lines will differ:

```plaintext
10.0.4.17 - - [30/Nov/2026:04:58:01 +0530] "GET /health HTTP/1.1" 200 2 "-" "ELB-HealthChecker/2.0"
10.0.4.17 - - [30/Nov/2026:04:58:11 +0530] "GET /health HTTP/1.1" 200 2 "-" "ELB-HealthChecker/2.0"
49.36.112.8 - - [30/Nov/2026:04:58:14 +0530] "POST /api/v1/shipments HTTP/1.1" 201 412 "-" "okhttp/4.12.0"
root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nol
```

GNU head accepts size suffixes for bytes. `-c 1K` means 1024 bytes and `-c 1kB` means 1000 bytes; `M` and `MB` work the same way. That is handy when you want to copy just the first slice of a huge file to your laptop for testing.

```bash
head -c 50M orders-2026-11-29.csv > sample.csv
wc -l sample.csv
```

*Take the first 50 MiB as a sample. The last line of the sample is probably cut in half, so drop it before using the sample for real tests.*

| Command | What it prints | Works on |
|---|---|---|
| head file | First 10 lines | GNU, BSD, BusyBox |
| head -n 20 file | First 20 lines | GNU, BSD, BusyBox |
| head -c 100 file | First 100 bytes | GNU, BSD, BusyBox |
| head -c 1K file | First 1024 bytes | GNU (suffixes vary elsewhere) |
| head -n -5 file | Everything except the last 5 lines | GNU (check before relying on others) |
| head -c -1 file | Everything except the last byte | GNU (check before relying on others) |
| head -q a b | Both files with no name headers | GNU and most BusyBox builds |
| head -5 file | Old style for -n 5, still accepted by GNU | Avoid in new scripts |

---

## 3. Looking at Many Files at Once

Give head more than one file and it prints a small header before each one. This is the quickest way to eyeball a folder full of CSV files.

```bash
head -n 2 partner-bluedart.csv partner-delhivery.csv
```

```plaintext
==> partner-bluedart.csv <==
order_id,partner_id,amount,currency,created_at
BD-889120,17,452.00,INR,2026-11-29T22:14:05+05:30

==> partner-delhivery.csv <==
order_id,partner_id,amount,currency,created_at
DL-301877,22,129.50,INR,2026-11-29T22:15:41+05:30
```

- **-q:** quiet. No `==>` headers, the files are simply printed one after another.
- **-v:** verbose. Always print the header, even for a single file. Useful in logs so you can see which file a line came from.

A neat trick for wide CSV files is to turn the header into a numbered column list. It tells you instantly that `amount` is column 3, which you will need for `cut` and `awk` later.

```bash
head -n 1 partner-bluedart.csv | tr ',' '\n' | nl
```

```plaintext
     1	order_id
     2	partner_id
     3	amount
     4	currency
     5	created_at
```

---

## 4. Everything Except the End

GNU head also takes a negative count. `-n -K` prints every line except the last K, and `-c -K` prints every byte except the last K. Bank and partner exports often end with a trailer line like `TOTAL,1842,903441.50`, and this is how you drop it before importing.

```bash
head -n -1 settlement-2026-11-29.csv > settlement-clean.csv
tail -n 1 settlement-2026-11-29.csv
```

*Keep everything except the trailer, then print the trailer on its own so you can check the totals.*

```plaintext
TOTAL,1842,903441.50
```

> **Note**
> 
> With a negative count, head cannot stop early. It has to read the whole file to know where the end is, so `head -n -1` on a 9 GB file reads 9 GB. Negative counts are a GNU feature; on macOS or in an Alpine container, test them before you depend on them.

---

## 5. head Inside Pipelines and the SIGPIPE Surprise

Most of the time head sits at the end of a pipe, trimming another command's output to the part you care about:

```bash
ps aux --sort=-%mem | head -n 4
du -sh /var/log/* 2>/dev/null | sort -rh | head -n 3
journalctl -u nginx --no-pager | head -n 20
```

*Top memory users, the three biggest log folders and the first 20 journal lines for nginx.*

On a busy Ubuntu 24.04 server the first command prints something like this; your numbers will differ:

```plaintext
USER         PID %CPU %MEM    VSZ   RSS TTY      STAT START   TIME COMMAND
app         2210 21.4 38.6 4718592 1517320 ?   Ssl  Nov29 188:02 java -Xmx2g -jar billing-import.jar
postgres    1102  3.1  9.8 1092412 386204 ?    Ss   Nov29  27:45 postgres: 16/main: checkpointer
root         734  0.6  1.2 1874304 47812 ?     Ssl  Nov29   5:10 /usr/bin/containerd
```

Here is the part that surprises people. When head has printed its lines, it exits and closes its end of the pipe. If the command on the left is still writing, its next write fails and the kernel sends it the **SIGPIPE** signal. The writer dies with exit status 141, which is 128 plus signal number 13. Normally nobody notices, because a pipeline's status is the status of its last command, and head succeeded.

![Two rows. Top row from left to right: zcat big.log.gz writes millions of lines, into the pipe, a small kernel buffer, then head -n 5 in yellow reads five lines and exits. An arrow drops to the bottom row: the next write fails and zcat gets SIGPIPE, in yellow, then zcat exits with 141, which is 128 plus signal 13, in grey, and finally in black, under pipefail the whole pipeline returns 141.](../images/scripting-head/1796025722053-107932587.png)

*head exits early on purpose. The writer on the left pays for it with SIGPIPE.*

Turn on `set -o pipefail`, which most careful scripts do, and the story changes. Now the pipeline returns the failing status of the writer, and with `set -e` your script stops on a line that did exactly what you wanted.

```bash
#!/usr/bin/env bash
set -euo pipefail

log=/var/log/app/app-2026-11-29.log.gz

first=$(zcat -- "$log" | head -n 5) || [[ $? -eq 141 ]]
printf '%s\n' "$first"

head -n 5 < <(zcat -- "$log")
```

*Two safe patterns. The first accepts status 141 but still fails on any other error. The second feeds head through process substitution, so the writer's status does not count.*

Use the first pattern when a real zcat failure, like a corrupt archive, should still stop the script.

---

## 6. Rishi's Header Check, Done Properly

Here is the rewritten job. It reads one line from each file, strips Windows line endings that some partners send, compares the result and exits with a non zero status if anything is wrong, so cron and the alerting wrapper can react.

```bash
#!/usr/bin/env bash
set -euo pipefail

expected="order_id,partner_id,amount,currency,created_at"
incoming="/data/incoming"
checked=0
bad=0

for f in "$incoming"/*.csv; do
  [[ -e "$f" ]] || continue
  header=$(head -n 1 -- "$f" | tr -d '\r')
  checked=$((checked + 1))
  if [[ "$header" != "$expected" ]]; then
    printf 'BAD HEADER %s: %s\n' "$f" "$header"
    bad=$((bad + 1))
  fi
done

printf 'checked %d files, %d bad\n' "$checked" "$bad"
[[ "$bad" -eq 0 ]]
```

*check_headers.sh. The `--` protects against file names that start with a dash, and the last line sets the exit status.*

![Flow from top to bottom. In black, 64 partner CSV files, about 320 GB in total. Then, in yellow, for each file head -n 1 reads one line. Then strip carriage returns, where tr -d removes CRLF ends. Then a decision: header matches, compared with the expected header. The yes branch goes to counted as good, move to the next file. The no branch goes to printed as bad, in yellow, showing the name and the real header. Both branches end in black at the exit status, which is 0 only if none are bad.](../images/scripting-head/1796025722777-120364625.png)

*One line read per file. The script's cost no longer depends on file size.*

On the instance, one morning's run printed this:

```plaintext
BAD HEADER /data/incoming/partner-shadowfax.csv: order_id,partner,amount,currency,created_at
checked 64 files, 1 bad

real	0m0.412s
user	0m0.118s
sys	0m0.201s
```

From 47 minutes to 0.4 seconds, and it caught a partner who had renamed `partner_id` to `partner`. The billing import now starts on time, and the bad file goes to a separate queue with a clear message.

> 💡 **Why one line was so expensive**
> 
> Reading the first line was never the slow part. The slow part was a tool that kept reading after it had the answer. When you only need the start of something, pick the command that stops, and the size of the file stops mattering.

---

## 7. More Real Uses in Scripts

#### Checking what a file really is

File extensions lie. The first bytes, called magic bytes, do not. A gzip file always starts with `1f 8b`.

```bash
head -c 2 -- backup-2026-11-29.sql.gz | od -An -tx1
```

```plaintext
 1f 8b
```

#### Reading only the first line in pure Bash

If all you need is the first line in a variable, the Bash builtin `read` avoids starting a process at all, which matters inside a loop over thousands of files.

```bash
IFS= read -r header < orders.csv
printf '%s\n' "$header"
```

---

## 8. Common Myths

**✅ Pros**

- Reality: head stops after the lines it needs, so it is just as fast on a 20 GB file as on a tiny one.
- Reality: with -c you can cut by bytes, which is how you check magic bytes or take a fixed size sample.
- Reality: negative counts like -n -1 exist in GNU head, but they read the whole file.
- Reality: a 141 exit code next to head is usually SIGPIPE, not a real failure.

**❌ Cons**

- Myth: head has to load the whole file first, so it is slow on big files.
- Myth: head only understands lines.
- Myth: every version of head supports negative counts and they are always instant.
- Myth: if a pipeline ending in head returns 141, something is broken.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using awk 'NR==1' or sed -n 1p for the first line | The tool reads the whole file, minutes on large files | Use head -n 1, or awk 'NR==1{print; exit}' |
| cat big.log \| head | An extra process and a pipe for no reason | Give the file to head directly |
| Forgetting CRLF endings in headers | Compare fails because of a hidden \r | Pipe through tr -d '\r' before comparing |
| pipefail plus writer \| head | Script dies with status 141 for no real error | Accept 141 explicitly or use process substitution |
| Assuming head -n -1 works everywhere | Errors on some BSD or BusyBox builds | Test it on the target image or use sed '$d' |
| File names starting with a dash | head treats -report.csv as an option | Use head -n 1 -- "$f" |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does head do by default? | First 10 lines of each file or of standard input |
| How do you print the first 100 bytes? | head -c 100, and why bytes and lines differ for binary files |
| Why is head fast on huge files? | It stops reading once it has enough; no full scan |
| How do you drop the last line of a file? | GNU head -n -1, or sed '$d', and that both read the whole file |
| A script with pipefail fails on cmd \| head. Why? | head exits, the writer gets SIGPIPE, status 141 becomes the pipeline status |
| How do you print lines 41 to 50? | head -n 50 file \| tail -n 10, or sed -n '41,50p;50q' file |

#### A weak answer and a strong one

> head shows the top of a file. You can give it a number to show more lines.

> head prints the start of a file or stream, 10 lines by default, with -n for lines and -c for bytes, and it stops reading once it has enough, so it costs the same on any file size. GNU head also accepts negative counts to drop the end, though those read the whole file. In pipelines it causes SIGPIPE upstream, so with pipefail I either accept status 141 or use process substitution. I once cut a 47 minute header check to under a second by replacing awk with head -n 1.

The strong answer explains why head is fast, knows the pipefail trap and ends with a real result.

---

## 11. Try This Today

You need only a Linux shell: WSL on Windows, Multipass on a Mac or a free tier Ubuntu instance on AWS. It takes about 15 minutes.

1. Create a big test file: `seq 1 50000000 > big.txt` (about 590 MB).
2. Time both tools: `time head -n 1 big.txt` and then `time awk 'NR==1' big.txt`. Write down the difference.
3. Now try `time awk 'NR==1{print; exit}' big.txt` and see that an early exit fixes awk too.
4. Run `seq 1 100 > small.txt && gzip -k small.txt`, then `head -c 2 small.txt.gz | od -An -tx1` and spot the gzip magic bytes `1f 8b`.
5. Run `bash -c 'set -o pipefail; seq 1 10000000 | head -n 1; echo status $?'` and see the 141 for yourself.
6. Delete the test files with `rm big.txt small.txt small.txt.gz`.

---

## 12. Key Takeaways

- head prints the first 10 lines by default; -n sets lines and -c sets bytes.
- It stops reading as soon as it has enough, so file size does not slow it down.
- With several files it prints ==> name <== headers; -q hides them and -v forces them.
- GNU negative counts drop the end of a file but must read all of it.
- In a pipe, head exiting early sends SIGPIPE to the writer, which shows up as 141 under pipefail.
- Next up is **tail**, which reads from the other end of a file and can follow a log live as new lines arrive.
