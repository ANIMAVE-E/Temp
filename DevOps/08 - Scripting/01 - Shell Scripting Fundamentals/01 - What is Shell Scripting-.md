# What is Shell Scripting?

*Scripting › Shell Scripting Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-what-is-shell-scripting

Ayaan was a junior DevOps engineer at an online exam company in Pune. Every weekday started the same way. Before the 9:30 standup, Ayaan logged in to 12 web servers one by one and typed the same five commands on each: check the disk, check memory, check that nginx was running, glance at the error log, log out. On a good day it took 45 minutes. On a busy day it took longer, and some days it did not happen at all.

Then came a Sunday mock test with 18,000 students. At 10:40 AM the disk on `exam-web-04` hit 100%, nginx could not write its logs, and about 2,300 students saw errors for 25 minutes. The morning check on Friday had covered only 11 servers, because the standup started early and Ayaan never got to the last one. The disk had been at 91% then. Nobody was careless. The process was simply a person typing the same commands 60 times a day, and people get interrupted.

The fix was not more discipline. It was a 30 line text file. This lesson explains what that file is, how it runs and why every DevOps engineer writes them.

![Map of this topic. A black header node, What is Shell Scripting, points to six parts in a dashed box. The idea, commands saved in a file. How a script runs, shebang, bash and exit code. Why DevOps needs it, CI, cron, Docker and cloud. Scripts at work, Ayaan's 12 server check. Anatomy of a script, the first lines that matter. And interview questions, what they really ask.](../images/scripting-what-is-shell-scripting/1796025422247-634264851.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Shell Scripting Actually Is

> 💡 **In one line**
> 
> A shell script is a plain text file of shell commands that the shell runs from top to bottom, so a task you would type by hand can be repeated exactly, as often as you like, by you or by a machine.

The **shell** is the program that reads what you type in a terminal and runs it. On most Linux servers that shell is **bash**. Anything you can type at the prompt, you can put in a file. Add a first line that says which shell should run it, make the file executable, and you have a script.

Scripts can also do things that are awkward to type by hand: store values in variables, make decisions with `if`, repeat work with loops, and report success or failure through an exit code. That turns a list of commands into a small program.

> If you have typed the same commands three times, the fourth time should be a script.

---

## 2. Why DevOps Engineers Write Scripts Every Week

Shell scripts hide inside almost every tool you will use in this course. Even teams that live in Terraform and Kubernetes still have shell running underneath.

| Where shell shows up | What it usually does | Example |
|---|---|---|
| CI/CD pipelines | Build, test and deploy steps | A `run:` block in GitHub Actions is a bash script |
| Dockerfiles | Install packages, start the app | `RUN apt-get install` and entrypoint scripts |
| Cloud server boot | Set up a fresh VM | EC2 user data and cloud-init scripts |
| Scheduled jobs | Backups, cleanup, reports | A cron entry that runs `backup.sh` at 2 AM |
| Kubernetes | Wait for a database, run a migration | The `command` of an init container |
| Incident response | Collect logs from many servers fast | A loop that runs one command on every host |

Scripts are not the answer to everything. Large tools in Python or Go, and configuration tools like Ansible, take over when logic gets big. But the shell is always there, on every Linux server and every CI runner, with nothing to install.

---

## 3. The Anatomy of a Script

Here is the smallest useful script. Save it as `hello.sh`.

```bash
#!/usr/bin/env bash
echo "Hello from $(hostname)"
echo "Today is $(date +%A)"
echo "You are logged in as $USER"
```

*Line one is the shebang. The rest are ordinary commands you could type at the prompt.*

- **The shebang:** `#!/usr/bin/env bash` tells the kernel which program should run this file. `env` finds bash wherever it is installed. `#!/bin/bash` is also common on servers.
- **Commands:** `echo` prints text. `$(hostname)` runs a command and puts its output into the line. This is called command substitution.
- **Variables:** `$USER` is an environment variable the shell already knows. You can create your own, as you will see in Bash Basics.

#### Running it

A new file is not executable, so the first attempt fails. These outputs come from an Ubuntu 24.04 VM; your names will differ.

```bash
./hello.sh
chmod +x hello.sh
./hello.sh
bash hello.sh
```

*`chmod +x` adds execute permission. `bash hello.sh` works even without it, because bash reads the file directly.*

```plaintext
bash: ./hello.sh: Permission denied
Hello from lab-vm
Today is Monday
You are logged in as ayaan
Hello from lab-vm
Today is Monday
You are logged in as ayaan
```

The `./` matters. Linux does not look in the current folder for commands unless you say so, which stops a file called `ls` in some random folder from running instead of the real one.

---

## 4. What Happens When a Script Runs

When you type `./healthcheck.sh`, a short chain of events starts. Knowing it helps you debug the strange errors beginners hit.

![Flow of a script run from top to bottom. You run ./healthcheck.sh. The kernel reads line one, the shebang #!/usr/bin/env bash. bash starts and opens the file, highlighted in yellow. bash runs each command line by line in order. At the end an exit code comes back, where 0 means success and anything else means failure, shown in black.](../images/scripting-what-is-shell-scripting/1796025423023-708650310.png)

*The shebang picks the interpreter, bash runs each line, and the exit code reports the result.*

1. The kernel sees the file is executable and reads the first two bytes. `#!` means: run the program named on this line and hand it this file.
2. bash starts as a new process and reads the script.
3. Each line runs in order. Built in commands like `echo` and `cd` run inside bash. Others, like `df` or `grep`, start as child processes.
4. When the last line finishes, or when `exit` is called, bash ends and returns an **exit code** to whoever started it.

The script runs in its own process. That is why `cd /tmp` inside a script does not change the folder of your terminal. When the script ends, its process and its current folder are gone.

---

## 5. Exit Codes: How Scripts Talk to Machines

Humans read output. Machines read exit codes. Every command returns a number from 0 to 255: **0 means success**, anything else means some kind of failure. The special variable `$?` holds the exit code of the last command.

```bash
ls /nope
echo $?
grep -q root /etc/passwd
echo $?
```

```plaintext
ls: cannot access '/nope': No such file or directory
2
0
```

This is what makes scripts so useful in automation. GitHub Actions marks a step red when its script exits with a non zero code. cron, systemd, Kubernetes probes and Jenkins all look at the same number. A script that prints "ERROR" but exits 0 looks like a success to every machine watching it.

> 💡 **Why this matters**
> 
> Your script's exit code is its real answer. Text output is for the person reading logs. The exit code is for the pipeline, the scheduler and the alerting system, and they all trust it completely.

---

## 6. Ayaan's Health Check Script

Ayaan wrote the morning routine down as a script. It checks one server and exits with 1 if anything needs attention.

```bash
#!/usr/bin/env bash
set -euo pipefail

THRESHOLD=80
SERVICE="nginx"
LOG_FILE="/var/log/nginx/error.log"
status=0

echo "Health check on $(hostname) at $(date '+%Y-%m-%d %H:%M')"

disk_used=$(df --output=pcent / | tail -1 | tr -dc '0-9')
if [ "$disk_used" -ge "$THRESHOLD" ]; then
  echo "WARN disk at ${disk_used}%"
  status=1
else
  echo "OK   disk at ${disk_used}%"
fi

mem_avail=$(free -m | awk '/^Mem:/ {print $7}')
echo "INFO memory available ${mem_avail} MB"

if systemctl is-active --quiet "$SERVICE"; then
  echo "OK   $SERVICE is running"
else
  echo "FAIL $SERVICE is not running"
  status=1
fi

errors=$(grep -c "error" "$LOG_FILE" || true)
echo "INFO ${errors} error lines in $LOG_FILE"

exit "$status"
```

*healthcheck.sh. It passes shellcheck with no warnings.*

- **set -euo pipefail:** stop on errors, treat unset variables as errors, and fail a pipeline if any part of it fails. Most production scripts start with this line.
- **df --output=pcent /:** prints only the use percentage of the root disk. `tr -dc '0-9'` keeps just the digits.
- **systemctl is-active --quiet:** prints nothing and returns exit code 0 only when the service is running, which is perfect for `if`.
- **grep -c ... || true:** counts matching lines. grep exits 1 when it finds nothing, and `|| true` stops `set -e` from ending the script for that.

A second script runs it on every server over SSH and posts to Slack if any server fails. The real list has all 12 names.

```bash
#!/usr/bin/env bash
set -uo pipefail

servers=(exam-web-01 exam-web-02 exam-web-03 exam-web-04)
failed=0

for host in "${servers[@]}"; do
  echo "===== $host ====="
  if ! ssh -o ConnectTimeout=5 "$host" 'sudo bash -s' < /opt/scripts/healthcheck.sh; then
    failed=$((failed + 1))
  fi
done

if [ "$failed" -gt 0 ]; then
  curl -s -X POST -H 'Content-type: application/json' \
    --data "{\"text\":\"$failed exam servers need attention\"}" \
    "$SLACK_WEBHOOK_URL"
  exit 1
fi

echo "All servers healthy"
```

*check-all.sh. `bash -s` reads the script from standard input, so it never has to be copied to each server.*

On Ayaan's servers the end of the run looked like this. The `ok` on the last line is Slack's reply to the webhook.

```plaintext
===== exam-web-03 =====
Health check on exam-web-03 at 2026-11-30 08:00
OK   disk at 52%
INFO memory available 2143 MB
OK   nginx is running
INFO 3 error lines in /var/log/nginx/error.log
===== exam-web-04 =====
Health check on exam-web-04 at 2026-11-30 08:00
WARN disk at 91%
INFO memory available 1876 MB
OK   nginx is running
INFO 37 error lines in /var/log/nginx/error.log
ok
```

Finally, cron runs it every weekday at 8 AM. The variable line at the top of the crontab gives the script its webhook URL.

```bash
crontab -e
```

*Then add these two lines in the editor that opens.*

```plaintext
SLACK_WEBHOOK_URL=https://hooks.slack.com/services/T000/B000/XXXX
0 8 * * 1-5 /opt/scripts/check-all.sh >> /var/log/healthcheck.log 2>&1
```

![Flow of the automated check from top to bottom. cron at 8:00 AM starts check-all.sh. It loops over 12 servers and runs healthcheck.sh on each. A yellow decision asks: did any server return an exit code other than 0? If no, a white node writes the log line All servers healthy. If yes, a black node sends a Slack alert so the team fixes it before 10 AM.](../images/scripting-what-is-shell-scripting/1796025423727-741741259.png)

*The exit code of each server's check decides whether anyone gets woken up.*

The 45 minute routine now takes about 40 seconds, runs on every server every day, and never skips the last one because a meeting started. The 91% disk on `exam-web-04` shows up in Slack at 8:01 AM, two days before it could hurt a single student.

---

## 7. Shell Script, Python or Ansible?

|  | Shell script | Python | Ansible |
|---|---|---|---|
| Best for | Gluing commands, short automation | Logic, APIs, data parsing | Configuring many servers the same way |
| Needs installing | No, bash is on every Linux server | Usually present, libraries may not be | Yes, on the control machine |
| Good size | Up to about 100 to 200 lines | Any size | Any number of hosts |
| Handles JSON well | Only with tools like jq | Yes, built in | Yes |
| Error handling | Exit codes and set -e | Exceptions | Task results and retries |
| Typical DevOps use | CI steps, cron jobs, entrypoints | Cloud SDK tools, custom CLIs | Server setup, patching, deploys |

A good rule: start in shell when the work is mostly running other commands. Move to Python when you find yourself parsing JSON with long pipelines, or when the script passes about 200 lines.

---

## 8. Common Myths

**✅ Pros**

- Reality: shell runs inside almost every pipeline, container and cloud server, so it never really went away.
- Reality: with set -euo pipefail, quoting and shellcheck, scripts can be as reliable as other code.
- Reality: a useful first script is five lines long and you can write it today.
- Reality: scripts belong in Git with reviews, like any other code.

**❌ Cons**

- Myth: shell scripting is old and modern DevOps tools replaced it.
- Myth: shell scripts are always fragile and unsafe for production.
- Myth: you need to be a programmer before you can write scripts.
- Myth: scripts are throwaway files that live on one server.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No shebang line | The script runs in whatever shell calls it and breaks in odd ways | Start every script with `#!/usr/bin/env bash` |
| Printing errors but exiting 0 | CI and cron think everything worked | Exit with a non zero code on failure |
| Not stopping on errors | A failed `cd` lets later commands run in the wrong folder | Use `set -euo pipefail` at the top |
| Writing scripts on Windows | Carriage returns cause `bad interpreter` errors | Use LF line endings or run `dos2unix` |
| Keeping scripts only on a server | The script is lost when the VM is replaced | Store scripts in Git and deploy them |
| Skipping shellcheck | Quoting bugs hide until a file name has a space | Run `shellcheck` before every commit |

---

## 10. Interview Questions on This Topic

This topic usually comes up early, and interviewers use it to see whether you have automated anything real.

| Question | What a strong answer includes |
|---|---|
| What is a shell script? | Text file of commands run by a shell, shebang, executable bit |
| What does the shebang do? | Tells the kernel which interpreter runs the file |
| What is an exit code? | 0 for success, non zero for failure, `$?`, used by CI and cron |
| What does set -euo pipefail do? | Stop on error, fail on unset variables, fail broken pipelines |
| When would you not use shell? | Heavy logic, JSON and APIs, large codebases, then Python or Ansible |

#### A weak answer and a strong one

> A shell script is a file with Linux commands in it that you can run to automate things.

> A shell script is a text file of commands run by an interpreter like bash, chosen by the shebang line. What makes it useful in DevOps is the exit code, because CI, cron and Kubernetes all decide success from it. I start scripts with set -euo pipefail and run shellcheck. At my last job I replaced a 45 minute manual server check with a cron script that alerts Slack.

The second answer explains the mechanism, shows care for reliability and ends with a real result with numbers. That is exactly what interviewers want to hear.

---

## 11. Try This Today

This takes about 20 minutes on any Linux machine, WSL on Windows, or a free tier cloud VM.

- **Write:** create `healthcheck.sh` with the shebang, `set -euo pipefail` and checks for disk, memory and one service such as `ssh` or `cron`.
- **Run:** `chmod +x healthcheck.sh`, then `./healthcheck.sh; echo $?`. Lower the threshold to 1 and confirm the exit code becomes 1.
- **Lint:** install shellcheck with `sudo apt install shellcheck` and fix every warning it reports.
- **Schedule:** add a crontab line that runs it every five minutes and appends to a log file, then check the log after ten minutes.

> **Note**
> 
> Never put passwords or tokens directly inside a script you commit. Read them from environment variables or a secrets manager instead.

---

## 12. Key Takeaways

- A shell script is a text file of commands that a shell such as bash runs from top to bottom.
- The shebang picks the interpreter, and `chmod +x` makes the file executable.
- Exit codes are how scripts report success to CI, cron and Kubernetes: 0 means success.
- `set -euo pipefail` and shellcheck make scripts much safer.
- Use shell for gluing commands; switch to Python or Ansible when logic or scale grows.
- Next up is **Bash Basics**, which covers variables, quoting, conditions, loops and functions so you can write scripts like Ayaan's from scratch.
