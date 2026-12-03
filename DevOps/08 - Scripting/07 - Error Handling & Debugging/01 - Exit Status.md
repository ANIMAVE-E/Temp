# Exit Status

*Scripting › Error Handling & Debugging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-exit-status

Ishita looked after the infrastructure at a logistics startup in Pune. The orders database was 38 GB of PostgreSQL, and a cron job backed it up to S3 every night at 2:30 AM. The script was eight lines long and ended with `echo "Backup completed"`. A small monitor checked that the job finished cleanly, and for months it showed green every single morning.

Then came the monthly restore drill. Ishita downloaded the latest backup to rebuild a test database, and the file was 20 bytes. So was the one before it, and the one before that. Nineteen days earlier the database password had been rotated, `pg_dump` had failed every night since, and nobody knew. The last good backup was nearly three weeks old. Every one of those failed nights had reported success, because the script's final command, the cheerful `echo`, always worked.

The fix was not a new tool. It was a number that every Linux command already returns and the script had been throwing away: the exit status.

![Map of this topic. At the top is Exit Status. Below it are six parts: what it is, a number from 0 to 255. Reading it with the special variable dollar question mark. Codes you will see, 1, 2, 126, 127 and 137. Pipelines, where PIPESTATUS shows every step. Your own codes, Ishita's backup script. And interview questions, what they really ask.](../images/scripting-exit-status/1796026016695-507858729.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Exit Status Is

> 💡 **In one line**
> 
> The exit status is a whole number from 0 to 255 that every command returns when it finishes, where 0 means success and anything else means some kind of failure.

Every program on Linux ends by handing a small number back to whoever started it. The shell, a cron daemon, a CI runner or systemd reads that number to decide what happened. It is the only signal a script gives a machine. Text on the screen is for humans; the exit status is for automation.

The convention is simple and the opposite of many programming languages: **0 is success**, and **non zero is failure**. Non zero values let a program say *which* failure happened. You will also hear it called the exit code or return code. They all mean the same number.

---

## 2. Reading $? in the Terminal

The shell stores the exit status of the last command in the special variable `$?`. Try these on any Linux machine. The outputs below are from an Ubuntu 24.04 server; the error text can vary slightly between distributions.

```bash
true; echo $?
false; echo $?
ls /nope; echo $?
grep -q nginx /etc/passwd; echo $?
nosuchcommand; echo $?
```

*`true` always succeeds, `false` always fails, and the rest fail in different ways.*

```plaintext
0
1
ls: cannot access '/nope': No such file or directory
2
1
nosuchcommand: command not found
127
```

Notice that `grep` returned 1. That is not an error. For `grep`, 0 means a match was found, 1 means no match, and 2 means a real error such as an unreadable file. Always check the man page, because "non zero" does not always mean "broken".

> **Note**
> 
> $? changes after every single command, including echo and [ ]. Read it immediately, or save it with status=$? before doing anything else.

---

## 3. The Exit Codes You Will Actually See

Only 0 has a fixed meaning everywhere. The rest are conventions, but these show up again and again on servers, in CI logs and in Kubernetes.

| Code | Usual meaning | Where you meet it |
|---|---|---|
| 0 | Success | Every command that worked |
| 1 | General failure | Most tools when something went wrong |
| 2 | Misuse or serious trouble | Bad flags to a builtin, grep errors, ls on a missing path |
| 126 | Found but not executable | Script without the execute bit |
| 127 | Command not found | Typo or missing package in PATH |
| 128 + N | Killed by signal N | 130 is Ctrl+C (SIGINT), 143 is SIGTERM |
| 137 | Killed by SIGKILL (128 + 9) | kill -9, or a container that was OOMKilled |
| 255 | Exit status out of range, or SSH error | exit -1, or ssh failing to connect |

Values wrap around at 256, so `exit 300` really returns 44 and `exit 256` returns 0, which looks like success. Keep your own codes between 1 and 125 so they never clash with the shell's reserved values.

---

## 4. How a Script Picks Its Exit Status

When a process ends, the kernel holds on to its status until the parent collects it. The shell is usually that parent, and it copies the number into `$?`.

![How an exit status travels, top to bottom. The program finishes and calls exit with a number. The kernel keeps the status until the parent collects it, highlighted in yellow. The parent shell waits and the wait system call returns the status. The shell sets dollar question mark, which is overwritten by the next command, highlighted in yellow. Finally the caller decides what to do, shown in black: cron, CI, systemd or an if statement.](../images/scripting-exit-status/1796026017549-87743862.png)

*The status passes from the child process, through the kernel, to the parent shell and on to whoever is in charge.*

A script follows three rules:

- **No exit at all:** the script returns the status of the last command it ran. That is exactly what hurt Ishita: the last command was `echo`, which never fails.
- **exit N:** ends the script immediately with status N. `exit` with no number uses the status of the previous command.
- **return N inside a function:** sets the function's status without ending the script. Without `return`, a function returns the status of its last command.

```bash
check_disk() {
  local used
  used=$(df --output=pcent / | tail -1 | tr -dc '0-9')
  if [ "$used" -ge 90 ]; then
    return 1
  fi
  return 0
}

check_disk
echo "check_disk returned $?"
```

*A function reports through its return status, just like a command.*

```plaintext
check_disk returned 0
```

---

## 5. Acting on Exit Status

You rarely need to type `$?` at all. Shell syntax is built around exit statuses.

```bash
if grep -q 'ERROR' /var/log/app.log; then
  echo "errors found"
fi

mkdir -p /backups && echo "folder ready"

cd /opt/app || exit 1

if ! systemctl is-active --quiet nginx; then
  echo "nginx is down" >&2
fi
```

*`if` runs a command and branches on its status. `&&` runs the next command only on success, `||` only on failure, and `!` flips the result.*

Writing `cmd; if [ $? -ne 0 ]` works, but `if ! cmd` is shorter and cannot be broken by a line accidentally added in between. ShellCheck even flags the indirect style with warning SC2181.

Many tools read your status without asking:

| Who runs your script | What it does with the status |
|---|---|
| GitHub Actions, GitLab CI, Jenkins | Non zero fails the step and usually the whole pipeline |
| systemd | Marks the unit failed, shows status=1/FAILURE, and Restart=on-failure acts on it |
| Kubernetes | Records the container's exit code; 137 with reason OOMKilled is a classic |
| cron | Ignores it completely; it only mails any output if MAILTO is set |
| Another script | Whatever you code with if, &&, \|\| or case |

That cron row explains Ishita's problem. Cron never cares about the status, so the only safety net is a wrapper or monitor that checks it properly.

---

## 6. Pipelines Hide Failures

A pipeline returns the status of its **last** command only. Ishita's script compressed the dump on the fly:

```bash
pg_dump -h 10.0.2.15 -U backup orders | gzip > /backups/orders.sql.gz
echo "status: $?"
ls -l /backups/orders.sql.gz
```

*pg_dump fails on a wrong password, but gzip happily compresses empty input.*

```plaintext
pg_dump: error: connection to server at "10.0.2.15", port 5432 failed: FATAL:  password authentication failed for user "backup"
status: 0
-rw-r--r-- 1 backup backup 20 Nov 12 02:30 /backups/orders.sql.gz
```

The status is 0 because `gzip` succeeded, and an empty gzip file is exactly 20 bytes. Bash keeps every stage's status in the array `PIPESTATUS`, which you must read straight after the pipeline:

```bash
pg_dump -h 10.0.2.15 -U backup orders | gzip > /backups/orders.sql.gz
echo "${PIPESTATUS[@]}"
```

```plaintext
1 0
```

The first number is `pg_dump`, the second is `gzip`. Later in this module, `set -o pipefail` makes the whole pipeline fail when any stage fails, so you do not have to check each one by hand.

---

## 7. Designing Exit Codes for Your Own Scripts

A script that only ever exits 0 or 1 tells the caller very little. Give each kind of failure its own code, name the codes at the top, and send error text to stderr with `>&2`. Here is Ishita's rewritten backup script. It passes ShellCheck with no warnings.

```bash
#!/usr/bin/env bash
readonly E_USAGE=2
readonly E_DUMP=3
readonly E_UPLOAD=4
readonly E_SMALL=5

if [ "$#" -ne 1 ]; then
  echo "usage: $0 <database>" >&2
  exit "$E_USAGE"
fi

db="$1"
file="/backups/${db}-$(date +%F).sql.gz"

pg_dump -h 10.0.2.15 -U backup "$db" | gzip > "$file"
dump_status=${PIPESTATUS[0]}
if [ "$dump_status" -ne 0 ]; then
  echo "pg_dump failed with status $dump_status" >&2
  exit "$E_DUMP"
fi

size=$(stat -c %s "$file")
if [ "$size" -lt 1048576 ]; then
  echo "backup is only $size bytes, refusing to call it a success" >&2
  exit "$E_SMALL"
fi

if ! aws s3 cp "$file" "s3://acme-db-backups/$db/" --only-show-errors; then
  echo "upload to S3 failed" >&2
  exit "$E_UPLOAD"
fi

echo "backup of $db ok, $size bytes"
exit 0
```

*backup.sh: one exit code per failure, and success only when the backup is real.*

- **Named codes:** `readonly E_DUMP=3` reads better than a bare 3 and keeps the values in one place.
- **PIPESTATUS[0]:** catches a failed `pg_dump` even though `gzip` succeeded.
- **A sanity check:** a 38 GB database never compresses to under 1 MB, so a tiny file is treated as a failure too.
- **exit 0 at the end:** makes success an explicit decision instead of an accident of the last command.

The caller now does something different for each code:

![How the caller uses the codes, top to bottom: the cron wrapper runs backup.sh orders. It saves the status right away with status equals dollar question mark, highlighted in yellow. It runs a case statement with one branch per code, highlighted in yellow. It branches into three boxes side by side: status 0 logs success. Status 3 or 5 pages the on call engineer, shown in black. Status 4 sends an alert and the next run retries.](../images/scripting-exit-status/1796026018268-859211005.png)

*Distinct codes let the caller choose the right reaction instead of treating every failure the same.*

```bash
#!/usr/bin/env bash
/opt/scripts/backup.sh orders
status=$?

case "$status" in
  0)
    logger -t backup "orders backup ok"
    ;;
  3 | 5)
    /opt/scripts/page-oncall.sh "orders dump failed, backup.sh exited $status"
    ;;
  4)
    /opt/scripts/alert.sh "orders upload to S3 failed, next run will retry"
    ;;
  *)
    /opt/scripts/alert.sh "backup.sh exited with unexpected status $status"
    ;;
esac

exit "$status"
```

*run-backup.sh: the script cron actually calls.*

When run by hand after the password rotation, it now fails loudly. On the Ubuntu box the session looks like this:

```plaintext
$ /opt/scripts/backup.sh orders; echo "exit status: $?"
pg_dump: error: connection to server at "10.0.2.15", port 5432 failed: FATAL:  password authentication failed for user "backup"
pg_dump failed with status 1
exit status: 3
```

---

## 8. Ishita's Backup, Fixed Properly

Here is what Ishita changed after the drill, in order. It took one afternoon.

1. **Fixed the credential:** updated `~/.pgpass` for the backup user and took a fresh backup by hand, 4.1 GB compressed.
2. **Rewrote backup.sh:** distinct exit codes, `PIPESTATUS` for the dump, a minimum size check and an explicit `exit 0`.
3. **Added the wrapper:** cron now calls `run-backup.sh`, which saves `$?` at once and branches with `case`.
4. **Tested every branch:** a wrong password gave 3, a stopped network gave 4 on upload, and an empty database gave 5.
5. **Wrote the codes down:** a short table in the runbook so whoever gets paged knows what 3, 4 and 5 mean.

> 💡 **What changed**
> 
> The commands inside the script barely changed. What changed was that the script stopped lying. A backup job's exit status is a promise to every tool above it, and 0 must only ever mean the backup really exists. Two weeks later a disk filled up on the S3 sync host, the job exited 4, and Ishita had an alert before breakfast instead of a surprise at the next drill.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a script returns its last command's status, so a final echo hides every earlier failure.
- Reality: grep, diff and test use 1 for a normal "no", not for an error.
- Reality: a pipeline reports only its last stage unless you check PIPESTATUS or use pipefail.
- Reality: cron ignores exit statuses, so you must check them yourself.

**❌ Cons**

- Myth: if no error appeared on screen, the script succeeded.
- Myth: any non zero status means something is broken.
- Myth: a pipeline fails whenever any command in it fails.
- Myth: cron alerts you when a job fails.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Ending a script with echo | The script always exits 0 | Finish with an explicit exit 0 after real checks |
| Reading $? two commands later | You read the status of echo or [ ] instead | Save it at once with status=$? |
| Using exit 256 or exit -1 | Wraps to 0 or 255 and misleads callers | Use codes from 1 to 125 |
| Printing errors to stdout | Callers mix errors into real output | Send error text to stderr with >&2 |
| One code for every failure | Callers cannot tell a bad password from a full disk | Name a distinct code for each failure |

---

## 10. Interview Questions on This Topic

Exit status questions are short, but interviewers use them to see whether you have written scripts that run unattended.

| Question | What a strong answer includes |
|---|---|
| What does $? hold? | Status of the last command, 0 success, overwritten by the next command |
| What do 127 and 137 mean? | Command not found; killed by SIGKILL, often OOMKilled in containers |
| What is a script's exit status if it has no exit? | The status of its last command, which can hide failures |
| How do you get the status of the first command in a pipeline? | PIPESTATUS[0] right after it, or set -o pipefail |
| Exit versus return? | exit ends the script; return sets a function's status and continues |

#### A weak answer and a strong one

> Exit status is 0 for success and 1 for failure. You can check it with $?.

> Every command returns a status from 0 to 255, 0 is success and the rest are failure codes the program defines, so grep uses 1 for no match. $? holds it until the next command runs. A script returns its last command's status unless it calls exit, and a pipeline only reports its last stage, so I check PIPESTATUS or use pipefail. I once found 19 days of empty backups because a script ended with echo, so now every job exits with a distinct, documented code.

The strong answer covers the range, the meaning of non zero, the two classic traps and a real consequence. That is what separates someone who has read about exit codes from someone who has been paged by one.

---

## 11. Try This Today

You need only a Linux shell: WSL, a Multipass VM or a free tier Ubuntu instance all work. Allow about 20 minutes.

- **Explore:** run `true`, `false`, `ls /nope`, `grep -q root /etc/passwd` and a misspelt command, printing `$?` after each.
- **Wrap around:** run `bash -c 'exit 300'; echo $?` and explain the 44.
- **Pipelines:** run `false | true; echo "$? ${PIPESTATUS[@]}"` and read both values.
- **Your own script:** write `check.sh` that exits 0 if `/tmp/ok` exists, 3 if it is missing and 4 if it is empty. Call it from a second script that uses `case` to print a different message for each code.
- **Lint it:** install ShellCheck with `sudo apt install shellcheck` and run it on both files.

---

## 12. Key Takeaways

- Every command returns an exit status from 0 to 255, and 0 is the only success.
- $? holds the last status and is overwritten immediately, so save it with status=$?.
- A script without exit returns its last command's status, which can turn failures into fake successes.
- Pipelines report only the last stage; PIPESTATUS shows every stage.
- Give each failure its own documented code between 1 and 125, and send error text to stderr.
- Next up is **Error Handling**, which turns these numbers into scripts that check, report, clean up and retry when something goes wrong.
