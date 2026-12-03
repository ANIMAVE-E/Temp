# elif

*Scripting › Control Flow*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-elif

Sara looked after the servers of a logistics software company in Hyderabad. Their platform tracked about 1.2 lakh parcels a day for courier partners, and every scan landed in a PostgreSQL database on a 500 GB data disk. Sara had written a small bash script that cron ran every five minutes. It checked disk usage and posted a Slack message for a warning and paged the on call engineer for anything critical.

One Sunday the disk filled up completely. The database stopped accepting writes at 4:40 AM, and for almost three hours delivery agents across four cities saw scans fail with a red error. The script had been running all along. It had posted a cheerful yellow WARNING every five minutes, 34 times in a row, while nobody was paged. When Sara opened the script on Monday, the bug took ten seconds to find. The check for 80% came before the check for 95%, so at 97% the first check matched, and the second one never got a chance. Fixing it properly meant understanding how **elif** chains really work.

![Map of this topic. A black header node labelled elif points to six parts. First match wins, the rest are skipped. Order matters, strict checks go first. Config per environment for prod, staging and dev. Mixed conditions using files, commands and numbers. Sara's disk alert with OK, WARNING and CRITICAL levels. And interview questions, what they really ask.](../images/scripting-elif/1796025631670-897427719.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What elif Actually Is

> 💡 **In one line**
> 
> `elif` (short for else if) adds more conditions to an if, which bash tests from top to bottom, running only the block of the first condition that succeeds and skipping everything after it.

In the previous topic, if-else gave you two paths. Real decisions often have more: three environments, four alert levels, five ways a preflight check can fail. You could nest an if inside every else, but the code drifts to the right and becomes hard to read. `elif` keeps every option at the same level.

```bash
if CONDITION_1; then
  block 1
elif CONDITION_2; then
  block 2
elif CONDITION_3; then
  block 3
else
  block when nothing matched
fi
```

*You can have as many elif parts as you need. The final else is optional, but you will almost always want it.*

Each `elif` needs its own `then`, and there is still only one `fi` at the end. Python spells the same idea `elif` too, while languages like Java and C write `else if`. In bash, `else if` is a different thing: it opens a brand new nested if that needs its own `fi`.

---

## 2. How Bash Walks the Chain

bash runs the first condition. If its exit status is 0, it runs that block and jumps straight to `fi`. If not, it moves to the next `elif` and repeats. Only if every condition fails does the `else` block run.

![How bash walks an elif chain, from top to bottom. A yellow decision, if condition 1, asks whether its exit status is 0. If yes, block 1 runs and bash jumps to fi. If no, a second yellow decision, elif condition 2, is tested. If yes, block 2 runs and bash jumps to fi. If no, the grey else block runs because nothing matched. All three paths end at a black fi node, which notes that only one block ran.](../images/scripting-elif/1796025632411-453540357.png)

*At most one block runs. Conditions after the first match are never even evaluated.*

That last point matters in practice. Because later conditions are not run at all, a slow or risky command in a later `elif` costs nothing when an earlier one matches. It also means any side effects in those later conditions, such as a `curl` call or a file being created, simply do not happen.

> **Note**
> 
> Two conditions can both be true at the same time. elif does not complain about overlap. It just takes the first one it reaches, which is exactly why order decides the result.

---

## 3. Order Matters: Sara's Bug

Here is the shape of Sara's original script, with the usage value fixed at 97 so you can run it anywhere:

```bash
usage=97
if [ "$usage" -ge 80 ]; then
  echo "WARNING: disk at ${usage}%"
elif [ "$usage" -ge 95 ]; then
  echo "CRITICAL: disk at ${usage}%"
else
  echo "OK: disk at ${usage}%"
fi
```

```plaintext
WARNING: disk at 97%
```

97 is greater than or equal to 80, so the first condition matches and the chain ends. The CRITICAL branch is unreachable for every possible number: anything that is 95 or more is also 80 or more. ShellCheck does not catch this, because the code is perfectly valid. It is a logic bug, not a syntax bug.

> 💡 **The ordering rule**
> 
> When conditions overlap, put the strictest one first. For thresholds that means the highest number first when you use greater than, and the lowest number first when you use less than. Read the chain top down and ask: can any later branch ever be reached?

Swap the two checks and the same value prints `CRITICAL: disk at 97%`, while 85 still prints the warning and 40 prints OK.

---

## 4. Choosing Between if-else, Nested if, elif and case

| Structure | Good for | Watch out for |
|---|---|---|
| if-else | Exactly two outcomes | Hiding a third case inside else |
| Nested if | A second question that only makes sense after the first | Deep indentation and a fi for every level |
| elif chain | Ranges, thresholds, different kinds of checks in order | Overlapping conditions in the wrong order |
| case | One value matched against fixed words or patterns | Cannot compare numbers with greater than |

A quick test: if every condition looks like `[ "$ENV" = something ]`, the same variable compared with fixed strings, a `case` statement (the next topic) will read better. If the conditions test different things or compare numbers, elif is the right tool.

---

## 5. Picking Settings per Environment

One of the most common elif chains in deploy scripts chooses settings based on the target environment:

```bash
#!/usr/bin/env bash
ENV="${1:-}"

if [ "$ENV" = "prod" ]; then
  REPLICAS=6
  DB_HOST="orders-db.prod.internal"
elif [ "$ENV" = "staging" ]; then
  REPLICAS=2
  DB_HOST="orders-db.staging.internal"
elif [ "$ENV" = "dev" ]; then
  REPLICAS=1
  DB_HOST="localhost"
else
  echo "Unknown environment '$ENV'. Use prod, staging or dev." >&2
  exit 1
fi

echo "Deploying to $ENV with $REPLICAS replicas, database $DB_HOST"
```

*`${1:-}` reads the first argument and falls back to empty, which keeps the script safe even under `set -u`.*

Running it with a good value and then with a typo gives:

```plaintext
$ ./deploy.sh staging
Deploying to staging with 2 replicas, database orders-db.staging.internal
$ ./deploy.sh qa
Unknown environment 'qa'. Use prod, staging or dev.
$ echo $?
1
```

The final `else` is the important part. Without it, `./deploy.sh prdo` would skip every branch, leave `REPLICAS` and `DB_HOST` empty, and carry on deploying with blank settings. A failing else turns a typo into a clear error before anything changes.

---

## 6. Mixing Different Kinds of Conditions

Each branch of an elif chain can test something completely different. This preflight check runs before any `kubectl apply` in Sara's team:

```bash
#!/usr/bin/env bash
if ! command -v kubectl >/dev/null 2>&1; then
  echo "kubectl is not installed" >&2
  exit 1
elif ! ctx=$(kubectl config current-context 2>/dev/null); then
  echo "No kubectl context is set" >&2
  exit 1
elif [[ "$ctx" == *prod* && "${CONFIRM:-}" != "yes" ]]; then
  echo "Context $ctx looks like prod. Run with CONFIRM=yes" >&2
  exit 1
else
  echo "Using context $ctx"
fi
```

- **command -v kubectl:** exits 0 if kubectl is on the PATH. It is the portable way to check that a tool exists.
- **ctx=$(...) as a condition:** an assignment from command substitution takes the exit status of the command, so the branch runs when `kubectl config current-context` fails.
- **[[ $ctx == *prod* ]]:** a pattern match inside double brackets. The stars match anything, so the test is true for names like `eks-prod-mumbai`.
- **Order:** each step depends on the one before it. There is no point reading the context if kubectl is missing.

On a laptop pointed at a production cluster, the output looks like this; your context name will differ:

```plaintext
Context eks-prod-mumbai looks like prod. Run with CONFIRM=yes
```

---

## 7. Sara's Disk Alert, Fixed

Sara rewrote the check to follow the exit code convention used by Nagios style monitoring plugins: 0 for OK, 1 for WARNING, 2 for CRITICAL and 3 for UNKNOWN. Tools like Nagios and Icinga read those codes directly, and the team's cron wrapper used them to decide between Slack and a page.

![The fixed disk alert chain from top to bottom. First a white decision asks whether usage is empty. If yes, a grey node reports UNKNOWN with exit 3. If no, a yellow decision asks whether usage is 95 or more. If yes, a black node reports CRITICAL with exit 2 and pages the on call engineer. If no, another yellow decision asks whether usage is 80 or more. If yes, a white node reports WARNING with exit 1 and sends a Slack message. If no, a white node reports OK with exit 0.](../images/scripting-elif/1796025633213-895265156.png)

*The strictest check comes first, so every level is reachable.*

```bash
#!/usr/bin/env bash
MOUNT="${1:-/}"
WARN=80
CRIT=95

usage=$(df --output=pcent "$MOUNT" 2>/dev/null | tail -1 | tr -dc '0-9')

if [ -z "$usage" ]; then
  echo "UNKNOWN: cannot read usage for $MOUNT"
  exit 3
elif (( usage >= CRIT )); then
  echo "CRITICAL: $MOUNT at ${usage}%"
  exit 2
elif (( usage >= WARN )); then
  echo "WARNING: $MOUNT at ${usage}%"
  exit 1
else
  echo "OK: $MOUNT at ${usage}%"
  exit 0
fi
```

*check_disk.sh, checked with ShellCheck. Inside `(( ))` variables do not need a dollar sign.*

Run against the data disk on four different days, the results were:

```plaintext
$ ./check_disk.sh /data; echo "exit $?"
CRITICAL: /data at 97%
exit 2
$ ./check_disk.sh /data; echo "exit $?"
WARNING: /data at 85%
exit 1
$ ./check_disk.sh /data; echo "exit $?"
OK: /data at 40%
exit 0
$ ./check_disk.sh /nosuch; echo "exit $?"
UNKNOWN: cannot read usage for /nosuch
exit 3
```

1. **Guard the input first:** an empty usage value gets its own branch, so a bad mount path is reported instead of being treated as zero.
2. **Strictest threshold next:** 95 comes before 80, so CRITICAL is reachable.
3. **Thresholds in variables:** WARN and CRIT sit at the top, so changing them never means editing the logic.
4. **One exit code per branch:** the caller can act on the result without parsing text.
5. **A catch all else:** everything below 80 is OK, and nothing falls through silently.

Three weeks later the disk crossed 95% at 2:15 AM after a burst of festival season orders. The on call engineer got paged within five minutes, extended the volume and was back in bed by 2:40. No scans failed.

---

## 8. Common Myths

**✅ Pros**

- Reality: elif stops at the first condition that succeeds, even if later ones are also true.
- Reality: else if in bash opens a new nested if that needs its own fi.
- Reality: ShellCheck checks syntax and common pitfalls, not whether your branch order makes sense.
- Reality: a final else that exits with an error protects you from typos and missing values.

**❌ Cons**

- Myth: bash checks every elif and runs all the ones that match.
- Myth: elif and else if are just two spellings of the same thing.
- Myth: if ShellCheck passes, the chain must be correct.
- Myth: the final else is optional decoration.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Loose threshold before strict one | Later branches can never run | Put the strictest check first |
| Forgetting then after elif | syntax error near unexpected token | Every elif needs its own then |
| Writing else if | Needs an extra fi, easy to mismatch | Use elif for chains |
| No final else | Unknown values fall through silently | Add else with an error and exit 1 |
| Comparing numbers with = or == | Treated as text, 08 and 8 differ | Use -ge or (( )) for numbers |
| Long chains on one variable | Hard to read and extend | Switch to case for fixed values |

---

## 10. Interview Questions on This Topic

elif questions usually test whether you understand evaluation order, not syntax.

| Question | What a strong answer includes |
|---|---|
| How does bash evaluate an elif chain? | Top to bottom, first exit status 0 wins, the rest are not run |
| Why might a branch never run? | An earlier overlapping condition always matches first |
| elif or case? | elif for ranges and mixed checks, case for one value against fixed patterns |
| Why add a final else? | Catch unexpected input, print to stderr, exit non zero |
| How do monitoring checks report status? | Exit codes 0, 1, 2, 3 for OK, WARNING, CRITICAL, UNKNOWN |

#### A weak answer and a strong one

> elif lets you check more conditions after if, like else if in other languages.

> elif adds conditions that bash checks from top to bottom, and only the first one with exit status 0 runs. Because conditions can overlap, order is part of the logic: in a disk check I put the 95% test before the 80% test, or CRITICAL can never fire. I always end with an else that exits non zero, and if every branch compares one variable to fixed strings I switch to case.

The strong answer explains first match wins, gives a real ordering example and shows judgement about when to use a different tool.

---

## 11. Try This Today

Spend 15 minutes on any free Linux shell: WSL, a Multipass VM or a free tier Ubuntu instance.

- **Step 1:** save the check_disk.sh script above and run `shellcheck check_disk.sh`.
- **Step 2:** run it on `/` and print `echo $?` to see the exit code.
- **Step 3:** set `WARN=1` and `CRIT=2` to force CRITICAL, then swap the two elif blocks and watch CRITICAL become unreachable.
- **Step 4:** run it on a path that does not exist and confirm you get UNKNOWN with exit 3.

---

## 12. Key Takeaways

- elif adds extra conditions to an if, and bash runs only the first block whose condition succeeds.
- Later conditions are not evaluated once a match is found.
- Overlapping conditions make order part of the logic, so put the strictest check first.
- End every chain with an else that handles unknown input, usually by exiting non zero.
- Exit codes 0, 1, 2 and 3 let monitoring tools read OK, WARNING, CRITICAL and UNKNOWN.
- Swapping two lines in Sara's script turned 34 ignored warnings into a page that saved the night.
- Next up is **case**, which matches one value against a list of patterns and replaces long elif chains that compare the same variable.
