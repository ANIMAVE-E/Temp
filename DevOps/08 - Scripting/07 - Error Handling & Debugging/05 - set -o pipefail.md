# set -o pipefail

*Scripting › Error Handling & Debugging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-set-o-pipefail

Harsh was the only DevOps engineer at an edtech company in Pune that ran a learning platform for about 1.8 lakh students. Every night at 2 AM a cron job ran a small bash script that dumped the main MySQL database, compressed it with gzip and copied it to an S3 bucket. The script ended with a Slack message that said *Backup OK*. For eight months that message arrived every single morning, and nobody gave it a second look.

Then a developer ran a migration on a Wednesday afternoon that deleted about 3,000 course enrolments by mistake. Harsh calmly opened the bucket to restore the previous night's backup and found a file of exactly 20 bytes. So was the one before it. Nine nights of backups, every one of them 20 bytes. A database password had been rotated, mysqldump had been failing with *Access denied* every night, and the script had still reported success. The team spent two days rebuilding enrolments from payment records and support emails.

The fix turned out to be one line at the top of the script. This lesson is about that line, why it matters, and the two surprises it brings with it.

![Map of this topic. In the centre is set -o pipefail. Around it are six parts: what it changes, the pipeline exit status. PIPESTATUS, every exit code at once. With set -e, stop on a broken pipe. Surprises, SIGPIPE 141 and grep with no match. Where it works, sh, Docker and CI runners. And interview questions, what they really ask.](../images/scripting-set-o-pipefail/1796034164347-597362684.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What pipefail Changes

> 💡 **In one line**
> 
> `set -o pipefail` makes a pipeline return the exit status of the rightmost command that failed, instead of the status of the last command, so a failure anywhere in `a | b | c` is no longer hidden.

A pipeline is two or more commands joined with `|`, where the output of one becomes the input of the next. Bash runs all of them at the same time. When they finish, the shell needs a single number to store in `$?`. By default bash simply takes the exit status of the **last** command and throws the others away.

That default made sense for interactive use, where you read the output yourself. In a script it is dangerous. In Harsh's backup line, `mysqldump ... | gzip > backup.sql.gz`, the last command is gzip, and gzip is perfectly happy to compress nothing. With `pipefail` turned on, the failure of mysqldump becomes the status of the whole line.

![Decision flow for a pipeline's exit status. A pipeline cmd1 | cmd2 | cmd3 finishes. Is pipefail on? If no, the status is that of cmd3, the last command only. If yes, did any command fail? If no, the status is 0 because all parts succeeded. If yes, the rightmost failure wins and its non zero code becomes the pipeline status.](../images/scripting-set-o-pipefail/1796034165679-310130797.png)

*Without pipefail only the last command counts. With it, any failure counts.*

---

## 2. Seeing the Problem for Yourself

The smallest possible demo uses two built in commands: `false` always exits 1 and `true` always exits 0.

```bash
#!/usr/bin/env bash
false | true
echo "without pipefail: $?"

set -o pipefail
false | true
echo "with pipefail: $?"
```

*Save as `pf.sh` and run it with `bash pf.sh`.*

```plaintext
without pipefail: 0
with pipefail: 1
```

Now the real thing. Harsh reproduced the nightly failure on the database server with a deliberately wrong password. This is the output on an Ubuntu 24.04 server with MySQL 8; your file dates will differ.

```bash
mysqldump -u backup -p'wrongpass' lms_prod | gzip > /tmp/test.sql.gz
echo "exit: $?"
ls -l /tmp/test.sql.gz
```

```plaintext
mysqldump: [Warning] Using a password on the command line interface can be insecure.
mysqldump: Got error: 1045: Access denied for user 'backup'@'localhost' (using password: YES) when trying to connect
exit: 0
-rw-rw-r-- 1 ubuntu ubuntu 20 Nov 18 02:00 /tmp/test.sql.gz
```

Exit 0 and a 20 byte file. Those 20 bytes are just the gzip header and trailer wrapped around empty input. The error message went to stderr, which cron discarded, and the script had no reason to stop.

---

## 3. Turning It On

You switch it on with `set`, usually on the second line of the script, right after the shebang. It stays on for the rest of the script and for subshells it creates, and you can turn it off again with `set +o pipefail`.

```bash
#!/usr/bin/env bash
set -euo pipefail
```

*The common strict mode line: `-e` stops on errors, `-u` stops on unset variables, and `-o pipefail` fixes pipelines.*

To check whether it is on in your current shell:

```bash
set -o | grep pipefail
```

```plaintext
pipefail       	off
```

Here is how the same pipelines behave with and without the option. These are real results from bash; the mysqldump row assumes it fails with status 2 as above.

| Pipeline | Default $? | With pipefail | Why |
|---|---|---|---|
| false \| true | 0 | 1 | false failed, so its 1 is reported |
| true \| false | 1 | 1 | The last command failed in both cases |
| (exit 2) \| (exit 3) \| true | 0 | 3 | The rightmost failure wins, not the first |
| mysqldump ... \| gzip > f.gz | 0 | 2 | mysqldump returns 2 on a connection error |
| seq 1 1000000 \| head -n 1 | 0 | 141 | seq was killed by SIGPIPE, more in section 6 |
| grep ERROR app.log \| wc -l (no match) | 0 | 1 | grep exits 1 when nothing matches |

---

## 4. Reading Every Exit Code with PIPESTATUS

Sometimes you want more than one number. Bash keeps an array called `PIPESTATUS` with the exit status of every command in the most recent foreground pipeline, in order. It works whether or not pipefail is on.

```bash
mysqldump --defaults-extra-file=/etc/mysql/backup.cnf lms_prod | gzip > /tmp/test.sql.gz
echo "${PIPESTATUS[@]}"
```

```plaintext
mysqldump: Got error: 1045: Access denied for user 'backup'@'localhost' (using password: YES) when trying to connect
2 0
```

`PIPESTATUS[0]` is mysqldump and `PIPESTATUS[1]` is gzip. The catch is that the very next command overwrites the array, even a simple `echo` or `[ ]` test. Copy it immediately if you need it later.

```bash
mysqldump lms_prod | gzip > /tmp/test.sql.gz
status=("${PIPESTATUS[@]}")
if [ "${status[0]}" -ne 0 ]; then
  echo "mysqldump failed with ${status[0]}" >&2
fi
```

*Copy the array on the very next line, then inspect it at leisure.*

> **Note**
> 
> pipefail tells you that something failed. PIPESTATUS tells you which part failed.

---

## 5. pipefail Together with set -e

On its own, pipefail only changes the number in `$?`. The script still carries on unless something checks that number. That is why it is almost always paired with `set -e`, which you met in the previous topic. With both on, a failing pipeline is treated like any other failing command and the script exits with that status.

The same exceptions from set -e still apply. A pipeline used as an `if` condition, after `!`, or on the left of `&&` or `||` is being tested, so it does not stop the script. Adding an `ERR` trap gives you a message instead of a silent exit:

```bash
set -euo pipefail
trap 'echo "backup FAILED, exit $?" >&2' ERR
mysqldump --defaults-extra-file=/etc/mysql/backup.cnf lms_prod | gzip > /tmp/test.sql.gz
echo "never printed when the dump fails"
```

```plaintext
mysqldump: Got error: 1045: Access denied for user 'backup'@'localhost' (using password: YES) when trying to connect
backup FAILED, exit 2
```

---

## 6. Two Surprises: SIGPIPE and grep

#### Exit 141 when you use head

When `head -n 1` has its one line, it exits and closes the pipe. The command still writing into that pipe receives the SIGPIPE signal and is killed. A process killed by signal 13 reports 128 + 13, which is **141**. Without pipefail nobody notices. With it, a perfectly good line fails.

```bash
set -o pipefail
seq 1 1000000 | head -n 1
echo "exit: $?"
```

```plaintext
1
exit: 141
```

It only happens when the writer still has output left after head quits, so a small input passes and a large one fails. That makes it a classic "works on my laptop, fails in production" bug. The simplest fix is to let a tool read the whole input, such as `awk 'NR==1'`, or to treat 141 as fine in that one place.

#### grep exits 1 when nothing matches

grep returns 0 when it finds a match, 1 when it finds none and 2 on a real error. Inside a pipeline with pipefail and set -e, "no errors found" kills the script without a word:

```bash
set -euo pipefail
errors=$(grep ERROR /var/log/app/app.log | wc -l)
echo "errors: $errors"
```

*On a clean log this prints nothing at all and exits with status 1.*

```bash
errors=$({ grep ERROR /var/log/app/app.log || true; } | wc -l)
echo "errors: $errors"
```

*Wrap only the grep, so a missing file (status 2) is still a failure if you check it separately.*

```plaintext
errors: 0
```

> 💡 **A useful habit**
> 
> When you add pipefail to an old script, search it for every `| head`, `| grep` and `| grep -q`. Those three patterns cause most of the new failures, and each one needs a quick decision: is a non zero status here a real problem or an expected answer?

---

## 7. Where pipefail Is and Is Not Available

- **bash, zsh and ksh:** all support `set -o pipefail`. It was added to POSIX in the 2024 edition, but many shells in the field predate that.
- **/bin/sh on Ubuntu and Debian:** is dash. The dash shipped on Ubuntu 24.04 rejects the option with `set: Illegal option -o pipefail`, so use a bash shebang and run the script with bash.
- **cron:** runs the command line with `/bin/sh`. Call the script by its path so its `#!/usr/bin/env bash` shebang is used, not `sh script.sh`.
- **Dockerfile RUN:** uses `/bin/sh -c` by default, so a failing `curl` piped into `tar` can still produce a green build. hadolint flags this as rule DL4006.
- **GitHub Actions:** a `run` step with no shell set uses `bash -e {0}`, which has no pipefail. Setting `shell: bash` explicitly gives `bash --noprofile --norc -eo pipefail {0}`.

```dockerfile
FROM buildpack-deps:bookworm-curl
SHELL ["/bin/bash", "-o", "pipefail", "-c"]
WORKDIR /tmp
RUN curl -fsSL https://get.helm.sh/helm-v3.16.3-linux-amd64.tar.gz | tar -xz \
 && mv linux-amd64/helm /usr/local/bin/helm \
 && helm version --short
```

*The SHELL line makes every later RUN use bash with pipefail, so a failed download fails the build.*

```yaml
name: tests
on: [push]
jobs:
  test:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - name: Run tests and keep a log
        shell: bash
        run: ./run-tests.sh | tee test.log
```

*Without `shell: bash`, a failing test run piped into tee would leave this step green.*

---

## 8. Harsh's Backup, Fixed Properly

Here is the chain of events that produced nine nights of empty backups. Every link in it behaved exactly as designed.

![How the empty backups happened, in two rows. First row: mysqldump gets access denied and exits 2, gzip receives empty input and exits 0, and the pipeline status is 0 because only the last command counts. Second row: aws s3 cp uploads a 20 byte file, and the Backup OK alert goes out for 9 nights in a row.](../images/scripting-set-o-pipefail/1796034168621-591840654.png)

*Nothing crashed. The script simply never looked at mysqldump's exit code.*

Harsh fixed it in an afternoon, in this order:

1. **Add strict mode:** `set -euo pipefail` on the line after the shebang.
2. **Add a loud failure:** an `ERR` trap that prints the exit code, and cron output mailed to the team.
3. **Move the password:** into `/etc/mysql/backup.cnf` with mode 600, read through `--defaults-extra-file`.
4. **Check the result, not just the exit code:** `gzip -t` tests the archive and a size check rejects anything under 1 MB.
5. **Prove it:** rotate the password on a staging copy and confirm the job fails and alerts.
6. **Restore test monthly:** load the latest backup into a scratch database and count rows in a few key tables.

```bash
#!/usr/bin/env bash
set -euo pipefail

DB_NAME="lms_prod"
BACKUP_DIR="/var/backups/mysql"
BUCKET="s3://lms-db-backups/mysql"
STAMP="$(date +%F-%H%M)"
FILE="${BACKUP_DIR}/${DB_NAME}-${STAMP}.sql.gz"

trap 'echo "backup FAILED, exit $?" >&2' ERR

mysqldump --defaults-extra-file=/etc/mysql/backup.cnf \
  --single-transaction --routines "${DB_NAME}" | gzip > "${FILE}"

gzip -t "${FILE}"
SIZE=$(stat -c %s "${FILE}")
if (( SIZE < 1048576 )); then
  echo "backup too small: ${SIZE} bytes" >&2
  exit 1
fi

aws s3 cp "${FILE}" "${BUCKET}/" --only-show-errors
echo "backup OK: ${FILE} (${SIZE} bytes)"
```

*`/usr/local/bin/db-backup.sh`, run by cron at 2 AM.*

When the staging password was rotated, the job now failed in under a second:

```plaintext
mysqldump: Got error: 1045: Access denied for user 'backup'@'localhost' (using password: YES) when trying to connect
backup FAILED, exit 2
```

A healthy night now looks like this:

```plaintext
backup OK: /var/backups/mysql/lms_prod-2026-11-28-0200.sql.gz (4512887296 bytes)
```

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: pipefail only changes the exit status; without set -e or a check, the script carries on.
- Reality: the rightmost failing command's status is reported, not the first one's.
- Reality: commands like head, grep and grep -q can produce expected non zero codes that you must handle.
- Reality: a pipeline in an if condition is still tested, so it never stops the script.

**❌ Cons**

- Myth: pipefail on its own makes a script stop when a pipe breaks.
- Myth: pipefail always tells you which command failed first.
- Myth: turning it on never changes the behaviour of working scripts.
- Myth: once pipefail is on, a failing pipeline inside an if condition stops the script.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running a pipefail script with sh script.sh | dash stops with Illegal option -o pipefail | Use a bash shebang and run it directly |
| Reading PIPESTATUS two lines later | An echo or test has already replaced it | Copy it into an array on the next line |
| Adding \|\| true to the whole pipeline | The real failure is hidden again | Wrap only the command that may exit 1 |
| Ignoring head in long pipelines | Random 141 exits on large input | Use awk 'NR==1' or allow 141 there |
| Trusting the exit code alone | A dump can succeed and still be empty | Also test the archive and check its size |

---

## 10. Interview Questions on This Topic

pipefail comes up whenever an interviewer asks about bash strict mode or flaky CI pipelines.

| Question | What a strong answer includes |
|---|---|
| What does set -o pipefail do? | Pipeline status becomes the rightmost non zero status, or 0 if all succeed |
| Why use it with set -e? | pipefail changes $? and set -e acts on it; together they stop on broken pipes |
| What is PIPESTATUS? | Bash array with every command's status in the last pipeline, overwritten by the next command |
| Why might a script exit 141? | SIGPIPE: a reader like head closed the pipe early; 128 plus signal 13 |
| Why does a Docker build pass when curl fails? | RUN uses sh without pipefail; set SHELL to bash with -o pipefail |

#### A weak answer and a strong one

> pipefail makes the script fail if there is an error in a pipe.

> By default a pipeline returns the status of its last command, so in mysqldump piped to gzip a failed dump is invisible. pipefail makes the pipeline return the rightmost non zero status, and with set -e the script stops. I also watch for SIGPIPE 141 from head and grep returning 1 on no match. We once had nine nights of 20 byte backups because of exactly this, so now we also check the backup size.

The strong answer explains the default behaviour first, separates pipefail from set -e, names the side effects and ends with a real incident.

---

## 11. Try This Today

This takes about 15 minutes on any Linux machine, WSL, or a free tier cloud instance.

- **Step 1:** run `false | true; echo $?`, then `set -o pipefail` and run it again. Compare the two numbers.
- **Step 2:** simulate Harsh's bug with `cat /no/such/file | gzip > /tmp/x.gz; echo "${PIPESTATUS[@]}"` and check the size with `ls -l /tmp/x.gz`.
- **Step 3:** run `seq 1 1000000 | head -n 1; echo $?` with pipefail on and see 141.
- **Step 4:** write a five line script that greps a log for ERROR with `set -euo pipefail`, run it on a clean log, then fix it so it prints `errors: 0`.
- **Step 5:** add `SHELL ["/bin/bash", "-o", "pipefail", "-c"]` to one of your Dockerfiles and run `hadolint` on it before and after.

---

## 12. Key Takeaways

- By default a pipeline's exit status is only the status of its last command.
- set -o pipefail returns the rightmost non zero status, so failures early in the pipe are no longer hidden.
- Pair it with set -e and an ERR trap so a broken pipeline actually stops the script loudly.
- PIPESTATUS shows every command's status, but copy it on the very next line.
- Expect SIGPIPE 141 with head and status 1 from grep with no match, and handle them on purpose.
- Use a bash shebang, SHELL in Dockerfiles and shell: bash in GitHub Actions to get pipefail where it matters.
- Next up is **Debug Mode (set -x)**, which makes bash print every command as it runs so you can see exactly where a script goes wrong.
