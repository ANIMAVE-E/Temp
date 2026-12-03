# case

*Scripting › Control Flow*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-case

Veer was a site reliability engineer at a food delivery startup in Chennai. The team managed about 30 services on a fleet of EC2 instances with a home grown helper called `appctl.sh`. Engineers typed `appctl.sh restart payments` or `appctl.sh logs orders`, and the script turned that into the right `systemctl` or `journalctl` command. Over two years it had grown into a 140 line chain of if and elif checks on `$1`, with no final else.

On a Friday at 9:10 PM, right in the dinner peak, the payment service started timing out. The on call engineer typed `appctl.sh restrat payments`. The typo matched none of the branches, the script printed nothing, exited with status 0, and the engineer moved on to watch the dashboards. For the next 18 minutes payments stayed broken, about 2,300 orders failed, and the business lost close to ₹9 lakh in order value before someone checked `systemctl status` by hand. Veer's job the next Monday was to rewrite the helper so this could never happen again, and the tool for that is the **case** statement.

![Map of this topic. A black header node labelled case points to six parts. One value, many patterns, the case in esac shape. Glob patterns such as a or b, star, question mark and bracket sets like Y or y. Choosing between case and elif, when each one wins. Real uses such as OS detection, prompts and file names. Veer's appctl, a typo that did nothing. And interview questions, what they really ask.](../images/scripting-case/1796025777419-435136391.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What case Actually Is

> 💡 **In one line**
> 
> A `case` statement takes one value, compares it against a list of patterns from top to bottom, runs the commands of the first pattern that matches, and ends at `esac`.

In the previous topic you saw elif chains that tested the same variable again and again: `[ "$ENV" = "prod" ]`, then `[ "$ENV" = "staging" ]`, and so on. `case` says the same thing once, more clearly, and adds pattern matching for free.

```bash
case WORD in
  PATTERN1)
    commands
    ;;
  PATTERN2|PATTERN3)
    commands
    ;;
  *)
    commands when nothing matched
    ;;
esac
```

*The shape of every case statement. `esac` is case spelt backwards, just like fi.*

- **case WORD in:** the value to test, usually a quoted variable like `"$1"`.
- **PATTERN):** a glob pattern followed by a closing bracket. `|` means or.
- **;;:** ends that branch. bash jumps to `esac` and continues after it.
- ***):** matches anything, so as the last pattern it acts as the default.

---

## 2. How bash Matches a Value

bash expands the word once, then walks the patterns in order. The first pattern that matches wins, its commands run up to `;;`, and every later pattern is skipped, even if it would also match.

![How a case statement runs, from top to bottom. First bash expands the word once, case dollar ACTION in. A yellow decision checks pattern 1, start or stop. On a match its commands run until the double semicolon. On no match a second yellow decision checks pattern 2, restart or reload, which also leads to running its commands on a match. On no match the grey default star pattern runs, printing usage and exiting 2. Both paths end at a black esac node, and the script continues.](../images/scripting-case/1796025778239-333167552.png)

*Patterns are checked in order, and the default star pattern catches everything else.*

Three details matter a lot in real scripts:

- **Patterns are globs, not regex:** they work like file name wildcards. `*.log` means anything ending in .log. There is no `+`, `\d` or `^` here.
- **No match is not an error:** if nothing matches and there is no `*)`, the case does nothing and its exit status is 0. That is exactly how Veer's typo slipped through silently.
- **Quoting the pattern turns off globbing:** with `x="*.log"`, the pattern `"$x")` only matches the literal text `*.log`, while `$x)` matches app.log.

---

## 3. Patterns You Will Actually Use

| Pattern | Matches | Typical use |
|---|---|---|
| prod) | Exactly prod | Environment names, sub commands |
| start\|stop) | start or stop | Aliases that share one action |
| *.gz) | Anything ending in .gz | File types in cleanup scripts |
| backup-*) | Anything starting with backup- | Name prefixes |
| v?.*) | v, one character, a dot, then anything | Version tags like v2.4 |
| [Yy]\|[Yy][Ee][Ss]) | y, Y, yes, YES, Yes and so on | Confirmation prompts |
| *) | Anything at all | The default branch, always last |

#### A safe confirmation prompt

```bash
#!/usr/bin/env bash
read -r -p "Drop the staging database? [y/N] " answer

case "$answer" in
  [Yy]|[Yy][Ee][Ss])
    echo "Dropping staging database"
    ;;
  *)
    echo "Cancelled"
    ;;
esac
```

*The capital N in [y/N] tells the user that pressing Enter means no. The default branch makes that true: an empty answer, a typo or `maybe` all cancel.*

#### Order still matters

This cleanup loop sorts files by name. Look at what happens to the backup file:

