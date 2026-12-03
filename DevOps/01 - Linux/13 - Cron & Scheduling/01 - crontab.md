# crontab

*Linux › Cron & Scheduling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-crontab

Sakshi was the only DevOps engineer at an edtech startup in Hyderabad with about 1.2 lakh students. The main PostgreSQL database, 38 GB of courses, quiz results and payments, lived on one EC2 server. In week one Sakshi wrote a neat backup script: dump the database, compress it, upload it to S3. Run by hand it worked every time, so it went into the crontab for 1:30 AM every night, and everyone moved on.

Eleven days later a teacher deleted a batch of 4,000 quiz results by mistake and asked for a restore. Sakshi opened the S3 bucket and found nothing newer than the day the cron job was added. The dumps were piling up on the server's own disk, now 94% full, but not one had reached S3. The script had failed every single night with an error nobody saw. The restore worked from a local file, by luck. The CTO asked one question in the review: how will we know next time? That question is what this lesson answers.

![Map of this topic. A black header node, crontab, points to six parts. What crontab is, a schedule per user. The cron environment, why jobs fail silently. The crontab command, edit, list and remove. Logs and output, proof that a job ran. Where jobs live, the spool, /etc/cron.d and the daily folder. Interview questions, what they really ask.](../images/linux-crontab/1796022027609-141293311.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What crontab Actually Is

> 💡 **In one line**
> 
> A crontab is a per user table of scheduled commands, and the `crontab` command is how you safely edit it, while the `cron` daemon reads these tables every minute and runs whatever is due.

Three names get mixed up, so separate them early.

- **cron:** the background service. On Ubuntu and Debian it is the `cron` package and unit; on RHEL, Rocky and Amazon Linux it is `cronie`, and the unit is `crond`.
- **A crontab:** a text file with one job per line: when to run, and what to run.
- **The crontab command:** the tool that opens, checks and installs your crontab. You never edit the stored file directly.

DevOps engineers use cron for backups, log cleanup, certificate renewal checks, report emails and small sync jobs. It is old, boring and on almost every server, which is exactly why it is worth knowing well.

---

## 2. How cron Runs a Job

![How cron runs a job, in two rows. First row: the cron daemon wakes every minute, reads crontabs from the spool, /etc/crontab and /etc/cron.d, then checks whether the time matches the five fields, highlighted in yellow. Second row: it runs /bin/sh with a tiny environment, highlighted in yellow, sends output to mail or your log file, then writes a CRON CMD line to syslog, shown in black.](../images/linux-crontab/1796022028316-115109271.png)

*cron does not care whether you are logged in. It just checks the clock every minute.*

Every minute the daemon checks all crontabs. When a line's time matches, cron starts `/bin/sh` as that user and passes it the command. Whatever the command prints is captured and, by default, mailed to the user. If the server has no mail system, the output is thrown away. That last detail is exactly what hid Sakshi's error.

---

## 3. The crontab Command

```bash
crontab -l
crontab -e
crontab -r
sudo crontab -u deploy -l
```

*`-l` lists your crontab, `-e` edits it, `-r` removes it, and `-u` lets root work on another user's crontab.*

On a fresh Ubuntu 24.04 server, the first two commands look like this for a new user.

```plaintext
no crontab for sakshi

no crontab for sakshi - using an empty one

Select an editor.  To change later, run 'select-editor'.
  1. /bin/nano        <---- easiest
  2. /usr/bin/vim.basic
  3. /bin/ed

Choose 1-3 [1]: 1
crontab: installing new crontab
```

When you save and quit, `crontab` checks the file and installs it. A broken line is rejected with an error and a chance to fix it, which is the main reason to use `crontab -e` instead of editing files by hand.

> **Note**
> 
> `crontab -r` deletes your whole crontab with no confirmation, and the r key sits right next to e. Keep a copy with `crontab -l > ~/crontab.bak`, keep the real version in Git, and restore with `crontab ~/crontab.bak`.

---

## 4. Inside a crontab File

Each job line has five time fields followed by the command. The next lesson covers the syntax in depth; for now, `30 1 * * *` means minute 30 of hour 1, every day. Lines can also set variables that apply to the jobs below them.

```plaintext
SHELL=/bin/bash
PATH=/usr/local/bin:/usr/bin:/bin
MAILTO=""

30 1 * * * /opt/scripts/db-backup.sh >> /var/log/db-backup/backup.log 2>&1
0 */6 * * * /usr/bin/find /tmp/uploads -type f -mmin +360 -delete
```

*A user crontab. MAILTO="" turns mail off, so output must be redirected to a log file instead.*

- **SHELL:** the shell cron uses for commands. The default is `/bin/sh`, which is dash on Ubuntu, not bash.
- **PATH:** where commands are searched for. Setting it here avoids the most common cron failure.
- **MAILTO:** who receives the output by mail. An empty value disables mail.
- **>> file 2>&1:** appends both normal output and errors to a log file you can actually read.

---

## 5. Where cron Jobs Live

Personal crontabs are only one of several places cron reads. The system ones include an extra field: the user to run as.

| Location | Who edits it | User field? | Typical use |
|---|---|---|---|
| /var/spool/cron/crontabs/USER (Debian, Ubuntu) | crontab -e | No | Personal or app user jobs |
| /var/spool/cron/USER (RHEL family) | crontab -e | No | Same, different path |
| /etc/crontab | root, by hand | Yes | Runs the hourly, daily, weekly, monthly folders |
| /etc/cron.d/NAME | root, packages, Ansible | Yes | System jobs shipped as files |
| /etc/cron.daily/ and friends | root | Not a crontab | Plain executable scripts |

![Choosing where a job goes. A black header node asks where a job goes, with three options. crontab -e, highlighted in yellow, for personal jobs with no user field. An /etc/cron.d file for system jobs, which has a user field. /etc/cron.daily for a plain script run by run-parts.](../images/linux-crontab/1796022028996-609711247.png)

*Personal jobs use crontab -e. Anything you deploy with automation fits best as a file in /etc/cron.d.*

Here is the stock `/etc/crontab` on Ubuntu 24.04. Notice the sixth column, `root`, and the daily folder running at 6:25 AM server time unless anacron is installed to handle it.

```plaintext
17 *	* * *	root	cd / && run-parts --report /etc/cron.hourly
25 6	* * *	root	test -x /usr/sbin/anacron || { cd / && run-parts --report /etc/cron.daily; }
47 6	* * 7	root	test -x /usr/sbin/anacron || { cd / && run-parts --report /etc/cron.weekly; }
52 6	1 * *	root	test -x /usr/sbin/anacron || { cd / && run-parts --report /etc/cron.monthly; }
```

Scripts in `/etc/cron.daily` must be executable, and on Debian and Ubuntu `run-parts` skips file names containing a dot, so `backup.sh` there is silently ignored while `backup` runs. Access to the crontab command itself can be limited with `/etc/cron.allow` and `/etc/cron.deny`.

---

## 6. The cron Environment Trap

A job that works in your terminal and fails in cron is the most common cron bug there is. Your terminal loaded `~/.bashrc`, your PATH and your shell. cron loads almost nothing. You can see exactly what a job gets with a one minute test job.

```plaintext
* * * * * env > /tmp/cron-env.txt
```

*Add this line with crontab -e, wait a minute, read the file, then remove the line.*

```plaintext
HOME=/home/sakshi
LOGNAME=sakshi
PATH=/usr/bin:/bin
LANG=C.UTF-8
SHELL=/bin/sh
PWD=/home/sakshi
```

That is from an Ubuntu 24.04 server; your list may differ slightly. The PATH has only `/usr/bin` and `/bin`. The AWS CLI version 2 installs to `/usr/local/bin/aws`, so Sakshi's upload line failed with *aws: command not found* every night, while `pg_dump` in `/usr/bin` worked fine. That is why dumps piled up locally and never reached S3.

- **Use full paths:** for commands and files, or set PATH at the top of the crontab.
- **Escape percent signs:** cron turns an unescaped `%` into a newline, so `date +%F` must be written `date +\%F` inside a crontab line. Inside a script file it is fine.
- **Do not rely on your profile:** variables from `~/.bashrc` do not exist in cron.

---

## 7. Logs and Output

cron writes one line to the system log each time it starts a job. On Ubuntu with rsyslog you can read it from `/var/log/syslog`; the journal works everywhere.

```bash
grep CRON /var/log/syslog | tail -3
journalctl -u cron --since today
```

*On RHEL family systems use `journalctl -u crond` or `/var/log/cron`.*

```plaintext
2026-11-12T01:30:01.284113+05:30 db-01 CRON[48211]: (sakshi) CMD (/opt/scripts/db-backup.sh)
2026-11-12T01:30:04.917305+05:30 db-01 CRON[48210]: (CRON) info (No MTA installed, discarding output)
2026-11-12T01:31:01.002871+05:30 db-01 CRON[48240]: (root) CMD (/usr/local/bin/node-exporter-textfile.sh)
```

That second line was the whole story. The job ran, printed an error, and cron had nowhere to send it. The CMD line only proves the job *started*; it says nothing about whether it succeeded. Success has to come from your own log file and exit codes.

---

## 8. Sakshi's Backup, Done Properly

The fixed script uses full paths, stops on the first error, and pings a heartbeat monitor only when everything worked.

```bash
#!/usr/bin/env bash
set -euo pipefail

STAMP=$(date +%Y-%m-%d_%H%M)
DIR=/var/backups/postgres
DUMP="$DIR/orders_$STAMP.sql.gz"

/usr/bin/pg_dump --dbname=orders | /usr/bin/gzip > "$DUMP"
/usr/local/bin/aws s3 cp "$DUMP" s3://edu-db-backups/orders/ --only-show-errors
/usr/bin/find "$DIR" -name '*.sql.gz' -mtime +3 -delete
/usr/bin/curl -fsS -m 10 --retry 3 "$HEARTBEAT_URL" > /dev/null
echo "$(date -Is) backup ok $(du -h "$DUMP" | cut -f1)"
```

*/opt/scripts/db-backup.sh. `set -euo pipefail` makes any failing step stop the script, so the heartbeat is never sent for a bad run.*

```plaintext
MAILTO=""
HEARTBEAT_URL=https://hc-ping.com/your-check-uuid
30 1 * * * /usr/bin/flock -n /tmp/db-backup.lock /opt/scripts/db-backup.sh >> /var/log/db-backup/backup.log 2>&1
```

*The crontab entry. `flock -n` skips a run if yesterday's is somehow still going.*

The log now shows one line per night, and the heartbeat service (Healthchecks.io in Sakshi's case, any similar monitor works) alerts on Slack if no ping arrives by 3 AM.

```plaintext
2026-11-23T01:34:12+05:30 backup ok 6.1G
2026-11-24T01:34:40+05:30 backup ok 6.1G
2026-11-25T01:34:27+05:30 backup ok 6.2G
```

1. Run the script by hand as the same user cron will use: `sudo -u sakshi /opt/scripts/db-backup.sh`.
2. Install the crontab entry with `crontab -e` and save a copy in Git.
3. Watch the syslog CMD line appear at the scheduled time.
4. Read your own log file and confirm the success line.
5. Break it on purpose once, for example a wrong bucket name, and confirm the alert fires.

> 💡 **What changed**
> 
> The schedule never changed. What changed is that the job now proves it worked: errors land in a log, a failure stops the script, and silence triggers an alert instead of looking like success.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a CMD line in syslog only means the job started, not that it worked.
- Reality: cron runs with a tiny PATH and /bin/sh, not your login shell.
- Reality: cron is still everywhere, and systemd timers or Kubernetes CronJobs build on the same idea.

**❌ Cons**

- Myth: if cron ran the job, the job succeeded.
- Myth: a script that works in my terminal will work in cron.
- Myth: cron is outdated and nobody uses it any more.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Relying on your terminal PATH | command not found every night | Full paths or a PATH line in the crontab |
| No output redirection | Errors vanish when no mail system exists | Append to a log with >> file 2>&1 |
| Typing crontab -r for -e | Whole crontab deleted with no prompt | Keep the crontab in Git and use crontab -l backups |
| Unescaped % in a job line | Command is cut off at the percent sign | Escape it as \% or move logic into a script |
| Script with a dot in cron.daily | run-parts silently skips it | Name it without an extension and chmod +x |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| A script works by hand but not in cron. Why? | Minimal PATH, /bin/sh instead of bash, no profile, unescaped %, different user |
| Where are crontabs stored? | User spool path, /etc/crontab and /etc/cron.d with a user field, the daily folders |
| How do you know a cron job succeeded? | Own log file, exit codes, heartbeat monitoring; syslog only proves it started |
| How do you stop two runs overlapping? | flock -n with a lock file, or a timer with built in overlap handling |
| cron or systemd timer? | Timers add logging per run, dependencies and catch up with Persistent=true |

#### A weak answer and a strong one

> I would put the script in crontab -e and check that it runs.

> I install it with crontab -e for the service user, use full paths because cron's PATH is just /usr/bin and /bin, redirect output to a log, and wrap it in flock so runs never overlap. Then I add a heartbeat ping at the end of a set -e script, so a silent failure becomes an alert. I learned that after backups failed quietly for eleven days because of a missing PATH entry.

The strong answer names the real failure modes and shows how the candidate would notice a broken job, which is what interviewers actually care about.

---

## 11. Try This Today

Any Ubuntu VM, WSL or a free tier EC2 instance works.

- **See the environment:** add the `env > /tmp/cron-env.txt` job, read the file after a minute, then delete the line.
- **Break it:** schedule a job that calls a command from `/usr/local/bin` without a full path, and find the failure in `journalctl -u cron`.
- **Fix it:** set PATH in the crontab, redirect output to `~/cron-test.log`, and confirm the success line.
- **Protect it:** save `crontab -l` to a file and practise restoring it with `crontab file`.

---

## 12. Key Takeaways

- cron is the daemon, a crontab is the table of jobs, and crontab -e is the safe way to edit it.
- System crontabs in /etc/crontab and /etc/cron.d have a user field; personal crontabs do not.
- cron runs jobs with /bin/sh and a PATH of /usr/bin:/bin, so use full paths.
- Redirect output to a log; without a mail system, cron throws it away.
- A CMD line proves a start, not a success; add a heartbeat so silence means trouble.
- Next up is **Cron Syntax**, which explains the five time fields, ranges, steps and special strings so every schedule means exactly what you intend.
