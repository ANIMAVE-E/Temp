# File Monitoring

*Scripting › Real-World Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-file-monitoring

Pihu worked as a DevOps engineer at a logistics startup in Pune. Every few minutes, a courier partner pushed a CSV of new orders into `/data/incoming` on an Ubuntu server over SFTP. A cron job ran every 15 minutes, imported whatever files it found and moved them to `/data/processed`. It worked well enough for a year, so nobody looked at it closely.

Then came the Diwali sale. Files arrived every two minutes, and orders waited up to 15 minutes before anyone could pack them, so about 1,800 parcels missed the same day pickup. Worse, one 9,000 row file was still uploading when cron fired. The script imported the first 2,300 rows, moved the file away, and the partner's upload finished into a folder nobody read. The missing 6,700 orders surfaced only when angry customers started calling the support line the next morning.

Pihu did not need a bigger server or a faster cron. Pihu needed the server to say "a complete file just arrived" the moment it happened. That is what file monitoring is about, and by the end of this topic you will build exactly that watcher.

![Map of this topic. A black header node File Monitoring points to six parts. Polling vs events, two ways to notice change. tail -F for logs, follow lines as they land. inotifywait, the kernel sends the events. Checksum baselines, catch silent config edits. Watcher as a service, systemd keeps it running. And interview questions, what they really ask.](../images/scripting-file-monitoring/1796025917324-672929402.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What File Monitoring Means

> 💡 **In one line**
> 
> File monitoring is having a script notice when a file or folder is created, changed, moved or deleted, and then react to it automatically, either by checking on a timer (polling) or by receiving events from the Linux kernel.

DevOps engineers watch files for three common reasons. New files arrive and must be processed, like Pihu's order CSVs. Log files grow and certain lines need an alert. Important configuration files must not change without anyone knowing. Each reason has a tool that fits it best.

| Approach | Tool | Best for | Weak spot |
|---|---|---|---|
| Polling on a timer | cron with find, stat, ls | Simple checks every few minutes | Delay between checks, can catch half written files |
| Kernel events | inotifywait (inotify-tools) | Reacting the moment a file lands | Local file systems only, needs a running process |
| Path triggers | systemd .path units | Starting a service when a path changes | Less control over each single event |
| Following a log | tail -F with grep | Alerting on new log lines | Only sees lines written while it runs |
| Checksum baselines | sha256sum -c | Detecting changed config files | Tells you what changed, not who changed it |
| Audit rules | auditd with auditctl -w | Recording who touched a file | Needs root and produces a lot of data |

---

## 2. inotifywait: Let the Kernel Tell You

Linux has a kernel feature called **inotify**. A program registers a watch on a file or directory, and the kernel puts an event in a queue every time something happens there. No polling, no wasted CPU. The easiest way to use it from a shell is `inotifywait`, from the `inotify-tools` package.

```bash
sudo apt install -y inotify-tools
inotifywait -m -e create,modify,close_write,moved_to /data/incoming
```

*`-m` keeps watching forever instead of exiting after the first event. `-e` lists the events you care about.*

Pihu ran this in one terminal and uploaded a test file from another. On an Ubuntu 24.04 server the output looks like this; your file names will differ.

```plaintext
Setting up watches.
Watches established.
/data/incoming/ CREATE orders_20261128_1400.csv
/data/incoming/ MODIFY orders_20261128_1400.csv
/data/incoming/ MODIFY orders_20261128_1400.csv
/data/incoming/ CLOSE_WRITE,CLOSE orders_20261128_1400.csv
```

Read that output carefully, because it explains the Diwali bug. `CREATE` fires the instant the file appears, while it is still empty. `MODIFY` fires on every chunk written. Only `CLOSE_WRITE` means the writer has closed the file, so the content is complete.

![How an inotify event reaches a script, from top to bottom. An SFTP upload writes orders.csv. The kernel file layer sees the write and the close, highlighted in yellow. The inotify queue holds a CLOSE_WRITE event, also yellow. inotifywait with -m prints the full path. Finally the watcher loop imports the file in seconds, shown as the black outcome node.](../images/scripting-file-monitoring/1796025918255-792323908.png)

*The kernel pushes events to inotifywait, so nothing has to check the folder on a timer.*

#### The events you will actually use

| Event | Fires when | Use it for |
|---|---|---|
| create | A file or folder appears | Rarely on its own, the file may be empty |
| modify | Data is written | Watching a file that grows |
| close_write | A file opened for writing is closed | Processing a fully written file |
| moved_to | A file is renamed or moved into the folder | Uploads that write a temp name then rename |
| delete | A file is removed | Alerting when something important vanishes |
| attrib | Permissions, owner or timestamps change | Spotting chmod or chown on sensitive files |

Many SFTP clients and tools like `rsync` write to a temporary name first and rename at the end. That rename shows up as `moved_to`, not `close_write`, so a solid watcher listens for both.

---

## 3. A Watcher Script for Incoming Files

Two more flags make the output easy to script. `-q` hides the "Setting up watches" lines, and `--format '%w%f'` prints only the full path, where `%w` is the watched directory and `%f` is the file name.

```bash
#!/usr/bin/env bash
set -euo pipefail

WATCH_DIR="/data/incoming"
DONE_DIR="/data/processed"
LOG="/var/log/order-watch.log"

inotifywait -m -q -e close_write -e moved_to --format '%w%f' "$WATCH_DIR" |
while IFS= read -r file; do
  case "$file" in
    *.csv) ;;
    *) continue ;;
  esac
  rows=$(( $(wc -l < "$file") - 1 ))
  if /opt/orders/bin/import-orders "$file"; then
    mv "$file" "$DONE_DIR/"
    echo "$(date '+%F %T') imported $rows rows from $(basename "$file")" >> "$LOG"
  else
    echo "$(date '+%F %T') FAILED $(basename "$file")" >> "$LOG"
  fi
done
```

*/usr/local/bin/order-watch.sh: wait for complete CSV files and import each one once. This passes shellcheck cleanly.*

- **inotifywait ... | while read:** inotifywait prints one line per event and the loop handles each line as it arrives.
- **IFS= read -r:** keeps spaces and backslashes in file names exactly as they are.
- **case "$file":** ignores anything that is not a CSV, such as `.part` or `.tmp` files from half finished uploads.
- **wc -l minus 1:** counts data rows, skipping the header line, so the log shows how many orders came in.
- **if import ... else:** only moves the file when the import succeeds. A failed file stays in place for a retry.

![Decision flow for each event, from top to bottom. An event line arrives with the path /data/incoming/orders.csv. A yellow check asks whether the name ends in .csv using a case statement. If no, a grey node says skip it, for .part and .tmp files. If yes, run import-orders to load rows into the database. On exit 0, a black outcome node says move to processed and log the row count. On a non zero exit, log FAILED and the file stays for a retry.](../images/scripting-file-monitoring/1796025919026-442373405.png)

*Every event goes through the same small decision, so a bad file never disappears quietly.*

---

## 4. Keeping the Watcher Alive with systemd

A watcher started in a terminal dies when you log out. On a real server it runs as a systemd service, so it starts at boot and restarts if it crashes.

```plaintext
[Unit]
Description=Import partner order files as they arrive
After=network-online.target
Wants=network-online.target

[Service]
ExecStart=/usr/local/bin/order-watch.sh
Restart=always
RestartSec=5
User=orders

[Install]
WantedBy=multi-user.target
```

*/etc/systemd/system/order-watch.service*

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now order-watch.service
systemctl status order-watch.service --no-pager
```

```plaintext
● order-watch.service - Import partner order files as they arrive
     Loaded: loaded (/etc/systemd/system/order-watch.service; enabled; preset: enabled)
     Active: active (running) since Sat 2026-11-28 14:05:12 IST; 4s ago
   Main PID: 48211 (order-watch.sh)
      Tasks: 3 (limit: 4598)
     Memory: 1.9M
        CPU: 21ms
```

#### systemd path units: no script needed

For simpler jobs, systemd can watch a path itself. A `.path` unit starts the service with the same name whenever the path changes. Here it tests and reloads nginx each time someone edits a file in `/etc/nginx/conf.d`.

```plaintext
[Unit]
Description=Watch nginx config

[Path]
PathChanged=/etc/nginx/conf.d

[Install]
WantedBy=multi-user.target
```

*/etc/systemd/system/nginx-reload.path*

```plaintext
[Unit]
Description=Test and reload nginx

[Service]
Type=oneshot
ExecStart=/usr/sbin/nginx -t
ExecStart=/usr/bin/systemctl reload nginx
```

*/etc/systemd/system/nginx-reload.service. If nginx -t fails, the reload never runs.*

`PathChanged=` fires when a file open for writing is closed, much like `close_write`. `PathModified=` also fires on every single write. You enable the `.path` unit, not the service: `sudo systemctl enable --now nginx-reload.path`.

---

## 5. Following Logs with tail -F

For log files, the question is not "did the file change" but "did a bad line appear". `tail -F` follows a file by name and keeps going even when logrotate replaces it, which plain `tail -f` does not.

```bash
tail -F /var/log/nginx/error.log | grep --line-buffered -E 'upstream timed out|connect\(\) failed'
```

*`--line-buffered` makes grep print each match immediately instead of waiting to fill a buffer.*

On a busy nginx server the matching lines look like this:

```plaintext
2026/11/28 14:02:11 [error] 1187#1187: *48213 upstream timed out (110: Connection timed out) while reading response header from upstream, client: 10.0.4.17, server: api.example.in, request: "GET /v1/orders HTTP/1.1", upstream: "http://127.0.0.1:8080/v1/orders", host: "api.example.in"
```

You can pipe those matches into another `while read` loop that posts to a chat webhook. Keep it to quick alerts on one server. For many servers, ship logs to a proper system like Loki, Elasticsearch or CloudWatch Logs and alert there.

---

## 6. Spotting Unexpected Changes with Checksums

Some files should almost never change: `/etc/ssh/sshd_config`, `/etc/sudoers`, your nginx config. A checksum baseline catches any edit, even one made while no watcher was running.

```bash
sudo mkdir -p /var/lib/filewatch
sudo sha256sum /etc/ssh/sshd_config /etc/sudoers /etc/nginx/nginx.conf | sudo tee /var/lib/filewatch/baseline.sha256 >/dev/null
sudo sha256sum -c --quiet /var/lib/filewatch/baseline.sha256
```

*Save a baseline once, then check against it. `--quiet` prints only files that fail.*

After someone quietly enabled password logins over SSH, the check printed this:

```plaintext
/etc/ssh/sshd_config: FAILED
sha256sum: WARNING: 1 computed checksum did NOT match
```

```bash
#!/usr/bin/env bash
set -uo pipefail

BASELINE="/var/lib/filewatch/baseline.sha256"

if ! changed=$(sha256sum -c --quiet "$BASELINE" 2>/dev/null); then
  echo "Config drift on $(hostname): $changed" | logger -t filewatch -p auth.warning
fi
```

*/usr/local/bin/check-config.sh, run by cron every 10 minutes as root. It writes a warning to the system log, where your log shipper can alert on it.*

> **Note**
> 
> A checksum tells you *what* changed. To learn *who* changed it, add an audit rule such as `sudo auditctl -w /etc/ssh/sshd_config -p wa -k sshd_watch` and search with `sudo ausearch -k sshd_watch`. Remember to update the baseline after every planned change, or the alert becomes noise.

---

## 7. Pihu's Import, Fixed Properly

Back to the Diwali problem. Here is the order Pihu followed to replace the 15 minute cron job in one afternoon.

1. **Watch first, change nothing:** ran `inotifywait -m /data/incoming` during real uploads and saw the partner's client write `.part` files and then rename them, which arrive as `MOVED_TO`.
2. **Write the script:** listened for `close_write` and `moved_to`, skipped non CSV names and moved files only after a successful import.
3. **Check it:** ran `shellcheck` and tested with a 9,000 row file uploaded slowly with `pv` to simulate a slow link.
4. **Run it as a service:** added the systemd unit with `Restart=always`.
5. **Keep a safety net:** changed cron to run hourly and only pick up CSV files older than 10 minutes with `find /data/incoming -name '*.csv' -mmin +10`, in case the watcher was down.
6. **Remove the old job:** deleted the 15 minute cron entry once a full day of logs looked right.

The next morning `/var/log/order-watch.log` showed files imported within two seconds of landing:

```plaintext
2026-11-29 09:14:02 imported 412 rows from orders_20261129_0914.csv
2026-11-29 09:16:03 imported 388 rows from orders_20261129_0916.csv
2026-11-29 09:18:01 imported 9000 rows from orders_20261129_0918.csv
```

> 💡 **Why it worked**
> 
> The fix was not running cron more often. It was waiting for the right signal. CREATE says a file exists, CLOSE_WRITE and MOVED_TO say it is finished. Picking the right event removed both the delay and the half file bug, and the slow cron sweep covers the rare moment the watcher is down.

---

## 8. Common Myths

**✅ Pros**

- Reality: inotify events cost almost nothing, while polling every few seconds wastes CPU and still misses timing.
- Reality: CREATE fires on an empty file; wait for CLOSE_WRITE or MOVED_TO before reading it.
- Reality: inotify sees only changes made through the local kernel, so edits from another NFS client are invisible.
- Reality: event watchers need a fallback sweep, because events that happen while the watcher is down are lost.

**❌ Cons**

- Myth: a cron job every minute is just as good as an event watcher.
- Myth: when a file appears, it is ready to process.
- Myth: inotify works the same on every mount, including NFS shares.
- Myth: once the watcher runs, you never need a backup check.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Triggering on create | The script reads an empty or half written file | Use close_write and moved_to |
| Using tail -f on rotated logs | The watch stays on the old file after rotation | Use tail -F, which follows by name |
| Forgetting --line-buffered on grep | Alerts arrive minutes late in big batches | Add --line-buffered in pipelines |
| Watching a huge tree with -r | Hits the max_user_watches limit and some folders are not watched | Watch only the folders you need, or raise fs.inotify.max_user_watches |
| Running the watcher in a terminal | It dies at logout and nobody notices | Run it as a systemd service with Restart=always |

If you do hit the watch limit, you can raise it with `sudo sysctl fs.inotify.max_user_watches=524288`, which prints `fs.inotify.max_user_watches = 524288`. Put the same line in a file under `/etc/sysctl.d/` to keep it after a reboot.

---

## 10. Interview Questions on This Topic

File monitoring questions usually appear as scripting or troubleshooting scenarios.

| Question | What a strong answer includes |
|---|---|
| How would you process files as soon as they arrive? | inotifywait -m with close_write and moved_to, a while read loop, run under systemd |
| Polling or inotify? | inotify for instant and cheap reaction on local disks, polling for NFS or as a fallback |
| tail -f vs tail -F? | -F follows the file name and retries after rotation, -f keeps the old file handle |
| How do you detect config tampering? | sha256sum baselines or AIDE for what changed, auditd rules for who changed it |
| Your watcher missed files overnight. Why? | Process was down, watch limit hit, NFS mount, or the script failed and exited |

#### A weak answer and a strong one

> I would write a cron job that checks the folder every minute and processes any new files.

> I would use inotifywait in monitor mode on the folder, listening for close_write and moved_to so I only read finished files, and feed the paths into a while read loop. It runs as a systemd service with Restart=always, and an hourly cron sweep picks up anything older than ten minutes in case events were lost. On a past project this cut order import delay from 15 minutes to about 2 seconds.

The strong answer names the exact events and explains why, plans for failure and ends with a measured result.

---

## 11. Try This Today

You need any Ubuntu machine: WSL, a Multipass VM or a free tier cloud instance. It takes about 20 minutes.

- **Install:** `sudo apt install -y inotify-tools` and create a folder with `mkdir -p ~/inbox`.
- **Watch:** in one terminal, run `inotifywait -m ~/inbox` with no `-e` so you see every event.
- **Trigger:** in a second terminal, try `echo hi > ~/inbox/a.txt`, then `cp /etc/hosts ~/inbox/`, then `mv ~/inbox/a.txt ~/inbox/b.txt`. Note which events each one produces.
- **Script it:** adapt the watcher script to print "ready: FILE" only on close_write and moved_to, then run it under `shellcheck`.
- **Baseline:** save a sha256sum of `/etc/hosts`, edit the file, and watch `sha256sum -c --quiet` report FAILED.

---

## 12. Key Takeaways

- File monitoring means reacting to file changes, either by polling on a timer or by receiving kernel events.
- inotifywait from inotify-tools gives your scripts kernel events; use -m, -q and --format '%w%f' to make them easy to read.
- Act on close_write and moved_to, never on create, so you only touch complete files.
- Run watchers under systemd with Restart=always, and keep a slow cron sweep as a safety net.
- Use tail -F with grep --line-buffered for log alerts, and sha256sum baselines plus auditd for config changes.
- Next up is **Disk Usage Monitoring**, which shows how to script checks with df and du that warn you before a disk fills up.