```bash
for f in app.log app.log.1.gz backup-2026-11-30.tar.gz config.yaml; do
  case "$f" in
    *.gz)     echo "$f: compressed, keep 30 days" ;;
    *.log)    echo "$f: live log, rotate" ;;
    backup-*) echo "$f: backup, never touch" ;;
    *)        echo "$f: ignore" ;;
  esac
done
```

```plaintext
app.log: live log, rotate
app.log.1.gz: compressed, keep 30 days
backup-2026-11-30.tar.gz: compressed, keep 30 days
config.yaml: ignore
```

The backup ends in .gz, so `*.gz)` catches it first and it is marked for deletion after 30 days. Move `backup-*)` above `*.gz)` and it gets the right label. Just like elif, put the most specific pattern first.

---

## 4. A Real Use: One Script for Every Linux Distribution

Bootstrap scripts often need to install a package on whatever Linux they land on. Every modern distribution ships `/etc/os-release` with an `ID` field, which makes a perfect case value:

```bash
#!/usr/bin/env bash
. /etc/os-release

case "$ID" in
  ubuntu|debian)
    sudo apt-get update && sudo apt-get install -y jq
    ;;
  rhel|rocky|almalinux|fedora|amzn)
    sudo dnf install -y jq
    ;;
  *)
    echo "Unsupported distribution: $ID" >&2
    exit 1
    ;;
esac
```

*The dot command loads the variables from /etc/os-release into the script. Amazon Linux 2023 reports `ID=amzn` and uses dnf.*

Running `shellcheck` on this prints one info level note, SC1091, saying it cannot follow `/etc/os-release` because the file is not on your laptop. That note is expected for system files and is not a bug.

On an Ubuntu 24.04 instance the first branch runs; on Amazon Linux 2023 the second one does. On something unexpected, such as Alpine with `ID=alpine`, the default branch stops the script with a clear message instead of failing halfway with `apt-get: command not found`.

---

## 5. case or elif: Picking the Right One

|  | case | elif chain |
|---|---|---|
| Tests | One value against many patterns | Any mix of commands and tests |
| Matching | Glob patterns with \| | Whatever [ ], [[ ]] or (( )) supports |
| Numbers and ranges | Not suited, no greater than | Natural with -ge or (( )) |
| Reading a long list | Very clean, one line per option | Repeats the variable on every line |
| Default branch | *) as the last pattern | Final else |
| Portability | POSIX, works in sh and bash | POSIX with [ ], bash only with [[ ]] |

A good habit: if you find yourself writing the same variable on three or more elif lines with plain string comparisons, rewrite it as a case. If the branches check different things, like whether a tool exists and then whether a port is open, stay with elif.

---

## 6. Fall Through and Case Insensitive Matching

bash 4.0 and later add two extra branch endings. You will rarely need them, but you will see them in other people's scripts.

| Ending | What happens next | Shell support |
|---|---|---|
| ;; | Stop, jump to esac | All POSIX shells |
| ;& | Run the next branch's commands without testing its pattern | bash 4.0 and later, zsh |
| ;;& | Keep testing the remaining patterns | bash 4.0 and later |

To match without caring about upper or lower case, turn on `nocasematch` before the case:

```bash
#!/usr/bin/env bash
shopt -s nocasematch
case "$1" in
  prod|production) echo "production" ;;
  *) echo "not production" ;;
esac
```

```plaintext
$ ./env.sh PROD
production
$ ./env.sh Staging
not production
```

> **Note**
> 
> macOS still ships bash 3.2 as /bin/bash, which does not understand ;& or ;;&. Scripts that only use ;; run everywhere, which is one more reason to keep to the simple form unless you control the bash version.

---

## 7. Veer's appctl, Rebuilt

Veer replaced the 140 line elif chain with this:

```bash
#!/usr/bin/env bash
set -euo pipefail

ACTION="${1:-}"
SERVICE="${2:-}"

usage() {
  echo "Usage: $0 {start|stop|restart|status|logs} SERVICE" >&2
  exit 2
}

[ -n "$SERVICE" ] || usage

case "$ACTION" in
  start|stop)
    sudo systemctl "$ACTION" "$SERVICE"
    ;;
  restart|reload)
    sudo systemctl restart "$SERVICE"
    systemctl is-active "$SERVICE"
    ;;
  status)
    systemctl status "$SERVICE" --no-pager
    ;;
  logs)
    journalctl -u "$SERVICE" -n 50 --no-pager
    ;;
  *)
    echo "Unknown action '$ACTION'" >&2
    usage
    ;;
esac
```

*appctl.sh, checked with ShellCheck. Exit status 2 is the common convention for wrong usage.*

![How the rebuilt appctl handles input, from top to bottom. An engineer types appctl restrat payments. A yellow decision, case on ACTION, asks which pattern matches. For start, stop or restart, a black node shows systemctl running and is-active confirming the result. For status or logs, a white node shows a read only view through systemctl status or journalctl. For anything else, a grey default node prints an error and the usage line and exits 2.](../images/scripting-case/1796025778916-344451711.png)

