# Recursive Functions (Concept)

*Scripting › Functions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-recursive-functions-concept

Kriti was a platform engineer at a lending fintech in Hyderabad. The staging environment was one large VM running 14 services, and each service lived in its own team repo with its own `compose.yaml`. To save about ₹18,000 a month, the VM was stopped every night and started again at 8:30 AM. Docker Compose's `depends_on` only works inside one compose file, so nothing made sure `postgres` came up before `users`, or `users` before `api`.

Kriti wrote a small script that read a list of dependencies and started each service after the services it needed. The function called itself for every dependency. It printed `starting` 14 times on the first Monday, yet only 4 services were actually running. Around 25 developers waited about 40 minutes while Kriti started the rest by hand. Two weeks later a teammate made `users` and `notify` depend on each other, and the script spun at 100% CPU until bash crashed.

Both bugs came from the same place. Kriti had written a **recursive function** without the two things every recursive function in bash needs.

![Map of this topic. A black header node, Recursive Functions, points to six parts in a dashed box. The idea, a function calls itself. Why local matters, shared variables break it. Base case, the rule that stops it. Recursion at work, Kriti's startup script. The call stack, calls wait and then return. And interview questions, what they really ask.](../images/scripting-recursive-functions-concept/1796025940372-480865438.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Recursion Actually Is

> 💡 **In one line**
> 
> A recursive function is a function that calls itself on a smaller part of the same problem, and keeps doing so until it reaches a base case simple enough to answer directly.

You already know how to declare functions, pass parameters, return values and use `local`. Recursion uses all four. The function solves a big problem by handing a slightly smaller version of it to another copy of itself, and then finishing its own share of the work once that copy returns.

Some problems are naturally shaped like this. A folder contains folders. A service depends on services that depend on other services. A JSON document contains objects inside objects. For these tree shaped problems, recursion often gives the shortest and clearest code.

> Every recursive call must move closer to a case the function can answer without calling itself again.

---

## 2. The Two Parts Every Recursive Function Needs

- **A base case:** a condition checked first that returns without calling the function again. Without it, the function never stops.
- **A step towards the base case:** each call must pass a smaller or simpler input, such as `n - 1`, a child folder, or one dependency.

```bash
#!/usr/bin/env bash
countdown() {
  local n="$1"
  if (( n == 0 )); then
    echo "liftoff"
    return
  fi
  echo "$n"
  countdown $(( n - 1 ))
}

countdown 3
```

*The base case is `n == 0`. The step is `n - 1`, so every call is closer to zero.*

```plaintext
3
2
1
liftoff
```

Change the step to `n + 1` and the base case is never reached. Change the check to `n == -1` and the same happens. Both mistakes look small on screen and both lead to a function that keeps calling itself until the shell runs out of stack and crashes.

---

## 3. How Bash Runs a Recursive Call

Bash functions cannot return numbers bigger than 255 with `return`, because `return` sets an exit status. So recursive functions that compute a value print it with `echo`, and the caller captures it with `$( )`.

```bash
#!/usr/bin/env bash
factorial() {
  local n="$1"
  if (( n <= 1 )); then
    echo 1
    return
  fi
  local rest
  rest="$(factorial $(( n - 1 )))"
  echo $(( n * rest ))
}

factorial 5
factorial 10
```

*`factorial 5` waits for `factorial 4`, which waits for `factorial 3`, and so on down to 1.*

```plaintext
120
3628800
```

Each waiting call sits on the **call stack**. When the base case finally answers, the waiting calls finish one by one in reverse order, each using the answer from the call below it.

![Call stack for factorial 3 in two rows. First row, going down: factorial 3 waits for factorial 2, factorial 2 waits for factorial 1, and factorial 1 is the base case and prints 1, shown in yellow. Second row, coming back up: factorial 2 prints 2 times 1 equals 2, then factorial 3 prints 3 times 2 equals 6, shown in black as the final result.](../images/scripting-recursive-functions-concept/1796025941801-245235188.png)

*Calls go down until the base case, then the answers come back up.*

> **Note**
> 
> Every `$( )` forks a subshell, so this factorial starts a new process at each level. That is fine for 10 levels and slow for 10,000. In bash, recursion is for clarity on small trees, not for heavy number crunching.

---

## 4. Why local Is Not Optional Here

This was Kriti's first bug. Here is the original function, trimmed to six services in `services.conf`.

```plaintext
api: users payments
users: postgres
payments: postgres redis
notify: redis
postgres:
redis:
```

*Each line is a service, a colon and the services it needs.*

```bash
#!/usr/bin/env bash
deps_of() {
  awk -F': *' -v s="$1" '$1 == s { print $2 }' services.conf
}

start_service() {
  svc="$1"
  for dep in $(deps_of "$svc"); do
    start_service "$dep"
  done
  echo "starting $svc"
}

start_service api
```

*`svc` is global, so every recursive call overwrites it.*

```plaintext
starting postgres
starting postgres
starting postgres
starting redis
starting redis
starting redis
```

Read the output carefully. `users`, `payments` and `api` never start. When `start_service users` calls `start_service postgres`, the inner call sets the one shared `svc` to `postgres`. By the time control comes back to the `users` call, its value is gone. In recursion, several copies of the same function are alive at once, so any variable that is not `local` is shared by all of them.

---

## 5. Where Recursion Fits in DevOps

Recursion is a concept every engineer should understand, but in shell scripts it is the right tool less often than you might think.

| Problem | Recursion in bash? | Usually better |
|---|---|---|
| Walk every file under a folder | Possible but slow | `find /data -type f -mtime +30` |
| Copy or delete a folder tree | No | `cp -r`, `rm -r`, `rsync -a` |
| Read nested JSON or YAML | No | `jq '..'` or `yq` |
| Retry a command 5 times | No, it grows the stack | A `for` or `until` loop |
| Start services in dependency order | Yes, a good fit | Recursion with a visited list |
| Expand nested include files in a config | Yes, a good fit | Recursion with a depth limit |

Notice the `-r` in `cp -r` and `rm -r`. It stands for recursive. These tools walk trees for you, written in C and well tested, so you rarely need to write that walk yourself.

---

## 6. Kriti's Startup Script, Fixed Properly

The fixed version keeps recursion, because a dependency tree is exactly the shape recursion handles well, and adds the missing safety.

```bash
#!/usr/bin/env bash
set -euo pipefail

STARTED=" "

deps_of() {
  awk -F': *' -v s="$1" '$1 == s { print $2 }' services.conf
}

start_service() {
  local svc="$1" chain="${2:-}"
  local dep deps
  if [[ "$STARTED" == *" $svc "* ]]; then
    return 0
  fi
  if [[ " $chain " == *" $svc "* ]]; then
    echo "ERROR: dependency cycle: ${chain# } $svc" >&2
    return 1
  fi
  deps="$(deps_of "$svc")"
  for dep in $deps; do
    start_service "$dep" "$chain $svc" || return 1
  done
  echo "starting $svc"
  docker compose -f "stacks/${svc}/compose.yaml" up -d --quiet-pull
  STARTED+="$svc "
}

for target in "$@"; do
  start_service "$target"
done
```

*Saved as `up.sh` and run as `./up.sh api notify`.*

1. **Every function variable is local:** `svc`, `chain`, `dep` and `deps` belong to one call, so nested calls cannot overwrite them.
2. **First base case, already started:** `STARTED` is an intentional global list. A service that is already running returns at once, so shared dependencies like `postgres` start only once.
3. **Second base case, a cycle:** `chain` holds the path that led here, passed down as an argument. If the service is already on the path, the script stops with a clear error instead of recursing forever.
4. **Dependencies first, then the service:** the loop finishes all recursive calls before `docker compose` starts the current service.
5. **Failure travels up:** `|| return 1` passes an error from any depth back to the top, and `set -e` turns it into exit status 1.

With Docker's own progress lines left out, the run on the staging VM printed this:

```plaintext
starting postgres
starting users
starting redis
starting payments
starting api
starting notify
```

![Dependency tree walked by up.sh. api, shown in black, is started 5th and last. api needs users, started 2nd, and payments, started 4th. users needs postgres, shown in yellow, started 1st. payments also needs postgres, drawn with a dashed arrow labelled skip, because it is already started. payments needs redis, shown in yellow, started 3rd.](../images/scripting-recursive-functions-concept/1796025943051-465046429.png)

*Arrows point to what each service needs. The walk starts the leaves first and api last.*

When the circular change came back in a later pull request, with `users` needing `notify` and `notify` needing `users`, the script failed in under a second with exit status 1:

```plaintext
ERROR: dependency cycle: api users notify users
```

The full staging stack of 14 services now comes up in the right order every morning in about 90 seconds, and nobody waits for a manual restart.

> 💡 **What changed**
> 
> The recursion itself was never the problem. Kriti's first version had no local variables and no way to stop on a cycle. The fixed version has two base cases and keeps every value inside its own call, which is what makes recursion safe in bash.

---

## 7. Limits of Recursion in Bash

- **No depth limit by default:** bash keeps nesting until it runs out of stack and crashes. Since bash 4.2 you can set `FUNCNEST=50` near the top of a script, and bash then refuses to nest functions deeper than 50 levels and reports an error instead of crashing.
- **Slow at depth:** each level that captures output with `$( )` forks a process.
- **Small integers:** arithmetic is 64 bit, so `factorial 21` already overflows.
- **No tail call optimisation:** a call at the end of a function still adds a new stack frame.

---

## 8. Common Myths

**✅ Pros**

- Reality: recursion is a normal tool for tree shaped problems such as dependencies and nested includes.
- Reality: a function with a base case that is reached on every path always stops.
- Reality: tools like find, cp -r and jq already walk trees, so most scripts never need hand written recursion.
- Reality: in bash, local is required in recursion because many copies of the function run at the same time.

**❌ Cons**

- Myth: recursion is only an interview trick with no use in real scripts.
- Myth: recursive functions are always at risk of running forever.
- Myth: you must write a recursive function to process every file in a folder tree.
- Myth: local is optional style, recursion works the same without it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No base case, or one that is never reached | Calls nest until bash crashes | Check the base case first and make every call step towards it |
| Variables without `local` | Inner calls overwrite the outer call's values | Declare every function variable with `local` |
| Returning results with `return` | Values above 255 wrap around | `echo` the result and capture it with `$( )` |
| No visited list on shared dependencies | The same service starts several times | Keep a list and return early if already done |
| Hand written folder walks | Slow, and fails on odd file names | Use `find` with `-print0` or `-exec` |

---

## 10. Interview Questions on This Topic

Interviewers rarely ask for recursive bash, but they often check that you understand the idea and its risks.

| Question | What a strong answer includes |
|---|---|
| What is a recursive function? | Calls itself on a smaller input, needs a base case and a step towards it |
| What happens without a base case? | Endless nesting, stack exhaustion, bash crashes; FUNCNEST can cap depth |
| How does a recursive bash function return a value? | echo the value and capture it with $( ), since return is only an exit status |
| Why is local important in recursion? | Many calls are alive at once and globals are shared between them |
| When would you avoid recursion in a script? | File walks, retries and nested JSON, where find, loops and jq are better |

#### A weak answer and a strong one

> Recursion is when a function calls itself. It is used for things like factorial.

> Recursion is a function calling itself on a smaller input until a base case answers directly. In bash it needs local for every variable, because several calls are alive at once, and it returns values through echo. I used it to start services in dependency order, with a visited list so shared dependencies start once and a chain check that fails fast on a cycle. For plain folder walks I use find instead.

The second answer shows the rules, the bash specific traps and a real use, plus the judgement to pick a simpler tool when it fits.

---

## 11. Try This Today

This takes about 20 minutes on any Linux machine, WSL or the free Google Cloud Shell.

- **Step 1:** save the countdown and factorial examples and run them. Then call `factorial 21` and see the overflow.
- **Step 2:** create `services.conf` from section 4 and run the broken version. Count which services are missing.
- **Step 3:** copy the fixed `start_service`, replace the `docker compose` line with `sleep 0.2`, and run it for `api notify`.
- **Step 4:** add a cycle such as `redis: payments` and confirm the script exits with status 1 and a clear error.

---

## 12. Key Takeaways

- A recursive function calls itself on a smaller input until a base case answers directly.
- Check the base case first and make every call move towards it, or bash will nest until it crashes.
- Use `local` for every variable, because many copies of the function run at the same time.
- Return values with `echo` and `$( )`, and remember each `$( )` forks a process.
- Use recursion for tree shaped problems like dependencies; prefer `find`, loops and `jq` for the rest.
- Next up is **Reading Files**, which opens the files module and shows how scripts read config files, logs and lists line by line without losing spaces or the last line.
