# awk

*Linux › Text Processing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-awk

Imran was an SRE at an online grocery company in Hyderabad. On the evening of a big weekend sale, the checkout API started returning errors at 8 PM, right when traffic peaked. About 2,300 customers raised tickets in thirty minutes. By 9 PM the errors stopped, and the head of engineering asked in the incident channel: which endpoints failed, how many times, and were a few clients hammering us?

The answer was sitting in the nginx access log on the load balancer box: 6 GB, about 18 million lines for the day. Imran's first plan was to copy the file to a laptop and open it in Excel. The download over the office VPN took 35 minutes, and then Excel stopped at 1,048,576 rows, less than a tenth of the file. The incident report was due in the morning and Imran had nothing to put in it.

A senior engineer joined the call, typed one line on the server and had the top failing endpoints in under a minute. The tool was `awk`. 

![Map of this topic. A black header node labelled awk points to six parts in a dashed box. Records and fields, with $1, $NF, NR and NF, in yellow. Arrays for counting, for top IPs, totals and averages, in yellow. Patterns and actions, filter a line then act. awk at work, Imran's sale day logs. BEGIN and END, setup and final summary. Interview questions, what they really ask, in grey.](../images/linux-awk/1796021840281-119181037.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What awk Actually Is

> 💡 **In one line**
> 
> awk is a small programming language and command that reads text line by line, splits each line into fields, and runs an action on the lines that match a pattern, which makes it ideal for pulling columns, filtering rows and adding up numbers in logs and command output.

The name comes from its three authors at Bell Labs: Alfred **A**ho, Peter **W**einberger and Brian **K**ernighan, who wrote it in 1977. It is part of POSIX, so every Linux server has it.

You will meet three common implementations. **gawk** is GNU awk, the default `awk` on Red Hat Enterprise Linux, Rocky Linux and Amazon Linux. **mawk** is a fast, lighter version, and it is the default `awk` on Debian and Ubuntu. macOS ships the original BSD style awk. Everything in this lesson works on all three.

> grep finds the lines. sed edits the lines. awk understands the columns inside the lines.

---

## 2. How awk Reads Text

Every awk program has the same shape: `pattern { action }`. awk reads its input one **record** at a time, which is a line by default. It splits that record into **fields** using the field separator, which is any run of spaces or tabs by default. Then it checks the pattern. If the pattern is true, it runs the action. If you leave out the pattern, the action runs on every line. If you leave out the action, awk prints the matching line.

![How awk processes input, from top to bottom. A black BEGIN block runs once before any input. Then awk reads one record, usually a line, and NR goes up. It splits the record into fields $1 to $NF using FS. A yellow decision asks whether the pattern is true. If yes, it runs the action such as print, count or sum. If no, a grey node skips the action and moves on. Both paths reach a node asking whether any lines are left, and if yes awk reads the next one. When there is no more input, a black END block prints the summary once.](../images/linux-awk/1796021841164-499652134.png)

*awk loops over the input for you. You only write what should happen to each line and at the end.*

- **$0:** the whole current line.
- **$1, $2, $3:** the first, second and third fields.
- **NF:** the number of fields on this line, so `$NF` is always the last field.
- **NR:** the record number, which is the line count so far across all input.
- **FS and OFS:** the input field separator and the output field separator.

---

## 3. Your First awk Commands

Imran's nginx used the standard combined log format with the request time added at the end. One line looks like this:

```plaintext
103.21.58.9 - - [28/Nov/2026:20:00:01 +0530] "POST /api/checkout HTTP/1.1" 502 166 "-" "okhttp/4.12.0" 3.012
```

Split on spaces, the client IP is `$1`, the time is `$4`, the path is `$7`, the status code is `$9`, the bytes sent are `$10` and the request time is `$NF`. The outputs below come from a short sample of that log; on a real server your lines will differ.

#### Print chosen columns

```bash
awk '{ print $1, $9 }' access.log | head -3
```

*A comma between fields puts the output separator, a single space by default, between them.*

```plaintext
49.36.120.14 200
103.21.58.9 502
49.36.120.14 200
```

#### Use a different separator

```bash
awk -F: '{ print $1, $7 }' /etc/passwd | head -3
```

*`-F:` splits on colons. This prints each user and their login shell. The output is from Ubuntu 24.04.*

```plaintext
root /bin/bash
daemon /usr/sbin/nologin
bin /usr/sbin/nologin
```

#### Change the output separator

```bash
awk -F: 'BEGIN { OFS = "," } { print $1, $3 }' /etc/passwd | head -3
```

*Setting OFS in BEGIN turns the output into simple CSV of user name and UID.*

```plaintext
root,0
daemon,1
bin,2
```

> **Note**
> 
> Why $NF and not $13 for the request time? The user agent field contains spaces, so a browser line has 16 fields while an okhttp line has 13. Counting from the end with $NF stays correct for both.

---

## 4. Patterns: Filtering Rows by Column

A pattern can be a comparison, a regular expression, or both joined with `&&` and `||`. This is where awk beats grep: grep matches text anywhere in the line, while awk can say "only when the ninth column is 500 or more".

```bash
awk '$9 >= 500 { print $7, $9, $NF }' access.log
```

*Numeric comparison on the status column, printing path, status and request time.*

```plaintext
/api/checkout 502 3.012
/api/checkout 502 3.004
/api/slots 504 5.001
```

```bash
awk '$9 ~ /^5/ { print $7 }' access.log | sort | uniq -c | sort -rn
```

*`~` means "matches this regex" and `!~` means "does not match". Here the status must start with 5.*

```plaintext
   2 /api/checkout
   1 /api/slots
```

```bash
awk -v limit=2 '$NF > limit { print $7, $NF }' access.log
```

*`-v` passes a shell value into awk safely, instead of gluing it into the quoted program.*

```plaintext
/api/checkout 3.012
/api/checkout 3.004
/api/slots 5.001
```

Two more useful patterns: `NR > 1` skips a header line, and a time window on one day works as plain text comparison: `$4 >= "[28/Nov/2026:20:00" && $4 < "[28/Nov/2026:20:30"`.

---

## 5. BEGIN, END and Arrays: Counting Like a Report

`BEGIN` runs before the first line and `END` after the last. Variables start as zero or empty, and arrays take any string as a key, such as an IP or a path. Together they give one line reports.

#### Average request time

```bash
awk '{ sum += $NF; n++ } END { printf "requests=%d avg=%.3fs\n", n, sum/n }' access.log
```

*`printf` works like C: `%d` for integers, `%.3f` for three decimals, `%s` for strings.*

```plaintext
requests=6 avg=2.182s
```

#### Requests per client IP

```bash
awk '{ hits[$1]++ } END { for (ip in hits) print hits[ip], ip }' access.log | sort -rn | head -5
```

*`hits[$1]++` adds one to the counter for that IP. The for loop order is not defined, so sort the output.*

```plaintext
3 49.36.120.14
2 103.21.58.9
1 157.48.77.201
```

#### Two quick operations checks

```bash
df -P | awk 'NR > 1 && $5+0 > 80 { print $6, $5 }'
ps aux | awk 'NR > 1 { mem[$1] += $6 } END { for (u in mem) printf "%-10s %8.1f MB\n", u, mem[u]/1024 }'
```

*The first prints mounts above 80% used. `$5+0` turns "92%" into the number 92. The second adds up resident memory (RSS, in KB) per user from ps.*

```plaintext
/ 92%
/data 84%
```

*Output of the df check on a busy server.*

```plaintext
www-data      412.3 MB
app          1200.6 MB
root          96.0 MB
```

*Output of the ps memory summary. The order of users can change between runs.*

`df -P` asks for the POSIX format, which keeps each file system on one line even when the device name is long. Without it, a long name can wrap and shift every column after it.

---

## 6. Reference: Built in Variables, Functions and Neighbours

| Item | What it does | Example |
|---|---|---|
| NR | Line number across all input | `NR > 1` skips a header |
| FNR | Line number within the current file | `FNR == 1` on each new file |
| NF | Number of fields on the line | `print $NF` prints the last field |
| FS / OFS | Input and output field separators | `-F,` or `BEGIN { OFS = "\t" }` |
| FILENAME | Name of the file being read | `print FILENAME, $0` |
| length, substr | String length and a slice of a string | `substr($4, 2, 11)` gives the date |
| split | Splits a string into an array | `split($7, part, "?")` drops query strings |
| sub, gsub | Replace first match, replace all matches | `gsub(/\r/, "")` removes Windows line endings |
| tolower, toupper | Change case | `tolower($2) == "error"` |

| Tool | Best at | Reach for it when |
|---|---|---|
| grep | Finding lines that contain text | You only need matching lines |
| sed | Find and replace, deleting lines | You are editing text in a stream or file |
| cut | Pulling fixed columns with one clear delimiter | Fields are cleanly separated, no maths |
| awk | Columns plus conditions, counting and sums | You need logic per column or a summary |
| Python | Complex parsing, real CSV and JSON | The awk one liner no longer fits on a screen |

---

## 7. Imran's Sale Night, Replayed Properly

A week later Imran ran the same analysis alone, directly on the server, with no download.

1. **Connect:** SSH to the nginx box and check the log size with `ls -lh /var/log/nginx/access.log`.
2. **Count the damage:** `awk '$9 >= 500' access.log | wc -l` gives the total number of 5xx responses.
3. **Find the endpoints:** the pipeline in the diagram below gives the top five failing paths.
4. **Find the clients:** the per IP counter from section 5, filtered to 5xx lines, shows whether a few clients dominate.
5. **Save the logic:** put the report in a file so the next incident takes one command.
6. **Check rotated logs too:** `zcat access.log.2.gz | awk -f report.awk` covers older days without unpacking to disk.

![The pipeline Imran used. First row: access.log with 18 million lines and 6 GB feeds awk, highlighted in yellow, which keeps lines where $9 is 500 or more and counts by $7. That feeds sort -rn, biggest count first. Second row: head -5 keeps the top five endpoints, and a black final node shows the answer on the server in under a minute.](../images/linux-awk/1796021841946-277588266.png)

*Small tools joined by pipes. awk does the heavy filtering and counting in a single pass.*

```plaintext
$9 >= 500 {
    errors[$7]++
    total++
}
$9 >= 500 && $NF > 2 {
    slow[$7]++
}
END {
    printf "%-16s %6s %6s\n", "endpoint", "5xx", "slow"
    for (path in errors)
        printf "%-16s %6d %6d\n", path, errors[path], slow[path]
    printf "total 5xx: %d of %d requests\n", total, NR
}
```

*report.awk: counts 5xx responses per endpoint, and how many of those took longer than 2 seconds.*

```bash
awk -f report.awk /var/log/nginx/access.log
```

*`-f` reads the program from a file, which is easier to review and keep in Git.*

```plaintext
endpoint            5xx   slow
/api/checkout     41870  41102
/api/slots         2311   2290
/api/offers          96      0
total 5xx: 44277 of 18204551 requests
```

The numbers told the real story. Almost every checkout error was also slow, which pointed at the payment gateway timing out rather than a code bug. The fix was a shorter upstream timeout with a retry, and the incident report went out the same night.

> 💡 **What changed**
> 
> Imran stopped moving the data to the tool and moved the tool to the data. awk reads the file once and keeps only counters in memory, so size stops mattering.

---

## 8. Common Myths

**✅ Pros**

- Reality: most daily awk is one pattern and one print, which you can learn in an afternoon.
- Reality: awk streams the file and keeps only what you store, so a 6 GB log is fine.
- Reality: awk is on every Linux server, every CI runner and most container images that include a shell.

**❌ Cons**

- Myth: awk is an old, cryptic language only greybeards can read.
- Myth: awk loads the whole file into memory, so big logs need a bigger machine.
- Myth: you need Python installed to do any real log analysis on a server.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using double quotes around the program | The shell expands $1 before awk runs | Always use single quotes |
| Hard coding $13 for the last column | Lines with spaces in a field shift the count | Use $NF or $(NF-1) from the end |
| Using -F, on real CSV | Commas inside quoted values split wrongly | Use a CSV aware tool such as Python's csv module |
| Expecting for (k in arr) to be sorted | Output order changes between runs and versions | Pipe the output to sort |
| Comparing "92%" without +0 | The value may be compared as text | Force a number with $5+0 |

---

## 10. Interview Questions on This Topic

awk usually shows up as a live log parsing task.

| Question | What a strong answer includes |
|---|---|
| How does awk process a file? | Record by record, split into fields, pattern then action, BEGIN and END |
| What are NR and NF? | NR is the line number so far, NF the field count, $NF the last field |
| Find the top 5 IPs in an access log | awk with an array counter, then sort -rn and head -5 |
| Sum a column of numbers | sum += $n in the body, print in END, printf for formatting |
| When would you not use awk? | Quoted CSV, nested JSON or long logic, where jq or Python is clearer |

#### A weak answer and a strong one

> awk is a command to print columns, like awk print dollar one.

> awk reads input a line at a time, splits it into fields on whitespace or a separator I give with -F, and runs an action for lines matching a pattern. BEGIN runs before input and END after it, so I can count with an array and print a summary. For the top five IPs in an nginx log I would run awk '{ c[$1]++ } END { for (i in c) print c[i], i }' piped to sort -rn and head -5. On a sale night I counted 5xx errors per endpoint on an 18 million line log this way in under a minute.

The strong answer explains the model, writes the command correctly and ends with real use.

---

## 11. Try This Today

About 20 minutes on WSL, a free Multipass VM or a free tier cloud instance.

- **Users and shells:** run `awk -F: '{ print $1, $7 }' /etc/passwd`, then change it to print only users whose shell is `/bin/bash`.
- **Disk check:** run `df -P | awk 'NR > 1 { print $6, $5 }'`, then add a pattern so only mounts above 50% appear.
- **Memory per user:** run the `ps aux` memory summary from section 5 and find which user uses the most RAM.
- **A real log:** install nginx with `sudo apt install nginx`, run `curl -s localhost > /dev/null` a few times, then count requests per status with `sudo awk '{ c[$9]++ } END { for (s in c) print s, c[s] }' /var/log/nginx/access.log`.

---

## 12. Key Takeaways

- awk reads text record by record, splits it into fields and runs `pattern { action }` on matching lines.
- $0 is the line, $1 to $NF are fields, NR counts lines and NF counts fields.
- Patterns can compare columns numerically or with regular expressions, which grep cannot do.
- BEGIN and END plus associative arrays turn awk into a one line report generator.
- Single quote the program, use -v for shell values, and sort array output yourself.
- Next up is **cut**, which pulls fixed columns out of text even more simply when you need no conditions or maths.
