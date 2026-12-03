# set -e

*Scripting › Error Handling & Debugging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-set-e

Trisha worked on the platform team of a payments company in Gurugram. Every night at 1 AM a bash script read the day's settlement log and emailed a report to 2,400 merchants, so each shop owner knew how much money would land in their bank account. After an old incident where the script carried on past a failed step, the team had added `set -e` at the top. Everyone agreed the script was now safe.

One Tuesday the reports never went out. There was no error in the cron mail, no alert and no line in the log after 1:00:04 AM. By 9:30 AM support had 340 tickets from merchants asking where their money was. The money was fine. Only the report was missing, and the script had died without a word.

The cause took Trisha an hour to find: for the first time in months, not a single payment had failed. `grep -c FAILED` found nothing, returned exit status 1, and `set -e` did exactly what it was told. This lesson is about what `set -e` really does, where it helps and where it surprises you.

![Map of this topic. At the top is set -e. Below it are six parts: what it does, exit on an unchecked failure. Where it looks away, inside if, double ampersand, double pipe and the not operator. Surprise exits, from grep, diff and count plus plus. Hidden misses, from local, functions and command substitution. Messages and fixes, Trisha's settlement report. And interview questions, what they really ask.](../images/scripting-set-e/1796026326768-661195962.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What set -e Does

> 💡 **In one line**
> 
> set -e tells bash to exit immediately, with the same status, when a command fails and nothing in the script is checking that failure.

In the previous topic you checked commands one by one with `if` and `||`. `set -e` is the automatic version. Its long name is `errexit`, and it turns "keep going no matter what" into "stop at the first unhandled failure". That one line has prevented countless deploys from running on top of a failed download.

But it follows precise rules, not intentions. It does not know which failures you care about. It only knows which ones were checked, and that gap is where both its value and its surprises come from.

---

## 2. Turning It On and Watching It Work

There are three ways to switch it on, and one way to switch it off:

- **set -e:** near the top of the script, the most common form.
- **set -o errexit:** the same option with a readable name.
- **#!/bin/bash -e:** in the shebang. This is ignored if someone runs `bash script.sh`, so prefer the `set` line.
- **set +e:** turns it off again, for example around a block where failures are expected.

```bash
#!/usr/bin/env bash
set -e

echo "step 1: copy config"
cp /etc/hostname /tmp/hostname.bak
echo "step 2: list releases"
ls /opt/app/releases/missing
echo "step 3: restart"
```

*A tiny script where step 2 fails.*

On an Ubuntu 24.04 server the run looks like this; the error text comes from GNU `ls`:

```plaintext
$ ./demo.sh; echo "exit status: $?"
step 1: copy config
step 2: list releases
ls: cannot access '/opt/app/releases/missing': No such file or directory
exit status: 2
```

Step 3 never ran, and the script passed on the exact status from `ls`. Many tools you already use turn this behaviour on for you:

| Where the script runs | Is errexit on? | What that means |
|---|---|---|
| GitHub Actions run step, no shell set | Yes, it runs bash -e | The step fails on the first failing line |
| GitHub Actions with shell: bash | Yes, plus pipefail | Pipelines also fail on any stage |
| Dockerfile RUN line | No, plain /bin/sh -c | Only the last command's status fails the build; chain with && |
| Your own script or cron job | Only if you add it | Default bash keeps going after failures |

---

## 3. Where set -e Deliberately Looks Away

`set -e` ignores a failure when the script is clearly testing that command. The bash manual lists the cases, and they all make sense once you see them as "someone is already handling this".

![Decision flow for set -e, top to bottom. A command fails with a non zero status, shown in black. Is it being tested, by if, while, until or the not operator, highlighted in yellow? If yes, the script continues because the test handles it. If no, is it inside a double ampersand or double pipe list and not the last part, highlighted in yellow? If yes, the script continues because the list handles it. If no, the shell exits with that same status, shown in black.](../images/scripting-set-e/1796026327634-874597067.png)

*set -e only acts on failures that nothing else is checking.*

| The failing command is... | Does set -e exit? | Example |
|---|---|---|
| A plain command on its own line | Yes | cp a b |
| The condition of if, elif, while or until | No | if grep -q x f; then |
| Before && or \|\| in a list | No | mkdir d \|\| echo skip |
| The last part of an && or \|\| list | Yes | true && false |
| Inverted with ! | No | ! grep -q x f |
| Any stage of a pipeline but the last | No, unless pipefail is on | false \| sort |

---

## 4. Failures That Are Not Errors

Several everyday commands use a non zero status to mean "no" rather than "broken". Under `set -e`, an unchecked "no" kills the script. This is exactly what happened to Trisha:

![How a harmless grep killed the report. Top row, left to right: grep minus c FAILED finds no matches and prints 0. grep exits 1, because no match is status 1, highlighted in yellow. The assignment failed equals dollar parenthesis takes status 1, highlighted in yellow. Bottom row: set -e fires with no message and exit status 1. No report is sent and 2,400 merchants wait, shown in black.](../images/scripting-set-e/1796026328266-17407589.png)

*A variable assignment takes the status of its command substitution, so a quiet grep became a fatal error.*

| Command | Returns non zero when | Under set -e |
|---|---|---|
| grep, grep -c | Nothing matches | Script exits on a perfectly good day |
| diff | Files differ (status 1) | Exits on the very result you wanted to see |
| ((count++)) with count at 0 | The expression's value is 0 | Exits on the first loop pass in bash 4.1 and later |
| [ -f x ] && action as a function's last line | The test is false | The function returns 1 and the caller exits |

The last row needs a closer look, because the `&&` itself is safe but its status leaks out of the function:

```bash
set -e

warn_if_old() {
  [ -f /tmp/old.flag ] && echo "old flag present"
}

warn_if_old
echo "this never prints when the flag is missing"
```

Write `count=$((count + 1))` instead of `((count++))`, and end such functions with an `if` block or an explicit `return 0`.

---

## 5. Failures set -e Quietly Misses

The opposite problem is worse, because nothing tells you. These failures slip straight past `set -e`:

- **local with a command substitution:** `local out=$(curl -fsS "$url")` returns the status of `local`, which is 0. Declare first, then assign: `local out` on one line and `out=$(...)` on the next. ShellCheck warns about this as SC2155.
- **Functions called from a test:** if a function runs as the condition of an `if` or before `||`, `set -e` is switched off for every line inside it, not just the last one.
- **Inside $( ):** by default bash does not pass errexit into command substitutions, so `x=$(false; echo hi)` sets x to hi and succeeds. Bash 4.4 and later can change that with `shopt -s inherit_errexit`.
- **Pipelines:** only the last stage counts unless `set -o pipefail` is on, which gets its own topic soon.

```bash
set -e

deploy() {
  cp build.tar.gz /opt/app/
  echo "copied"
}

if deploy; then
  echo "deploy ok"
fi
```

*If cp fails, the function still prints copied and deploy ok, because the whole function runs as an if condition.*

> **Note**
> 
> set -e is a safety net, not a substitute for checking the commands that matter. Keep explicit checks on downloads, deploys and anything destructive.

---

## 6. Allowing Expected Failures

When a non zero status is a normal answer, say so in the code. There are three clean ways:

```bash
failed=$(grep -c 'status=FAILED' "$log" || true)

if grep -q 'batch=complete' "$log"; then
  echo "batch finished"
fi

rc=0
diff -q old.conf new.conf || rc=$?
if [ "$rc" -eq 1 ]; then
  echo "config changed"
fi
```

*|| true when any result is fine, if when you want to branch, and rc=$? when the exact code matters.*

On a quiet night the first line now stores the count instead of ending the script:

```plaintext
$ grep -c 'status=FAILED' /var/log/settlement/2026-11-24.log || true
0
```

Use `|| true` only on commands you have thought about. Sprinkled everywhere, it simply switches `set -e` off one line at a time.

---

## 7. Adding a Message with an ERR Trap

The worst part of Trisha's night was the silence. `set -e` exits without printing anything of its own. Pair it with the ERR trap from the previous topic and every unexpected exit explains itself. With `set -e` on, bash runs the ERR trap first and then exits, so the handler does not even need its own `exit`.

```bash
set -e
trap 'echo "settlement.sh: line $LINENO: $BASH_COMMAND exited with $?" >&2' ERR
```

*$LINENO and $BASH_COMMAND point at the failing line; $? is its status.*

Had this been in place that Tuesday, the cron mail would have contained one line pointing straight at the cause:

```plaintext
settlement.sh: line 9: failed=$(grep -c 'status=FAILED' "$log") exited with 1
```

Many teams start every script with `set -Eeuo pipefail`. The `-E` makes functions inherit the ERR trap, and `-u` and `pipefail` are the next two topics.

---

## 8. Trisha's Report, Fixed Properly

Here is the corrected script. It passes ShellCheck with no warnings.

```bash
#!/usr/bin/env bash
set -e
trap 'echo "settlement.sh: line $LINENO: $BASH_COMMAND exited with $?" >&2' ERR

today=$(date +%F)
log="/var/log/settlement/$today.log"
report="/srv/reports/settlement-$today.csv"

if ! grep -q 'batch=complete' "$log"; then
  echo "settlement.sh: batch for $today is not complete yet" >&2
  exit 3
fi

failed=$(grep -c 'status=FAILED' "$log" || true)
settled=$(grep -c 'status=SETTLED' "$log" || true)

/opt/settlement/build-report --date "$today" --out "$report"
/opt/settlement/send-report --to merchants --file "$report"

echo "report sent: $settled settled, $failed failed"
```

*settlement.sh: strict by default, explicit about expected failures, never silent.*

On the next quiet night, with zero failed payments, the cron mail on the reporting server showed:

```plaintext
report sent: 18342 settled, 0 failed
```

1. **Found the line:** reran the script with `bash -x` and saw it stop right after `grep -c`.
2. **Marked expected failures:** added `|| true` to both counts, where zero is a valid answer.
3. **Checked the real precondition:** the script now exits 3 with a message if the batch is not complete.
4. **Added the ERR trap:** any future unexpected exit names its line and command.
5. **Searched the other scripts:** found the same `grep -c` pattern in two more cron jobs and fixed them too.

> 💡 **What changed**
> 
> set -e stayed. What went away was the belief that it made the script safe by itself. Trisha now treats it as one layer: set -e stops on surprises, explicit checks handle the failures that matter, || true documents the ones that do not, and the ERR trap makes sure no exit is ever silent again.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: set -e skips failures inside if, while, && and || lists, and inside functions called from them.
- Reality: a non zero status can be a normal answer, so grep and diff need care.
- Reality: set -e exits silently; an ERR trap adds the message.
- Reality: set -e and explicit checks work together, each covering the other's gaps.

**❌ Cons**

- Myth: set -e catches every failure in the script.
- Myth: non zero always means something broke.
- Myth: set -e tells you which line failed.
- Myth: with set -e you no longer need to check commands.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Unchecked grep or grep -c | Script dies when nothing matches | Use if grep -q, or add \|\| true |
| ((count++)) under set -e | Script dies when count is 0 | count=$((count + 1)) |
| local x=$(cmd) | Failure of cmd is hidden | Declare local x, then assign |
| -e only in the shebang | Ignored when run as bash script.sh | Put set -e on its own line |
| No ERR trap | Script exits with no clue why | Trap ERR and print LINENO and BASH_COMMAND |

---

## 10. Interview Questions on This Topic

set -e is a favourite interview topic because a confident wrong answer is so common.

| Question | What a strong answer includes |
|---|---|
| What does set -e do? | Exits on an unchecked non zero status, with that status |
| When does it not trigger? | if and while tests, && and \|\| lists except the last part, !, non last pipeline stages |
| Why might a script with set -e die on a good day? | grep or diff returning 1, ((count++)) at 0 |
| How do you allow one command to fail? | \|\| true, an if, or capture with \|\| rc=$? |
| Is set -e enough on its own? | No; pair with pipefail, -u, an ERR trap and explicit checks |

#### A weak answer and a strong one

> set -e makes the script stop if any command fails, so it is always safe to use.

> set -e exits on the first unchecked failure. It is deliberately ignored inside if and while conditions, in && and || lists except the last command, after !, and in any function called from those places. It also misses local x=$(cmd) and pipeline stages unless pipefail is on. On the other side it can kill a script when grep finds nothing. So I use it with an ERR trap for a message, mark expected failures with || true, and still check critical steps explicitly. A silent grep -c exit once stopped a settlement report for 2,400 merchants.

The strong answer shows both halves: what `set -e` catches, what it misses, and how a real team works around both.

---

## 11. Try This Today

Any bash 5 shell works: WSL, a Multipass VM or a free tier Ubuntu instance. Allow about 20 minutes.

- **See it stop:** write the demo script above, run it, and check `echo $?`.
- **See it surprise you:** add `count=0` and `((count++))` under `set -e`, then `grep -c nomatch /etc/hostname` in an assignment. Watch both end the script.
- **See it miss:** call a function containing `false; echo still here` from an `if` and note that the echo runs.
- **Fix and explain:** add the ERR trap, replace the risky lines with `|| true` or `count=$((count + 1))`, and run ShellCheck on the result.

---

## 12. Key Takeaways

- set -e exits with the failing command's status when that failure is not being checked.
- It looks away inside if and while conditions, && and || lists except the last part, after !, and in functions called from those places.
- grep, diff and ((count++)) can return non zero on a good day and end the script.
- local x=$(cmd), command substitutions and non last pipeline stages can hide failures from it.
- Pair set -e with an ERR trap, || true for expected failures and explicit checks on critical steps.
- Next up is **set -u**, which makes bash stop when a script uses a variable that was never set, before a typo can turn into rm -rf on the wrong path.
