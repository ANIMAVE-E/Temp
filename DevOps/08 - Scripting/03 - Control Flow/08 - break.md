# break

*Scripting › Control Flow*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-break

Laksh worked as a DevOps engineer at a logistics startup in Gurugram that shipped about 22 releases a day across its tracking services. Every release ended with a small bash step that waited for the new version to answer on `/health`. The step looped 30 times, called curl, printed "Healthy" when the app replied, and slept 10 seconds. It looked fine, and it had been copied into nine pipelines.

Then two things happened in the same week. First, the team noticed that every release took at least five minutes even though the apps were healthy in about 20 seconds. That was close to 110 minutes of runner time burnt every day for nothing. Second, a release of the parcel tracking API never came up at all, and the pipeline still went green. Around 40,000 customers saw "tracking unavailable" for 25 minutes before anyone looked. Both problems had the same root: the loop had no way to stop early, and no way to say whether it ever succeeded. The fix was one keyword and one variable, and that keyword is `break`.

![Map of this topic. A black header node named break points to a dashed box with six parts. What break does, leaves the nearest loop. Nested loops, break 2 and beyond. Every loop type, for, while, until and select. Did we find it, flags after the loop. Polling with a limit, Laksh's health check. Interview questions, what they really ask.](../images/scripting-break/1796025573131-200383911.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What break Actually Does

> 💡 **In one line**
> 
> `break` is a shell builtin that ends the nearest enclosing `for`, `while`, `until` or `select` loop right away, skips any remaining iterations and continues with the first command after that loop's `done`.

Without `break`, a loop only stops when its list runs out (`for`), its condition turns false (`while`) or its condition turns true (`until`). Real scripts often know the answer earlier. You found the healthy server, the user typed yes, the backup file exists. At that point every extra round is wasted time, and sometimes it is actively harmful because later rounds can overwrite a good result.

`break` is part of the POSIX shell standard, so it works the same way in bash, dash, zsh and the `sh` on Alpine containers. It does not end the script and it does not end a function. It only ends a loop.

> A loop answers the question "how many times?". break answers the question "when is enough?"

---

## 2. Syntax and Where It Works

```bash
break
break 2
```

*Plain `break` leaves one loop. `break n` leaves n levels of nested loops at once.*

A few rules hold in every POSIX shell, and bash follows them:

- **Nearest loop only:** plain `break` is the same as `break 1`. It ends the loop it sits in, not the outer ones.
- **n must be 1 or more:** bash rejects `break 0` with an error. A number bigger than the depth simply leaves every loop.
- **case is not a loop:** a `break` inside a `case` branch ends the surrounding loop. In C or Java a break inside a switch only leaves the switch, so people coming from those languages get surprised here.
- **Outside a loop:** bash prints a warning and carries on, which hides the bug. Never rely on that.

You can see the last two rules for yourself. These lines were run in bash on Ubuntu 24.04; the same messages appear on any recent bash.

```bash
bash -c 'break; echo "status $?"'
bash -c 'for i in 1 2; do break 0; done; echo "status $?"'
```

```plaintext
bash: line 1: break: only meaningful in a `for', `while', or `until' loop
status 0
bash: line 1: break: 0: loop count out of range
status 1
```

---

## 3. break in for, while, until and select

#### for: stop at the first match

```bash
for i in 1 2 3 4 5; do
  echo "$i"
  if [ "$i" -eq 3 ]; then
    break
  fi
done
echo "loop over"
```

```plaintext
1
2
3
loop over
```

Items 4 and 5 are never touched. The `echo "loop over"` after `done` still runs, because `break` only leaves the loop.

#### while read: first reachable mirror

```bash
found=""
while read -r host; do
  if ping -c 1 -W 1 "$host" > /dev/null 2>&1; then
    found="$host"
    break
  fi
done < mirrors.txt
echo "using mirror: ${found:-none}"
```

*The file is fed with `< mirrors.txt`, not piped in with cat, so `found` survives after the loop.*

#### while true: the confirm prompt

```bash
while true; do
  read -r -p "Deploy build 412 to production? (yes/no): " answer
  case "$answer" in
    yes) break ;;
    no) echo "Cancelled"; exit 0 ;;
    *) echo "Please type yes or no" ;;
  esac
done
echo "Deploying build 412"
```

This is the classic shape: an endless loop whose only clean way out is `break`. Notice that `break` sits inside a `case` branch and still ends the `while` loop. Typing "maybe" and then "yes" gives this:

```plaintext
Deploy build 412 to production? (yes/no): maybe
Please type yes or no
Deploy build 412 to production? (yes/no): yes
Deploying build 412
```

#### until: a safety limit

```bash
count=0
until [ -f /tmp/build.done ]; do
  count=$((count + 1))
  if [ "$count" -gt 60 ]; then
    echo "Build marker never appeared" >&2
    break
  fi
  sleep 5
done
```

*Without the counter and break, this loop waits forever if the build crashes and never writes the marker file.*

The `select` menu loop, which you met earlier in this module, is also endless by design, and `break` is how a menu choice like Quit leaves it.

---

## 4. Polling With a Limit: Laksh's Health Check

Here is the original step from the nine pipelines. Read it slowly and find both bugs.

```bash
url="http://localhost:8080/health"
for attempt in $(seq 1 30); do
  if curl -fs "$url" > /dev/null; then
    echo "Healthy on attempt $attempt"
  fi
  sleep 10
done
echo "Deploy finished"
```

*The old step. It always runs all 30 rounds and always exits 0.*

- **Bug one:** after the first successful curl, nothing stops the loop. It keeps calling the app and sleeping until all 30 rounds are done, so every release waits 300 seconds.
- **Bug two:** the script never records whether any attempt succeeded. The last command is an `echo`, which exits 0, so the CI job passes even if the app never came up.

The fixed version adds `break`, a flag and a final check. It also gives curl a timeout so one hung request cannot freeze the loop.

```bash
#!/usr/bin/env bash
set -euo pipefail

url="${1:-http://localhost:8080/health}"
max_attempts=30
healthy=false

for attempt in $(seq 1 "$max_attempts"); do
  if curl -fs --max-time 3 "$url" > /dev/null; then
    healthy=true
    echo "Healthy after attempt $attempt"
    break
  fi
  echo "Attempt $attempt/$max_attempts: not ready, waiting 10s"
  sleep 10
done

if [ "$healthy" != true ]; then
  echo "App did not become healthy in $((max_attempts * 10))s" >&2
  exit 1
fi
```

*wait-healthy.sh, checked with shellcheck. `curl -f` treats HTTP 400 and above as failure, `-s` hides the progress bar.*

![Flow of the health check loop. Next attempt, numbered 1 to 30, leads to curl the health URL with a 3 second limit. That leads to the yellow check, got a 2xx reply, which curl -f decides. On yes, the black break node leaves the loop now. On no, sleep 10 then go round again, which returns to next attempt. When no attempts are left, the loop also ends. Both break and running out of attempts arrive at the yellow node, after done, check the healthy flag.](../images/scripting-break/1796025573962-106295534.png)

*break gives the loop a fast exit on success. The flag tells the code after done which exit was taken.*

In a GitHub Actions run of a healthy release, the log now reads like this; your attempt count will differ:

```plaintext
Attempt 1/30: not ready, waiting 10s
Attempt 2/30: not ready, waiting 10s
Healthy after attempt 3
```

---

## 5. Nested Loops and break n

A week later Laksh had to find which web server first logged an `OutOfMemoryError` during a sale. Logs from three servers were copied to `/srv/logs/web1`, `web2` and `web3`. That means two loops: one over servers, one over the log files on each server.

```bash
for server in web1 web2 web3; do
  for log in /srv/logs/"$server"/*.log; do
    echo "checking $log"
    if grep -q "OutOfMemoryError" "$log"; then
      echo "found it in $log"
      break 2
    fi
  done
done
echo "search finished"
```

```plaintext
checking /srv/logs/web1/app.log
checking /srv/logs/web1/gc.log
checking /srv/logs/web2/app.log
found it in /srv/logs/web2/app.log
search finished
```

With `break 2`, both loops end at the first match and web3 is never opened. With a plain `break`, only the inner loop would end. The outer loop would move on to web3, check its logs too, and you might print a second "found it" line from a later server.

![Nested loops with break. The outer loop runs for server in web1, web2 and web3 and leads to the inner loop, for log in that server's logs. The inner loop leads to the yellow node, match found, grep sees OutOfMemoryError. With break or break 1, the inner loop ends and the outer loop moves to the next server, which leads back to the outer loop. With break 2, the black node shows both loops end and the code after the outer done runs.](../images/scripting-break/1796025575040-420192869.png)

*The number after break counts loops from the inside out.*

> **Note**
> 
> If you find yourself writing `break 3`, the loop is usually doing too much. Moving the inner search into a function that returns 0 or 1 is easier to read and to test.

---

## 6. Knowing Whether the Loop Found Something

After a loop ends you often need to know why it ended: did it break on success, or did it simply run out of items? The loop itself does not tell you. `break` returns 0, and a `for` loop that runs out also ends with a normal status, so `$?` after `done` is not a reliable signal.

Use one of these patterns instead:

- **A flag variable:** set `healthy=true` or `found="$host"` just before `break`, then test it after `done`. This is what Laksh used.
- **A function with return:** put the loop inside a function, `return 0` on success and `return 1` after the loop. The caller writes `if find_mirror; then`.
- **Exit directly:** when the success case is the end of the script, `exit 0` inside the loop is fine. `break` is better when there is cleanup or reporting after the loop.

> 💡 **The pipe trap**
> 
> If you write `cat mirrors.txt | while read -r host`, bash runs that while loop in a subshell. The `break` still works, but the `found` variable you set inside is thrown away when the subshell ends, so the script always prints "none". Feed the file with `done < mirrors.txt` and the variable survives.

---

## 7. break, continue, return and exit Compared

| Keyword | What it ends | Where execution goes next | Typical use |
|---|---|---|---|
| break | The nearest loop (or n loops) | First command after done | Stop searching once found |
| continue | Only the current iteration | Next round of the same loop | Skip a bad item, keep going |
| return | The current function | Line after the function call | Report success or failure to the caller |
| exit | The whole script or subshell | Back to the calling shell or CI job | Fatal error, or the script is done |

Bash happens to let a `break` written inside a function end a loop in the code that called it. POSIX leaves this unspecified and other shells behave differently, so do not build on it. Have the function `return` a status and put the `break` in the loop itself.

---

## 8. Common Myths

**✅ Pros**

- Reality: break only leaves a loop; the script carries on after done.
- Reality: break inside a case branch ends the surrounding loop, not just the case.
- Reality: a plain break leaves one loop; nested loops need break n or a function.
- Reality: break with a flag or a function is clean, readable shell scripting.

**❌ Cons**

- Myth: break stops the whole script like exit does.
- Myth: break inside case works like break inside a C switch.
- Myth: one break gets you out of every loop at once.
- Myth: using break is a hack and good loops never need it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No break after the goal is reached | The loop keeps running and wastes minutes, like Laksh's 300 second wait | Break as soon as the result is known |
| No record of why the loop ended | Failure looks like success and CI goes green | Set a flag before break and check it after done |
| Endless while true with no limit | A stuck dependency hangs the job until the CI timeout | Count attempts and break or exit after a maximum |
| Plain break in nested loops | Only the inner loop ends and the search keeps going | Use break 2 or move the inner loop into a function |
| Setting a flag inside a piped while loop | The flag is lost because the loop ran in a subshell | Use done < file or process substitution |
| break placed outside any loop | bash only warns and continues, hiding the bug | Run shellcheck; it flags misplaced break |

---

## 10. Interview Questions on This Topic

break comes up in shell scripting rounds, usually inside a "write a retry loop" or "what does this script print" question.

| Question | What a strong answer includes |
|---|---|
| What does break do in bash? | Ends the nearest for, while, until or select loop and runs the command after done |
| break versus continue? | break ends the loop, continue skips the rest of one iteration |
| How do you leave two nested loops? | break 2, or a function with return, and why deep break n hurts readability |
| Write a retry loop for a health check | Limit on attempts, curl timeout, break on success, flag, exit 1 on failure |
| Why is my variable empty after the loop? | Piped while runs in a subshell; feed the loop with redirection instead |

#### A weak answer and a strong one

> break is used to come out of a loop.

> break ends the nearest for, while, until or select loop, and break n ends n nested loops. Execution continues after done, so the script keeps going. I pair it with a flag so the code after the loop knows whether we broke on success or ran out of tries. In our deploy pipeline a health check loop without break waited the full five minutes on every release and passed even when the app never came up; adding break, a flag and exit 1 fixed both.

The strong answer covers the rule, the nested case, the follow up problem of knowing why a loop ended and a real use. Interviewers usually ask next how to make it fail the pipeline, and this candidate has already answered that.

---

## 11. Try This Today

This takes about 15 minutes on any Linux machine, WSL, or a free tier cloud instance.

1. Start a tiny web server that comes up late: `(sleep 25; python3 -m http.server 8080) &`
2. Save the fixed `wait-healthy.sh` from section 4, run `chmod +x wait-healthy.sh`, then run `./wait-healthy.sh http://localhost:8080/`.
3. Watch it report a few failed attempts, then stop at the first success instead of running 30 rounds.
4. Stop the server with `kill %1`, change `max_attempts` to 3 and run the script again. Check `echo $?` prints 1.
5. Remove the `break` line, run it once more with the server up, and time how much longer it takes with `time ./wait-healthy.sh http://localhost:8080/`.
6. Run `shellcheck wait-healthy.sh` and fix anything it reports.

When Laksh rolled the fixed step out to all nine pipelines, average release time dropped from just over 5 minutes to under 1, and the next time an app failed to start, the pipeline went red within 300 seconds instead of quietly passing.

---

## 12. Key Takeaways

- `break` ends the nearest for, while, until or select loop and continues after its `done`.
- `break n` leaves n nested loops; `break 0` is an error and a larger n leaves them all.
- A `break` inside a `case` branch ends the loop around the case.
- Pair `break` with a flag or a function return, so the code after the loop knows whether it succeeded.
- Every polling loop needs a maximum attempt count, a timeout on each attempt and an `exit 1` when it gives up.
- Next up is **continue**, which skips just the current round of a loop instead of ending the whole loop.
