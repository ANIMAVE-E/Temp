# awk

*Scripting › Files & Text Processing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-awk

Harsh worked as a site reliability engineer at a food delivery startup in Hyderabad. On the Friday of a big weekend sale, around 7:40 PM, the checkout API started returning 502 errors. About 60,000 people were in the app, and the growth team estimated that every ten minutes of broken checkout cost close to ₹3 lakh in lost orders. The engineering manager asked three simple questions on Slack: which endpoints are failing, which clients are causing it, and how slow is checkout right now?

The answers were sitting in one nginx access log on the load balancer: 4.2 GB and about 18 million lines. Harsh first tried to copy it to a laptop over the VPN. The download estimate said 25 minutes. Opening it in a spreadsheet was never going to work, since Excel stops at 1,048,576 rows. A senior colleague joined the call, typed one line starting with `awk`, and had the failing endpoints on screen in under a minute. Harsh decided that night to learn awk properly.

![Map of this topic. At the top is a black header node, awk. Below it, inside a dashed box, are six parts in two columns. Records and fields, dollar 0, dollar 1, NF and NR. Field separators, minus F, FS and OFS. Patterns and actions, BEGIN, main block and END. Counting with arrays, top IPs, totals and averages. Harsh's sale night, a 4.2 GB log in seconds. Interview questions, what they really ask.](../images/scripting-awk/1796025601606-340380430.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What awk Actually Is

> 💡 **In one line**
> 
> awk is a small programming language built for text that comes in columns: it reads input one line at a time, splits each line into fields, and runs an action on the lines that match a pattern.

The name comes from its three authors at Bell Labs: Alfred **A**ho, Peter **W**einberger and Brian **K**ernighan. It appeared in 1977 and is part of the POSIX standard, so every Linux server and every Mac has some version of it.

You will meet three versions in practice. Ubuntu and Debian install **mawk** as the default `awk`. Red Hat Enterprise Linux, Rocky and Amazon Linux use **gawk**, the GNU version. macOS ships the original BSD style awk. For the everyday work in this lesson, all three behave the same.

Every awk program has the same shape: `pattern { action }`. If the pattern is true for a line, the action runs. Leave out the pattern and the action runs for every line. Leave out the action and awk prints the matching line.

> grep finds lines. awk finds lines and then does something useful with the columns inside them.

---

## 2. Records and Fields

awk calls each line a **record** and each column a **field**. By default, fields are separated by any run of spaces or tabs, and leading spaces are ignored. A few built in variables make the rest easy.

| Variable | Meaning | Example use |
|---|---|---|
| $0 | The whole current line | `awk '{print $0}'` prints every line |
| $1, $2 ... $NF | First field, second field, last field | `awk '{print $NF}'` prints the last column |
| NF | Number of fields on this line | `awk 'NF == 0'` finds blank lines |
| NR | Line number across all input | `awk 'NR > 1'` skips a header row |
| FS / OFS | Input and output field separators | `-F:` or `BEGIN {OFS=","}` |
| FNR | Line number inside the current file | Useful when reading two files at once |

Here is one line from Harsh's nginx log. The team had added `$request_time` to the end of the standard combined log format, so the last field is the response time in seconds.

```plaintext
49.36.112.18 - - [27/Nov/2026:19:41:35 +0530] "POST /api/checkout HTTP/1.1" 502 2739 "-" "okhttp/4.12.0" 2.270
```

Counting from the left, `$1` is the client IP, `$7` is the path, `$9` is the HTTP status and `$10` is the bytes sent. The response time is `$NF`, because user agent strings often contain spaces and shift the field numbers after them.

![How awk handles one line, top to bottom. Read one record, the whole line goes into dollar 0. Split into fields, FS cuts it into dollar 1 to dollar NF. Then a yellow decision box, pattern matches, for example status 500 or more. If yes, run the action, print, count or sum. If no, a grey box, skip this line, nothing is printed. Both paths lead to the black box, next line, NR goes up by one.](../images/scripting-awk/1796025602846-397366452.png)

*awk repeats this loop for every line, so memory use stays small even on a 4 GB file.*

---

## 3. Field Separators: -F, FS and OFS

Plenty of files do not use spaces. `/etc/passwd` uses colons, CSV exports use commas, and some application logs use pipes. Tell awk with `-F`.

```bash
awk -F: '$3 >= 1000 {print $1, $7}' /etc/passwd
```

*List normal user accounts and their login shells. On Ubuntu, regular users start at UID 1000.*

```plaintext
nobody /usr/sbin/nologin
harsh /bin/bash
deploy /bin/bash
```

The output above is from an Ubuntu 24.04 server; your accounts will differ. Notice that `nobody` appears, because its UID is 65534, which is greater than 1000.

**OFS** controls what goes between fields when you print with commas. It is set in a `BEGIN` block so it applies before the first line is read.

```bash
awk -F: 'BEGIN {OFS=","} $3 >= 1000 {print $1, $3, $7}' /etc/passwd > users.csv
```

*Turn passwd entries into a small CSV file.*

#### The comma rule

`print $1, $2` puts OFS (a single space by default) between the fields. `print $1 $2` with no comma glues them together with nothing in between. This one character causes a lot of confused output.

> **Note**
> 
> A plain `-F,` breaks on real CSV files where a quoted value contains a comma, such as "Bengaluru, KA". For those files use a proper CSV tool, Python's csv module, or newer gawk releases (5.3 and later) which have a `--csv` option.

---

## 4. Patterns, BEGIN and END

A pattern can be a comparison, a regular expression, or a mix of both.

```bash
awk '$9 >= 500' access.log
awk '/checkout/' access.log
awk '$9 ~ /^5/ && $7 == "/api/checkout"' access.log
awk 'NR >= 100 && NR <= 120' access.log
```

*Server errors, lines containing checkout, checkout server errors only, and lines 100 to 120.*

- **Comparison:** `$9 >= 500` compares numbers when both sides look like numbers.
- **Regex on the whole line:** `/checkout/` works like grep.
- **Regex on one field:** `$9 ~ /^5/` matches only when the status field starts with 5. Use `!~` for does not match.
- **Combined:** join conditions with `&&`, `||` and `!`.

Two special patterns run outside the line loop. `BEGIN` runs once before any input is read, which is the place to set separators or print a header. `END` runs once after the last line, which is the place to print totals.

```bash
awk 'BEGIN {print "Status report"} $9 >= 500 {errors++} END {print "5xx lines:", errors + 0, "of", NR}' access.log
```

```plaintext
Status report
5xx lines: 241893 of 18204417
```

The `errors + 0` trick prints 0 instead of an empty string when no line matched, because a variable awk has never set is empty until you use it as a number.

---

## 5. Counting, Summing and Formatting

This is where awk leaves grep and cut behind. awk has **associative arrays**, which are key value maps. `count[$1]++` means: use the IP as the key and add one to its counter. Variables start at zero, so there is nothing to declare.

```bash
awk '$9 >= 500 {c[$1]++} END {for (ip in c) print c[ip], ip}' access.log | sort -rn | head -5
```

*Top five client IPs by number of server errors.*

```plaintext
88412 49.36.112.18
1931 103.21.244.7
1207 223.185.20.44
1164 27.60.14.33
1032 117.99.3.150
```

![Two rows of boxes. Top row, left to right: BEGIN, runs once before input. Main block in yellow, c of dollar 1 plus plus on every line. END in yellow, loop over c and print counts. An arrow drops to the second row, left to right: sort minus rn, biggest count first. head minus 5, keep the top five. And a black box, answer, the top five client IPs.](../images/scripting-awk/1796025603698-745029753.png)

*awk does the counting in one pass; sort and head only see a few thousand short lines.*

The order of `for (ip in c)` is not guaranteed, which is why the output goes through `sort -rn`. Sums and averages work the same way.

```bash
awk '{bytes += $10} END {printf "%.1f GB sent\n", bytes / 1024 / 1024 / 1024}' access.log
awk '$7 == "/api/checkout" {t += $NF; n++} END {if (n) printf "requests=%d avg=%.3fs\n", n, t / n}' access.log
```

*Total bytes served, and the average checkout response time.*

```plaintext
61.8 GB sent
requests=1412960 avg=1.702s
```

`printf` works like it does in C or bash: `%d` for whole numbers, `%.3f` for three decimals, `%s` for text, `%-20s` to left align in 20 characters. Unlike `print`, it does not add a newline, so you add `\n` yourself.

#### Passing shell variables in

Never paste a shell variable inside the single quoted program. Pass it with `-v` so awk gets a clean variable.

```bash
min_status=500
awk -v min="$min_status" '$9 >= min {n++} END {print n + 0}' access.log
```

---

## 6. awk Compared With grep, cut and sed

| Tool | Best at | Can it do maths? | Typical DevOps use |
|---|---|---|---|
| grep | Finding lines that match a pattern | No, only counts lines with -c | Search logs for an error message |
| cut | Pulling fixed columns by one exact delimiter | No | Take the first field of a CSV |
| sed | Editing text in a stream or file | No | Change a value in a config file |
| awk | Filtering on columns and computing results | Yes, sums, averages, counts by key | Top IPs, error rates, report scripts |
| Python | Anything bigger than a screen of logic | Yes, plus libraries | Real CSV, JSON and long reports |

A useful rule: if you start writing more than about ten lines of awk, or you need JSON, switch to Python or `jq`. awk shines in one liners and short report scripts.

---

## 7. Harsh's Sale Night, Replayed Properly

Here is how the same incident goes once Harsh knows awk. No download, no spreadsheet, all on the server.

1. **Connect:** SSH to the load balancer and find the log with `ls -lh /var/log/nginx/`.
2. **Check the column numbers:** `head -1 access.log | awk '{for (i = 1; i <= NF; i++) print i, $i}'` prints each field with its number, so nobody guesses.
3. **Failing endpoints:** count 5xx lines by `$7`.
4. **Who is causing it:** count 5xx lines by `$1`. One IP stands out with 88,412 errors.
5. **How slow is checkout:** average `$NF` for checkout requests.
6. **Act and confirm:** the IP belongs to a partner integration stuck in a retry loop. The team adds an nginx rate limit for it, and five minutes later the same awk count shows 5xx lines dropping.

Harsh then saved the commands as a script in the team's runbook repository so the next on call engineer gets the answers in one command.

```bash
#!/usr/bin/env bash
set -euo pipefail

log="${1:-/var/log/nginx/access.log}"
min_status="${2:-500}"

echo "5xx by endpoint"
awk -v min="$min_status" '$9 >= min {hits[$7]++} END {for (p in hits) printf "%7d  %s\n", hits[p], p}' "$log" | sort -rn | head -5

echo
echo "Top client IPs with 5xx"
awk -v min="$min_status" '$9 >= min {ips[$1]++} END {for (ip in ips) printf "%7d  %s\n", ips[ip], ip}' "$log" | sort -rn | head -3

echo
echo "Checkout latency"
awk '$7 == "/api/checkout" {t += $NF; n++; if ($NF > 2) slow++} END {if (n) printf "requests=%d avg=%.3fs slow=%d\n", n, t / n, slow}' "$log"
```

*sale-report.sh: three answers from one log. It passes shellcheck.*

```plaintext
5xx by endpoint
 104227  /api/checkout
  61908  /api/cart
  40311  /api/orders
  32019  /api/menu
   3428  /health

Top client IPs with 5xx
  88412  49.36.112.18
   1931  103.21.244.7
   1207  223.185.20.44

Checkout latency
requests=1412960 avg=1.702s slow=611204
```

*On the load balancer the run took about 40 seconds for 18 million lines; your numbers will differ.*

> 💡 **What changed**
> 
> The log was the same 4.2 GB file. Harsh simply stopped moving the data to a tool and moved the tool to the data. awk streams one line at a time, so it never needs the whole file in memory.

---

## 8. Common Myths

**✅ Pros**

- Reality: most useful awk is one line long and follows pattern { action }.
- Reality: awk is installed on every Linux server, container base image with a shell, and Mac.
- Reality: awk streams line by line and handles multi GB files with very little memory.
- Reality: awk is a real language with variables, arrays, loops and functions.

**❌ Cons**

- Myth: awk is an ancient language you need weeks to learn.
- Myth: you have to install something special to use awk.
- Myth: big log files must be copied to a laptop or a spreadsheet first.
- Myth: awk is only a fancier way of printing one column.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Wrapping the program in double quotes | The shell replaces $1 and $9 before awk sees them | Always use single quotes around the awk program |
| Putting $var inside the program | awk reads it as a field number, not your shell variable | Pass values with -v name="$var" |
| Forgetting -F on colon or comma files | The whole line lands in $1 | Set -F: or -F, to match the file |
| Using -F, on CSV with quoted commas | Columns shift on rows like "Pune, MH" | Use Python csv or gawk --csv |
| Writing print $1 $2 | Fields are joined with no space | Use print $1, $2 |
| Guessing field numbers | Spaces in quoted strings shift every later field | Print each field with its number first, or use $NF |

---

## 10. Interview Questions on This Topic

awk questions usually come as small practical tasks in DevOps and SRE interviews, often on a shared terminal.

| Question | What a strong answer includes |
|---|---|
| Print the second column of a file | awk '{print $2}' and the default whitespace separator |
| Sum a column of numbers | A running total in the main block, printed in END |
| Find the top 10 IPs in an access log | count[$1]++, a for in loop in END, then sort -rn and head |
| Difference between NR and NF | NR is the line number, NF is the field count on the current line |
| How do you pass a shell variable to awk? | -v name=value, never splicing it into the quoted program |
| When would you not use awk? | Real CSV with quotes, JSON, or logic longer than a few lines |

#### A weak answer and a strong one

> awk is a command to print columns, like awk print dollar one.

> awk reads input line by line, splits each line into fields and runs pattern { action } on matching lines. To find the top IPs returning 5xx in an nginx log I would run awk '$9 >= 500 {c[$1]++} END {for (ip in c) print c[ip], ip}' then sort -rn and head. During a sale incident I used exactly this to find one partner IP stuck in a retry loop.

The strong answer explains the model, writes a working command for a real problem, and ends with a believable story.

---

## 11. Try This Today

About 20 minutes on any Linux box, WSL, or a free tier cloud instance.

- **Get a log:** install nginx with `sudo apt install nginx`, then hit it a few times with `for i in $(seq 1 50); do curl -s localhost/ > /dev/null; curl -s localhost/missing > /dev/null; done`.
- **Count statuses:** `sudo awk '{c[$9]++} END {for (s in c) print s, c[s]}' /var/log/nginx/access.log` should show both 200 and 404.
- **Sum bytes:** add up `$10` and print it in END with printf.
- **Read passwd:** use `-F:` to list every user whose shell is `/bin/bash`.
- **Stretch goal:** write your own `report.sh` that takes the log path as `$1`, and run `shellcheck` on it.

---

## 12. Key Takeaways

- awk reads text line by line, splits each line into fields and runs pattern { action } on the lines that match.
- $0 is the line, $1 to $NF are the fields, NF counts fields and NR counts lines.
- Use -F for the input separator, OFS for output, and BEGIN and END for setup and totals.
- Associative arrays like c[$1]++ turn awk into a quick reporting tool for logs.
- Keep the program in single quotes and pass shell values with -v.
- Next up is **sed**, which edits text as it streams, so you can change values in config files and logs without opening an editor.
