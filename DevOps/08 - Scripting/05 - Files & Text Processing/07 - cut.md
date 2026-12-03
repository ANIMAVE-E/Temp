# cut

*Scripting › Files & Text Processing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-cut

Agastya was a cloud engineer at a logistics company in Chennai with 62 Linux servers spread across two AWS regions. Three weeks before an ISO 27001 audit, the security lead asked for one thing: a list of every account on every server that can actually log in, with its shell. The auditor wanted it as a spreadsheet by Friday.

Agastya did it the slow way. SSH into a server, `cat /etc/passwd`, copy the output into a spreadsheet, split it on colons, delete the system accounts by hand, and move to the next server. It took six hours. On Friday the auditor compared it with a sample and found three accounts missing, all from servers where a copy paste had gone wrong. One of them belonged to a contractor who had left eight months earlier. The whole list was now in doubt, and Agastya had to start again.

![Map of this topic. At the top is a black header node, cut. Below it, inside a dashed box, are six parts in two columns. Fields by delimiter, minus d and minus f. Characters and bytes, minus c and minus b. Handy options, complement and minus s. Where cut stops, spaces, quotes and maths. Agastya's audit, 62 servers in 2 minutes. Interview questions, what they really ask.](../images/scripting-cut/1796026295329-191489439.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What cut Actually Is

> 💡 **In one line**
> 
> cut is a small command that prints selected parts of every line: chosen fields split by one delimiter character, or chosen character and byte positions.

cut is part of GNU coreutils, so it is on every Linux server next to `ls` and `cat`. It does exactly one job and does not try to be clever. It has no patterns, no conditions and no maths. That is why it is fast to type and easy to read in a script months later.

You must tell cut what to select. Every useful command has one of three options: `-f` for fields, `-c` for characters or `-b` for bytes.

> If awk is a Swiss army knife, cut is a pair of scissors. Most days you only need scissors.

---

## 2. Cutting Fields by Delimiter: -d and -f

`-d` sets the delimiter, which must be exactly one character. The default is a tab. `-f` chooses the fields, counted from 1.

```bash
cut -d: -f1,7 /etc/passwd | head -4
```

*Username and login shell for the first few accounts.*

```plaintext
root:/bin/bash
daemon:/usr/sbin/nologin
bin:/usr/sbin/nologin
sys:/usr/sbin/nologin
```

The output above is from an Ubuntu 24.04 server; your accounts will differ. Notice that cut keeps the original delimiter between the fields it prints.

| Field list | Meaning | Example |
|---|---|---|
| -f3 | Only field 3 | `cut -d, -f3 costs.csv` |
| -f1,3,5 | Fields 1, 3 and 5 | `cut -d: -f1,3,5 /etc/passwd` |
| -f2-4 | Fields 2 to 4 | `cut -d'\|' -f2-4 orders.log` |
| -f3- | Field 3 to the end of the line | `cut -d' ' -f3- app.log` |
| -f-2 | From the start up to field 2 | `cut -d, -f-2 users.csv` |

> **Note**
> 
> cut always prints fields in the order they appear in the line. `cut -d, -f3,1` prints field 1 and then field 3. To reorder columns, use awk.

---

## 3. Cutting by Characters and Bytes: -c and -b

Some text has a fixed layout, where the same information always sits at the same position. ISO timestamps are the classic case: the date is always the first 10 characters.

```bash
grep ERROR app.log | cut -c1-10 | sort | uniq -c
```

*Count errors per day from log lines that start with an ISO 8601 timestamp.*

```plaintext
    412 2026-11-25
    389 2026-11-26
   2817 2026-11-27
```

The jump on 27 November stands out at once. Position lists work like field lists: `-c5`, `-c1-10`, `-c12-` and so on.

`-b` selects bytes instead of characters. For plain English text the two give the same result. Many versions of GNU cut treat `-c` exactly like `-b`, so a multi byte character such as ₹ or a Hindi letter can be split in half. Test first if your data is not plain ASCII.

---

## 4. Handy Options Worth Knowing

| Option | What it does | Example |
|---|---|---|
| --complement | Prints every field except the ones listed | `cut -d, -f2 --complement users.csv` drops the email column |
| -s | Skips lines that do not contain the delimiter | `cut -d= -f2 -s app.conf` ignores comment lines |
| --output-delimiter | Joins output fields with a different string | `cut -d: -f1,7 --output-delimiter=',' /etc/passwd` |
| -z | Uses NUL as the line end instead of newline | Pairs with `find -print0` |

`--complement`, `--output-delimiter` and `-z` are GNU options. They work on any Linux server but not with the BSD cut on macOS.

#### Why -s matters

A line with no delimiter at all is printed whole by default. That surprises people reading config files.

```bash
printf '# app settings\nDB_PORT=5432\nLOG_LEVEL=info\n' > app.conf
cut -d= -f2 app.conf
echo ---
cut -d= -f2 -s app.conf
```

```plaintext
# app settings
5432
info
---
5432
info
```

---

## 5. Where cut Stops and awk Takes Over

cut treats every single delimiter as a boundary. Command output that lines columns up with several spaces breaks it, because two spaces in a row create an empty field between them.

```bash
ps aux | cut -d' ' -f2 | head -3
echo ---
ps aux | tr -s ' ' | cut -d' ' -f2 | head -3
```

*The first version prints mostly empty lines. tr -s squeezes runs of spaces into one, and then cut works.*

```plaintext



---
PID
1
2
```

![A decision flow from top to bottom. A black box, need one or more columns, look at the separator first. Then a yellow question, one exact character, such as colon, comma, tab or pipe. If yes, a yellow box, use cut, cut minus d colon minus f 1 comma 7. If no, the next question, runs of spaces, like ps or df output. If yes, use awk, or tr minus s then cut. If no, a grey box, quoted CSV or JSON, use Python, csvkit or jq.](../images/scripting-cut/1796026295990-913390887.png)

*Look at the separator before you choose the tool.*

| Need | cut | awk |
|---|---|---|
| One field split on a colon or comma | Yes, shortest command | Yes, a little longer |
| Columns separated by runs of spaces | Only after tr -s | Yes, by default |
| Reorder columns | No | Yes, print $3, $1 |
| Filter rows by a value | No, pair it with grep | Yes, $3 > 1000 |
| Sums, counts and averages | No | Yes |
| Fixed character positions | Yes, -c | Yes, with substr() |

---

## 6. cut Inside Pipelines

cut is rarely used alone. Its real strength is trimming each line down to the one thing the next command needs.

```bash
cut -d' ' -f1 /var/log/nginx/access.log | sort | uniq -c | sort -rn | head -5
```

*Busiest client IPs. The nginx combined format puts the IP first, followed by a single space.*

```plaintext
  48211 49.36.112.18
   9733 103.21.244.7
   8120 157.48.90.201
   6904 27.60.14.33
   6118 117.99.3.150
```

![Two rows of boxes. Top row, left to right: access dot log, one request per line. cut minus d space minus f 1 in yellow, keep only the IP. sort, same IPs side by side. An arrow drops to the second row, left to right: uniq minus c, count each IP. sort minus rn pipe head, biggest counts first. And a black box, the answer, the busiest client IPs.](../images/scripting-cut/1796026296617-635481414.png)

*Each command does one small job, and cut keeps the data small for the rest of the pipe.*

#### Reading an AWS IAM credential report

The IAM credential report is a plain CSV with no quoted commas, which suits cut well. Always check column numbers from the header instead of guessing.

```bash
aws iam generate-credential-report
aws iam get-credential-report --query Content --output text | base64 -d > report.csv
head -1 report.csv | tr ',' '\n' | cat -n | head -8
cut -d, -f1,4,8 report.csv | grep ',true,false$'
```

*Download the report, number the header columns, then list users with a console password but no MFA.*

```plaintext
     1	user
     2	arn
     3	user_creation_time
     4	password_enabled
     5	password_last_used
     6	password_last_changed
     7	password_next_rotation
     8	mfa_active
ravi.k,true,false
ops-intern-2,true,false
```

*Sample output; your user names will differ.*

---

## 7. Agastya's Audit, Replayed Properly

Here is how the same audit goes once Agastya trusts cut. The idea is to let the servers produce the data instead of copying it by hand.

1. **List the hosts:** put the 62 server names in `hosts.txt`, one per line, from the AWS console or inventory.
2. **Read accounts the right way:** `getent passwd` returns the same records as `/etc/passwd`, plus accounts from other configured sources.
3. **Keep only login shells:** `grep` lines ending in bash, sh or zsh, so service accounts with nologin drop out.
4. **Cut the two fields:** `cut -d: -f1,7 --output-delimiter=','` turns each line into CSV.
5. **Tag the host and collect:** prefix each line with the server name and append to one dated CSV file.
6. **Act on the result:** sort by user and look for names that should not be there.

```bash
#!/usr/bin/env bash
set -euo pipefail

hosts_file="${1:-hosts.txt}"
out="login-users-$(date +%F).csv"

echo "host,user,shell" > "$out"
while read -r host; do
  [ -z "$host" ] && continue
  ssh -n -o BatchMode=yes -o ConnectTimeout=5 "$host" 'getent passwd' \
    | grep -E '(/bash|/sh|/zsh)$' \
    | cut -d: -f1,7 --output-delimiter=',' \
    | sed "s/^/${host},/" >> "$out"
done < "$hosts_file"

wc -l "$out"
```

*audit-shells.sh: one CSV of login accounts across every server. It passes shellcheck.*

```plaintext
187 login-users-2026-11-24.csv
```

*186 accounts plus the header line, collected in about two minutes.*

The `-n` on ssh matters. Without it, ssh reads the rest of `hosts.txt` from standard input and the loop stops after the first server.

The new list had 186 accounts. Sorting it showed the departed contractor on four servers and two old test accounts nobody owned. Agastya removed all of them, reran the script, and gave the auditor a file generated by code, with the script attached as evidence.

> 💡 **What changed**
> 
> Agastya stopped being the data pipeline. getent produced the records, grep kept the right lines, cut picked the two fields, and the same script can run again before every audit.

---

## 8. Common Myths

**✅ Pros**

- Reality: cut is ideal whenever the delimiter is one exact character, such as /etc/passwd or the IAM report.
- Reality: cut is in coreutils, so it is everywhere, including slim container images that include coreutils or BusyBox.
- Reality: simple tools in a pipeline are often clearer than one long awk program.
- Reality: cut cannot reorder or filter, and knowing that saves time.

**❌ Cons**

- Myth: cut is outdated now that awk exists.
- Myth: cut might not be installed on the server.
- Myth: real engineers do everything in one awk line.
- Myth: cut -f3,1 prints field 3 before field 1.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using cut -d' ' on ps or df output | Empty fields and wrong columns | Use awk, or squeeze spaces with tr -s first |
| Forgetting -d on a CSV file | The default tab delimiter matches nothing, so whole lines print | Always pass -d, for comma files |
| Using -d with two characters like -d', ' | cut errors: the delimiter must be a single character | Cut on one character, or use awk -F |
| Cutting real CSV with quoted commas | Columns shift on rows like "Chennai, TN" | Use Python csv, csvkit or gawk --csv |
| Guessing column numbers | You pick the wrong field silently | Number the header with tr and cat -n |
| Expecting -f3,1 to swap columns | Fields still come out in file order | Use awk to reorder |

---

## 10. Interview Questions on This Topic

cut usually appears as a quick warm up task before harder awk and sed questions.

| Question | What a strong answer includes |
|---|---|
| Print all usernames on a Linux server | cut -d: -f1 /etc/passwd, or getent passwd piped to cut |
| What is the default delimiter of cut? | Tab, which is why -d is almost always needed |
| Why does cut fail on ps output? | Runs of spaces create empty fields; use awk or tr -s |
| Show everything except column 2 | --complement with -f2 on GNU cut |
| Find the top IPs in an access log | cut the first field, then sort, uniq -c, sort -rn and head |
| When would you choose awk over cut? | Reordering, filtering rows, maths, or uneven spacing |

#### A weak answer and a strong one

> cut is used to cut columns from a file using -f.

> cut prints selected fields split by one delimiter character, or selected character positions. I use it when the separator is exact, like cut -d: -f1,7 on getent passwd. It keeps fields in file order and cannot filter or do maths, so for ps output or calculations I switch to awk. For an ISO 27001 audit I used cut in a loop over 62 servers to build a CSV of login accounts in two minutes.

The strong answer explains both modes, names the limits and shows a real task where cut was the right choice.

---

## 11. Try This Today

About 15 minutes on WSL, a Linux VM or a free tier cloud instance.

- **Users and shells:** run `cut -d: -f1,7 /etc/passwd`, then add `grep -v nologin` before cut to keep real logins.
- **Different output:** repeat it with `--output-delimiter=','` and save the result as `users.csv`.
- **Fixed positions:** run `date -Iseconds | cut -c1-10` to print only today's date.
- **See the space problem:** compare `df -h | cut -d' ' -f5` with `df -h | awk '{print $5}'` and explain the difference.

---

## 12. Key Takeaways

- cut prints selected fields with -d and -f, or selected positions with -c and -b.
- The delimiter is one character and the default is a tab, so pass -d almost every time.
- Fields always come out in file order; cut cannot reorder, filter or calculate.
- Runs of spaces and quoted CSV break cut, so use awk, tr -s or a real CSV parser there.
- cut shines inside pipelines with grep, sort and uniq, keeping each line small and focused.
- Next up is **sort**, which orders lines by text, numbers or a chosen column, the step that makes uniq and top N reports work.
