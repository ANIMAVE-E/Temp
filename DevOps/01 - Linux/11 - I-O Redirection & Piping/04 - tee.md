# tee

*Linux › I/O Redirection & Piping*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-tee

Anita worked as a DevOps engineer at a logistics startup in Pune that ran a delivery app for about 4,000 riders. Every release went through a GitHub Actions job on a self hosted runner, and the key step was one line: `./deploy.sh 2>&1 | tee deploy.log`. The team liked it because they could watch the deploy live in the Actions page and still keep a log file as an artifact for later.

One Thursday evening the database migration inside `deploy.sh` failed halfway. The script printed the error, exited with status 1, and the step still showed a green tick. The new app version went live against the old schema. For 25 minutes riders could not mark orders as delivered, and support received more than 600 complaints. When Anita opened `deploy.log`, the error was right there on line 212. The log was perfect. The exit code was the problem, and the reason was the tiny command at the end of the pipe.

This lesson is about that command. `tee` is simple, useful in almost every DevOps job, and it has two traps that catch experienced engineers: it hides exit codes, and it does not see errors unless you send them to it.

![Map of this topic. A black header node named tee points to six parts. What tee does, one input and two outputs. Errors and exit codes, 2>&1, pipefail and PIPESTATUS. Everyday flags, -a, -i and -p. Logging whole scripts, exec with tee. sudo tee, writing root owned files. And interview questions, what they really ask.](../images/linux-tee/1796021842244-910659716.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What tee Actually Does

> 💡 **In one line**
> 
> tee reads from standard input and writes the same data to standard output and to one or more files at the same time, so you can watch output and save it in one step.

The name comes from the T shaped pipe fitting plumbers use, where water comes in from one side and leaves from two. On Linux, the data comes in from a pipe, and leaves to your screen and to a file. `tee` is part of GNU coreutils, so it is already installed on Ubuntu, Debian, RHEL, Amazon Linux and almost every other distribution.

Without `tee` you have to choose. `cmd > out.log` saves the output but shows you nothing. `cmd` alone shows output but keeps nothing. `cmd | tee out.log` gives you both.

---

## 2. How tee Sits in a Pipeline

`tee` is just another process in a pipeline. The kernel connects the stdout of the command on the left to the stdin of `tee` through a pipe. `tee` reads chunks of bytes and writes each chunk to its own stdout and to every file you named.

![Flow of data through tee from top to bottom. deploy.sh writes lines to stdout. A pipe, a kernel buffer between processes, carries them. tee deploy.log, highlighted in yellow, reads stdin and copies every byte. From tee two arrows go out: one to stdout, which is your terminal or the next command, and one to deploy.log, a file on disk, shown in black.](../images/linux-tee/1796021842874-856700334.png)

*One input, two outputs. tee does not change the data at all.*

Because the stdout of `tee` can feed another command, you can save a copy at any point in a longer pipeline. That makes `tee` a handy debugging tool: drop it in the middle and see exactly what one stage produced.

```bash
kubectl logs deploy/orders-api --since=1h | tee orders-1h.log | grep -c ERROR
```

*Save the full hour of logs and count the error lines in the same pass.*

```plaintext
37
```

Only the count reaches the terminal, because the stdout of `tee` went into `grep`. The complete log is in `orders-1h.log` for a closer look.

---

## 3. Everyday tee Commands and Flags

#### Save and watch

```bash
df -h / | tee disk-report.txt
```

```plaintext
Filesystem      Size  Used Avail Use% Mounted on
/dev/root        30G   21G  8.6G  71% /
```

The same two lines are now in `disk-report.txt`. Run it again and the file is overwritten, just like `>`.

#### Append instead of overwrite

```bash
date -Is | tee -a disk-report.txt
df -h / | tee -a disk-report.txt
```

*`-a` adds to the end of the file, like `>>`, so you build up a history.*

#### Write to several files at once

```bash
./healthcheck.sh | tee /tmp/latest.txt /var/tmp/healthcheck-history.txt
```

#### Keep logging when you press Ctrl+C

```bash
ping -c 100 10.0.4.12 | tee -i ping.log
```

*With `-i`, tee ignores the interrupt signal. Ctrl+C stops ping, and tee still writes everything it received, including the summary lines.*

#### Keep the file complete when the reader quits early

```bash
journalctl -u nginx --since today | tee -p nginx-today.log | head -5
```

*Without `-p`, tee is killed when `head` exits, and the file stops at a few lines. With `-p`, tee keeps writing the full log to the file.*

| Flag | Long form | What it does | When you use it |
|---|---|---|---|
| -a | --append | Adds to the file instead of truncating it | Running logs and reports you collect over time |
| -i | --ignore-interrupts | Ignores SIGINT from Ctrl+C | Long jobs where you may stop the producer early |
| -p | --output-error=warn-nopipe | Does not die when a pipe reader exits early | Pipelines ending in head or a pager |
| (none) |  | Overwrites each file and copies to stdout | Most one off captures |

Here is how `tee` compares with plain redirection.

| Command | Screen | File | Existing file |
|---|---|---|---|
| cmd > out.log | Nothing | stdout only | Overwritten |
| cmd >> out.log | Nothing | stdout only | Appended |
| cmd \| tee out.log | stdout | stdout only | Overwritten |
| cmd \| tee -a out.log | stdout | stdout only | Appended |
| cmd 2>&1 \| tee out.log | stdout and stderr | stdout and stderr | Overwritten |

---

## 4. Writing Root Owned Files with sudo tee

This is the most common reason DevOps engineers type `tee`. Suppose you want to raise a kernel setting for Elasticsearch. The obvious command fails.

```bash
sudo echo "vm.max_map_count=262144" > /etc/sysctl.d/99-elastic.conf
```

```plaintext
bash: /etc/sysctl.d/99-elastic.conf: Permission denied
```

The redirection `>` is done by your own shell, which runs as your normal user, before `sudo` even starts. `sudo` only makes `echo` run as root, and `echo` never opens the file. The fix is to let a root process open the file, and that process is `tee`.

```bash
echo "vm.max_map_count=262144" | sudo tee /etc/sysctl.d/99-elastic.conf > /dev/null
sudo sysctl --system | grep max_map_count
```

*`sudo tee` opens the file as root. The `> /dev/null` hides the copy tee prints to the screen.*

```plaintext
vm.max_map_count = 262144
```

For multi line files, a here document works well. Use `sudo tee -a` when you want to add to a file such as `/etc/hosts` rather than replace it.

```bash
sudo tee /etc/logrotate.d/orders-api > /dev/null <<'EOF'
/var/log/orders-api/*.log {
    daily
    rotate 14
    compress
    missingok
    notifempty
    copytruncate
}
EOF
```

---

## 5. Capturing Errors and Keeping the Real Exit Code

Two separate problems hit Anita's team, and both are about what a pipe really carries.

#### Problem one: errors skip tee

A pipe carries only stdout. Error messages go to stderr, which still goes straight to the terminal and never reaches the file. Merge stderr into stdout before the pipe with `2>&1`. In bash you can also write `|&`, which means the same thing.

```bash
./deploy.sh 2>&1 | tee deploy.log
./deploy.sh |& tee deploy.log
```

#### Problem two: tee hides the exit code

By default the exit status of a pipeline is the exit status of the *last* command. The last command is `tee`, and `tee` succeeds as long as it can write the file. So a failed deploy looks like a success. This is exactly what turned Anita's job green.

```bash
false | tee /tmp/out.txt
echo "pipeline: $?  each: ${PIPESTATUS[*]}"
set -o pipefail
false | tee /tmp/out.txt
echo "with pipefail: $?"
```

*`false` always exits with 1. `PIPESTATUS` is a bash array with the status of every command in the last pipeline.*

```plaintext
pipeline: 0  each: 1 0
with pipefail: 1
```

![Decision flow from top to bottom. deploy.sh fails because the migration exits with 1. tee finishes normally and exits with 0. Then a yellow decision asks whether pipefail is set. If no, the pipeline status is 0, CI shows green and the bad deploy goes out, shown in grey. If yes, the pipeline status is 1 and CI stops the deploy, shown in black.](../images/linux-tee/1796021843451-471464907.png)

*pipefail makes the pipeline report the failure of any command, not just the last one.*

> **Note**
> 
> In GitHub Actions, a run step with no shell key runs as bash -e, which does not include pipefail. Writing shell: bash explicitly makes the runner use bash with -eo pipefail. Putting set -o pipefail at the top of your own scripts is the safest habit either way.

---

## 6. Logging a Whole Script with tee

Adding `| tee` to every line of a script is messy. Bash can send everything the script prints through one `tee` with `exec` and process substitution.

```bash
#!/usr/bin/env bash
set -euo pipefail

LOG_DIR=/var/log/deploy
LOG_FILE="$LOG_DIR/deploy-$(date +%Y%m%d-%H%M%S).log"
mkdir -p "$LOG_DIR"
exec > >(tee -a "$LOG_FILE") 2>&1

echo "Deploy started at $(date -Is) on $(hostname)"
./migrate.sh
systemctl restart orders-api
echo "Deploy finished"
```

*deploy.sh: from the exec line onwards, stdout and stderr both go to the terminal and to a timestamped log file.*

- **exec > >(...):** replaces the stdout of the whole script with a pipe into the tee process. It does not start a new script.
- **2>&1:** sends stderr to the same place, so errors land in the log too.
- **set -euo pipefail:** stops on the first failure, on unset variables, and on failures inside pipes.
- **tee -a:** appends, so two runs in the same second never overwrite each other.

One thing surprises people: some programs hold their output in a buffer when stdout is a pipe instead of a terminal. Python is the usual example. Output then appears in bursts, or only at the end. Run Python with `python3 -u` or set `PYTHONUNBUFFERED=1`, and for C programs use `stdbuf -oL` to get line by line output through `tee`.

---

## 7. Anita's Deploy, Replayed Properly

After the incident, Anita changed four lines and wrote a short runbook. The next failed migration, two weeks later, stopped the job in 40 seconds and no rider noticed.

1. **Fail fast:** add `set -euo pipefail` as the first line after the shebang in `deploy.sh`.
2. **Log inside the script:** use the `exec > >(tee -a "$LOG_FILE") 2>&1` line so every run has its own log.
3. **Be explicit in CI:** set `shell: bash` on the step so the runner adds pipefail too.
4. **Keep the evidence:** upload the log as an artifact even when the job fails, using `if: always()`.
5. **Test the failure:** make `migrate.sh` exit 1 on a staging branch and confirm the job turns red.

```yaml
name: deploy
on:
  push:
    branches: [main]
jobs:
  deploy:
    runs-on: self-hosted
    steps:
      - uses: actions/checkout@v4
      - name: Deploy
        shell: bash
        run: ./deploy.sh 2>&1 | tee deploy.log
      - name: Keep the log
        if: always()
        uses: actions/upload-artifact@v4
        with:
          name: deploy-log
          path: deploy.log
```

*.github/workflows/deploy.yml: the same tee line as before, now with a shell that reports pipe failures.*

> 💡 **What changed**
> 
> The tee line itself stayed. Anita still watched deploys live and still kept a log. What changed was understanding that tee only sees stdout and always succeeds, so errors had to be merged in with 2>&1 and failures had to be surfaced with pipefail.

---

## 8. Common Myths

**✅ Pros**

- Reality: a pipe carries only stdout, so add 2>&1 or |& to capture errors.
- Reality: tee usually exits 0, so use pipefail or PIPESTATUS to see real failures.
- Reality: tee overwrites by default; you need -a to append.
- Reality: sudo tee works because tee itself opens the file as root.

**❌ Cons**

- Myth: cmd | tee log captures everything the command prints.
- Myth: if the pipeline exits 0, every command in it succeeded.
- Myth: tee always adds to the end of a log file.
- Myth: sudo echo text > file should work, the shell is just being difficult.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Piping a deploy into tee without pipefail | Failed deploys report success | Use set -o pipefail or check PIPESTATUS |
| Forgetting 2>&1 | Errors show on screen but are missing from the log | Write cmd 2>&1 \| tee file |
| Using tee without -a for a running log | Each run wipes the previous history | Use tee -a for logs you collect |
| sudo echo ... > /etc/file | Permission denied, the shell opens the file | echo ... \| sudo tee /etc/file > /dev/null |
| Forgetting > /dev/null after sudo tee | Secrets or long configs print to the screen and CI logs | Hide tee's stdout when you do not need it |
| Expecting live Python output | Output arrives in bursts because of buffering | Use python3 -u or PYTHONUNBUFFERED=1 |

---

## 10. Interview Questions on This Topic

tee comes up in Linux rounds and, more often, in CI and scripting questions.

| Question | What a strong answer includes |
|---|---|
| What does tee do? | Copies stdin to stdout and to files, used to watch and save at once |
| Why does sudo echo > file fail? | Redirection happens in your shell before sudo; use sudo tee |
| How do you capture errors with tee? | 2>&1 before the pipe, or \|& in bash |
| A pipeline with tee hides failures. Why? | Pipeline status is the last command; tee exits 0; fix with pipefail |
| How do you log a whole script? | exec > >(tee -a file) 2>&1 near the top |

#### A weak answer and a strong one

> tee is used to save output to a file. You pipe a command into it.

> tee copies stdin to stdout and to one or more files, so I can watch a deploy and keep a log. A pipe only carries stdout, so I add 2>&1 to catch errors. The catch is that a pipeline returns the status of its last command, and tee nearly always succeeds, so I use set -o pipefail. We once had a failed migration show green in CI because of exactly that, and pipefail fixed it.

The strong answer covers what tee does, both traps, and a real incident. Interviewers love the exit code point because it shows the candidate has actually run tee in a pipeline that mattered.

---

## 11. Try This Today

You need only a Linux shell: WSL on Windows, Multipass on a Mac, or a free tier Ubuntu instance. It takes about 15 minutes.

- **Watch and save:** run `ls -l /etc | tee etc-list.txt | wc -l`, then open the file and compare.
- **Append:** run `date | tee -a history.txt` three times and check that the file has three lines.
- **See the exit code trap:** run `ls /nope | tee out.txt; echo $?`, then `echo ${PIPESTATUS[*]}` right after a fresh run, then repeat with `set -o pipefail`.
- **Catch errors:** compare `ls /nope | tee e1.txt` with `ls /nope 2>&1 | tee e2.txt` and look inside both files.
- **Root file:** write `127.0.0.1 lab.local` into `/etc/hosts` with `sudo tee -a`, then remove it again with a text editor.

---

## 12. Key Takeaways

- tee copies stdin to stdout and to files, so you can watch and save output in one step.
- tee overwrites by default; -a appends, -i ignores Ctrl+C, -p survives an early closing reader.
- A pipe only carries stdout, so use 2>&1 or |& to get errors into the file.
- A pipeline returns the status of tee, so use set -o pipefail or PIPESTATUS to catch real failures.
- echo text | sudo tee /etc/file > /dev/null is the standard way to write root owned files.
- Next up is **xargs**, which turns lines of input into arguments for another command, so one pipeline can act on hundreds of files or servers.
