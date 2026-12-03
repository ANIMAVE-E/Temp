# Logical Operators

*Scripting › Data Types & Operators*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-logical-operators

Aadhya was an SRE at a cloud kitchen company in Hyderabad that took about 60,000 orders a day. A small Linux box called `db-backup-01` pulled a PostgreSQL dump every night, and at 1:30 AM a cron job cleaned up dumps older than seven days. The cleanup was one line, written two years earlier by someone who had since left: `cd /mnt/backups/orders; find . -mtime +7 -delete`.

One Tuesday the box rebooted after a kernel patch and the NFS share did not mount. The `cd` failed, but the semicolon does not care whether the previous command worked. `find` ran anyway, in the cron job's starting directory, the deploy user's home folder. That folder also held a small reporting service. In two seconds about 3,400 files older than seven days were gone, including its config and part of its Python virtual environment. At 9 AM the service would not start, 180 restaurant partners got no daily sales report, and the team spent two hours rebuilding it. The fix Aadhya shipped that afternoon was mostly two characters: `&&` in place of `;`. This lesson is about those characters and their friends.

![Map of this topic. A black header node named Logical Operators points to a dashed box with six parts. In yellow: AND and OR, the && and || operators between commands, and NOT, where ! flips the exit status. In white: logic inside tests with double brackets, single brackets and double parentheses; precedence, which operator binds first; and the a && b || c trap, which is not a real if-else. In grey: Aadhya's cleanup job and interviews.](../images/scripting-logical-operators/1796027208129-59818029.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Logical Operators Do

> 💡 **In one line**
> 
> Logical operators join or flip exit statuses: && runs the next command only if the previous one succeeded, || runs it only if the previous one failed, and ! turns success into failure and back, so a script can make decisions without a full if block.

Bash has three logical operators, and they work in two places. Between whole commands they decide *whether the next command runs at all*. Inside a test like `[[ ]]` or `(( ))` they combine several conditions into one answer.

- **&& (AND):** the right side runs only when the left side exits with status 0.
- **|| (OR):** the right side runs only when the left side exits with a non zero status.
- **! (NOT):** inverts a status. 0 becomes 1, and any non zero becomes 0.

Remember from the previous topics that Bash has no real true or false. Every command returns an exit status between 0 and 255, and 0 means success. Logical operators simply read that number.

---

## 2. && and || Between Commands

Type these into a terminal. They behave the same on Bash 3.2 on a Mac and Bash 5.2 on Ubuntu 24.04.

```bash
true && echo "ran because true"
false && echo "never printed"
echo "status: $?"
false || echo "ran because false"
```

```plaintext
ran because true
status: 1
ran because false
```

This is called **short circuit** evaluation. Bash stops as soon as the answer is known. If the left side of `&&` fails, the whole list has already failed, so there is no point running the right side. If the left side of `||` succeeds, the list has already succeeded.

![Short circuit flow from top to bottom. First Bash runs the left command, for example cd /mnt/backups/orders. A yellow decision checks whether its exit status is 0. On 0, success, && runs the right side and || skips it. On 1 to 255, failure, || runs the right side and && skips it. Both paths end in a black node: the list status is the status of the last command that actually ran.](../images/scripting-logical-operators/1796027209043-941917041.png)

*Bash looks only at the exit status of the left side to decide whether the right side runs.*

These patterns appear in almost every production script:

```bash
mkdir -p /opt/app/releases && cp app.tar.gz /opt/app/releases/
cd "$backup_dir" || exit 1
command -v jq >/dev/null || { echo "jq is not installed" >&2; exit 1; }
systemctl is-active --quiet nginx && echo "nginx is up"
```

*Chain a step only on success, stop on failure, check a dependency, and test a service in one line.*

The braces in the third line group two commands so both run on failure. Note the spaces after `{` and the semicolon before `}`. Bash insists on both. Parentheses would also group them, but they start a subshell, so an `exit` inside them would only leave the subshell, not your script.

---

## 3. ! Flips the Result

Many useful commands tell you about success, but you want to act on failure. `!` lets you say that directly.

```bash
if ! grep -q '^deploy:' /etc/passwd; then
  echo "user deploy is missing"
fi
! systemctl is-active --quiet nginx && echo "nginx is down"
```

Put a space after `!`. Without it, an interactive Bash may treat `!grep` as a history expansion and try to rerun your last grep command.

There is one subtle rule to remember. Under `set -e`, a command that starts with `!` never stops the script, whatever its result. The same goes for every command in an && or || list except the last one. That is by design, because those failures are "expected" and you are handling them yourself. It also means `set -e` will not save you from a broken chain, so check the important steps explicitly.

---

## 4. Logic Inside [[ ]], [ ] and (( ))

Inside a test you combine conditions instead of commands. Each test style has its own rules.

| Style | AND | OR | NOT | Grouping | Notes |
|---|---|---|---|---|---|
| [[ ]] (Bash) | && | \|\| | ! | ( ) | Best choice for Bash scripts; no word splitting surprises |
| (( )) (Bash) | && | \|\| | ! | ( ) | Whole number maths only, like C |
| [ ] (POSIX) | [ a ] && [ b ] | [ a ] \|\| [ b ] | ! [ a ] | { ...; } | Use separate tests joined by shell operators |
| [ ] legacy | -a | -o | ! | \( \) | Ambiguous with some values; ShellCheck warns (SC2166) |

```bash
env=prod
approved=yes
free_gb=42
if [[ $env == prod && $approved == yes ]]; then echo "prod deploy allowed"; fi
if (( free_gb > 20 && free_gb < 500 )); then echo "disk looks sane"; fi
if [ "$env" = prod ] && [ "$approved" = yes ]; then echo "POSIX style works too"; fi
```

*The same AND check in three styles. Run in Bash.*

```plaintext
prod deploy allowed
disk looks sane
POSIX style works too
```

Inside `[[ ]]`, Bash also short circuits. In `[[ -f $file && $(wc -l < "$file") -gt 0 ]]` the line count only happens when the file exists. Use that to avoid errors from the second check.

> **Note**
> 
> Write a script for /bin/sh, such as an Alpine container entrypoint, and `[[ ]]` and `(( ))` are not available. Use separate `[ ]` tests joined by && and || instead of -a and -o.

---

## 5. Precedence: Who Binds First

This is where most bugs hide. Between commands, && and || have **equal precedence** and are read left to right. That is different from almost every programming language you know.

```bash
true || echo "one" && echo "two"
```

```plaintext
two
```

Read it as `(true || echo one) && echo two`. The first part succeeds without printing anything, so `two` runs. Many people expect nothing to print, because in C or Python AND binds tighter than OR.

Inside `[[ ]]` and `(( ))` the rules match other languages: ! first, then &&, then ||. So `[[ $a == 1 || $b == 2 && $c == 3 ]]` means `$a == 1 || ($b == 2 && $c == 3)`.

> 💡 **The safe habit**
> 
> When a line mixes && and ||, add grouping even when you know the rules: ( ) inside [[ ]], or { ...; } between commands. The next person reading the script at 2 AM will not have to remember precedence tables.

---

## 6. The a && b || c Trap

This one liner looks like a compact if-else:

```bash
[[ -d $backup_dir ]] && rotate_backups || echo "backup dir missing"
```

It is not. If the directory exists but `rotate_backups` fails, the || part runs too, and the log says the directory is missing when the real problem was the rotation. ShellCheck flags this pattern as SC2015. The rule is simple: `c` runs when `a` fails *or* when `b` fails.

| a | b | Does c run? | What you probably wanted |
|---|---|---|---|
| succeeds | succeeds | No | No |
| succeeds | fails | Yes | No, report that b failed |
| fails | not run | Yes | Yes |

Use the one liner only when `b` cannot fail, such as a plain `echo`. For anything that does real work, write a proper `if`, which you will meet in detail two topics from now.

---

## 7. Aadhya's Cleanup Script, Fixed

Aadhya did not stop at swapping `;` for `&&`. The new script checks every assumption before it deletes anything, and each check uses a logical operator.

1. **Is the share mounted?** `! mountpoint -q` catches the exact failure from Tuesday.
2. **Can we enter the folder?** `cd ... || { alert; exit 1; }` stops the script on failure.
3. **Are the settings sane?** One `[[ ]]` test checks the folder is writable and the retention is at least 3 days.
4. **Delete only matching dumps** with `-maxdepth 1` and a name pattern, never every old file.
5. **Report honestly** with a real if-else instead of a && b || c.

![Cleanup script flow in two rows. Top row from left to right: share mounted, checked with mountpoint -q, in yellow; cd works, using cd dir || exit 1, in white; settings safe, using double brackets with -w and days -ge 3, in yellow. Bottom row: delete old dumps with find -mtime +7 -delete, in white, then report the result with a log or alert using a real if, in black.](../images/scripting-logical-operators/1796027211388-970579030.png)

*Every step guards the next one. Any failure stops the script before it deletes anything.*

```bash
#!/usr/bin/env bash
set -uo pipefail

mount_dir="/mnt/backups"
backup_dir="$mount_dir/orders"
keep_days=7

alert() {
  logger -t backup-cleanup "$1"
  echo "ALERT: $1" >&2
}

if ! mountpoint -q "$mount_dir"; then
  alert "$mount_dir is not mounted, nothing deleted"
  exit 1
fi

cd "$backup_dir" || { alert "cannot enter $backup_dir"; exit 1; }

[[ -w . && $keep_days -ge 3 ]] || { alert "unsafe settings, nothing deleted"; exit 1; }

old=$(find . -maxdepth 1 -name 'orders-*.sql.gz' -mtime +"$keep_days" | wc -l)

if find . -maxdepth 1 -name 'orders-*.sql.gz' -mtime +"$keep_days" -delete; then
  echo "removed $old old dumps from $backup_dir"
else
  alert "find failed while deleting in $backup_dir"
  exit 1
fi
```

*cleanup-backups.sh, checked with ShellCheck with no warnings.*

To prove it, Aadhya unmounted the share on a staging copy of the box and ran the script by hand. The output on Ubuntu 24.04 looked like this:

```plaintext
ALERT: /mnt/backups is not mounted, nothing deleted
```

With the share mounted, the next night's run printed `removed 1 old dumps from /mnt/backups/orders` and left everything else alone. The reporting service has not lost a file since.

---

## 8. Common Myths

**✅ Pros**

- Reality: && and || are about exit statuses, so they work with any command, not only tests.
- Reality: between commands, && and || have equal precedence and run left to right.
- Reality: a && b || c runs c when b fails, so it is not an if-else.
- Reality: set -e ignores failures in every part of an && or || list except the last.

**❌ Cons**

- Myth: && and || only work inside [ ] or [[ ]].
- Myth: && always binds tighter than ||, like in C or Python.
- Myth: a && b || c is a short way to write if-then-else.
- Myth: with set -e on, any failed command stops the script.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using ; between dependent steps | Later steps run after an earlier one fails | Join them with && or check with \|\| |
| cd dir without a check | Commands run in the wrong folder | cd "$dir" \|\| exit 1 |
| Writing ( echo err; exit 1 ) | exit leaves only the subshell | Use { echo err; exit 1; } |
| Using -a and -o in [ ] | Breaks with some values, hard to read | [ a ] && [ b ] or [[ a && b ]] |
| Mixing && and \|\| without grouping | Left to right order surprises you | Group with { } or ( ) inside [[ ]] |
| Typing !grep with no space | History expansion in an interactive shell | Always write ! grep |

---

## 10. Interview Questions on This Topic

Logical operators come up in scripting rounds and in "read this script and find the bug" questions.

| Question | What a strong answer includes |
|---|---|
| What does cmd1 && cmd2 do? | cmd2 runs only if cmd1 exits 0; short circuit evaluation |
| Difference between ; and &&? | ; always runs the next command; && depends on the exit status |
| Is a && b \|\| c the same as if-else? | No, c also runs when b fails; SC2015; use if |
| Precedence of && and \|\|? | Equal and left to right between commands; && first inside [[ ]] and (( )) |
| Why avoid -a and -o? | Obsolescent, ambiguous parsing; use separate tests or [[ ]] |
| How does set -e treat && lists? | Failures before the last command in the list do not stop the script |

#### A weak answer and a strong one

> && means AND and || means OR, so I use them to combine conditions.

> && and || read exit statuses. The right side of && runs only on success and the right side of || only on failure, and Bash stops as soon as the answer is known. Between commands they have equal precedence, so I group mixed chains. I avoid a && b || c for real work because c runs when b fails too. We once had a cleanup job that used ; after cd, and it deleted files in the wrong folder when an NFS mount failed, so now every cd is followed by || exit 1.

The strong answer explains the mechanism, names two traps and ends with a real bug, which shows the candidate has actually run scripts in production.

---

## 11. Try This Today

This takes about 15 minutes on any Linux machine, WSL or a free tier cloud instance.

- **Short circuit:** run `false && echo A || echo B` and `true && false || echo C`, then predict each output before pressing Enter.
- **Precedence:** run `true || echo one && echo two` and explain why `two` appears.
- **Safe cd:** write a five line script that does `cd /does/not/exist || exit 1` followed by `touch marker`, run it, and confirm no marker file appears.
- **Lint:** install ShellCheck with `sudo apt install shellcheck`, add `[ -f a -a -f b ]` and `x && y || z` to a script, and read the SC2166 and SC2015 warnings.

---

## 12. Key Takeaways

- && runs the next command only on success, || only on failure, and ! flips an exit status.
- A semicolon ignores failure, so use && or || whenever a step depends on the one before it.
- Inside [[ ]] and (( )), use && and ||; inside [ ], join separate tests instead of using -a and -o.
- Between commands, && and || have equal precedence and run left to right, so group mixed chains.
- a && b || c is not an if-else; use a real if when b can fail.
- Next up is **String Operations**, which shows how to measure, slice, replace and trim text in Bash with parameter expansion, so scripts can build file names, read versions and clean up input without extra tools.
