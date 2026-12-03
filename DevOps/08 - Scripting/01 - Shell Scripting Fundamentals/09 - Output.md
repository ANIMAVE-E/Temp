# Output

*Scripting › Shell Scripting Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-output

Advik had moved from backend work into the DevOps team at a payments company in Gurugram. One of the jobs Advik inherited was a nightly cron script, `export-settlements.sh`. At 5:30 AM it pulled the previous day's merchant settlements from a reporting database and wrote them out with `export-settlements.sh > settlements.csv`. At 7 AM the finance team's reconciliation tool imported that CSV and released payouts to about 1,200 merchants.

A colleague debugging a slow query had added two friendly lines to the script: `echo "Connecting to replica db-replica-2..."` and `echo "Fetched 18,412 rows"`. Both went to standard output, which meant both went into the CSV. At 7:02 AM the import rejected the file at row 1. Payouts worth about ₹3.4 crore went out three hours late, the support team took 140 calls from shopkeepers, and the only clue sat in a cron mailbox that nobody had opened in a year.

The script had no bug in its logic. It simply printed everything to the same place. This lesson covers how scripts should talk: `echo` and `printf`, the difference between stdout and stderr, redirection, logging and exit codes, so that data and messages never get mixed up again.

![Map of this topic. A black header node labelled Output points to a dashed box with six parts in two rows. Top row: echo and printf, printing text properly, in yellow. Format strings, %s, %d, %.2f and %-12s, in white. stdout vs stderr, data and messages apart, in white. Bottom row: Redirection, the >, >>, 2>&1 and tee operators, in yellow. Logging and exit codes, timestamps and 0 or not, in white. Interview questions, what they really ask, in grey.](../images/scripting-output/1796026239466-224758196.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Output Means for a Script

> 💡 **In one line**
> 
> A script's output is everything it sends out of the process: data on standard output (file descriptor 1), messages and errors on standard error (file descriptor 2), and a final exit status, where 0 means success and anything else means failure.

When you run a script in a terminal, stdout and stderr both appear on the screen, so they look like one stream. They are not. The shell can send each one to a different place, and every tool that consumes your script, whether that is a pipe, a CSV import, Jenkins or cron, relies on that difference.

A good rule of thumb: **stdout is for the result**, the thing another program might read. **stderr is for the humans**, the progress messages, warnings and errors. **The exit status is for the machines** that decide what happens next.

---

## 2. echo: Quick but Quirky

`echo` prints its arguments separated by spaces and adds a newline. For a quick message it is perfect.

```bash
echo "Deploy started"
echo -n "Waiting for health check... "
echo "ok"
```

*`-n` leaves out the trailing newline, so the second echo finishes the same line.*

```plaintext
Deploy started
Waiting for health check... ok
```

The trouble starts when the text is not fully under your control. Bash's `echo` treats a leading `-n`, `-e` or `-E` as options, and `echo -e` only interprets `\t` and `\n` in Bash, not in every shell. `/bin/sh` on Ubuntu is `dash`, whose echo behaves differently again.

```bash
flag="-n"
echo "$flag"
printf '%s\n' "$flag"
```

*Printing a value that happens to look like an option.*

```plaintext
-n
```

Run under Bash, the `echo` line prints nothing at all, because `-n` was taken as an option, and only the `printf` line shows the value. That is why style guides say: use `echo` for fixed messages, and `printf` for anything containing variables or special characters.

---

## 3. printf: Exact, Predictable Output

`printf` takes a **format string** and then the values to fill it. It never adds a newline you did not ask for, it never treats your data as options, and it behaves the same in Bash, dash and zsh.

```bash
#!/usr/bin/env bash
printf '%s\n' "Settlement report"
printf '%-12s %8s %10s\n' "MERCHANT" "TXNS" "AMOUNT"
printf '%-12s %8d %10.2f\n' "chai_point" 1342 48210.5 "dosa_hub" 87 3125
printf 'Batch %05d done in %ss\n' 42 3.7
printf '%s, ' alpha beta gamma
printf '\n'
```

*When there are more values than placeholders, printf reuses the format, which is how two table rows came from one line.*

```plaintext
Settlement report
MERCHANT         TXNS     AMOUNT
chai_point       1342   48210.50
dosa_hub           87    3125.00
Batch 00042 done in 3.7s
alpha, beta, gamma, 
```

| Format | Meaning | Example output |
|---|---|---|
| %s | A string, as is | chai_point |
| %d | A whole number | 1342 |
| %.2f | A decimal with 2 places | 3125.00 |
| %-12s | Left aligned in 12 columns | dosa_hub followed by 4 spaces |
| %8d | Right aligned in 8 columns | 4 spaces then 1342 |
| %05d | Padded with zeros to 5 digits | 00042 |
| \n and \t | Newline and tab | Line breaks and columns |
| %% | A literal percent sign | 98% |

> **Note**
> 
> Keep the format string in single quotes and pass values as separate arguments. Never write `printf "$msg"`, because any `%` inside the message becomes a placeholder. shellcheck flags this as SC2059.

---

## 4. stdout and stderr: Two Separate Pipes

Every process starts with three open file descriptors: 0 for standard input, 1 for standard output and 2 for standard error. `echo` and `printf` write to 1 unless you redirect them. Adding `>&2` sends that one command's output to 2 instead.

```bash
#!/usr/bin/env bash
echo "merchant_id,amount_inr"
echo "Connecting to replica db-replica-2..." >&2
echo "M1001,48210.50"
```

*streams.sh: two lines of data and one progress message sent to stderr.*

```bash
./streams.sh > out.csv
cat out.csv
```

*Redirect only stdout into a file, then look at the file.*

```plaintext
Connecting to replica db-replica-2...
merchant_id,amount_inr
M1001,48210.50
```

The first line appeared on the terminal while the script ran, because stderr was not redirected. The file got only the two data lines. That single `>&2` is the difference between Advik's broken CSV and a clean one.

![How the fixed export script's output is routed. The black node export-settlements.sh, one running process, sends three things. File descriptor 1, stdout, in yellow, carries CSV rows only and is redirected to settlements.tmp, the file finance imports. File descriptor 2, stderr, carries progress and errors and is appended with 2>> to settlements.log for the on call engineer. The exit status, where 0 means success, feeds && mv so the file is published only on success.](../images/scripting-output/1796026240212-714196045.png)

*One process, three outputs, each going exactly where its reader expects it.*

---

## 5. Redirecting and Capturing Output

These operators are where output skills meet real cron jobs and pipelines. The order of redirections matters, because the shell applies them from left to right.

| You write | What happens | Typical use |
|---|---|---|
| cmd > file | stdout replaces the file | Write a fresh report |
| cmd >> file | stdout is appended | Add to a running log |
| cmd 2> err.log | stderr goes to a file | Keep errors for later |
| cmd > all.log 2>&1 | stdout to file, then stderr to the same place | Capture everything from cron |
| cmd 2>&1 > file | stderr goes to the old stdout, the terminal | A common ordering mistake |
| cmd &> all.log | Bash shorthand for both streams | Same as > all.log 2>&1 |
| cmd 2>/dev/null | stderr is thrown away | Silence expected noise only |
| cmd \| tee -a run.log | stdout shown and appended to a file | Watch and keep a copy |

#### Capturing output in a variable

`$(cmd)` captures only stdout. That is another reason to keep messages on stderr: a function that prints progress to stdout will pollute any variable that captures it.

```bash
count=$(./streams.sh 2>/dev/null | wc -l)
echo "data lines: $count"
```

```plaintext
data lines: 2
```

#### Writing multi line files with a here document

```bash
#!/usr/bin/env bash
app="tracker"
port=8080
cat <<EOT > app.env
APP_NAME=${app}
PORT=${port}
EOT
cat <<'EOT'
Literal: ${app} stays as typed
EOT
```

*An unquoted delimiter expands variables. Quoting it, as in `'EOT'`, keeps the text exactly as written.*

```plaintext
Literal: ${app} stays as typed
```

The file `app.env` now holds `APP_NAME=tracker` and `PORT=8080`. Here documents are the clean way to generate config files, SQL and systemd units from a script, far easier to read than ten `echo` lines with `>>`.

---

## 6. Logging and Exit Codes

Real scripts send messages through one small function so every line has the same shape. A timestamp and a level make the log searchable at 3 AM.

```bash
log() {
  printf '%s [%s] %s\n' "$(date '+%F %T')" "$1" "$2" >&2
}
log INFO "exporting settlements for 2026-11-29"
log ERROR "no settlements found for 2026-11-29"
```

```plaintext
2026-11-30 05:30:01 [INFO] exporting settlements for 2026-11-29
2026-11-30 05:30:01 [ERROR] no settlements found for 2026-11-29
```

![Decision for every line a script prints. A yellow decision asks what this line is for. If it is data, printf it to stdout because the next tool reads it. If it is a message, send it through log() to stderr because a person reads it. If it is the result, shown in black, set exit 0 or a non zero code because cron and CI read it.](../images/scripting-output/1796026240963-277126763.png)

*Ask this question for every echo or printf you write.*

The exit status is the last and most important output. `exit 0` means success. Any value from 1 to 255 means failure, and using different numbers for different failures helps whoever reads the log. Cron, systemd, Jenkins, GitHub Actions and the `&&` operator all decide what to do next from this number alone.

- **Colours:** only add colour codes when `[[ -t 2 ]]` is true, so log files do not fill up with escape sequences.
- **Quiet by default:** print what someone needs, not every step. A `-v` flag can turn on extra detail.
- **System logs:** `logger -t export "message"` sends a line to the system journal, readable with `journalctl -t export`.

---

## 7. Advik's Script, Fixed Properly

Advik rewrote the export so that stdout carries CSV and nothing else, every message goes through `log` to stderr, and each failure has its own exit code. It passes `shellcheck` cleanly.

```bash
#!/usr/bin/env bash
set -euo pipefail

log() {
  printf '%s [%s] %s\n' "$(date '+%F %T')" "$1" "$2" >&2
}

day="${1:-$(date -d yesterday +%F)}"
if [[ ! "$day" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
  log ERROR "date must look like 2026-11-29, got '$day'"
  exit 2
fi

log INFO "exporting settlements for $day"
data=$(psql "${REPORT_DB_URL:?REPORT_DB_URL is not set}" -At -F, -v day="$day" <<'SQL'
SELECT merchant_id, count(*), sum(amount_inr)
FROM settlements
WHERE settled_on = :'day'
GROUP BY merchant_id
ORDER BY merchant_id;
SQL
)

if [[ -z "$data" ]]; then
  log ERROR "no settlements found for $day"
  exit 3
fi

rows=0
printf 'merchant_id,txn_count,amount_inr\n'
while IFS=, read -r id count amount; do
  printf '%s,%d,%.2f\n' "$id" "$count" "$amount"
  rows=$(( rows + 1 ))
done <<< "$data"

log INFO "wrote $rows merchant rows"
```

*export-settlements.sh. `psql -At -F,` prints unaligned rows separated by commas, and `:'day'` safely quotes the date inside the SQL.*

The crontab line writes to a temporary file and only renames it when the script exits with 0. It contains no `%` sign, which cron would otherwise treat as a newline.

```plaintext
30 5 * * * /opt/reports/export-settlements.sh > /data/exports/settlements.tmp 2>> /var/log/settlements.log && mv /data/exports/settlements.tmp /data/exports/settlements.csv
```

On a normal night, the two outputs look like this. The first block is the top of the CSV, the second is the log.

```plaintext
merchant_id,txn_count,amount_inr
M1001,1342,48210.50
M1002,87,3125.00
M1003,512,19877.25
```

```plaintext
2026-11-30 05:30:01 [INFO] exporting settlements for 2026-11-29
2026-11-30 05:30:09 [INFO] wrote 1200 merchant rows
```

1. **Data only on stdout:** the header and rows are the only things `printf` sends to file descriptor 1.
2. **Messages on stderr:** `log` writes timestamped lines to file descriptor 2, which cron appends to a log.
3. **Fixed formats:** `%d` and `%.2f` keep counts and rupee amounts consistent for the import.
4. **Meaningful exit codes:** 2 for a bad date, 3 for an empty day, and `set -e` for anything else.
5. **Publish on success:** `&& mv` means finance never sees a half written file.
6. **Alerting:** a monitoring check now looks for `[ERROR]` in the log instead of an unread mailbox.

> 💡 **What changed**
> 
> Two weeks later someone added another debug line to the script, this time with `log DEBUG`. It landed in the log file, the CSV stayed clean, and the 7 AM import ran as usual. The fix was not clever code. It was deciding, for every line, who the reader is.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: stdout and stderr are separate streams that only look merged on a terminal.
- Reality: printf behaves the same across shells and never treats data as options.
- Reality: the exit status is what cron, CI and && actually act on.
- Reality: 2>/dev/null hides the clues you need when the script fails.

**❌ Cons**

- Myth: everything a script prints ends up in the same place.
- Myth: echo and printf are interchangeable, so echo is always fine.
- Myth: printing ERROR on the screen is enough to signal a failure.
- Myth: silencing stderr makes a script cleaner and safer.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Progress messages on stdout | They end up inside files and pipes | Send messages to stderr with >&2 |
| printf "$msg" | A % in the text breaks the output | Use printf '%s\n' "$msg" |
| echo -e for portable scripts | Different shells print different things | Use printf for escapes |
| cmd 2>&1 > file | Errors still go to the terminal | Write cmd > file 2>&1 |
| Error message but exit 0 | Cron and CI think it worked | exit with a non zero code |
| Writing straight to the final file | Readers see half written output | Write to a temp file, then mv on success |

---

## 10. Interview Questions on This Topic

Output questions sound basic, but they quickly show whether someone has debugged a real pipeline.

| Question | What a strong answer includes |
|---|---|
| echo vs printf? | printf has format control and is portable; echo varies by shell |
| What are stdout and stderr? | File descriptors 1 and 2, results versus messages |
| Difference between > file 2>&1 and 2>&1 > file? | Redirections apply left to right, so order changes the target |
| How do you log from a script? | A log function with timestamp and level, writing to stderr or logger |
| What does exit status 0 mean? | Success; 1 to 255 are failures that callers act on |
| How do you show and save output at once? | tee, with -a to append |

#### A weak answer and a strong one

> I use echo to print messages, and if I want them in a file I use the greater than sign.

> I keep stdout for the result another program will read, and send progress and errors to stderr through a log function with a timestamp and level. I use printf with a fixed format for data, because echo varies between shells. In cron I write > out.tmp 2>> job.log and rename only if the exit status is 0. I learned this when debug echo lines once ended up inside a CSV that another team imported.

The strong answer separates the two streams by purpose, mentions exit codes and gives a real failure story. Expect a follow up on why `2>&1` has to come after the file redirect.

---

## 11. Try This Today

About 20 minutes in any Bash shell: WSL, a Multipass VM or a free tier cloud instance.

- **Two streams:** write a script that prints three data lines with `printf` and two progress lines with `>&2`.
- **Split them:** run it with `> data.txt`, then `2> msgs.txt`, then `> all.txt 2>&1`, and check each file with `cat`.
- **Order test:** try `2>&1 > all.txt` and explain why the messages still reach the terminal.
- **Format a table:** print a two column table of disk mounts using `printf '%-20s %8s\n'` with values from `df -h --output=target,size`.
- **Exit codes:** make the script `exit 3` on purpose and run `./script.sh && echo ok || echo "failed with $?"`.

---

## 12. Key Takeaways

- Scripts produce three outputs: data on stdout, messages on stderr and an exit status.
- Use `echo` for simple fixed messages and `printf` with a quoted format for anything with variables.
- Send progress and errors to stderr with `>&2`, ideally through a timestamped `log` function.
- Redirections apply left to right, so write `> file 2>&1`, and use `tee` to see and save at once.
- Exit with 0 only on success, and publish result files only after the script succeeds.
- Next up is **Environment Variables**, which explains how values like `REPORT_DB_URL` reach a script through `export`, cron and CI settings, and how to keep secrets out of logs.