*Every possible input now ends in a known place. A typo can no longer look like success.*

The same typo from that Friday now looks like this on any of the servers:

```plaintext
$ ./appctl.sh restrat payments
Unknown action 'restrat'
Usage: ./appctl.sh {start|stop|restart|status|logs} SERVICE
$ echo $?
2
```

1. **Read arguments safely:** `${1:-}` and `${2:-}` keep `set -u` happy when arguments are missing.
2. **Check required input first:** a missing service name prints usage before anything runs.
3. **Group aliases:** `restart|reload)` shares one branch, so both words work.
4. **Confirm the result:** `systemctl is-active` prints `active` or fails, so the restart is verified, not assumed.
5. **Fail loudly on anything else:** the `*)` branch writes to stderr and exits 2.

The new script was 35 lines instead of 140. A month later, during another peak, an engineer typed `appctl.sh restat orders`, saw the usage line in under a second, fixed the typo and had the service back in 40 seconds.

> 💡 **Why this works**
> 
> The bug was never really the typo. It was a decision with no default, so an unexpected value quietly became a success. A case statement with a loud `*)` branch makes every input either a known action or a visible error.

---

## 8. Common Myths

**✅ Pros**

- Reality: case patterns are shell globs, so * and ? work like file name wildcards.
- Reality: if nothing matches and there is no *), case does nothing and returns 0.
- Reality: bash stops at the first matching pattern, so order decides overlaps.
- Reality: plain ;; works in every POSIX shell, while ;& and ;;& need bash 4 or later.

**❌ Cons**

- Myth: case patterns are regular expressions.
- Myth: an unmatched case fails the script.
- Myth: case checks every pattern and runs all that match.
- Myth: all branch endings work in every shell.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No *) default | Typos and unknown values do nothing silently | End with *) that prints usage and exits non zero |
| Forgetting ;; | syntax error near unexpected token | End every branch with ;; |
| Putting *) first | Every value matches the default | Keep *) as the last pattern |
| Using regex like ^v[0-9]+$ | Pattern never matches as expected | Use globs, or [[ =~ ]] when you need regex |
| Broad pattern above a narrow one | The narrow branch is unreachable | Put the most specific pattern first |
| Quoting a glob held in a variable | "$x" matches only the literal text | Leave pattern variables unquoted on purpose |

---

## 10. Interview Questions on This Topic

case questions are short, but they quickly show whether a candidate writes defensive scripts.

| Question | What a strong answer includes |
|---|---|
| When do you use case instead of elif? | One value against many fixed words or globs; elif for ranges and mixed checks |
| What kind of patterns does case use? | Shell globs with *, ?, [] and \| for alternatives, not regex |
| What happens when nothing matches? | Nothing runs and status is 0, so always add a *) default |
| What do ;; ;& and ;;& do? | Stop, fall through without testing, continue testing; the last two need bash 4+ |
| How do you match case insensitively? | shopt -s nocasematch, or bracket patterns like [Yy] |

#### A weak answer and a strong one

> case is like switch in other languages. You use it when there are many options.

> case compares one value against glob patterns from top to bottom and runs the first match, ending each branch with ;;. I use it for sub commands, OS detection from /etc/os-release and yes or no prompts, and always finish with a *) branch that prints usage and exits 2, because an unmatched case otherwise returns 0 and a typo looks like success. For ranges or checks on different things I use elif.

The strong answer explains matching, names real uses and shows why the default branch matters in production.

---

## 11. Try This Today

Build your own small helper in about 20 minutes on WSL, a Multipass VM or a free tier Ubuntu instance.

- **Step 1:** save the appctl.sh script above and run `shellcheck appctl.sh`.
- **Step 2:** try `./appctl.sh status cron` and `./appctl.sh logs cron`.
- **Step 3:** try a typo like `./appctl.sh stauts cron` and check that `echo $?` prints 2.
- **Step 4:** add a new `enable|disable)` branch that runs `sudo systemctl "$ACTION" "$SERVICE"`, and update the usage line.

---

## 12. Key Takeaways

- case matches one value against glob patterns in order and runs only the first match.
- Use | for aliases, * and ? for wildcards, and bracket sets like [Yy] for single characters.
- An unmatched case does nothing and returns 0, so always end with a *) default that fails loudly.
- Put specific patterns above broad ones, exactly as with elif.
- Prefer case when one variable is compared with fixed words, and elif for ranges and mixed checks.
- A case with a proper default turned Veer's silent 18 minute outage into a typo caught in one second.
- Next up is **for Loop**, which repeats the same commands for every item in a list, such as each server, each file or each service.
