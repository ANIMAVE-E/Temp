# Writing Files

*Scripting › Files & Text Processing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-writing-files

Nitya was a DevOps engineer at a grocery delivery startup in Pune. Every 5 minutes a cron job on the shared storage server pulled the latest prices from the pricing service and saved them as `/srv/shop/prices.json`. Eighteen app servers read that file to show prices for about 4,200 products. The script was one line long, and it had worked for eight months.

Then on a Saturday evening at 7:40 PM, right in the dinner rush, the pricing service slowed down and the request timed out. Within a minute the app showed every single product as unavailable. Support got 600 complaints, and by the time someone found the problem 11 minutes later the team estimated about ₹3 lakh in lost orders. The file was still there, but `ls -l` showed its size as **0 bytes**. The download had failed, yet the old prices were gone.

Nobody had deleted anything on purpose. The one line script had done exactly what it was written to do. This lesson is about how scripts write files, and how to write them so a failure leaves the old file untouched.

![Map of this topic. A black header node, Writing Files, points to six parts in a dashed box. Redirects, the greater than, double greater than, 2 greater than ampersand 1 and ampersand greater than operators. Safe writes, mktemp, validate and mv. Building content, printf and here documents. Writing at work, Nitya's empty price file. Root owned files, sudo tee and noclobber. And interview questions, what they really ask.](../images/scripting-writing-files/1796027267729-546303730.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Writing a File Means in a Script

> 💡 **In one line**
> 
> Writing a file in a script means sending a command's output into a file with a redirect like `>` or `>>`, a tool like `tee`, or a here document, and doing it so other programs never read a missing, empty or half written file.

Scripts write files constantly: config files for nginx, lists of servers, JSON exports, reports, lock files and logs. Most of the time a single `>` is enough. The trouble starts when another program reads the file while your script is writing it, or when the command producing the data fails halfway.

So there are two skills here. The first is knowing the operators and what each one does to the file. The second is knowing when a plain redirect is not safe enough.

---

## 2. Redirects: Overwrite, Append and Errors

Every process starts with three open streams: standard input (file descriptor 0), standard output (1) and standard error (2). A redirect tells the shell where to send them.

| Operator | What it does | Typical use |
|---|---|---|
| `cmd > file` | Creates the file, or empties it first, then writes stdout | Generating a fresh config or report |
| `cmd >> file` | Creates the file if needed and adds to the end | Log lines, audit trails |
| `cmd 2> err.log` | Sends only stderr to the file | Keeping errors apart from output |
| `cmd > out.log 2>&1` | Sends stdout to the file, then stderr to the same place | Cron jobs, full run logs |
| `cmd &> out.log` | Bash shortcut for the line above | Same, in bash only |
| `cmd > /dev/null` | Throws stdout away | Silencing noisy commands |
| `: > file` | Empties the file without deleting it | Clearing a log a process still holds open |

The key fact for Nitya's incident: with `>`, **the shell opens and truncates the file before the command even starts**. If the command then fails, the file stays empty.

![What happens with a plain redirect, top to bottom. You run curl URL greater than prices.json. The shell opens the file first and truncates it to 0 bytes, shown in yellow. curl starts and writes to standard output. The API times out and curl exits with code 28. prices.json is empty and the old data is already gone, shown in black.](../images/scripting-writing-files/1796027268767-414641267.png)

*The file is emptied before curl sends a single byte.*

#### Order matters with 2>&1

`2>&1` means "point stderr wherever stdout points right now". The shell reads redirects from left to right, so these two lines are different.

```bash
./sync.sh > run.log 2>&1
./sync.sh 2>&1 > run.log
```

*The first line puts both streams in the file. The second sends stderr to the terminal, because stdout still pointed there when 2>&1 was read.*

---

## 3. Building Content: printf and Here Documents

For single lines, prefer `printf` over `echo`. `echo` behaves differently across shells with `-n`, `-e` and backslashes, while `printf` always does what the format says.

```bash
printf '%s\n' "$host" >> servers.txt
printf '%s,%s,%d\n' "$today" "$region" "$orders" >> daily.csv
```

*`%s` prints a string, `%d` a whole number and `\n` the newline.*

For multi line files such as configs, use a **here document**. Everything between `<<EOF` and the closing `EOF` becomes the input of `cat`, and the redirect writes it to the file.

```bash
app_port=8080
cat > /etc/nginx/conf.d/shop.conf <<EOF
upstream shop_app {
    server 127.0.0.1:${app_port};
}
server {
    listen 80;
    location / {
        proxy_pass http://shop_app;
    }
}
EOF
```

*With a plain `EOF`, bash expands variables such as `${app_port}` inside the text.*

When the text itself contains `$` signs that must stay as they are, such as nginx variables, quote the delimiter. Bash then writes everything literally.

```bash
cat > snippet.conf <<'EOF'
proxy_set_header X-Real-IP $remote_addr;
proxy_set_header Host $host;
EOF
```

*With `'EOF'` in quotes, `$remote_addr` and `$host` reach the file untouched.*

- **`<<EOF`:** variables and `$(command)` are expanded.
- **`<<'EOF'`:** nothing is expanded. Safest for configs and scripts.
- **`<<-EOF`:** removes leading tab characters, not spaces, so the block can be indented inside a function.

---

## 4. Writing Root Owned Files with sudo tee

A classic first week mistake looks like this.

```bash
sudo echo 'vm.swappiness=10' > /etc/sysctl.d/99-app.conf
```

```plaintext
bash: /etc/sysctl.d/99-app.conf: Permission denied
```

`sudo` only runs `echo` as root. The redirect belongs to your own shell, which runs as your normal user and cannot open a file in `/etc`. ShellCheck flags this exact line as SC2024. The fix is `tee`, which reads its input and writes it to a file. Run `tee` itself with `sudo`.

```bash
echo 'vm.swappiness=10' | sudo tee /etc/sysctl.d/99-app.conf > /dev/null
echo '192.168.10.25 db01' | sudo tee -a /etc/hosts > /dev/null
```

*`tee` overwrites by default, `tee -a` appends. The `> /dev/null` stops it from echoing the text back to your terminal.*

`tee` is also handy without `sudo`, when you want to watch output and keep a copy: `./deploy.sh 2>&1 | tee deploy.log`.

---

## 5. Protecting Files from Accidents

#### noclobber

Typing `>` when you meant `>>` wipes a file. Bash can refuse to overwrite existing files with `set -o noclobber` (short form `set -C`).

```bash
set -o noclobber
echo 'new line' > audit.log
echo 'new line' >| audit.log
```

```plaintext
bash: audit.log: cannot overwrite existing file
```

*The first write is refused. The second uses `>|`, which overrides noclobber on purpose, and succeeds silently.*

#### Keep a file open with exec

A script that writes hundreds of log lines can open the file once and write through a numbered descriptor, instead of reopening it on every line.

```bash
exec 3>> /var/log/backup.log
printf '%s start\n' "$(date '+%F %T')" >&3
printf '%s done\n' "$(date '+%F %T')" >&3
exec 3>&-
```

*`exec 3>>` opens descriptor 3 for appending, `>&3` writes to it and `exec 3>&-` closes it.*

> **Note**
> 
> Writes to a file do not lock it. If two scripts append to the same file at once, short `printf` lines in append mode usually land whole, but large writes can interleave. Give each job its own log, or use `flock` when two jobs must share a file.

---

## 6. Atomic Writes: Temp File, Check, Rename

Here is the idea that fixes Nitya's problem. Never write straight into the file other programs read. Write somewhere else in the **same folder**, check the result, then rename it over the real file.

![The safe write pattern in two rows. First row: mktemp creates a temp file in the same folder, the data is written into it with curl -o, then it is validated with size and JSON checks, shown in yellow. Second row: chmod 644 sets the mode on the temp file, mv renames it over the target as an atomic rename, shown in yellow, and readers see the old file or the new file, never half of one, shown in black.](../images/scripting-writing-files/1796027269734-960067043.png)

*If any step before mv fails, the real file is never touched.*

- **Why the same folder:** `mv` inside one file system is a single `rename` call, which the kernel does in one step. Across file systems, such as `/tmp` on a different disk, `mv` copies and deletes, and readers can see a partial file.
- **Why it works for readers:** a program that already opened the old file keeps reading the old data. Any new open gets the complete new file.
- **Why chmod:** `mktemp` creates files with mode `600`, readable only by the owner. Without `chmod 644`, the app user cannot read the new file after the rename.
- **Why trap:** if the script dies early, `trap 'rm -f "$tmp"' EXIT` removes the leftover temp file.

---

## 7. Nitya's Price Sync, Fixed Properly

This was the original cron script.

```bash
#!/usr/bin/env bash
curl -s https://pricing.internal.example/api/v2/export > /srv/shop/prices.json
echo "synced at $(date)" >> /var/log/prices-sync.log
```

Three problems hide in two lines. The redirect truncated the file before the download. `curl -s` without `-f` treats an HTTP 500 error page as success and saves it. And the log said "synced" even when nothing was synced. Here is the rewrite.

```bash
#!/usr/bin/env bash
set -euo pipefail

readonly URL="https://pricing.internal.example/api/v2/export"
readonly TARGET="/srv/shop/prices.json"
readonly LOG="/var/log/prices-sync.log"

log() {
  printf '%s %s\n' "$(date '+%F %T')" "$*" >> "$LOG"
}

tmp="$(mktemp "${TARGET}.XXXXXX")"
trap 'rm -f "$tmp"' EXIT

if ! curl -fsS --max-time 20 -o "$tmp" "$URL"; then
  log "download failed, keeping old prices"
  exit 1
fi

if ! jq -e '(.products | length) > 1000' "$tmp" > /dev/null; then
  log "bad or short JSON, keeping old prices"
  exit 1
fi

chmod 644 "$tmp"
mv -f "$tmp" "$TARGET"
log "prices updated: $(jq '.products | length' "$TARGET") products"
```

*ShellCheck reports no issues for this script.*

1. **Temp file next to the target:** `mktemp "${TARGET}.XXXXXX"` creates something like `prices.json.k3P9xa` in `/srv/shop`, so the final `mv` is a true rename.
2. **Download that fails loudly:** `-f` turns HTTP errors into a non zero exit, `-sS` hides the progress bar but still prints errors, and `--max-time 20` stops a hung request.
3. **Check the content:** `jq -e` exits non zero if the file is not JSON, is empty, or has 1,000 products or fewer. A healthy export has about 4,200.
4. **Fix the mode, then rename:** `chmod 644` and `mv -f` swap the file in one step.
5. **Log what really happened:** success and failure write different lines, each with a timestamp.

Two weeks later the pricing service timed out again during a sale. The cron mail showed the error from `curl`, and the log on the storage server looked like this:

```plaintext
curl: (28) Operation timed out after 20001 milliseconds with 0 bytes received
```

```plaintext
2026-11-21 20:05:02 prices updated: 4218 products
2026-11-21 20:10:22 download failed, keeping old prices
2026-11-21 20:15:02 prices updated: 4221 products
```

*Lines from `/var/log/prices-sync.log`. The 20:10 run failed and the shop kept the 20:05 prices.*

Customers saw prices that were five minutes old for one cycle. Nobody noticed, and nobody lost an order.

> 💡 **What changed**
> 
> Nitya did not add a database or a queue. The fix was a habit: never write straight into a file someone else reads. Write to a temp file in the same folder, prove it is good, then rename it into place.

---

## 8. Common Myths

**✅ Pros**

- Reality: > empties the file before the command runs, so a failed command leaves an empty file.
- Reality: sudo applies to the command only; the redirect runs as your own user.
- Reality: mv is atomic only inside one file system; across disks it copies and deletes.
- Reality: echo differs between shells with flags and backslashes; printf is predictable.

**❌ Cons**

- Myth: if a command fails, the file it was redirected into keeps its old content.
- Myth: sudo echo text > /etc/file writes the file as root.
- Myth: mv is always atomic, even from /tmp to another disk.
- Myth: echo and printf are interchangeable in scripts.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Redirecting a download straight into a live file | A failure leaves readers with an empty or partial file | Write to `mktemp`, validate, then `mv` |
| Using `>` instead of `>>` on a log | Months of history disappear | Use `>>` for logs, and `set -o noclobber` in risky scripts |
| `sudo echo ... > /etc/file` | Permission denied | `echo ... \| sudo tee /etc/file > /dev/null` |
| Unquoted `<<EOF` for nginx configs | `$host` and `$remote_addr` become empty | Quote the delimiter: `<<'EOF'` |
| Forgetting the mode after `mktemp` | The app cannot read the 600 file after the rename | `chmod 644` before `mv` |
| Deleting a log the app still writes to | Disk space is not freed | Empty it with `: > file` or rotate it |

---

## 10. Interview Questions on This Topic

Interviewers like this topic because one small operator decides whether a service stays up.

| Question | What a strong answer includes |
|---|---|
| Difference between `>` and `>>`? | Truncate and write versus append, and that truncation happens before the command runs |
| Why does `sudo echo x > /etc/f` fail? | The redirect runs in the caller's shell; use `sudo tee` |
| How do you update a config file safely? | Temp file in the same directory, validate, set mode, atomic `mv`, trap cleanup |
| What does `2>&1` do, and does order matter? | Duplicates stderr onto stdout; redirects apply left to right |
| Quoted versus unquoted here document delimiter? | Unquoted expands variables, quoted writes text literally |

#### A weak answer and a strong one

> To write a file I just use echo with the greater than sign, or double greater than if I want to append.

> For simple output I use printf with > or >>, and tee with sudo for root owned files. For anything another program reads, like a config or a JSON feed, I write to a mktemp file in the same directory, validate it with something like jq or nginx -t, chmod it, and mv it over the original, because a plain > truncates the file before the command runs. We once lost 11 minutes of orders to an empty price file before switching to that pattern.

The second answer covers the basics, then shows the candidate knows why the basics fail under real load.

---

## 11. Try This Today

This takes about 20 minutes on any Linux machine, WSL or the free Google Cloud Shell.

- **Step 1:** create a file with `printf '{"products": [1, 2, 3]}\n' > data.json` and check it with `cat data.json`.
- **Step 2:** run `curl -fsS --max-time 2 https://10.255.255.1/ > data.json`. It fails, then run `ls -l data.json` and see the 0 byte file.
- **Step 3:** restore the file, then write a small script using `mktemp`, `jq -e` and `mv` from section 7, and repeat the failing download. Confirm `data.json` still has its content.
- **Step 4:** try `set -o noclobber` and overwrite an existing file with `>`, then with `>|`.
- **Step 5:** write an nginx style snippet with an unquoted and a quoted here document and compare what happens to `$host`.

---

## 12. Key Takeaways

- `>` truncates the file before the command runs; `>>` appends.
- Redirects apply left to right, so write `> file 2>&1`, not the other way round.
- Use `printf` for lines and quoted here documents for config files.
- For root owned files, pipe into `sudo tee` or `sudo tee -a`.
- For files other programs read, write a temp file in the same folder, validate it, set its mode and `mv` it into place.
- Next up is **File Permissions**, which explains who can read, write and run the files your scripts create, and how chmod, chown and umask control that.
