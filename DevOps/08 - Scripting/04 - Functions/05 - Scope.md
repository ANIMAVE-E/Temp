# Scope

*Scripting › Functions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-scope

Om was a DevOps engineer at a direct to consumer fashion brand in Ahmedabad. Every night at 2 AM a cron job dumped 52 MySQL databases to S3, and at 3 AM a small bash script checked the dumps. It listed the files, flagged any dump smaller than 1 MB, printed `Backups failed: N` and exited with that number so the monitoring tool could raise an alert. For 19 nights in a row the report said `Backups failed: 0`.

On the 20th day a developer ran a bad migration and wiped the `orders` table. Om went to restore last night's dump and found a file of exactly 20 bytes. That is the size of an empty gzip file. A password rotation three weeks earlier had broken the dump user for two databases, and every dump since then was empty. The team restored from an older RDS snapshot instead, and three people spent most of the day matching about 4,100 orders against the payment gateway by hand.

The script had even printed the two `SMALL:` lines every night. It found the problem, counted it, and then reported zero. The bug was not in the logic. It was in **scope**, the rules that decide which part of a script can see and change a variable.

![Map of this topic. A black header node, Scope, points to six parts in a dashed box. Global by default, one shared space. Subshells, copies that vanish. Function scope, local and dynamic lookup. Scope at work, Om's backup check. Environment, export and source. And interview questions, what they really ask.](../images/scripting-scope/1796025583308-390932182.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Scope Means in Bash

> 💡 **In one line**
> 
> Scope is the set of rules that decides where a variable is visible and where a change to it is kept: in bash, variables are global by default, `local` limits them to a function and the functions it calls, and every subshell or child process works on a copy that is thrown away when it ends.

In the previous topic you met the `local` keyword. Scope is the bigger picture around it. A running bash script has three kinds of places where a variable can live.

- **The current shell:** the script itself and every function it calls. Without `local`, they all share one set of variables.
- **A subshell:** a copy of the current shell created by `( )`, `$( )`, a pipe or `&`. It starts with every variable, but its changes vanish when it exits.
- **A child process:** a separate program, such as another script you run. It only receives variables you `export`, and it can never change the parent's values.

Python and JavaScript developers are often surprised by bash here, because bash does not have block scope. A variable set inside an `if`, a `for` loop or a `{ }` group is still the same global variable after the block ends.

---

## 2. Global by Default

Any variable assigned in a script, or inside a function without `local`, goes into the global scope. A function can read and overwrite it, and it can create new globals that the rest of the script will see.

```bash
#!/usr/bin/env bash
env_name="staging"

set_target() {
  env_name="production"
  release="v2.4.1"
}

echo "before: $env_name"
set_target
echo "after: $env_name"
echo "release: $release"
```

*`set_target` changes an existing global and quietly creates a new one called `release`.*

```plaintext
before: staging
after: production
release: v2.4.1
```

This output is the same on any bash version. Sometimes that is what you want, like a `parse_args` function that sets `DRY_RUN` for the whole script. The problem is when it happens by accident. A helper that uses a common name like `i`, `result` or `host` can silently overwrite the caller's variable with the same name.

> **Note**
> 
> A good habit: write intentional globals in UPPER_CASE and set them near the top of the script, and make every other variable inside a function `local`. Anyone reading the script can then tell at a glance which values are shared.

---

## 3. Function Scope and Dynamic Lookup

`local` makes a variable belong to the function that declared it. Here is the part most people miss: bash uses **dynamic scope**. A local variable is visible not only inside its function but also inside every function that function calls, while it is running.

```bash
#!/usr/bin/env bash
region="ap-south-1"

show_region() {
  echo "show_region sees: $region"
}

deploy() {
  local region="us-east-1"
  show_region
}

deploy
show_region
```

*`show_region` never declares `region`, so bash looks up the call chain to find it.*

```plaintext
show_region sees: us-east-1
show_region sees: ap-south-1
```

When `deploy` calls `show_region`, the lookup finds `deploy`'s local first. When the script calls `show_region` directly, there is no caller with a local, so it reaches the global. The same function prints two different regions depending on who called it.

![Decision flow for a variable lookup. show_region reads the variable region. First check, yellow: is there a local declared inside show_region? If yes, use its own value. If no, second check, yellow: does the caller have a local? deploy has local region. If yes, use us-east-1, the caller's value wins, shown in black. If no, use the global value ap-south-1.](../images/scripting-scope/1796025584136-986969622.png)

*Bash searches the current function, then its callers, then the global scope.*

Dynamic scope cuts both ways. If `show_region` *assigned* to `region`, it would change `deploy`'s local, not the global. This is why helper functions should take values as arguments (`show_region "$region"`) instead of reading variables they do not own.

---

## 4. Subshells: Copies That Never Come Back

A subshell is a forked copy of your shell. It inherits every variable, even ones you did not export, but nothing it changes travels back. Four everyday things create one.

```bash
#!/usr/bin/env bash
count=0
( count=5; echo "inside ( ): $count" )
echo "after ( ): $count"

result=$(count=9; echo "$count")
echo "captured: $result, count is still: $count"

printf 'db1\ndb2\ndb3\n' | while read -r _; do
  count=$((count + 1))
done
echo "after pipe loop: $count"
```

*Parentheses, command substitution and a pipe each run code in a subshell.*

```plaintext
inside ( ): 5
after ( ): 0
captured: 9, count is still: 0
after pipe loop: 0
```

The fourth case is a background job with `&`, which behaves the same way. The pipe case is the one that bit Om. In bash, each part of a pipeline runs in its own subshell by default, so a `while read` loop on the right side of `|` counts into a copy of the variable.

![Flow of the pipe bug in two rows. First row: the main shell sets failed to 0, then the pipe starts and the while loop runs in a subshell, shown in yellow, then the subshell copy of failed becomes 2. Second row: the subshell exits and its copy is thrown away, shown in yellow, then the main shell prints Backups failed: 0, shown in black.](../images/scripting-scope/1796025584797-762136502.png)

*The loop did count both failures. It counted them in a copy that disappeared.*

#### Three ways to keep the value

- **Process substitution:** `while read -r line; do ...; done < <(command)`. The loop runs in the current shell and reads the command's output from a file descriptor. This is the most common fix.
- **A here string:** capture first with `out=$(command)`, then `done <<< "$out"`. Useful when you also need the command's exit code.
- **lastpipe:** `shopt -s lastpipe` in bash 4.2 or newer runs the last part of a pipe in the current shell. It only works when job control is off, which is the case in scripts but not in an interactive terminal.

---

## 5. Environment Variables and Child Processes

Running another script with `./other.sh` or `bash -c` starts a new process, not a subshell. It only sees variables marked with `export`, and it gets its own copy of them.

```bash
#!/usr/bin/env bash
export APP_ENV="staging"
bash -c 'echo "child sees: $APP_ENV"; APP_ENV="production"; echo "child changed it to: $APP_ENV"'
echo "parent still has: $APP_ENV"
```

```plaintext
child sees: staging
child changed it to: production
parent still has: staging
```

This is why a script that only does `export DB_HOST=10.0.2.15` appears to do nothing when you run it. The export happens in the child, and the child exits. To load variables into your current shell, **source** the file instead, which runs it line by line in the current scope.

```bash
./set-env.sh
echo "after running: [$DB_HOST]"
source ./set-env.sh
echo "after source: [$DB_HOST]"
```

*`source` (or its short form `.`) runs the file in the current shell.*

```plaintext
after running: []
after source: [10.0.2.15]
```

---

## 6. Scope Reference Table

| Where the code runs | Sees the caller's variables? | Do its changes come back? |
|---|---|---|
| Function, plain assignment | Yes, all of them | Yes, it changes the global or the caller's local |
| Function, `local` variable | Yes | No, it ends when the function returns |
| `if`, `for`, `while`, `{ }` block | Yes | Yes, bash has no block scope |
| `( )` or `$( )` | Yes, a full copy | No, only printed output comes back |
| Each part of a pipe | Yes, a full copy | No, unless lastpipe applies to the last part |
| Background job with `&` | Yes, a full copy | No |
| Child script or `bash -c` | Only exported variables | No, never |
| `source file.sh` | Yes | Yes, it runs in the current shell |

---

## 7. Om's Script, Fixed Properly

Here is the original check, trimmed to the part that mattered.

```bash
#!/usr/bin/env bash
failed=0
aws s3 ls "s3://acme-db-backups/$(date +%F)/" | while read -r _ _ size name; do
  if (( size < 1048576 )); then
    echo "SMALL: $name"
    failed=$((failed + 1))
  fi
done
echo "Backups failed: $failed"
exit "$failed"
```

*`aws s3 ls` prints date, time, size and name, so `read` skips the first two fields with `_`.*

ShellCheck would have caught it in one second. Running `shellcheck backup-check.sh` on that file prints:

```plaintext
In backup-check.sh line 6:
    failed=$((failed + 1))
    ^----^ SC2030 (info): Modification of failed is local (to subshell caused by pipeline).


In backup-check.sh line 9:
echo "Backups failed: $failed"
                      ^-----^ SC2031 (info): failed was modified in a subshell. That change might be lost.
```

Om rewrote it with clear scope: two read only globals for settings, everything else `local`, the loop in the current shell, and the result returned as an exit code.

```bash
#!/usr/bin/env bash
set -euo pipefail

readonly BUCKET="s3://acme-db-backups"
readonly MIN_BYTES=1048576

check_backup() {
  local size="$1" name="$2"
  if (( size < MIN_BYTES )); then
    echo "SMALL: ${name} is only ${size} bytes"
    return 1
  fi
}

main() {
  local day listing total
  local failed=0
  day="$(date +%F)"
  listing="$(aws s3 ls "${BUCKET}/${day}/")"
  while read -r _ _ size name; do
    check_backup "$size" "$name" || failed=$((failed + 1))
  done < <(printf '%s\n' "$listing")
  total="$(grep -c . <<< "$listing")"
  echo "Checked ${total} backups, failed: ${failed}"
  (( failed == 0 ))
}

main "$@"
```

*The listing is captured first so that a failed `aws` call stops the script under `set -e`.*

1. **Settings are readonly globals:** `BUCKET` and `MIN_BYTES` cannot be overwritten by any function.
2. **Locals are declared first, assigned later:** `local listing="$(aws ...)"` would hide a failed command, because the exit code would be the one from `local`. ShellCheck reports this as SC2155.
3. **The loop reads from process substitution:** it runs in the current shell, so `failed` keeps its count.
4. **The helper takes arguments:** `check_backup` never reads the loop's variables through dynamic scope.
5. **The answer is an exit code:** `(( failed == 0 ))` makes the script exit 1 when anything failed, which the monitoring tool turns into an alert.

On the first night after the fix, with all 52 dumps listed, the report looked like this. The real file list is longer; the two failures are what matter.

```plaintext
SMALL: orders.sql.gz is only 20 bytes
SMALL: inventory.sql.gz is only 20 bytes
Checked 52 backups, failed: 2
```

The script exited with status 1, the alert reached the on call channel at 3:01 AM, and the dump user's password was fixed before the office opened. The same bug could never again hide behind a zero.

> 💡 **What changed**
> 
> Om did not add any clever logic. The script did the same checks as before. What changed was knowing where each variable lives: which values are shared, which belong to one function, and which code runs in a copy that is thrown away.

---

## 8. Common Myths

**✅ Pros**

- Reality: bash has no block scope, so a variable set inside an if or a loop is still there afterwards.
- Reality: a local variable is visible to every function its function calls, because bash uses dynamic scope.
- Reality: a pipe runs its parts in subshells, so a while loop after a pipe changes only a copy.
- Reality: a child script can never change its parent's variables, exported or not.

**❌ Cons**

- Myth: variables declared inside a loop or if block disappear when the block ends.
- Myth: local makes a variable private to exactly one function, like in Python.
- Myth: a while loop always runs in the same shell as the rest of the script.
- Myth: if you export a variable in a child script, the parent will see it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Counting inside `cmd \| while read` | The count is lost and the script reports zero | Use `done < <(cmd)` or a here string |
| Skipping `local` in helpers | A helper overwrites the caller's `i` or `result` | Declare every function variable with `local` |
| `local out="$(cmd)"` | A failed command looks successful | Write `local out`, then `out="$(cmd)"` |
| Running an env file with `./env.sh` | Exports vanish with the child process | Use `source env.sh` |
| Helpers reading caller variables by name | Output changes depending on who called the helper | Pass values as arguments |

---

## 10. Interview Questions on This Topic

Scope questions are popular because they show whether someone has actually debugged a real script.

| Question | What a strong answer includes |
|---|---|
| What is the default scope of a bash variable? | Global, no block scope, `local` only inside functions |
| Why does a counter stay 0 after `cmd \| while read`? | Pipe parts run in subshells; fix with process substitution or lastpipe |
| What is dynamic scope? | A local is visible to called functions; lookup goes current function, callers, then global |
| Difference between running and sourcing a script? | Running starts a child process; source runs in the current shell |
| What does `export` actually do? | Marks a variable to be copied into child processes, one way only |

#### A weak answer and a strong one

> Variables in bash are global unless you use local, and local makes them private to the function.

> Bash variables are global by default and there is no block scope. local limits a variable to a function, but bash uses dynamic scope, so functions it calls can still see and change it. Subshells from parentheses, command substitution and pipes get a copy, which is why a counter in cmd | while read ends at zero. I once found a backup check reporting zero failures for exactly that reason and fixed it with process substitution.

The second answer corrects the half truth about `local`, names the subshell trap and ends with a real fix.

---

## 11. Try This Today

This takes about 15 minutes on any Linux machine, WSL or Google Cloud Shell, which is free.

- **Step 1:** save the subshell example from section 4 as `scope.sh` and run `bash scope.sh`. Confirm that all three changes are lost.
- **Step 2:** install ShellCheck with `sudo apt install shellcheck` and run `shellcheck scope.sh`. Read the SC2030 and SC2031 notes.
- **Step 3:** change the pipe loop to `done < <(printf 'db1\ndb2\ndb3\n')` and run it again. The count should now be 3.
- **Step 4:** write two functions where the outer one has `local mode=fast` and the inner one prints `$mode`. Call the inner one from both places and explain the two outputs.

---

## 12. Key Takeaways

- Bash variables are global by default, and loops, if blocks and braces do not create a new scope.
- `local` limits a variable to a function and, through dynamic scope, to every function it calls.
- Parentheses, command substitution, pipes and background jobs run in subshells that work on copies.
- A child script only sees exported variables and can never change the parent; `source` runs a file in the current shell.
- ShellCheck warnings SC2030, SC2031 and SC2155 catch most scope bugs before they reach production.
- Next up is **Recursive Functions (Concept)**, which shows how a function can call itself, and why `local` becomes essential when it does.
