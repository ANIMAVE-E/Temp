# continue

*Scripting › Control Flow*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-continue

Siya was an SRE at a payments company in Hyderabad. Every night at 1 AM a bash script copied the application logs from 48 servers into a backup folder, and from there to long term storage. Compliance rules said those logs had to be kept for a year. The script was short and it had run for months, so nobody looked at it.

Then pay-17 was taken down for a disk replacement. That night the script reached pay-17, the ssh call failed, and the line `|| exit 1` stopped everything. The 31 servers after it in the list were never backed up. The same thing happened for four nights, because the replacement disk was delayed. By the time an auditor asked for transaction logs from 12 of those servers, logrotate had already removed the oldest days. Siya did not need a bigger script. Siya needed the loop to say "this one failed, note it, move on", and that is exactly what `continue` does.

![Map of this topic. A black header node named continue points to a dashed box with six parts. What continue does, skips to the next round. Siya's backup loop, one bad server and 47 good ones. Every loop type, for, while and until. Nested loops, continue 2. Skipping noise, comments and blank lines. Interview questions, what they really ask.](../images/scripting-continue/1796026099035-669075635.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What continue Actually Does

> 💡 **In one line**
> 
> `continue` is a shell builtin that stops the current iteration of the nearest `for`, `while`, `until` or `select` loop, skips the rest of the loop body and jumps straight to the next round.

In the previous topic you saw that `break` ends the whole loop. `continue` is the gentler sibling. The loop keeps running; only the current item is dropped. That makes it the natural tool whenever one bad item should not stop the others: a malformed CSV row, an unreachable server, a file you do not have permission to read, a comment line in a config file.

Like `break`, `continue` is defined by POSIX, so it behaves the same in bash, dash, zsh and the `sh` inside Alpine containers.

> break says "we are done". continue says "not this one, next please".

---

## 2. Syntax and the Rules Behind It

```bash
continue
continue 2
```

*Plain `continue` moves on in the nearest loop. `continue n` moves on in the nth enclosing loop.*

- **Where it jumps:** in a `for` loop, to the next item in the list. In `while` and `until`, back to the condition test. In a C style `for ((i=0; i<n; i++))`, bash runs the `i++` part first, then the test.
- **n must be 1 or more:** `continue 0` is an error. A number larger than the nesting depth uses the outermost loop.
- **case is not a loop:** a `continue` inside a `case` branch moves on in the loop around the case.
- **Outside a loop:** bash prints a warning and returns 0, which hides the mistake. shellcheck catches it.

The two error cases, run in bash on Ubuntu 24.04:

```bash
bash -c 'continue; echo "status $?"'
bash -c 'for i in 1; do continue 0; done; echo "status $?"'
```

```plaintext
bash: line 1: continue: only meaningful in a `for', `while', or `until' loop
status 0
bash: line 1: continue: 0: loop count out of range
status 1
```

---

## 3. continue in for, while and until

#### for: skip one item

```bash
for i in 1 2 3 4 5; do
  if [ "$i" -eq 3 ]; then
    continue
  fi
  echo "$i"
done
```

```plaintext
1
2
4
5
```

Only 3 is skipped. Swap `continue` for `break` and the output would stop at 1 and 2.

#### while: the counter trap

With `while` and `until`, `continue` jumps back to the condition. If the line that changes the condition sits below the `continue`, it never runs and the loop spins forever. This version is safe because the counter moves first:

```bash
i=0
while [ "$i" -lt 5 ]; do
  i=$((i + 1))
  if [ "$i" -eq 3 ]; then
    continue
  fi
  echo "processing item $i"
done
```

```plaintext
processing item 1
processing item 2
processing item 4
processing item 5
```

> 💡 **Why this matters at 3 AM**
> 
> Put `i=$((i + 1))` at the bottom of the loop instead, and the moment `i` reaches 3 the loop jumps back to the test with `i` still 3, forever. On a CI runner that looks like a job that hangs until the timeout. Always update the loop variable before any `continue`, or use a `for` loop, where the shell moves to the next item for you.

A C style `for ((i=1; i<=5; i++))` does not have this trap, because bash runs the `i++` part even after a `continue`.

---

## 4. Skipping Noise: continue as a Guard Clause

A very common shape in ops scripts is reading a file line by line and ignoring lines that do not matter. Instead of wrapping the real work in two or three nested `if` blocks, you put the skips at the top, each with its own `continue`. These are called guard clauses.

```bash
while IFS= read -r line; do
  [[ -z "$line" || "$line" == \#* ]] && continue
  [[ "$line" != *"ERROR"* ]] && continue
  echo "$line"
done < app.log
```

*Blank lines and lines starting with # are skipped first, then anything without ERROR. Only matching lines reach the echo.*

For this exact job `grep -v '^#' app.log | grep ERROR` would be shorter. The guard clause pattern earns its place when the real work is more than one command, for example parsing fields, calling an API or writing to several files per line.

- **IFS= read -r:** keeps leading spaces and backslashes in the line exactly as written.
- **\#*:** the backslash stops bash from treating # as the start of a comment inside the test.
- **One skip per line:** each guard is easy to read, easy to remove and easy to log.

---

## 5. Siya's Backup Loop, Fixed

This was the old loop. One failed host ended the whole run.

```bash
while read -r host; do
  ssh -n -o BatchMode=yes "$host" "tar -czf - -C /var/log app" > "/backup/$host.tgz" || exit 1
done < servers.txt
```

Siya rewrote it so that a failed host is recorded and skipped, the other 47 still get backed up, and the script still fails loudly at the end so the on call engineer hears about it.

```bash
#!/usr/bin/env bash
set -uo pipefail

backup_dir="/backup/$(date +%F)"
mkdir -p "$backup_dir"
failed=()
ok=0

while read -r host; do
  if [[ -z "$host" || "$host" == \#* ]]; then
    continue
  fi
  echo "Backing up $host"
  if ! ssh -n -o ConnectTimeout=5 -o BatchMode=yes "$host" "tar -czf - -C /var/log app" > "$backup_dir/$host.tgz"; then
    echo "  skipped $host: ssh or tar failed" >&2
    rm -f "$backup_dir/$host.tgz"
    failed+=("$host")
    continue
  fi
  ok=$((ok + 1))
done < servers.txt

echo "Backed up $ok servers, failed ${#failed[@]}"
if (( ${#failed[@]} > 0 )); then
  echo "Failed hosts: ${failed[*]}" >&2
  exit 1
fi
```

*backup-logs.sh, checked with shellcheck.*

- **ssh -n:** stops ssh from reading standard input. Without it, ssh swallows the rest of servers.txt and the loop ends after the first host.
- **ConnectTimeout=5 and BatchMode=yes:** a dead host fails in 5 seconds instead of hanging, and ssh never stops to ask for a password.
- **rm -f on failure:** removes the half written archive so nobody mistakes it for a real backup.
- **failed+=(...):** collects every skipped host so the summary can name them.

![Flow of the backup loop. Read next host from servers.txt leads to the yellow check, blank or comment, meaning an empty line or one starting with a hash. At the end of the file, read next host leads instead to the black summary node, which exits 1 if any host failed. If the line is blank or a comment, a grey continue node goes back to read next host. If not, ssh and tar streams /var/log/app, then the yellow check, did it work, looks at the exit status of ssh. On no, record the failure, add the host, then continue. On yes, count success, ok goes up and the loop moves to the next host.](../images/scripting-continue/1796026099797-377301116.png)

*Two continue paths keep the loop moving: one for lines to ignore, one for hosts that failed.*

With a short servers.txt that has a comment line, a blank line and four hosts, one of them down, the run looks like this; your host names will differ:

```plaintext
Backing up pay-01
Backing up pay-02
Backing up pay-07
ssh: connect to host pay-07 port 22: Connection timed out
  skipped pay-07: ssh or tar failed
Backing up pay-08
Backed up 3 servers, failed 1
Failed hosts: pay-07
```

The exit status is 1, so the cron wrapper sends an alert naming pay-07, and every other server is safely backed up.

---

## 6. Nested Loops and continue 2

Siya also had a morning check that asked each web server about three services. If a server could not be reached at all, there was no point trying its other two services. That is a job for `continue 2`: skip the rest of the inner loop and move the outer loop on to the next server.

```bash
for server in web1 web2 web3; do
  for svc in nginx app-api worker; do
    rc=0
    status=$(ssh -n -o ConnectTimeout=5 -o BatchMode=yes "$server" systemctl is-active "$svc") || rc=$?
    if [ "$rc" -eq 255 ]; then
      echo "$server unreachable, skipping its other services"
      continue 2
    fi
    echo "$server $svc: $status"
  done
done
```

```plaintext
web1 nginx: active
web1 app-api: active
web1 worker: active
ssh: connect to host web2 port 22: Connection timed out
web2 unreachable, skipping its other services
web3 nginx: active
web3 app-api: failed
web3 worker: active
```

ssh returns 255 when the connection itself fails. Any other code is the exit status of the remote command, and `systemctl is-active` returns non zero for an inactive or failed unit, which is why the script checks for 255 specifically. With a plain `continue`, web2 would have been tried three times, wasting 15 seconds and printing three timeout errors.

![Nested loops with continue 2. The outer loop runs for server in web1, web2 and web3 and leads to the inner loop, for svc in nginx, app-api and worker. That leads to the yellow check, ssh exit status, where 255 means unreachable. If reachable, print the state, then go to the next service back in the inner loop. If the status is 255, continue 2 leads to the black node, skip this server, and the outer loop takes the next one.](../images/scripting-continue/1796026100593-379052837.png)

*continue 2 abandons the rest of the inner loop and moves the outer loop forward.*

---

## 7. break and continue Side by Side

|  | break | continue |
|---|---|---|
| What it ends | The whole loop | Only the current iteration |
| Where it jumps | First command after done | Next item, or back to the condition |
| With a number | break 2 ends two loops | continue 2 moves on in the outer loop |
| Typical use | Found what you were looking for | This item is bad or irrelevant, keep going |
| Risk | Stopping too early and missing items | Infinite while loop if the counter is skipped |

A quick way to choose: if the rest of the items still matter, use `continue`. If they no longer matter, use `break`. If the whole script should stop, use `exit`.

---

## 8. Common Myths

**✅ Pros**

- Reality: continue ends only the current iteration; the loop keeps going.
- Reality: continue inside case moves the surrounding loop on.
- Reality: in while and until, continue re-checks the condition, so update the counter first.
- Reality: skipping a bad item is fine as long as you record it and fail at the end.

**❌ Cons**

- Myth: continue and break are interchangeable.
- Myth: continue only works directly in the loop body, not inside case or if.
- Myth: continue in a while loop moves to the next item automatically.
- Myth: skipping failures means the script can never report an error.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| exit 1 on one bad item in a batch | One failure stops every remaining item, like Siya's 31 missed servers | Record the failure, continue, and exit 1 after the loop |
| Counter updated after continue | The while loop never ends and the job hangs | Update the counter at the top, or use a for loop |
| Silent continue | Items vanish and nobody knows why | Print a skip message to stderr before continue |
| Plain continue in nested loops | A dead server is retried for every inner item | Use continue 2 to move the outer loop on |
| ssh without -n inside while read | ssh eats the rest of the input file | Use ssh -n or read from a different file descriptor |
| continue where break was meant | The loop keeps searching after the answer is found | Use break once the remaining items no longer matter |

---

## 10. Interview Questions on This Topic

Interviewers usually ask about continue together with break, often by showing a short loop and asking for the output.

| Question | What a strong answer includes |
|---|---|
| break versus continue? | break ends the loop, continue skips to the next iteration |
| Where does continue jump in a while loop? | Back to the condition test, which is why counter placement matters |
| How would you process 500 files when some may be corrupt? | Validate each file, log and record failures, continue, summary and non zero exit at the end |
| What does continue 2 do? | Skips the rest of the inner loop and moves the outer loop to its next item |
| Why does my loop over a hosts file only process one host? | ssh reads stdin and swallows the file; use ssh -n |

#### A weak answer and a strong one

> continue skips the current iteration and break stops the loop.

> continue ends the current iteration of the nearest loop and moves to the next one; in a while loop that means back to the condition, so I update the counter before any continue. I use it to skip bad items in batch jobs. In a nightly log backup, one unreachable server used to stop the whole run with exit 1. I changed it to log the host, add it to a failed list and continue, then exit 1 after the loop with the list. Every other server got backed up and on call still got alerted.

The strong answer is correct, mentions the while loop trap, and shows the candidate knows that skipping errors is only half the job; reporting them is the other half.

---

## 11. Try This Today

This takes about 15 minutes on any Linux machine, WSL or a free tier cloud instance. No real servers are needed.

1. Create a folder with five files: `mkdir lab && cd lab && for n in 1 2 3 4 5; do echo "order $n" > "order$n.csv"; done`
2. Make one unreadable: `chmod 000 order3.csv`
3. Write a loop over `*.csv` that checks `[ -r "$f" ]`, prints a skip message to stderr, adds the name to a `failed` array and uses `continue`; otherwise it prints the file's line count with `wc -l < "$f"`.
4. After the loop, print how many files failed and exit 1 if any did. Check with `echo $?`.
5. Replace `continue` with `break` and see how many files get processed. Then try `exit 1` and compare.
6. Run `shellcheck` on your script, then clean up with `chmod 644 order3.csv`.

When Siya's new script went live, the next maintenance window took two servers offline. The backup still covered the other 46, and the 1 AM alert named exactly the two that were down. The compliance team got complete logs for every server that was running.

---

## 12. Key Takeaways

- `continue` ends only the current iteration and moves to the next one; `break` ends the loop.
- In `while` and `until`, continue jumps back to the condition, so update the counter before it.
- Guard clauses with `continue` at the top of a loop keep the real work flat and readable.
- In batch jobs, skip a bad item with continue, record it, and exit non zero at the end so failures are not silent.
- `continue 2` moves the outer loop on when one inner failure makes the rest pointless.
- Next up is **Function Declaration**, which shows how to package logic like this backup step into a reusable named function.
