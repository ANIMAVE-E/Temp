# Exit Codes

*Linux › Shell & Bash Scripting Basics*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-exit-codes

Tejas looked after the infrastructure of an edtech company in Hyderabad. The main PostgreSQL database held quiz scores and course progress for about 180,000 students, and a cron job backed it up every night at 1:30 AM. The script was one line long, and every morning its log said *Backup done*. Nobody ever had a reason to doubt it.

Then the security team rotated the database passwords. For the next nine nights `pg_dump` failed to log in, yet the log still said *Backup done*. On the tenth day a developer ran a migration that dropped a quiz table by mistake. Tejas opened the backup folder and found nine files of exactly 20 bytes each. The last real backup was nine days old, and the team spent a weekend rebuilding scores for 40,000 students from application logs. The cause was one number that nobody checked: the exit code.

![Map of this topic. A black header node reads Exit Codes and points to six parts in a dashed box. What an exit code is, 0 means success. Pipelines and pipefail, the hidden failure. Reading the codes, dollar question mark, 1, 2, 126, 127 and 137. Exit codes at work, Tejas's silent backup. Acting on them, if, double ampersand, double pipe and exit. Interview questions, what they really ask.](../images/linux-exit-codes/1796021596373-858967935.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Exit Code Is

> 💡 **In one line**
> 
> An exit code is a number from 0 to 255 that every command, script and container returns when it finishes, where 0 means success and anything else means some kind of failure.

When a process ends, the kernel keeps its exit code until the parent process collects it. Your shell is the parent of every command you type, and it stores the last exit code in a special variable called `$?`. The exit code is also called the exit status or return code.

The rule is simple: **zero is success, non zero is failure**. Which non zero number means what is up to each program, and good tools document it in their man page under EXIT STATUS. Exit codes are how scripts, cron, CI pipelines and Kubernetes know whether something worked, without reading any text output.

> Output is for humans. Exit codes are for machines.

---

## 2. Reading Exit Codes With $?

Run a command, then print `$?` straight away. On an Ubuntu 24.04 server the output looks like this.

```bash
ls /etc/hosts
echo $?
ls /etc/nope
echo $?
grep -q root /etc/passwd
echo $?
grep -q nobody-here /etc/passwd
echo $?
```

```plaintext
/etc/hosts
0
ls: cannot access '/etc/nope': No such file or directory
2
0
1
```

`ls` returns 2 for a path it cannot access. `grep` has three answers: 0 when it finds a match, 1 when it finds none, and 2 when something went wrong, like a missing file. So a non zero code from grep does not always mean an error, which trips up many scripts.

> **Note**
> 
> $? is overwritten by every command, including echo and [ ]. If you need the value later, save it first with rc=$? on the very next line.

---

## 3. Common Exit Codes You Will Meet

| Code | Meaning | Where you see it |
|---|---|---|
| 0 | Success | Every command that worked |
| 1 | General error | Most scripts and tools when something failed |
| 2 | Misuse or serious trouble | Wrong flags to bash builtins, ls on a missing path, grep errors |
| 126 | Found but cannot execute | Script without the execute bit |
| 127 | Command not found | Typo in a command name, tool not installed, wrong PATH |
| 128 + N | Killed by signal N | 130 is Ctrl+C (SIGINT 2), 137 is SIGKILL 9, 143 is SIGTERM 15 |
| 255 | Often an ssh connection error | ssh returns 255 when the connection itself fails |

You can see 126, 127 and 130 yourself. The `bash -c` form runs each command in a fresh shell so the messages are the standard ones.

```bash
bash -c 'nosuchcmd'; echo $?
bash -c '/etc/passwd'; echo $?
sleep 60
echo $?
```

*Press Ctrl+C while sleep is running.*

```plaintext
bash: line 1: nosuchcmd: command not found
127
bash: line 1: /etc/passwd: Permission denied
126
^C
130
```

Exit code 137 deserves special attention in DevOps. It means the process got SIGKILL, and on containers that very often means the kernel's out of memory killer stopped it.

---

## 4. Setting and Acting on Exit Codes

#### Return your own code

A script ends with the exit code of its last command, unless you call `exit` yourself. Inside a function, use `return`. Keep values between 0 and 255; larger numbers wrap around.

```bash
bash -c 'exit 3'; echo $?
bash -c 'exit 300'; echo $?
```

```plaintext
3
44
```

300 became 44 because only the lowest 8 bits are kept (300 minus 256). Pick small, documented codes such as 1 for failure and 2 for bad input.

#### Use the code directly

You rarely need to compare `$?` by hand. `if`, `&&` and `||` all read the exit code for you.

```bash
#!/bin/bash
is_up() {
  systemctl is-active --quiet "$1"
}

if is_up nginx; then
  echo "nginx is running"
else
  echo "nginx is down, restarting"
  sudo systemctl restart nginx
fi
```

*`if` runs the function and checks its exit code. `--quiet` prints nothing and only sets the code.*

- **cmd1 && cmd2:** run cmd2 only if cmd1 returned 0, for example `make build && make deploy`.
- **cmd1 || cmd2:** run cmd2 only if cmd1 failed, for example `mkdir /data || exit 1`.
- **! cmd:** flip the result, so a failure counts as success in an `if`.

#### When several codes mean different things

For tools like grep, save the code safely and branch on it with `case`. The `|| rc=$?` trick also keeps `set -e` from stopping the script on an expected code 1.

```bash
#!/bin/bash
set -euo pipefail

rc=0
grep -q "ERROR" /var/log/app/app.log || rc=$?

case $rc in
  0) echo "errors found in the log" ;;
  1) echo "log is clean" ;;
  *) echo "could not read the log, grep exit code $rc" >&2; exit "$rc" ;;
esac
```

*scan.sh*

---

## 5. Pipelines, set -e and pipefail

This is exactly what broke Tejas's backup. A pipeline returns the exit code of its **last** command only. If the first command fails but the last one succeeds, the whole pipeline reports success.

```bash
#!/bin/bash
pg_dump -h db.internal -U backup school | gzip > "/backups/school-$(date +%F).sql.gz" && echo "Backup done"
```

*The original one line backup script.*

![Two rows showing a hidden pipeline failure. Top row from left to right: pg_dump fails with exit 1 and writes nothing, highlighted in yellow. gzip still succeeds with exit 0 and writes a 20 byte file. The pipeline returns 0 because only the last command counts. Bottom row: set -o pipefail makes any failure fail the pipeline, highlighted in yellow, so the script stops and an alert reaches the team, shown in black.](../images/linux-exit-codes/1796021597180-403987850.png)

*Without pipefail, a dead pg_dump hides behind a happy gzip.*

`gzip` happily compressed an empty stream into a 20 byte file and returned 0, so `&&` printed *Backup done*. You can prove the behaviour in any bash shell.

```bash
false | true; echo $?
set -o pipefail
false | true; echo $?
false | true; echo "${PIPESTATUS[@]}"
```

```plaintext
0
1
1 0
```

- **set -o pipefail:** the pipeline returns the last non zero code from any of its commands.
- **PIPESTATUS:** a bash array holding the code of every command in the last pipeline, here 1 for false and 0 for true.
- **set -e:** stops the script when a command fails. It does not fire for commands inside an `if` condition, for any command in an `&&` or `||` list except the last, or for a command negated with `!`.

---

## 6. Exit Codes Across DevOps Tools

Almost every automation tool decides what to do next by reading an exit code.

| Tool | How it uses the exit code |
|---|---|
| GitHub Actions, GitLab CI, Jenkins | A step that exits non zero fails the job, and later steps are skipped by default |
| cron | Ignores it unless your crontab line acts on it, which is why silent failures are common |
| systemd | Marks the unit failed and shows code=exited, status=1/FAILURE; Restart=on-failure uses it |
| Docker | docker run returns the container's exit code; docker ps -a shows Exited (code) |
| Kubernetes | Shows Exit Code and Reason for each container; 137 with OOMKilled means out of memory |
| Ansible | The command and shell modules fail the task on a non zero rc |
| terraform plan -detailed-exitcode | 0 means no changes, 1 means error, 2 means changes are pending |

![Flow from top to bottom. A script or container exits and returns a number from 0 to 255. The caller reads the code, for example a CI runner, cron or the kubelet, highlighted in yellow. If the code is 0, the result is success and the next step runs. If it is 1 to 255, the result is failure and the caller stops, retries or alerts, shown in black.](../images/linux-exit-codes/1796021597858-649658215.png)

*The caller never reads your output. It reads one number.*

Here is a CI workflow where the exit code decides everything. If `run-tests.sh` exits non zero, the Deploy step never runs.

```yaml
name: ci
on: [push]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
      - name: Run unit tests
        run: ./run-tests.sh
      - name: Deploy
        run: ./deploy.sh
```

*.github/workflows/ci.yml*

And here is what a memory hungry container looks like in `kubectl describe pod`. Your times and restart count will differ.

```plaintext
    Last State:     Terminated
      Reason:       OOMKilled
      Exit Code:    137
      Started:      Sun, 29 Nov 2026 22:14:03 +0530
      Finished:     Sun, 29 Nov 2026 22:31:47 +0530
    Restart Count:  4
```

---

## 7. Tejas's Backup, Done Properly

After the weekend of rebuilding scores, Tejas rewrote the backup so that any failure produces a non zero exit code, and made cron act on it.

```bash
#!/bin/bash
set -euo pipefail

DB="school"
OUT="/backups/${DB}-$(date +%F).sql.gz"

if ! pg_dump -h db.internal -U backup "$DB" | gzip > "$OUT"; then
  echo "backup of $DB failed" >&2
  rm -f "$OUT"
  exit 1
fi

size=$(stat -c %s "$OUT")
if (( size < 1024 )); then
  echo "backup of $DB is only $size bytes" >&2
  exit 2
fi

echo "backup ok: $OUT ($size bytes)"
```

*/usr/local/bin/db-backup.sh. It passes shellcheck with no warnings.*

```plaintext
30 1 * * * /usr/local/bin/db-backup.sh >> /var/log/db-backup.log 2>&1 || /usr/local/bin/alert.sh "db-backup failed on $(hostname)"
```

*The crontab line. alert.sh is a small script of the team's own that posts to their chat channel.*

1. **pipefail:** a failed `pg_dump` now fails the whole pipeline.
2. **Explicit exits:** exit 1 for a failed dump, exit 2 for a suspiciously small file.
3. **Clean up:** the broken file is deleted so nobody mistakes it for a backup.
4. **Act on the code:** `||` in the crontab line runs the alert only when the script exits non zero.
5. **Test the failure path:** Tejas ran it once with a wrong password on purpose to see the alert arrive.

That test run, with the old password, printed this and returned 1.

```plaintext
pg_dump: error: connection to server at "db.internal" (10.0.2.15), port 5432 failed: FATAL:  password authentication failed for user "backup"
backup of school failed
```

> 💡 **What changed**
> 
> The backup command itself stayed the same. What changed was that every way it can fail now ends in a non zero exit code, and something is listening for that code. Two months later, a full disk on the backup volume triggered the alert at 1:31 AM instead of being found nine days late.

---

## 8. Common Myths

**✅ Pros**

- Reality: an error message can print while the exit code is still 0; only the code is reliable.
- Reality: non zero just means not success; grep returns 1 for no match, which may be fine.
- Reality: set -e skips if conditions, && lists and pipelines without pipefail.
- Reality: exit codes are 8 bits, so values wrap after 255.

**❌ Cons**

- Myth: if a command printed no error, it must have worked.
- Myth: every non zero exit code means something broke.
- Myth: set -e alone catches every failure in a script.
- Myth: a script can return any number it likes, such as 1000.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Piping without pipefail | A failed first command is hidden by a successful last one | Use set -o pipefail or check PIPESTATUS |
| Reading $? after another command | You get the exit code of echo or [ ], not the real one | Save it at once with rc=$? |
| Treating every non zero grep as an error | Scripts stop when there is simply no match | Handle 1 and 2 separately with case |
| Ending a script with echo "done" | The script always exits 0 because echo succeeds | Call exit 1 on failure paths |
| Cron jobs that never check the result | Failures go unnoticed for days | Add \|\| alert on the crontab line |
| Using exit codes above 255 | The caller sees a wrapped, wrong number | Use small documented codes like 1 and 2 |

---

## 10. Interview Questions on This Topic

Exit codes come up in Linux, scripting and Kubernetes rounds, often hidden inside a debugging scenario.

| Question | What a strong answer includes |
|---|---|
| What is an exit code? | 0 to 255, 0 is success, stored in $?, read by callers |
| What do 126, 127 and 137 mean? | Not executable, not found, killed by SIGKILL, often OOM |
| Why can a pipeline succeed when a command in it failed? | Only the last code counts; pipefail and PIPESTATUS fix it |
| What does set -e not catch? | if conditions, && and \|\| lists, negated commands, pipelines without pipefail |
| A pod keeps restarting with exit code 137. What do you check? | kubectl describe for OOMKilled, memory limits, actual usage |

#### A weak answer and a strong one

> Exit code 0 means success and 1 means failure.

> Every process returns a number from 0 to 255, and the shell keeps the last one in $?. Zero is success and any other value is a failure the program defines, like grep returning 1 for no match and 2 for an error. Codes above 128 mean a signal, so 137 is SIGKILL, which in Kubernetes usually shows as OOMKilled. In scripts I use set -euo pipefail, because a pipeline otherwise reports only its last command. I learnt that from a backup that wrote 20 byte files for nine nights and still said done.

The weak answer is not wrong, just shallow. The strong one shows the range, signals, pipelines and a real lesson from production.

---

## 11. Try This Today

Everything here works on WSL, a Multipass VM or a free tier Ubuntu instance in about 20 minutes.

1. Run `ls /etc/hosts`, `ls /nope` and `grep -q root /etc/passwd`, printing `$?` after each one.
2. Run `bash -c 'nosuchcmd'; echo $?` and then `sleep 30`, press Ctrl+C, and check for 127 and 130.
3. Compare `false | true; echo $?` before and after `set -o pipefail`, and print `${PIPESTATUS[@]}`.
4. Write a script that checks whether a file passed as `$1` exists and exits 0, 1 or 2 for found, missing or no argument.
5. Chain it: `./check.sh /etc/hosts && echo found || echo problem`.

---

## 12. Key Takeaways

- Every command returns an exit code from 0 to 255; 0 means success.
- $? holds the last code and is overwritten by the next command, so save it at once.
- 126 means not executable, 127 means not found, and 128 plus N means killed by signal N.
- A pipeline reports only its last command unless you use set -o pipefail.
- CI, cron, systemd, Docker and Kubernetes all decide what happens next from this one number.
- Next up is **cat**, which starts the text processing module with the simplest way to read, join and create files.
