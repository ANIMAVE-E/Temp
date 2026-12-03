# Local Variables

*Scripting › Functions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-local-variables

Harsh was a platform engineer at an HR software company in Noida that ran its own Kubernetes cluster on 12 EC2 worker nodes. When a serious Linux kernel vulnerability was announced, Harsh had a bash script ready from an earlier round of patching: drain a node, install the new kernel, reboot, wait for the node to come back Ready, uncordon it, move on. The script took about 40 minutes for the whole cluster and ended with a friendly `Patched 12 nodes`. Harsh ran it on a Thursday night and went to bed.

Sixteen days later a large banking customer ran its quarterly vulnerability scan and flagged 11 of the 12 nodes as still running the vulnerable kernel. A ₹42 lakh annual renewal went on hold until the company could show a clean report. Harsh replayed the script with extra logging and found that it had patched `worker-01` and then simply stopped. No error, no failure, just a cheerful summary. The cause was a single variable called `i`, used by two different loops that were never meant to share it.

![Map of this topic. A black header node named Local Variables points to a dashed box with six parts. Global by default, why functions leak. The local keyword, shadow then restore. Leaky loop counters, in for, read and while. Harsh's patch script, 12 nodes, not 1. local options, dash r, dash i, dash a and dash n. Interview questions, what they really ask.](../images/scripting-local-variables/1796034350320-955787572.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Local Variable Is

> 💡 **In one line**
> 
> A local variable is a variable declared with `local` inside a bash function; it exists only while that function call runs, hides any variable with the same name outside, and disappears the moment the function returns.

In most programming languages, a variable you create inside a function belongs to that function automatically. Bash is the opposite. Every variable is **global** unless you say otherwise, even one created deep inside a function. The `local` builtin is how you say otherwise.

This matters more in DevOps scripts than people expect. Deployment and maintenance scripts grow over months. Someone adds a helper function, another person adds a loop, and soon two parts of the script are quietly writing to the same name. Local variables are the cheapest protection you have against that.

> In bash, a function does not own its variables unless it asks for them with local.

---

## 2. Global by Default: the Problem

Here is the default behaviour in its smallest form. The function sets `count`, and the variable is still there after the function has finished.

```bash
set_count() {
  count=7
}

set_count
echo "count=$count"
```

```plaintext
count=7
```

That can look convenient, but it means every function can change the state of the whole script. A helper that sets `file`, `host`, `status` or `i` overwrites whatever the caller had under that name. Nothing warns you. The script keeps running with a wrong value.

---

## 3. The local Keyword

Put `local` in front of the variable inside the function. While the function runs, the local copy *shadows* any global with the same name. When the function returns, the local copy is thrown away and the global comes back untouched.

```bash
env_name=prod

deploy() {
  local env_name=staging
  echo "inside: $env_name"
}

deploy
echo "outside: $env_name"
```

```plaintext
inside: staging
outside: prod
```

![Life of a variable through one call, from top to bottom. Before the call, the global env_name is prod. deploy starts and declares local env_name equals staging, highlighted in yellow. Inside deploy, env_name reads staging. deploy returns and the local copy is thrown away, also in yellow. After the call, in the black outcome node, env_name is prod again.](../images/scripting-local-variables/1796034351416-909218271.png)

*A local variable shadows the global for one call, then disappears.*

#### Rules worth knowing

- **Several at once:** `local host port=8080 retries=3` declares three locals in one line.
- **declare and typeset:** inside a function, `declare x=1` also creates a local, exactly like `local`. Use `declare -g` when you really want a global.
- **Only inside functions:** running `local x=1` at the top level of a script fails with `local: can only be used in a function`.
- **Visible to callees:** bash uses dynamic scope. A function you call from `deploy` can read and change the locals of `deploy`. The next topic, Scope, covers this properly.

---

## 4. Loop Counters and read Variables Leak

The variables people forget are the ones that do not look like assignments: the counter of a `for` loop and the names given to `read`. Both create or overwrite ordinary globals unless you declare them local first.

This cut down replay of Harsh's script shows the bug. `wait_ready` pretends the node becomes Ready on the 14th check.

```bash
wait_ready() {
  for ((i = 1; i <= 30; i++)); do
    if [ "$i" -eq 14 ]; then
      return 0
    fi
  done
  return 1
}

nodes=(worker-01 worker-02 worker-03 worker-04 worker-05 worker-06
  worker-07 worker-08 worker-09 worker-10 worker-11 worker-12)

for ((i = 0; i < ${#nodes[@]}; i++)); do
  echo "patching ${nodes[i]}"
  wait_ready
done
echo "Patched ${#nodes[@]} nodes"
```

*Both loops use the same global `i`.*

```plaintext
patching worker-01
Patched 12 nodes
```

![How the shared counter broke the loop, in two rows. First row: the outer loop starts with i equals 0 on worker-01. wait_ready runs, and its own loop also uses i, highlighted in yellow. The node becomes Ready on check 14, so i is now 14. Second row: back in the outer loop, i plus plus makes i 15, highlighted in yellow. The black outcome: 15 is not below 12, so the loop ends after one node.](../images/scripting-local-variables/1796034352524-480015087.png)

*The inner function moved the outer loop's counter, and the loop ended early without any error.*

A C style `for ((...))` loop re-reads `i` on every round, so the inner function changing it ends the outer loop. A word list loop like `for node in "${nodes[@]}"` would have survived, because bash expands that list before the loop starts. The real script had the C style loop, so 11 nodes were skipped.

> **Note**
> 
> The same trap hides in `while read -r line`. If a helper function reads its own file with `read -r line`, it overwrites the caller's `line`. Add `local line` before the loop in every function that reads.

---

## 5. local Options You Will Actually Use

`local` accepts the same attribute flags as `declare`. These are the ones that show up in real scripts.

| Form | What it does | Typical use |
|---|---|---|
| local x | Creates a local, unset until you assign it | Declare first, assign later |
| local -r x=val | Read only for the rest of this call | Paths and names that must not change |
| local -i n | Integer; assignments are evaluated as arithmetic | Counters, retry numbers |
| local -a arr | Local indexed array | Lists of pods, hosts, files |
| local -A map | Local associative array (bash 4+) | Host to IP, service to port |
| local -n ref=$1 | Nameref to the caller's variable (bash 4.3+) | Returning values without a subshell |
| local - | Makes set options like -x local to the call (bash 4.4+) | Turning on tracing in one function |

```bash
summarise() {
  local -r report=/tmp/patch-report.txt
  local -i total=0
  local -a hosts=("$@")
  total=${#hosts[@]}
  printf '%s hosts written to %s\n' "$total" "$report"
  printf '%s\n' "${hosts[@]}" > "$report"
}

summarise worker-01 worker-02 worker-03
```

*A read only path, an integer counter and a local array, all gone after the call.*

```plaintext
3 hosts written to /tmp/patch-report.txt
```

---

## 6. The local x=$(cmd) Trap

This one catches experienced engineers too. When you declare and assign in one line, the exit status you see afterwards belongs to the `local` builtin, not to the command inside `$( )`. `local` almost always succeeds, so the failure is swallowed.

```bash
one_line() {
  local out=$(false)
  echo "one line: $?"
}

two_lines() {
  local out
  out=$(false)
  echo "two lines: $?"
}

one_line
two_lines
```

```plaintext
one line: 0
two lines: 1
```

Under `set -e` this is worse: the one line version keeps running after a failed command, because the status that `set -e` sees is 0. `shellcheck` flags the pattern as SC2155. The fix is always the same: declare on one line, assign on the next.

---

## 7. Harsh's Patch Script, Fixed Properly

Harsh rewrote the script with three rules: every variable inside a function is local, the outer loop uses its own name, and the summary counts real successes instead of printing the array length.

```bash
#!/usr/bin/env bash
set -euo pipefail

wait_ready() {
  local node=$1
  local -i try
  local status
  for ((try = 1; try <= 30; try++)); do
    status=$(kubectl get node "$node" --no-headers | awk '{print $2}')
    if [[ $status == Ready ]]; then
      echo "$node Ready after $try checks" >&2
      return 0
    fi
    sleep 10
  done
  return 1
}

patch_node() {
  local node=$1
  kubectl drain "$node" --ignore-daemonsets --delete-emptydir-data --timeout=300s
  ssh "ubuntu@$node" 'sudo apt-get update -q && sudo apt-get install -y -q linux-image-aws'
  ssh "ubuntu@$node" 'sudo systemctl reboot' || true
  sleep 30
}

main() {
  local -a nodes
  local -i n patched=0
  local node
  mapfile -t nodes < <(kubectl get nodes --selector '!node-role.kubernetes.io/control-plane' \
    -o custom-columns=NAME:.metadata.name --no-headers)
  for ((n = 0; n < ${#nodes[@]}; n++)); do
    node=${nodes[n]}
    patch_node "$node"
    if ! wait_ready "$node"; then
      echo "$node not Ready after 5 minutes, stopping" >&2
      exit 1
    fi
    kubectl uncordon "$node"
    patched+=1
  done
  echo "Patched $patched of ${#nodes[@]} nodes"
}

main "$@"
```

*patch-workers.sh: the reboot call ends with `|| true` because ssh drops the connection as the node goes down.*

On the rerun the last lines looked like this; kubectl's own drain and uncordon messages are trimmed.

```plaintext
ip-10-0-3-88.ap-south-1.compute.internal Ready after 13 checks
node/ip-10-0-3-88.ap-south-1.compute.internal uncordoned
Patched 12 of 12 nodes
```

> 💡 **What changed**
> 
> The kubectl and ssh commands stayed exactly the same. What changed was ownership. Each function now owns its working variables, so `wait_ready` can count tries however it likes without touching the loop that called it. The summary also counts what really happened instead of assuming success.

The next scan came back clean on all 12 nodes, and the renewal was signed the following week. Harsh also added `shellcheck` to the repository's CI so that new scripts get the same checks.

---

## 8. Common Myths

**✅ Pros**

- Reality: bash variables are global by default, even inside functions.
- Reality: for loop counters and read targets are ordinary variables and leak too.
- Reality: local x=$(cmd) hides the command's exit status.
- Reality: locals are visible to functions called from the declaring function.

**❌ Cons**

- Myth: a variable created inside a function belongs to that function.
- Myth: only plain assignments with = need local.
- Myth: declaring and assigning in one line is just shorter, nothing else.
- Myth: a local variable is completely private to its own function body.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reusing i in nested function loops | Inner loop moves the outer counter and ends it early | local i in every function, or distinct names |
| local out=$(cmd) in one line | Failures vanish, even under set -e | local out, then out=$(cmd) on the next line |
| Using local at the top level | Error: can only be used in a function | Use plain assignment or readonly outside functions |
| Forgetting local on read targets | Helper overwrites the caller's line or file | local line before while read -r line |
| Summary printed from array length | Script reports success it never checked | Count successes as they happen |

---

## 10. Interview Questions on This Topic

Scripting rounds for DevOps roles often include a short script with a scoping bug and ask what it prints.

| Question | What a strong answer includes |
|---|---|
| Are bash variables in functions local by default? | No, they are global unless declared with local or declare |
| What happens to a local when the function returns? | It is discarded and any shadowed global is visible again |
| Why is local x=$(cmd) risky? | $? is the status of local, so the command's failure is lost; SC2155 |
| Can a called function see the caller's locals? | Yes, bash uses dynamic scope, so callees can read and change them |
| Name some local flags | -r read only, -i integer, -a and -A arrays, -n nameref |

#### A weak answer and a strong one

> local makes a variable private to the function, so it is good practice to use it.

> Bash variables are global by default, even inside functions. local creates a copy that shadows any global for the length of one call and is discarded on return, though functions called from there can still see it because bash scoping is dynamic. I declare every working variable local, including loop counters, and I split local out from out=$(cmd) so the exit status is not lost. I once traced a patch script that stopped after 1 of 12 nodes because two loops shared i.

The strong answer states the default first, explains shadowing and dynamic scope correctly, mentions the exit status trap, and backs it with a real bug. That shows hands on experience, not just a definition.

---

## 11. Try This Today

Any Linux shell works: WSL, a Multipass VM, a free tier cloud instance or your cloud provider's browser shell. Plan for about 15 minutes.

1. Copy the replay script from section 4 into `leak.sh` and run `bash leak.sh`. Confirm it patches only worker-01.
2. Add `local i` as the first line of `wait_ready` and run it again. All 12 nodes should print.
3. Change the outer loop to `for node in "${nodes[@]}"` without the fix and explain why it now works.
4. Write `local out=$(false); echo $?` inside a function, then the two line version, and compare.
5. Run `shellcheck leak.sh` and read every warning it gives you.

---

## 12. Key Takeaways

- Bash variables are global by default, even when created inside a function.
- `local` shadows a global for one call and is discarded on return.
- Loop counters and `read` targets leak too, so declare them local.
- Write `local x` and `x=$(cmd)` on separate lines to keep the exit status.
- Count real successes in summaries instead of printing what you expected.
- Next up is **Scope**, which explains dynamic lookup, subshells and environment variables, the wider rules that local works inside.
