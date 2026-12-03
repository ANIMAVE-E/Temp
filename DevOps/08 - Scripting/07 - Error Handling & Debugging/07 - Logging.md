# Logging

*Scripting › Error Handling & Debugging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-logging

Shanaya was the only DevOps engineer at a logistics company in Pune that moved goods for about 600 small businesses. Every night at 1:30 AM a cron job ran `invoice-sync.sh` on a server called app-01. The script picked up the day's invoices, roughly 3,200 JSON files, and posted each one to the billing service, which emailed them to customers. It had worked quietly for eight months.

One Monday at 11 AM the finance head walked over with a printout. Forty customers had called asking where their invoices were. Shanaya opened the crontab and found the line ending in `> /dev/null 2>&1`. Every message the script ever printed had been thrown away. The only clue was a stray `echo "done"` that nobody could see. It took three hours of digging through the billing service's nginx logs to learn that billing had returned 503 errors at 1:41 AM during a deploy, and that 2,096 of the 3,214 invoices never went out.

The fix for the outage took five minutes. The search took three hours. That gap is exactly what logging in a script is for, and this lesson builds the logging Shanaya added that week.

![Map of this topic. A black header node says Logging and points to a dashed box with six parts. A log() function with timestamp, level and PID, in yellow. Capture everything with exec, tee and trap ERR, in yellow. Log levels from DEBUG up to ERROR. Logging at work, Shanaya's missing invoices. Where logs go: stderr, a file and journald. Interview questions, what they really ask, in grey.](../images/scripting-logging/1796026155223-804973219.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Logging Means in a Script

> 💡 **In one line**
> 
> Logging is writing a timestamped, levelled record of what a script did, while it runs, to a place that still exists after the terminal is closed, so that anyone can reconstruct a run hours or days later.

A plain `echo` is output. It is meant for whoever is watching right now. A log line is evidence. It is meant for someone who was asleep when the script ran. That changes what each line must carry:

- **When:** a full timestamp with the time zone, so you can line it up with other systems' logs.
- **How serious:** a level such as INFO, WARN or ERROR, so you can filter.
- **Which run:** the process ID or a run ID, because two runs can overlap.
- **What happened:** a short message with the facts: counts, file names, exit codes, durations.

You already met `set -x` in the previous topic. That traces every command and is perfect while debugging, but it is far too noisy to leave on every night. Logging is the permanent, readable layer that stays switched on.

---

## 2. A log() Function With Timestamps

Every serious script starts with a small `log` function. Here is the simplest useful version.

```bash
#!/usr/bin/env bash
log() {
  local level="$1"
  shift
  printf '%s %-5s %s\n' "$(date '+%Y-%m-%dT%H:%M:%S%z')" "$level" "$*" >&2
}

log INFO "run started"
log WARN "outbox has 0 files, nothing to send"
```

*The first argument is the level, `shift` drops it, and `$*` joins the rest into the message.*

Run it on any Linux machine and you get lines like these; your timestamps will differ.

```plaintext
2026-11-28T01:30:02+0530 INFO  run started
2026-11-28T01:30:02+0530 WARN  outbox has 0 files, nothing to send
```

A few details matter here:

- **ISO 8601 time with %z:** `2026-11-28T01:30:02+0530` sorts correctly as text and leaves no doubt about IST versus UTC.
- **%-5s:** pads the level to five characters so the messages line up and are easy to scan.
- **>&2:** sends log lines to stderr. Stdout stays clean for real data, so `./script.sh | jq` still works.
- **printf, not echo:** printf behaves the same everywhere and does not trip over messages that start with a dash.

Calling `date` forks a new process for every line. In a loop of 3,000 invoices that adds up. Bash 4.2 and later have a builtin for this: `printf -v ts '%(%Y-%m-%dT%H:%M:%S%z)T' -1` stores the current time in `ts` without starting any process. The macOS default bash is 3.2 and lacks it, but every current Linux distribution ships bash 5.

---

## 3. Log Levels You Can Turn Up and Down

Levels let you keep detailed lines in the script and choose at run time how many you see. An associative array maps each level to a number, and an environment variable sets the minimum.

```bash
LOG_LEVEL="${LOG_LEVEL:-INFO}"
declare -A LEVELS=([DEBUG]=10 [INFO]=20 [WARN]=30 [ERROR]=40)

log() {
  local level="$1"
  shift
  if (( LEVELS[$level] < LEVELS[$LOG_LEVEL] )); then
    return 0
  fi
  local ts
  printf -v ts '%(%Y-%m-%dT%H:%M:%S%z)T' -1
  printf '%s %-5s %s\n' "$ts" "$level" "$*" >&2
}

log DEBUG "outbox path is /data/invoices/outbox"
log INFO "run started"
```

*Lines below the chosen level return early and print nothing.*

```bash
./invoice-sync.sh
LOG_LEVEL=DEBUG ./invoice-sync.sh
```

```plaintext
2026-11-28T10:12:40+0530 INFO  run started

2026-11-28T10:12:51+0530 DEBUG outbox path is /data/invoices/outbox
2026-11-28T10:12:51+0530 INFO  run started
```

| Level | Use it for | Example message |
|---|---|---|
| DEBUG | Detail you only want while investigating | sending INV-20261127-0419.json |
| INFO | Normal milestones of a healthy run | found 3214 invoices to send |
| WARN | Something odd, but the script continues | outbox has 0 files, nothing to send |
| ERROR | A step failed and needs a human | line 43 exited 22: curl ... |

---

## 4. Where Script Logs Should Go

A well behaved script writes each line once, and the line ends up in the places that matter. Here is the flow Shanaya settled on.

![Flow of one log line from top to bottom. A white node, log INFO message, called inside the script, leads to a yellow level filter node where anything below LOG_LEVEL is dropped. Next a white node formats the line with ISO time, level and PID. The line then reaches three destinations side by side in a dashed box: stderr for the terminal or CI log, tee to a file under /var/log/invoice-sync, and logger, in yellow, which sends errors only to journald. All three feed a black final node: one searchable record of every run on every server.](../images/scripting-logging/1796026155908-893320676.png)

*Write the line once, then let the shell and the system carry it to the right places.*

| Destination | How | Good for | Watch out for |
|---|---|---|---|
| stderr | `>&2` | Manual runs and CI job logs | Lost if cron sends it to /dev/null |
| Log file | `exec > >(tee -a file) 2>&1` | Full history of one script on one server | Grows forever without logrotate |
| journald or syslog | `logger -t name -p user.err` | Filtering by tag and priority, central shipping | No /dev/log in many containers |
| Central platform | An agent reads the file or journal | Many servers: CloudWatch Logs, Loki, Elasticsearch | Needs an agent and a retention plan |

---

## 5. Capturing Every Line With exec, tee and trap

Your own log lines are only half the story. When `curl`, `tar` or `psql` fails, their error messages go to stderr too. One line near the top of the script sends everything, including output from commands you call, into a file as well as the screen.

```bash
#!/usr/bin/env bash
set -Eeuo pipefail
LOG_FILE="/var/log/invoice-sync/invoice-sync.log"
exec > >(tee -a "$LOG_FILE") 2>&1

on_error() {
  echo "ERROR line $2 exited $1: $3" >&2
}
trap 'on_error $? $LINENO "$BASH_COMMAND"' ERR

cp /data/invoices/missing.json /tmp/
```

*`exec` with no command rewires the script's own stdout, and `2>&1` joins stderr to it.*

- **exec > >(tee -a file):** sends stdout through `tee`, which appends to the file and still prints to the terminal.
- **2>&1:** points stderr at the same place, so command errors land in the file too.
- **trap ... ERR:** runs `on_error` whenever a command fails. `$?` is the exit code, `$LINENO` the failing line and `$BASH_COMMAND` the command text.
- **set -E:** makes the ERR trap also fire inside functions. Without it, failures inside `log` or other functions slip past.

```plaintext
cp: cannot stat '/data/invoices/missing.json': No such file or directory
ERROR line 11 exited 1: cp /data/invoices/missing.json /tmp/
```

![Flow of a failure in two rows. First row, left to right: a white node, a command fails, curl exits with 22. A yellow node, the ERR trap fires before the shell exits. A yellow node, on_error runs and logs the line number and command. Second row: a white node, logger copies the message to journald as err. Then a black final node, set -e stops the script with a non zero exit code that cron sees.](../images/scripting-logging/1796026156669-761391509.png)

*The trap turns a silent exit into a line that says exactly where and why.*

---

## 6. logger, journald and logrotate

On a systemd server, the journal is the natural place for errors. The `logger` command writes a message to the system log with a tag and a priority.

```bash
logger -t invoice-sync --id=$$ -p user.err -- "line 43 exited 22: curl to billing failed"
journalctl -t invoice-sync -p err --since yesterday
```

*`-t` sets the tag, `--id=$$` records the script's PID and `-p user.err` sets facility and priority.*

On an Ubuntu 24.04 server the journal shows it like this; your host name and PID will differ.

```plaintext
Nov 28 01:41:24 app-01 invoice-sync[48213]: line 43 exited 22: curl to billing failed
```

Now no one needs to know where the log file lives. `journalctl -t invoice-sync` works on every server, and log agents that ship the journal to a central platform pick it up for free. Add `|| true` after `logger` inside your function, because in a minimal container there is often no syslog socket and you do not want logging itself to kill the script.

#### Keeping the file small

A file that only grows will eventually fill the disk, which is a classic 2 AM incident in itself. Drop a rule into `/etc/logrotate.d/invoice-sync`.

```plaintext
/var/log/invoice-sync/*.log {
    daily
    rotate 14
    compress
    delaycompress
    missingok
    notifempty
    create 0640 deploy adm
}
```

*Rotate daily, keep 14 old files, gzip all but the newest old one, and skip empty files.*

```bash
sudo logrotate -d /etc/logrotate.d/invoice-sync
```

*`-d` is a dry run. It prints what would happen and changes nothing.*

Because the script opens the file fresh on every run, renaming it during rotation is safe. A long running daemon would need `copytruncate` or a signal instead.

---

## 7. Shanaya's Script, Fixed Properly

Here is the version of `invoice-sync.sh` that went to production. It combines everything above.

```bash
#!/usr/bin/env bash
set -Eeuo pipefail

readonly SCRIPT_NAME="invoice-sync"
readonly LOG_DIR="/var/log/invoice-sync"
readonly LOG_FILE="${LOG_DIR}/${SCRIPT_NAME}.log"
readonly OUTBOX="/data/invoices/outbox"
readonly API_URL="https://billing.internal.example/api/v1/invoices"
LOG_LEVEL="${LOG_LEVEL:-INFO}"

declare -A LEVELS=([DEBUG]=10 [INFO]=20 [WARN]=30 [ERROR]=40)

log() {
  local level="$1"
  shift
  if (( LEVELS[$level] < LEVELS[$LOG_LEVEL] )); then
    return 0
  fi
  local ts
  printf -v ts '%(%Y-%m-%dT%H:%M:%S%z)T' -1
  printf '%s %-5s [%s] %s\n' "$ts" "$level" "$$" "$*" >&2
  if [[ "$level" == "ERROR" ]]; then
    logger -t "$SCRIPT_NAME" --id=$$ -p user.err -- "$*" || true
  fi
}

on_error() {
  log ERROR "line $2 exited $1: $3"
}
trap 'on_error $? $LINENO "$BASH_COMMAND"' ERR

mkdir -p "$LOG_DIR"
exec > >(tee -a "$LOG_FILE") 2>&1

log INFO "run started host=$(hostname) level=${LOG_LEVEL}"
start=$SECONDS
mapfile -t invoices < <(find "$OUTBOX" -name '*.json' -mmin -1440)
log INFO "found ${#invoices[@]} invoices to send"

sent=0
for f in "${invoices[@]}"; do
  log DEBUG "sending ${f##*/}"
  curl -fsS --retry 3 -o /dev/null -H 'Content-Type: application/json' --data @"$f" "$API_URL"
  sent=$((sent + 1))
  if (( sent % 500 == 0 )); then
    log INFO "progress sent=${sent}"
  fi
done

log INFO "run finished sent=${sent} duration=$((SECONDS - start))s"
```

*Levels, ISO timestamps, PID, file capture, journald for errors and a trap that names the failing line.*

1. **Change the cron line:** `30 1 * * * /opt/scripts/invoice-sync.sh` with no `/dev/null` at the end. The script handles its own logging now.
2. **Create the directory once:** `sudo install -d -o deploy -g adm -m 0750 /var/log/invoice-sync`.
3. **Add the logrotate rule** and test it with `logrotate -d`.
4. **Run it by hand once** with `LOG_LEVEL=DEBUG` and read the file.
5. **Point the alert at the journal:** the log agent already ships it, so an alert on `invoice-sync` with priority err reaches Shanaya's phone.

Two weeks later billing had another bad deploy at 1:40 AM. This time the file told the whole story.

```plaintext
2026-12-12T01:30:02+0530 INFO  [51877] run started host=app-01 level=INFO
2026-12-12T01:30:03+0530 INFO  [51877] found 3188 invoices to send
2026-12-12T01:35:41+0530 INFO  [51877] progress sent=500
2026-12-12T01:41:06+0530 INFO  [51877] progress sent=1000
curl: (22) The requested URL returned error: 503
2026-12-12T01:41:24+0530 ERROR [51877] line 43 exited 22: curl -fsS --retry 3 -o /dev/null -H 'Content-Type: application/json' --data @"$f" "$API_URL"
```

> 💡 **What changed**
> 
> The failure was the same kind as the first one. The difference was four lines of evidence: when the run started, how far it got, which line failed and what billing said. Shanaya read them at 7 AM, confirmed billing was healthy again and reran the script. All 3,188 invoices were out by 7:15, before a single customer called.

---

## 8. Common Myths

**✅ Pros**

- Reality: a dozen lines of bash give you timestamps, levels and an error trap.
- Reality: cron, CI and systemd only keep what your script writes somewhere useful.
- Reality: INFO lines at milestones are cheap; DEBUG stays off until you need it.
- Reality: logs are evidence, so they must avoid passwords and tokens entirely.

**❌ Cons**

- Myth: proper logging needs a framework, which bash does not have.
- Myth: cron keeps the output of every job somewhere for you.
- Myth: more log lines always means better debugging.
- Myth: logs are internal, so printing a token there is harmless.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Ending cron lines with > /dev/null 2>&1 | Failures vanish without a trace | Let the script log to a file or the journal |
| Time without date or zone | You cannot match lines to other systems | Use ISO 8601 with %z |
| Logging to stdout | Log lines corrupt data piped to the next tool | Send log lines to stderr |
| No logrotate rule | The log file fills the disk months later | Add a rotate and compress rule on day one |
| Logging secrets | Tokens end up in files and central platforms | Log the key name or the last 4 characters only |
| set -x left on in production | Huge noisy logs that also print secrets | Use LOG_LEVEL=DEBUG for detail instead |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you add logging to a bash script? | A log function with ISO time, level, PID, written to stderr |
| How do you capture output of every command into a file? | exec > >(tee -a file) 2>&1 near the top |
| How do you know which line failed? | trap ERR with $?, $LINENO and $BASH_COMMAND, plus set -E |
| Where should a cron script log? | A rotated file or journald via logger, never /dev/null |
| How do you stop logs filling the disk? | logrotate with rotate, compress and missingok |

#### A weak answer and a strong one

> I add echo statements and redirect the output of the script to a log file in cron.

> I give every script a log function that prints an ISO timestamp, level and PID to stderr, with LOG_LEVEL to switch DEBUG on. Near the top I use exec with tee so command errors land in the file too, and a trap on ERR logs the failing line and command. Errors also go to journald through logger, and a logrotate rule keeps the file small. That setup cut a three hour investigation down to a few minutes for an invoice job I ran.

The strong answer covers format, levels, capture, failure context and retention, then proves it with a real result.

---

## 11. Try This Today

You need a Linux machine with systemd: a Multipass VM, a free tier Ubuntu instance on AWS, or WSL with systemd enabled. It takes about 20 minutes.

- **Write:** a script with the levelled `log` function and the `exec` plus `tee` line, logging to `~/lab/run.log`.
- **Break it:** add `cp /nope /tmp/` near the end and add the ERR trap. Check that the file names the failing line.
- **Turn it up:** run it again with `LOG_LEVEL=DEBUG` and compare the files.
- **Use the journal:** call `logger -t mylab -p user.err "test failure"`, then read it with `journalctl -t mylab -p err`.

---

## 12. Key Takeaways

- A log line needs a timestamp with zone, a level, a run identifier and facts.
- Send log lines to stderr and keep stdout for data.
- exec with tee captures your lines and every command's errors in one file.
- trap ERR with set -E records the failing line, command and exit code.
- logger puts errors in journald, and logrotate keeps files from filling the disk.
- Next up is **Validation**, which shows how to check arguments, files and variables at the start of a script so it fails fast with a clear message instead of halfway through a run.
