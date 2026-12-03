# for Loop

*Scripting › Control Flow*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-for-loop

Mira was a DevOps engineer at a health insurance platform in Pune. The claims service ran on 36 Ubuntu servers, and each one wrote about 3 GB of logs a day into `/var/log/claims`. Every Monday someone from the ops team logged into all 36 machines one by one, compressed the old logs with gzip and checked `df -h`. It took close to two hours, and nobody enjoyed it.

One Monday the person on duty skipped `claims-app-17` by mistake. On Tuesday at 4:40 PM its disk hit 100%, the service could not write anything, and for 25 minutes about 3,100 customers saw an error while submitting a claim. Mira was asked to automate the job. The first script used `for f in $(ls /var/log/claims)`, and on the very first night it tried to gzip three files that did not exist, because a vendor tool had written a file called `export batch.log` with a space in the name. To do this properly, Mira had to understand how a bash **for loop** really works.

![Map of this topic. A black header node labelled for Loop points to six parts. One item at a time, the for x in list do shape. Three loop shapes, list, range and C style. Word splitting traps, dollar ls and brace ranges with a variable. Files and servers, looping over globs, arrays and host lists. Mira's log cleanup, 36 servers and one script. And interview questions, what they really ask.](../images/scripting-for-loop/1796027180425-597863929.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a for Loop Actually Is

> 💡 **In one line**
> 
> A bash `for` loop takes a list of words, puts each word in turn into a variable, and runs the commands between `do` and `done` once for every word.

Until now, your scripts ran top to bottom once. A loop lets one block of commands run many times. The `for` loop is the right choice when you already know the list: these 36 servers, these log files, these five environments. When you do not know how many rounds you need, for example waiting until a port opens, the `while` and `until` loops in the next topics fit better.

```bash
for VARIABLE in WORD1 WORD2 WORD3; do
  commands that use "$VARIABLE"
done
```

*The shape of every list style for loop. The semicolon before do can be a newline instead.*

- **for VARIABLE:** the name to fill on each round. Write it without a dollar sign here.
- **in WORD1 WORD2:** the list. It can be typed out, come from a glob like `*.log`, an array, or a brace range.
- **do ... done:** the body. It runs once per word, in order.

```bash
for env in dev staging prod; do
  echo "Checking $env"
done
```

```plaintext
Checking dev
Checking staging
Checking prod
```

---

## 2. How bash Runs a for Loop

The most important detail is the first step: bash expands the whole list *once*, before the first round. Globs become file names, braces become numbers, variables become their values. Only then does the loop start walking through the result.

![How a for loop runs, from top to bottom. First bash expands the list once, including globs, braces and variables. A yellow decision asks whether any items are left. On yes, bash sets the loop variable, file equals the next item, then runs the body, everything up to done, and goes back to the decision. On no, the black node shows the loop ends at done and the script carries on.](../images/scripting-for-loop/1796027181465-161190912.png)

*The list is fixed before the first round. Changing files during the loop does not change the list.*

A few rules follow from this, and they are worth knowing before you write real scripts:

- **The list is a snapshot:** if the body creates new .log files, they are not added to a loop that started with `*.log`.
- **The variable stays after the loop:** after `done`, the loop variable still holds the last item. bash has no block scope.
- **An empty list is fine:** if the list expands to nothing, the body never runs and the loop's exit status is 0.
- **No in at all:** `for arg; do` loops over the script's arguments, exactly like `for arg in "$@"; do`.

---

## 3. The Three Shapes of for in bash

bash gives you three ways to build the list. You will use all three in real work. The outputs below come from bash 5.2 on Ubuntu 24.04.

```bash
for i in {1..5}; do printf '%s ' "$i"; done; echo
for i in {0..20..5}; do printf '%s ' "$i"; done; echo
for host in web-{01..03}; do printf '%s ' "$host"; done; echo
for (( i = 1; i <= 3; i++ )); do echo "attempt $i"; done
```

*Brace ranges, a range with a step, zero padded names and the C style form.*

```plaintext
1 2 3 4 5 
0 5 10 15 20 
web-01 web-02 web-03 
attempt 1
attempt 2
attempt 3
```

| Shape | Example | Best for | Watch out for |
|---|---|---|---|
| Word list | for env in dev staging prod | A short fixed list | Unquoted variables split on spaces |
| Glob | for f in /var/log/app/*.log | Files in a folder | No match leaves the pattern itself |
| Array | for h in "${hosts[@]}" | Lists built earlier in the script | Forgetting the quotes or the [@] |
| Brace range | for i in {1..10} | Fixed numbers and padded names | Cannot use a variable like {1..$n} |
| seq | for i in $(seq 1 "$n") | Numeric ranges from a variable | Spawns a process, POSIX sh friendly |
| C style | for (( i = 0; i < n; i++ )) | Counters, steps, retries | bash only, not in plain sh or dash |

Zero padding with `{01..36}` needs bash 4 or newer. Every current Linux distribution ships bash 5, but macOS still ships bash 3.2 at `/bin/bash`, so a padded range that works on the server may print `web-1` on a Mac.

---

## 4. Looping Over Files the Right Way

This is where Mira's first script broke. The folder on one server held three files: `claims-2026-11-28.log`, `claims-2026-11-29.log` and `export batch.log`. Here are two ways to loop over it.

```bash
for f in $(ls /var/log/claims); do
  echo "item: $f"
done
```

*The broken version. The output of ls is split on every space, tab and newline.*

```plaintext
item: claims-2026-11-28.log
item: claims-2026-11-29.log
item: export
item: batch.log
```

The file `export batch.log` became two items, and gzip was asked to compress files called `export` and `batch.log`, which do not exist. Each word is also checked as a glob, so a file name containing `*` could expand into a list of other files. The fix is to let bash build the list with a glob, and to quote the variable everywhere.

```bash
for f in /var/log/claims/*.log; do
  echo "item: $f"
done
```

*A glob gives each file as one whole item, spaces and all.*

```plaintext
item: /var/log/claims/claims-2026-11-28.log
item: /var/log/claims/claims-2026-11-29.log
item: /var/log/claims/export batch.log
```

#### When nothing matches

If a glob matches no files, bash leaves the pattern as it is and the loop runs once with that literal text. Turn on `nullglob` and an empty match becomes an empty list.

```bash
for f in /var/log/orders/*.gz; do echo "item: $f"; done
shopt -s nullglob
for f in /var/log/orders/*.gz; do echo "item: $f"; done
echo "loop finished"
```

*The same loop before and after nullglob, in a folder with no .gz files.*

```plaintext
item: /var/log/orders/*.gz
loop finished
```

The second loop printed nothing at all, which is what you want. In a script without nullglob, a common guard is `[ -e "$f" ] || continue` as the first line of the body.

> 💡 **Let the shell do the listing**
> 
> Whenever you are tempted to write `$(ls ...)` or `$(cat file)` after `in`, stop. A glob already gives you file names safely, an array gives you a list you built safely, and reading a file line by line is a job for `while read`, which the next topic covers.

---

## 5. Looping Over Servers and Arrays

For servers, build an array first and loop over it with `"${hosts[@]}"`. The quotes and the `[@]` together make each element exactly one item.

```bash
hosts=(claims-app-{01..03} "reports db")
for h in "${hosts[@]}"; do echo "[$h]"; done
echo "---"
for h in ${hosts[*]}; do echo "[$h]"; done
```

*The second loop uses the unquoted star form, which word splits again.*

```plaintext
[claims-app-01]
[claims-app-02]
[claims-app-03]
[reports db]
---
[claims-app-01]
[claims-app-02]
[claims-app-03]
[reports]
[db]
```

The same rule applies to script arguments. `for arg in "$@"` keeps each argument whole, while an unquoted `$*` or `$@` splits them again.

#### The brace range trap

```bash
n=3
for i in {1..$n}; do echo "$i"; done
for (( i = 1; i <= n; i++ )); do echo "$i"; done
```

*Brace expansion happens before variables are expanded, so the first loop never sees a number.*

```plaintext
{1..3}
1
2
3
```

The first loop ran once with the literal text `{1..3}`. When the end of a range lives in a variable, use the C style form, or `$(seq 1 "$n")` in a POSIX sh script.

---

## 6. Mira's Log Cleanup, Rebuilt

Mira split the job into two small scripts. The first is installed on every server and compresses every log except today's. It uses a glob, nullglob and quotes, so odd file names and empty folders are both safe.

```bash
#!/usr/bin/env bash
set -u
shopt -s nullglob

log_dir="/var/log/claims"
today="claims-$(date +%F).log"
count=0

for file in "$log_dir"/*.log; do
  if [[ "$(basename "$file")" != "$today" ]]; then
    gzip -- "$file"
    count=$((count + 1))
  fi
done

echo "$(hostname): compressed $count files"
```

*compress-logs.sh, installed at /usr/local/bin on each server. The -- stops gzip reading a file name that starts with a dash as an option.*

The second script runs from a jump box and loops over all 36 servers. It records every failure in an array instead of stopping, and it exits with status 1 if anything failed, so cron or a CI job can raise an alert.

```bash
#!/usr/bin/env bash
set -u

hosts=(claims-app-{01..36})
failed=()

for host in "${hosts[@]}"; do
  if ! ssh -n -o BatchMode=yes -o ConnectTimeout=5 "$host" sudo /usr/local/bin/compress-logs.sh; then
    failed+=("$host")
  fi
done

echo "Done: $(( ${#hosts[@]} - ${#failed[@]} )) ok, ${#failed[@]} failed"
if (( ${#failed[@]} > 0 )); then
  printf 'Failed: %s\n' "${failed[@]}"
  exit 1
fi
```

*run-cleanup.sh. -n stops ssh reading standard input, BatchMode stops it waiting for a password, and ConnectTimeout caps a dead host at 5 seconds.*

![Mira's cleanup flow in two rows. Top row, left to right: the hosts array, claims-app-01 to 36, feeds the yellow for host loop, one server at a time, which leads to ssh to the host, running compress-logs.sh. Bottom row, left to right: the yellow for file loop gzips each old log, then record the result, adding the host to the failed array on error, then the black summary line, which exits 1 if any host failed.](../images/scripting-for-loop/1796027182308-282876726.png)

*Two for loops: one over servers on the jump box, one over files on each server.*

On the first scheduled run the output looked like this, trimmed to the first and last lines:

```plaintext
claims-app-01: compressed 6 files
claims-app-02: compressed 6 files
claims-app-03: compressed 7 files
ssh: connect to host claims-app-22 port 22: Connection timed out
claims-app-36: compressed 6 files
Done: 35 ok, 1 failed
Failed: claims-app-22
```

The whole run took about 4 minutes instead of two hours. The one server that was down for maintenance was named in the summary, so it was cleaned by hand that afternoon instead of being forgotten.

---

## 7. Common Myths

**✅ Pros**

- Reality: a glob after in gives file names safely, with no ls and no parsing.
- Reality: a for loop over an empty list simply does nothing and returns 0.
- Reality: bash loops are fine for hundreds of servers or files; slowness comes from the commands inside.
- Reality: brace ranges are expanded before variables, so a variable end needs C style or seq.

**❌ Cons**

- Myth: you need $(ls) to get a list of files for a loop.
- Myth: a for loop always runs at least once.
- Myth: loops in bash are too slow for real automation.
- Myth: {1..$n} works the same as {1..10}.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Looping over $(ls dir) | Names with spaces split into several items | Use a glob like dir/*.log |
| Unquoted "$f" inside the body | gzip or rm receives broken pieces of a name | Quote every use: "$f" |
| No nullglob in a cron script | The loop runs once on the literal *.log text | shopt -s nullglob or test -e first |
| Using ${arr[*]} without quotes | Array elements with spaces split again | Use "${arr[@]}" |
| Writing {1..$n} | The loop runs once on the text {1..3} | Use for (( i = 1; i <= n; i++ )) |
| ssh inside a loop without -n or BatchMode | A password prompt or stdin read hangs the run | ssh -n -o BatchMode=yes -o ConnectTimeout=5 |

---

## 9. Interview Questions on This Topic

for loops show up in almost every shell scripting round, often as "what does this print" or "write a loop that does X on every file".

| Question | What a strong answer includes |
|---|---|
| How do you loop over all .log files in a folder? | A glob, quoted variable, nullglob or an existence check |
| Why is for f in $(ls) a bad idea? | Word splitting on spaces and glob expansion of each word |
| "$@" versus $* in a loop? | Quoted @ keeps each argument whole, unquoted forms split again |
| Why does {1..$n} not work? | Brace expansion runs before parameter expansion; use C style or seq |
| Run a command on 50 servers and report failures | Array of hosts, ssh -n with timeouts, failed array, non zero exit |

#### A weak answer and a strong one

> I would write for f in $(ls *.log) and then gzip $f inside the loop.

> I would write for f in /var/log/app/*.log with shopt -s nullglob, and quote "$f" everywhere, so names with spaces stay whole and an empty folder does nothing. I avoid parsing ls. For many servers I keep the hosts in an array, loop with "${hosts[@]}", use ssh -n with BatchMode and a connect timeout, collect failures in an array and exit 1 at the end. We replaced a two hour manual cleanup on 36 servers that way.

The strong answer names the trap, the fix, the empty case and the failure handling, and it ends with a real result. That is what interviewers listen for.

---

## 10. Try This Today

This takes about 15 minutes on any Linux machine, WSL, or a free tier cloud instance. Nothing here touches system files.

1. Make a practice folder: `mkdir -p ~/looplab && cd ~/looplab`
2. Create test files, including one with a space: `touch a.log b.log "export batch.log"`
3. Run `for f in $(ls); do echo "[$f]"; done` and count the items. You should see four, not three.
4. Run `for f in *.log; do echo "[$f]"; done` and confirm you get exactly three.
5. Run `for f in *.gz; do echo "[$f]"; done`, then `shopt -s nullglob` and run it again. Compare.
6. Write a script that gzips every .log file and prints a count at the end, then check it with `shellcheck`.

Mira's version of this script has now run every night for months. No server has filled its disk with claims logs since, and the Monday chore is gone from the ops calendar.

---

## 11. Key Takeaways

- A `for` loop runs its body once for each word in a list that bash expands once, before the first round.
- Use globs for files, quoted `"${array[@]}"` for lists and `"$@"` for arguments. Never loop over `$(ls)`.
- Quote the loop variable every time you use it, and turn on `nullglob` so an empty match does nothing.
- Brace ranges cannot take a variable; use the C style `for (( ))` form or `seq` instead.
- For fleet jobs, collect failures in an array and exit non zero at the end, so automation can alert on them.
- Next up is **while Loop**, which keeps running as long as a condition stays true and is the right way to read a file line by line.
