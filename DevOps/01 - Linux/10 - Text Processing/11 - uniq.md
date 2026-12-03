# uniq

*Linux › Text Processing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-uniq

Sana was the only SRE on shift at a food delivery startup in Hyderabad when the alert fired at 8:40 PM, right in the dinner rush. The login API was taking 4 seconds to answer, and the payments team was asking why 30% of checkouts were failing. Someone was hammering `/api/v1/login` with stolen passwords, about 40,000 requests in ten minutes. Sana needed one answer fast: which IP addresses were doing it?

The nginx log on the busiest server was 1.8 GB. Sana pulled out the IPs and ran `uniq -c` on them, expecting a neat count per address. Instead the screen filled with thousands of lines, most of them showing a count of 1 or 2, the same IPs appearing again and again. After 25 wasted minutes and a half built spreadsheet, a teammate on Slack typed six words: "you forgot to sort it first". This lesson is about why that one missing step mattered, and how to use uniq properly.

![Map of this topic. A black header node labelled uniq points to six parts. Adjacent lines only, why sort comes first. The top N pipeline, sort, uniq -c, sort -rn. Everyday flags, -c, -d, -u, -i and -D. Skipping fields, -f, -s and -w. uniq vs sort -u and the awk trick. Interview questions, what they really ask.](../images/linux-uniq/1796021903688-235111672.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What uniq Actually Does

> 💡 **In one line**
> 
> uniq reads lines one by one and collapses runs of identical lines that sit next to each other into a single line, optionally counting them, showing only the repeated ones or only the ones that never repeat.

The key words are **next to each other**. uniq never looks back further than the previous line. It does not build a list of everything it has seen. That design is deliberate: uniq uses almost no memory and can stream a 50 GB file without breaking a sweat, but it only finds duplicates that are adjacent.

The basic form is `uniq [OPTION]... [INPUT [OUTPUT]]`. With no file name it reads standard input, which is how you use it 95% of the time, at the end of a pipe. It ships in GNU coreutils, so it is already on every Ubuntu, Debian, RHEL, Amazon Linux and Alpine (BusyBox) machine you will touch.

> uniq does not remove duplicates. It removes repeated neighbours. Sorting is what turns one into the other.

---

## 2. Why Adjacent Matters: Sort First

Here is a tiny file of IP addresses, the kind you get after pulling the first column out of an access log.

```bash
cat ips.txt
uniq ips.txt
```

*Run uniq straight on unsorted input and see what it keeps.*

```plaintext
10.0.4.17
10.0.4.17
203.0.113.45
10.0.4.17
198.51.100.8
203.0.113.45
203.0.113.45
203.0.113.45
---- uniq output ----
10.0.4.17
203.0.113.45
10.0.4.17
198.51.100.8
203.0.113.45
```

The two copies of `10.0.4.17` at the top merged, but the third copy further down survived because a different line sat between them. The same happened to `203.0.113.45`. This is exactly what Sana saw on a much bigger scale.

![How uniq works. Read the next line from a file or a pipe. A yellow decision asks whether it is the same as the line just before it. If yes, add 1 to the count and print nothing yet. If no, print the old group and then start a new one. Both paths lead to repeat for every line, with only one line kept in memory. A black final node says end of input, print the last group.](../images/linux-uniq/1796021904979-638101495.png)

*uniq only ever compares a line with the one right before it.*

Sort the input first, and identical lines become neighbours. Now uniq does what you expected.

```bash
sort ips.txt | uniq
```

```plaintext
10.0.4.17
198.51.100.8
203.0.113.45
```

> **Note**
> 
> There are cases where you want uniq without sort. A log is already in time order, and you only want to squash bursts of the same message that happen back to back. Then skipping sort keeps the timeline intact.

---

## 3. The Flags You Will Actually Use

These are the GNU coreutils options. BusyBox on Alpine supports the common ones (`-c`, `-d`, `-u`, `-i`, `-f`, `-s`, `-w`), and macOS uses the BSD version, which has no `-w` at all.

| Flag | Long form | What it does | Typical use |
|---|---|---|---|
| -c | --count | Prefix each line with how many times it appeared in its group | Top IPs, top errors, top URLs |
| -d | --repeated | Print one copy of each line that appears more than once | Find duplicate hosts in an inventory |
| -D | --all-repeated | Print every copy of the repeated lines | See all duplicate rows before cleaning |
| -u | --unique | Print only lines that appear exactly once | Find the odd one out in a list |
| -i | --ignore-case | Treat ERROR and error as the same line | Messy user typed values |
| -f N | --skip-fields=N | Ignore the first N blank separated fields | Skip a timestamp column |
| -s N | --skip-chars=N | Ignore the first N characters | Skip a fixed width prefix |
| -w N | --check-chars=N | Compare only the first N characters | Group by date or hour prefix |
| -z | --zero-terminated | Lines end with a NUL byte, not a newline | Pairs with find -print0 |

#### Duplicates and singles

```bash
sort ips.txt | uniq -d
sort ips.txt | uniq -u
```

*First line lists addresses seen more than once. Second lists addresses seen exactly once.*

```plaintext
10.0.4.17
203.0.113.45
198.51.100.8
```

A real use: before a Terraform import, Sana's team once found two EC2 instances with the same Name tag by running `sort names.txt | uniq -d` on an exported list. It took two seconds and saved a confusing afternoon.

One rule to remember: `-c` with `-D` is rejected by GNU uniq with the message *printing all duplicated lines and repeat counts is meaningless*. Pick one.

---

## 4. Counting With uniq -c and the Top N Pipeline

The single most useful uniq line in DevOps is the count and rank pipeline. You will type it hundreds of times in your career.

```bash
sort ips.txt | uniq -c | sort -rn
```

```plaintext
      4 203.0.113.45
      3 10.0.4.17
      1 198.51.100.8
```

- **sort:** puts identical lines next to each other.
- **uniq -c:** collapses each group and writes the count in a right aligned column before the line. GNU pads the count to seven characters.
- **sort -rn:** sorts numerically (`-n`) in reverse (`-r`), so the biggest count comes first. Without `-n`, 9 would sort above 14211 as text.
- **head:** trims the list to the top few lines you care about.

![The top N pipeline in two rows. First row: access.log with 90 lakh lines, then awk keeps the IP of login hits, then sort makes the same IPs neighbours, highlighted yellow. Second row: uniq -c counts each group, highlighted yellow, then sort -rn and head put the biggest counts on top, ending in a black node, top offenders ready to block.](../images/linux-uniq/1796021906210-918181592.png)

*Extract, sort, count, rank, trim. Every step is a separate small tool.*

The same shape answers dozens of questions. Swap the first command and you get top URLs, top user agents, top status codes or top error messages.

```bash
awk '{print $9}' /var/log/nginx/access.log | sort | uniq -c | sort -rn
```

*In the default nginx combined format, field 9 is the status code. Swap in field 7 to rank request paths instead.*

```plaintext
1843201 200
  91877 304
  40322 401
   2210 404
    318 502
```

That output is from one evening on a busy API server; your numbers will differ. Notice how 40,322 responses with status 401 jump out. That is the credential stuffing attack showing up in plain numbers.

---

## 5. Skipping Fields and Characters

Log lines usually start with a timestamp, so no two lines are ever identical. The skip options tell uniq to ignore the noisy start of each line.

```bash
cat app.log
uniq -c -f 1 app.log
```

*`-f 1` skips the first field, the timestamp, and compares the rest.*

```plaintext
2026-11-18T09:14:02 ERROR db timeout on orders-db
2026-11-18T09:14:05 ERROR db timeout on orders-db
2026-11-18T09:14:09 WARN cache miss rate high
2026-11-18T09:15:11 ERROR db timeout on orders-db
2026-11-18T10:02:40 ERROR db timeout on orders-db
---- uniq -c -f 1 output ----
      2 2026-11-18T09:14:02 ERROR db timeout on orders-db
      1 2026-11-18T09:14:09 WARN cache miss rate high
      2 2026-11-18T09:15:11 ERROR db timeout on orders-db
```

uniq prints the first line of each group, so you still see when each burst started. A field is a run of blanks followed by non blank characters, which means multiple spaces between columns do not confuse it.

`-w` works the other way round: compare only the first N characters. The text `2026-11-18T09` is 13 characters, so this counts errors per hour on a time ordered log without any sort at all.

```bash
grep ERROR app.log | uniq -c -w 13
```

```plaintext
      3 2026-11-18T09:14:02 ERROR db timeout on orders-db
      1 2026-11-18T10:02:40 ERROR db timeout on orders-db
```

When you combine options, GNU uniq skips fields first, then characters, then applies the `-w` limit to whatever is left.

---

## 6. uniq vs sort -u vs the awk Trick

| Approach | Order of output | Memory use | Can count | Best for |
|---|---|---|---|---|
| uniq alone | Original order | Tiny, one line at a time | Yes, with -c | Squashing bursts in time ordered logs |
| sort \| uniq | Sorted | sort spills to temp files on disk | Yes, with -c | Counting and ranking |
| sort -u | Sorted | Same as sort | No | Just a distinct list, one process fewer |
| awk '!seen[$0]++' | First appearance order | Holds every distinct line in RAM | Needs more awk | Dedupe while keeping order |

```bash
awk '!seen[$0]++' hosts.txt
```

*Prints a line only the first time it is seen, so the original order is kept.*

On large files, set `LC_ALL=C` before sort. Sorting by raw bytes instead of language rules is often several times faster, and it makes the order identical on every server regardless of locale settings.

---

## 7. Sana's Incident, Replayed Properly

Here is how the same 8:40 PM alert goes once Sana has the pipeline in muscle memory. The whole investigation takes under four minutes.

1. **Connect:** SSH to the busiest nginx server from the bastion host.
2. **Pull only login hits:** use awk to print field 1, the client IP, where field 7 starts with `/api/v1/login`.
3. **Sort with LC_ALL=C:** the 1.8 GB log sorts in well under a minute.
4. **Count and rank:** `uniq -c | sort -rn | head` shows the worst addresses.
5. **Act:** add the top three addresses to the WAF block list and watch 401s drop.
6. **Save the command:** put it in a small script in the team runbook so nobody types it from memory at 9 PM.

```bash
#!/usr/bin/env bash
set -eu

log="${1:-/var/log/nginx/access.log}"
limit="${2:-10}"

awk '$7 ~ /^\/api\/v1\/login/ {print $1}' "$log" \
  | LC_ALL=C sort \
  | uniq -c \
  | sort -rn \
  | head -n "$limit"
```

*top-login-ips.sh, checked with shellcheck. Usage: ./top-login-ips.sh /var/log/nginx/access.log 5*

```plaintext
  14211 203.0.113.77
  11893 198.51.100.23
   9022 192.0.2.140
     87 10.20.1.15
     64 10.20.3.9
```

Three addresses sent 35,126 login requests between them. The next one down sent 87, which is the office NAT where the support team works. The gap between 9,022 and 87 is the whole story, and it only shows up after sorting.

> 💡 **What changed**
> 
> Same server, same log, same uniq. The only difference was putting sort before uniq, and sort -rn after it. Once identical lines sit together, uniq -c turns a 1.8 GB wall of text into five lines a person can act on.

---

## 8. Common Myths

**✅ Pros**

- Reality: uniq only removes repeated neighbours, so you sort first for true duplicates.
- Reality: uniq streams one line at a time and is fine on files far bigger than RAM.
- Reality: sort -u is enough for a distinct list; you need uniq when you want counts.
- Reality: -f, -s and -w let uniq ignore timestamps and compare only the part you care about.

**❌ Cons**

- Myth: uniq removes every duplicate line in a file.
- Myth: uniq loads the whole file into memory.
- Myth: you always need sort | uniq, even for a simple distinct list.
- Myth: uniq is useless on logs because every line has a different timestamp.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running uniq on unsorted data | Duplicates far apart survive and counts are split | Pipe through sort first |
| Using sort -r instead of sort -rn | Counts sort as text, so 9 lands above 14211 | Always add -n when sorting counts |
| Writing uniq in.txt out.txt by accident | The second name is the output file and gets overwritten | Pass one file, or use a pipe and redirect |
| Expecting -w on a Mac | BSD uniq says invalid option | Test on a Linux box or install GNU coreutils |
| Forgetting trailing spaces | "api " and "api" count as different lines | Clean with sed or awk before sorting |

---

## 10. Interview Questions on This Topic

uniq comes up in log analysis and scripting rounds, often as "find the top 10 IPs in this log".

| Question | What a strong answer includes |
|---|---|
| Why does uniq need sorted input? | It only compares each line with the previous one, so duplicates must be adjacent |
| Find the top 10 IPs in an access log | awk '{print $1}' \| sort \| uniq -c \| sort -rn \| head |
| Difference between uniq -d and uniq -u? | -d prints repeated lines once, -u prints lines that appear only once |
| sort -u vs sort \| uniq? | Same distinct list, but only uniq can count with -c |
| How do you dedupe without changing order? | awk '!seen[$0]++', with the cost of holding distinct lines in memory |

#### A weak answer and a strong one

> uniq removes duplicate lines from a file, so I would just run uniq on the log.

> uniq collapses adjacent identical lines, so I sort first. For top IPs I run awk to print field 1, LC_ALL=C sort, uniq -c, then sort -rn and head. During a login attack last quarter that pipeline showed three IPs sending over 35,000 requests, and we blocked them at the WAF in minutes.

The strong answer names the adjacency rule, gives the full pipeline with the reason for each part, and ends with a result the candidate actually got.

---

## 11. Try This Today

Practise on any Linux shell: WSL, a Multipass VM or a free tier Ubuntu instance. It takes about 15 minutes.

- **Make data:** run `for i in $(seq 1 200); do echo "10.0.0.$((RANDOM % 8))"; done > ips.txt` to create 200 lines from 8 fake IPs.
- **See the trap:** compare `uniq ips.txt | wc -l` with `sort ips.txt | uniq | wc -l`.
- **Rank them:** run `sort ips.txt | uniq -c | sort -rn` and check the counts add up to 200.
- **Try the flags:** use `uniq -d`, `uniq -u` and `uniq -c -f 1` on `/var/log/syslog` or `journalctl -n 500` output.

---

## 12. Key Takeaways

- uniq collapses only adjacent identical lines, so sort the input first when you want true duplicates.
- `sort | uniq -c | sort -rn | head` is the classic top N pipeline for IPs, URLs, status codes and errors.
- -d shows repeated lines, -u shows lines seen once, -D shows every copy of the repeats.
- -f, -s and -w let you skip timestamps or compare only a prefix like the date or hour.
- Use sort -u for a plain distinct list and awk '!seen[$0]++' when original order matters.
- Next up is **wc**, which counts lines, words and bytes, and is the quickest way to check how big a log or a result set really is.
