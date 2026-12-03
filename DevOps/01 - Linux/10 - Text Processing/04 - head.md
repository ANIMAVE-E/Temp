# head

*Linux › Text Processing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-head

Varun was a DevOps engineer on the data platform team of an e-commerce company in Gurugram. Every night at 2 AM a job pulled a vendor's sales CSV from S3 and loaded it into PostgreSQL for the morning reports. One Thursday the job failed. The file was 18 GB with about 64 million rows, and PostgreSQL complained that it could not read a price: `invalid input syntax for type numeric: "FESTIVE10"`. The category managers had a 10 AM review and no numbers.

Varun did what felt natural and downloaded the whole file to a laptop to open it in Excel. Over the office Wi-Fi that took 47 minutes. Excel then loaded only the first 1,048,576 rows, its row limit, and froze for a while doing it. The answer was in the very first line of the file: the vendor had added a new column called `discount_code` in the middle, so every column after it had shifted by one. A single `head` command on the server would have shown it in under a second.

![Map of this topic. At the top is head in a black box. Below it six parts in two rows: peek at the start, first lines or bytes. head in pipelines, top N of anything. Options you need, -n, -c, -q and -v. The pipefail trap, exit code 141. Several files, headers and -q. And interview questions, what they really ask.](../images/linux-head/1796022118659-67802517.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What head Actually Is

> 💡 **In one line**
> 
> head prints the first part of a file or of piped input, 10 lines by default, and stops reading as soon as it has printed what you asked for, so it is instant even on files of many gigabytes.

`head` is part of GNU coreutils, so it is on every Linux server, container base image and CI runner you will meet. It answers one question very fast: *what does the start of this look like?* That covers CSV headers, the first lines of a config, the top results of a sorted list, and the first bytes of a file whose type you are not sure about.

```bash
head /etc/passwd
head -n 3 vendor_sales_2026-11-27.csv
```

*With no option head shows 10 lines. -n chooses how many.*

The second command on Varun's server printed this; it is the line that explained the whole failure.

```plaintext
order_id,sku,quantity,discount_code,price,order_ts
OD-88213001,SKU-55120,2,FESTIVE10,1499.00,2026-11-27T09:14:22+05:30
OD-88213002,SKU-10984,1,,349.00,2026-11-27T09:14:25+05:30
```

| Tool | What it shows | Reads the whole file? |
|---|---|---|
| head -n 20 | The first 20 lines | No, stops after 20 lines |
| tail -n 20 | The last 20 lines | No, it seeks near the end of a file |
| sed -n '11,20p' | Lines 11 to 20 | Yes, unless you tell it to quit |
| less | Any part, interactively | No, reads on demand |
| cat | Everything | Yes |

---

## 2. How head Reads Only What It Needs

head reads its input in small chunks and counts newlines. The moment it has the number of lines you asked for, it prints them and exits. The remaining 17.99 GB of Varun's file was never touched.

![How head works, in two rows. Top row: head opens the input, a file or a pipe, reads until it has N lines and ignores the rest, then prints and exits in milliseconds. Bottom row: the pipe closes because nobody is reading, so the writer gets SIGPIPE and stops early.](../images/linux-head/1796022119336-521227044.png)

*head stops early, and in a pipeline it makes the command before it stop early too.*

The bottom row matters in pipelines. When head exits, the pipe it was reading from has no reader. The next time the command before it tries to write, the kernel sends that command a **SIGPIPE** signal and it stops. That is why `zcat huge.csv.gz | head -n 5` finishes in a moment instead of decompressing the whole archive. Keep this in mind, because it is also the cause of a nasty scripting trap in section 6.

---

## 3. The Options You Will Use

| Option | What it does | Example |
|---|---|---|
| -n N | First N lines | head -n 5 app.log |
| -n -N | Everything except the last N lines | head -n -1 vendor.csv |
| -c N | First N bytes; K and M suffixes work | head -c 1K dump.bin |
| -c -N | Everything except the last N bytes | head -c -2 data.txt |
| -q | Never print file name headers | head -q -n 1 *.csv |
| -v | Always print the file name header | head -v -n 3 app.conf |

The negative forms are a GNU feature, so they work on Linux but not with the BSD head on a Mac. Vendor files often end with a trailer line such as `TOTAL,64000000`. `head -n -1` drops it before an import.

```bash
head -n -1 vendor_sales_2026-11-27.csv > /data/import/sales_clean.csv
```

*Copy every line except the trailer. This form must read to the end, so it takes as long as reading the file.*

`-c` counts bytes instead of lines, which is perfect for checking what a file really is. A download that should be a gzip archive starts with the bytes `1f 8b`. If someone saved an HTML error page with a `.gz` name, you will see `<!` instead.

```bash
head -c 2 backup-2026-11-27.tar.gz | xxd
```

```plaintext
00000000: 1f8b                                     ..
```

> **Note**
> 
> 1K means 1024 bytes and 1kB means 1000 bytes, the same convention as other GNU coreutils. When the exact size matters, write the plain number.

---

## 4. head on Several Files

Give head more than one file and it prints a header before each one, with a blank line between them. This is a quick way to compare the start of many files at once.

```bash
head -n 2 /etc/hostname /etc/os-release
```

On an Ubuntu 24.04 server on AWS the output looks like this; your host name will differ.

```plaintext
==> /etc/hostname <==
ip-10-20-4-117

==> /etc/os-release <==
PRETTY_NAME="Ubuntu 24.04.1 LTS"
NAME="Ubuntu"
```

When you want the lines without the headers, for example to check that every daily file has the same header, add `-q` and let `sort` and `uniq -c` count the duplicates.

```bash
head -q -n 1 /data/vendor/*.csv | sort | uniq -c
```

*If all files share one header, you get a single line with a count. Two lines means a format change.*

```plaintext
     29 order_id,sku,quantity,price,order_ts
      1 order_id,sku,quantity,discount_code,price,order_ts
```

---

## 5. head in Pipelines

Most of the time you will use head at the end of a pipeline to keep just the top few results.

#### Which processes use the most memory?

```bash
ps aux --sort=-%mem | head -n 4
```

```plaintext
USER         PID %CPU %MEM    VSZ   RSS TTY      STAT START   TIME COMMAND
postgres    2210 12.4 41.8 4712340 1652208 ?   Ss   Nov27  91:12 postgres: 16/main: checkpointer
postgres    2214  3.1 18.6 4710220 735412 ?    Ss   Nov27  22:40 postgres: 16/main: background writer
root         688  0.6  1.2 1801216 48120 ?      Ssl  Nov27   4:51 /usr/bin/containerd
```

#### What is filling the disk?

```bash
sudo du -sh /var/log/* 2>/dev/null | sort -rh | head -n 3
```

```plaintext
6.2G	/var/log/postgresql
1.1G	/var/log/journal
214M	/var/log/syslog
```

#### A random secret for a config file

```bash
head -c 32 /dev/urandom | base64
```

*32 random bytes encoded as base64. /dev/urandom never ends, so head is what makes this stop.*

```plaintext
rcIpUUEXm3SUTfqQXOK7O1KziFL1GL8lfzV0rbFU7DA=
```

#### Lines 11 to 20 of a file

```bash
head -n 20 app.log | tail -n 10
```

*Take the first 20 lines, then keep the last 10 of those.*

---

## 6. The pipefail Trap

Good shell scripts start with `set -euo pipefail`, so that a failure anywhere in a pipeline stops the script. That is usually what you want. With head, it can bite.

![The pipefail trap from top to bottom: a script uses set -euo pipefail. It runs zcat big.csv.gz piped into head -n 1. head prints one line and exits at once. zcat gets SIGPIPE and exits with status 141. The pipeline fails and set -e stops the script.](../images/linux-head/1796022119896-322243186.png)

*head finishing early makes the writer before it die with SIGPIPE, and pipefail reports that as a failure.*

Exit status 141 is 128 plus 13, the signal number of SIGPIPE. You can see it with a command that writes forever:

```bash
bash -c 'set -o pipefail; yes | head -n 1 > /dev/null; echo "exit: $?"'
```

```plaintext
exit: 141
```

With a small file the writer often finishes before head exits, so the bug hides in testing and appears only with the big production file. The clean fix is to switch pipefail off for that one line, on purpose:

```bash
#!/usr/bin/env bash
set -euo pipefail

file="$1"

set +o pipefail
header="$(zcat "$file" | head -n 1)"
set -o pipefail

echo "header: $header"
```

*Turn pipefail off only around the pipeline that is expected to stop its writer early.*

---

## 7. Varun's Incident, Replayed Properly

Here is the same Thursday once Varun knows head. Finding the cause takes under a minute, and the fix stops it happening silently again.

1. **Read the error:** PostgreSQL says it found `FESTIVE10` where it expected a price.
2. **Look at the start:** `head -n 3 vendor_sales_2026-11-27.csv` on the server shows the new `discount_code` column.
3. **Compare with yesterday:** `head -q -n 1 /data/vendor/*.csv | sort | uniq -c` confirms only today's file changed.
4. **Load today's data:** update the import column list to include `discount_code` and rerun the job.
5. **Fail fast next time:** add a header check before the import so a format change stops the job in one second with a clear message.

```bash
#!/usr/bin/env bash
set -euo pipefail

file="$1"
expected="order_id,sku,quantity,discount_code,price,order_ts"
actual="$(head -n 1 "$file" | tr -d '\r')"

if [[ "$actual" != "$expected" ]]; then
  echo "Header mismatch in $file" >&2
  echo "expected: $expected" >&2
  echo "actual:   $actual" >&2
  exit 1
fi
echo "Header OK, starting import"
```

*check-header.sh: tr removes Windows line endings so a file from a Windows vendor does not fail for the wrong reason.*

When the vendor later dropped a column, the nightly job printed this and stopped before touching the database:

```plaintext
Header mismatch in /data/vendor/vendor_sales_2026-12-09.csv
expected: order_id,sku,quantity,discount_code,price,order_ts
actual:   order_id,sku,quantity,price,order_ts
```

> 💡 **What changed**
> 
> Varun stopped moving 18 GB to look at one line. head read a few hundred bytes on the server, and the same command became a one second safety check in the pipeline. The next format change was caught at 2 AM by the script, not at 9 AM by an angry review meeting.

---

## 8. Common Myths

**✅ Pros**

- Reality: head stops after N lines, so file size barely matters for head -n.
- Reality: -c reads bytes, which is how you check magic numbers and binary headers.
- Reality: negative counts like head -n -1 work on Linux with GNU head.
- Reality: head ending early can make the writer exit with 141 under pipefail.

**❌ Cons**

- Myth: head has to read the whole file first, so it is slow on big files.
- Myth: head only works with lines of text.
- Myth: you need sed or awk to drop the last line of a file.
- Myth: piping into head can never make a script fail.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Downloading a huge file to see its header | Wasted time, bandwidth and laptop memory | Run head on the server where the file lives |
| Using head -n -1 in a Mac script | BSD head rejects the negative count | Test on Linux, or use sed '$d' for portability |
| Ignoring exit 141 under pipefail | Scripts fail only on large production files | Turn pipefail off around that one pipeline |
| Comparing headers with Windows line endings | A hidden \r makes equal headers look different | Strip it with tr -d '\r' |
| Forgetting -q with many files | File name headers end up in your data | Use head -q when output feeds another tool |

---

## 10. Interview Questions on This Topic

head rarely gets its own question, but it shows up inside log, scripting and data pipeline questions all the time.

| Question | What a strong answer includes |
|---|---|
| How do you see a CSV header on a 20 GB file? | head -n 1 on the server, and why it is instant |
| How do you print lines 11 to 20? | head -n 20 file \| tail -n 10, or sed -n '11,20p' |
| What does head -n -5 do? | Prints all but the last 5 lines; GNU only |
| Why did my script exit with 141? | SIGPIPE: head closed the pipe early and pipefail reported the writer |
| How do you check if a .gz file is really gzip? | head -c 2 file \| xxd and look for 1f8b |

#### A weak answer and a strong one

> head shows the first 10 lines of a file. You can change the number with -n.

> head prints the start of a file or a pipe and stops as soon as it has enough, so head -n 1 on an 18 GB CSV is instant. I use -c for byte checks like gzip magic numbers, and negative counts to drop trailer lines. One thing to watch is pipefail: if head exits early, the writer gets SIGPIPE and the pipeline returns 141. We added a head based header check before a nightly import, and it now catches vendor format changes before they reach the database.

The strong answer explains why head is fast, covers options beyond -n, names a real trap with its exit code, and ends with something the candidate built.

---

## 11. Try This Today

Do this on any Linux machine, WSL, or a free tier cloud instance in about 15 minutes.

```bash
printf 'id,name,city\n' > /tmp/users.csv
for i in $(seq 1 200000); do printf '%d,user%d,Pune\n' "$i" "$i"; done >> /tmp/users.csv
echo 'TOTAL,200000,' >> /tmp/users.csv
ls -lh /tmp/users.csv
```

*Build a 200,000 row CSV with a header and a trailer line.*

- **Peek:** run `head -n 3 /tmp/users.csv` and `head -c 20 /tmp/users.csv` and compare lines with bytes.
- **Trim:** run `head -n -1 /tmp/users.csv | tail -n 2` and check the TOTAL line is gone.
- **Rank:** run `ps aux --sort=-%cpu | head -n 5` to see your busiest processes.
- **Trap:** run the `yes | head -n 1` pipefail example and see exit 141 for yourself, then write the check-header.sh script and test it against a copy of the CSV with a changed header.

---

## 12. Key Takeaways

- head prints the first 10 lines by default, and -n or -c choose lines or bytes.
- It stops reading once it has enough, so it is instant on huge files.
- GNU head accepts negative counts to print everything except the last N lines or bytes.
- Several files get ==> name <== headers; -q removes them.
- When head exits early, the writer before it gets SIGPIPE, which pipefail reports as exit 141.
- Next up is **tail**, which reads from the other end of a file and can follow a log live as new lines arrive.
