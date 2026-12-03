# Arrays

*Scripting › Data Types & Operators*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-arrays

Arnav worked as a site reliability engineer at a quick commerce startup in Pune. Every night at 1 AM, a Bash script uploaded about 40 archived log bundles from a storage server to an S3 bucket. The finance team relied on those logs for audits, and the script had run quietly for eight months. Nobody looked at it, because nothing ever went wrong.

Then a vendor tool started naming its exports like `orders export 2026-11-24.tar.gz`, with spaces. The script built its file list as one long string, so Bash broke every name at the spaces and tried to upload files called `orders`, `export` and `2026-11-24.tar.gz`. Each upload failed, cron sent the output nowhere, and four nights of order logs, about 27 GB, never reached S3. Arnav found out only when finance asked for the logs of 25 November. The fix was not a new tool. It was a Bash array, used correctly.

![Map of this topic. A black header node named Arrays points to a dashed box with six parts in two rows of three. Top row: creating arrays with lists, indexes and globs, in yellow, reading and changing with index, count, slice and append, in white, and quoting the expansion and why spaces stop breaking, in white. Bottom row: associative arrays for key value lookups, in yellow, filling from files with mapfile and read -a, in white, and Arnav's fix and interviews with a real upload script, in grey.](../images/scripting-arrays/1796025582886-437464282.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Array Is in Bash

> 💡 **In one line**
> 
> A Bash array is a single variable that holds a list of separate values, each stored at its own index or key, so names with spaces, empty strings and long lists stay exactly as they are.

A normal variable holds one string. When you squeeze a list into one string, like `SERVERS="web1 web2 web3"`, Bash has to guess where each item ends, and it guesses by splitting on spaces, tabs and newlines. That guess is wrong the moment an item contains a space.

An array removes the guessing. Each element is stored separately, and Bash remembers the boundaries for you. Bash has two kinds:

- **Indexed arrays:** elements are numbered from 0. Use them for lists of servers, files, ports or arguments.
- **Associative arrays:** elements are named by string keys, such as `api` or `web`. They need Bash 4.0 or newer and `declare -A`.

> **Note**
> 
> Arrays are a Bash feature, not part of POSIX `sh`. A script that uses them must start with `#!/usr/bin/env bash` or `#!/bin/bash` and must be run with Bash. On Ubuntu and Debian, `/bin/sh` is dash, which has no arrays at all.

---

## 2. Creating Arrays

There are four common ways to create an indexed array. Each line below is a separate example.

```bash
servers=(web1 web2 web3)
ports[0]=80
ports[1]=443
ports[5]=8080
logs=(/var/log/nginx/*.log)
declare -a pending=()
declare -p servers ports
```

*Parentheses build a list, `name[index]=value` sets one slot, a glob fills an array with matching file names, and `declare -p` prints exactly what is stored.*

With Bash 5.2 on Ubuntu 24.04, `declare -p` prints this:

```plaintext
declare -a servers=([0]="web1" [1]="web2" [2]="web3")
declare -a ports=([0]="80" [1]="443" [5]="8080")
```

Notice that `ports` has no index 2, 3 or 4. Bash arrays can be **sparse**: indexes do not have to be continuous. Also notice there are no commas between elements. `servers=(web1, web2)` creates elements `web1,` and `web2`, with the comma kept inside the first one.

The glob form is the safest way to collect files, because each matching name becomes one element even if it has spaces. If nothing matches, Bash keeps the pattern itself as the only element, so scripts usually turn on `shopt -s nullglob` to get an empty array instead.

---

## 3. Reading and Changing Elements

Every read uses curly braces. Without them, `$servers[1]` means the first element followed by the literal text `[1]`.

```bash
servers=(web1 web2 web3 db1)
echo "${servers[0]}"
echo "${servers[-1]}"
echo "${#servers[@]}"
echo "${!servers[@]}"
echo "${servers[@]:1:2}"
echo "$servers"
```

```plaintext
web1
db1
4
0 1 2 3
web2 web3
web1
```

Line by line: index 0 is the first element, `-1` counts from the end (Bash 4.3 and newer), `${#servers[@]}` is the count, `${!servers[@]}` lists the indexes, `:1:2` takes two elements starting at index 1, and plain `$servers` silently gives only element 0, which is a common source of bugs.

#### Adding, replacing and removing

```bash
servers+=(web4 cache1)
servers[1]=web2b
unset 'servers[2]'
echo "${#servers[@]}"
echo "${!servers[@]}"
servers=("${servers[@]}")
echo "${!servers[@]}"
```

*`+=( )` appends, assignment replaces, `unset` removes one slot, and copying the array into itself renumbers it.*

```plaintext
5
0 1 3 4 5
0 1 2 3 4
```

After `unset`, index 2 is simply gone and the others do not move. A loop over `"${servers[@]}"` handles that fine, but a loop that counts from 0 to the length would read an empty slot and miss the last element.

| You want | Syntax | Result for (web1 web2 web3 db1) |
|---|---|---|
| One element | ${arr[1]} | web2 |
| Last element | ${arr[-1]} | db1 |
| All elements, safely | "${arr[@]}" | four separate words |
| Count of elements | ${#arr[@]} | 4 |
| Length of one element | ${#arr[0]} | 4 (characters in web1) |
| All indexes | ${!arr[@]} | 0 1 2 3 |
| Slice | ${arr[@]:1:2} | web2 web3 |
| Append | arr+=(x y) | two new elements at the end |

---

## 4. Why "${arr[@]}" Must Be Quoted

This is the single most important rule in this topic, and it is exactly what broke Arnav's script. Here is the difference with two file names that contain spaces. The `printf` wraps every argument it receives in square brackets, so you can see where each word starts and ends.

```bash
files=("orders export 24.tar.gz" "payments 24.tar.gz")
printf '[%s]\n' ${files[@]}
echo ---
printf '[%s]\n' "${files[@]}"
echo ---
printf '[%s]\n' "${files[*]}"
```

```plaintext
[orders]
[export]
[24.tar.gz]
[payments]
[24.tar.gz]
---
[orders export 24.tar.gz]
[payments 24.tar.gz]
---
[orders export 24.tar.gz payments 24.tar.gz]
```

![Flow from one array element holding orders export 24.tar.gz, shown in black at the top. It splits into two paths. Left path: unquoted expansion with @ and no quotes, which splits into three words, orders, export and 24.tar.gz, shown in grey, and ends in three failed uploads with no such file three times. Right path, in yellow: quoted expansion with @ in quotes, which keeps one word with the name intact and the spaces inside it, and ends in black with one correct upload where the real file reaches S3.](../images/scripting-arrays/1796025583637-600666296.png)

*Same array, same loop. Only the quotes decide whether the file name survives.*

- **"${arr[@]}":** each element becomes exactly one argument. Use this almost every time.
- **"${arr[*]}":** all elements joined into one single string, separated by the first character of `IFS` (a space by default).
- **${arr[@]} without quotes:** every element is split on whitespace and glob characters are expanded. This is the bug.

The `[*]` form is still useful when you want one joined string, for example a comma separated list for a config file: `(IFS=,; echo "${files[*]}")` prints `orders export 24.tar.gz,payments 24.tar.gz`. The subshell keeps the changed `IFS` from leaking into the rest of the script.

---

## 5. Associative Arrays for Key Value Data

When the data has names rather than positions, use an associative array. A common DevOps case is a map of services to ports for health checks.

```bash
declare -A ports=([api]=8080 [web]=80 [metrics]=9100)
ports[grafana]=3000
echo "${ports[api]}"
echo "${#ports[@]}"
for svc in "${!ports[@]}"; do
  printf '%-8s %s\n' "$svc" "${ports[$svc]}"
done | sort
[[ -v ports[redis] ]] || echo "no port set for redis"
```

*`${!ports[@]}` gives the keys. The keys come back in no fixed order, so the loop output is piped through `sort`.*

```plaintext
8080
4
api      8080
grafana  3000
metrics  9100
web      80
no port set for redis
```

Two traps catch people here. First, `declare -A` is mandatory. Without it, `ports[api]=8080` creates an indexed array, Bash treats `api` as an arithmetic expression that evaluates to 0, and every key silently writes to index 0. Second, macOS still ships Bash 3.2 at `/bin/bash`, where `declare -A` fails with `declare: -A: invalid option`. Linux servers, containers and CI runners have Bash 5, and on a Mac you can install a current Bash with Homebrew.

---

## 6. Filling Arrays from Files and Commands

Real scripts rarely type their lists by hand. They read them from a file or from another command. The right tool is `mapfile`, also called `readarray`, which stores one line per element.

```bash
mapfile -t hosts < /etc/deploy/hosts.txt
echo "loaded ${#hosts[@]} hosts, first is ${hosts[0]}"
mapfile -t big_logs < <(find /var/log -name '*.log' -size +100M)
read -r -a parts <<< "10.0.3.21 22 ubuntu"
echo "user=${parts[2]} port=${parts[1]}"
```

*`-t` strips the trailing newline from each line. `< <( )` is process substitution, which feeds a command's output in without a subshell. `read -a` splits one line into words.*

With a hosts file of 12 lines, the output looks like this:

```plaintext
loaded 12 hosts, first is app-01.internal
user=ubuntu port=22
```

![Two rows. Top row from left to right: hosts.txt with one server per line, then mapfile -t which reads every line, then the hosts array with index 0 to N minus 1, the last two in yellow. The array connects down to the second row: a for loop using the quoted @ expansion, then a black final node, every server handled and the count matches the file.](../images/scripting-arrays/1796025584424-224565960.png)

*Read once with mapfile, loop with the quoted expansion, and the count always matches the file.*

Avoid the older pattern `hosts=($(cat hosts.txt))`. It splits on every space, not just newlines, and it expands any `*` in the data into file names from the current folder. ShellCheck flags it as **SC2207**. If file names could contain newlines, use `mapfile -d '' -t files < <(find . -name '*.gz' -print0)`, which splits on the null byte instead (Bash 4.4 and newer).

---

## 7. Arnav's Upload Script, Rewritten

Here is how Arnav rebuilt the nightly job. The steps matter as much as the code.

1. **Collect files with a glob** into an array, with `nullglob` on, so each name stays whole.
2. **Exit early** if the array is empty, instead of uploading nothing and reporting success.
3. **Loop with "${files[@]}"** and quote `"$f"` everywhere it is used.
4. **Collect failures in a second array** rather than ignoring them.
5. **Print a summary and exit 1** on any failure, so cron and the alerting system notice.
6. **Run ShellCheck** before committing the script.

```bash
#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob

archive_dir="/data/archive"
bucket="s3://qc-log-archive/$(date +%Y/%m)"
files=("$archive_dir"/*.tar.gz)

if (( ${#files[@]} == 0 )); then
  echo "nothing to upload in $archive_dir"
  exit 0
fi

failed=()
for f in "${files[@]}"; do
  if aws s3 cp "$f" "$bucket/" --only-show-errors; then
    echo "uploaded: ${f##*/}"
  else
    failed+=("$f")
  fi
done

echo "uploaded $(( ${#files[@]} - ${#failed[@]} )) of ${#files[@]} files"
if (( ${#failed[@]} > 0 )); then
  printf 'FAILED: %s\n' "${failed[@]}" >&2
  exit 1
fi
```

*upload-archive.sh: passes ShellCheck with no warnings. `${f##*/}` strips the folder and prints only the file name.*

On the storage server the next night, the end of the run looked like this:

```plaintext
uploaded: orders export 2026-11-28.tar.gz
uploaded: payments 2026-11-28.tar.gz
uploaded: riders 2026-11-28.tar.gz
uploaded 41 of 41 files
```

> 💡 **What changed**
> 
> The data and the bucket were the same. The script stopped turning a list into one string and back again. Arnav also re-ran it once for each of the four missed nights, and all 27 GB of order logs were in S3 before finance closed the audit.

---

## 8. Common Myths

**✅ Pros**

- Reality: an array keeps every element whole, so names with spaces, tabs or empty values are safe.
- Reality: Bash 5 on every Linux server supports indexed and associative arrays out of the box.
- Reality: "${arr[@]}" with quotes is the default you should reach for, not an advanced trick.
- Reality: Bash arrays can be sparse, so the highest index is not always the count minus one.

**❌ Cons**

- Myth: a space separated string works just as well as an array.
- Myth: arrays need Python, Bash is only for simple commands.
- Myth: quoting array expansions is optional style.
- Myth: indexes always run from 0 to length minus 1 with no gaps.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Looping over ${arr[@]} without quotes | Elements with spaces split into several words | Always write "${arr[@]}" |
| Using $arr to mean the whole array | Only element 0 is used | Use "${arr[@]}" for all elements |
| Writing arr+=value without parentheses | The text is glued onto element 0 | Append with arr+=(value) |
| Using commas between elements | Commas end up inside the values | Separate elements with spaces only |
| Forgetting declare -A | All keys collapse into index 0 | Declare associative arrays first |
| Filling with arr=($(cmd)) | Splits on spaces and expands globs | Use mapfile -t arr < <(cmd) |
| Running the script with sh | Syntax error, dash has no arrays | Use a Bash shebang and run it with bash |

---

## 10. Interview Questions on This Topic

Array questions are popular in DevOps and SRE screens because the quoting answer quickly shows who has written real scripts.

| Question | What a strong answer includes |
|---|---|
| Difference between "${arr[@]}" and "${arr[*]}"? | @ gives one argument per element, * joins everything into one string using the first IFS character |
| How do you get the number of elements? | ${#arr[@]}, and that ${#arr[0]} is the length of one element |
| How do you read a file into an array? | mapfile -t, why -t matters, and why arr=($(cat file)) is unsafe |
| What are associative arrays? | declare -A, string keys, Bash 4.0 or newer, keys come back unordered |
| What happens after unset arr[2]? | The slot is removed, other indexes stay, the array becomes sparse |
| Are arrays POSIX? | No, they are a Bash feature, so dash and plain sh scripts cannot use them |

#### A weak answer and a strong one

> An array stores many values. You loop over it with ${arr[@]} and get the length with ${#arr[@]}.

> An array keeps each value as a separate element, so I use it for any list that might contain spaces, like file names or arguments. I always expand it as "${arr[@]}" so each element becomes exactly one argument; "${arr[*]}" joins them into one string. I fill arrays from files with mapfile -t instead of $(cat), and I use declare -A for key value maps like service ports. We once lost four nights of log uploads because a script stored file names in a string, and switching to a quoted array fixed it.

The second answer explains why arrays exist, gets the quoting rule right with the reason, mentions safe input and associative arrays, and ends with a real failure the candidate understood.

---

## 11. Try This Today

This takes about 15 minutes on any Linux machine, WSL on Windows, or the free Google Cloud Shell in your browser. On a Mac, run `brew install bash` first and use that Bash, since the built in one is 3.2.

- **Make test files:** `mkdir -p ~/arr-lab && cd ~/arr-lab && touch "orders export 1.gz" "payments 1.gz" "plain.gz"`
- **Break it:** run `for f in $(ls *.gz); do echo "[$f]"; done` and count how many lines you get for three files.
- **Fix it:** run `files=(*.gz); for f in "${files[@]}"; do echo "[$f]"; done` and check that you now get exactly three.
- **Read a file:** write five host names into `hosts.txt`, load them with `mapfile -t hosts < hosts.txt` and print `${#hosts[@]}`.
- **Map ports:** build a `declare -A` array of three services and their ports, and print each pair.
- **Lint it:** save your loop as a script and run `shellcheck` on it. Remove the quotes and watch it warn.

---

## 12. Key Takeaways

- A Bash array stores each value as its own element, so file names and arguments with spaces survive intact.
- Expand arrays as "${arr[@]}" almost every time; "${arr[*]}" joins them into one string.
- ${#arr[@]} is the count, ${!arr[@]} lists the indexes, and plain $arr is only element 0.
- Use mapfile -t to read lines into an array and declare -A for key value maps on Bash 4 or newer.
- Arrays are Bash only, so scripts that use them need a Bash shebang, not sh.
- Next up is **Arithmetic Operators**, which shows how Bash does maths with $(( )), why 7 / 2 gives 3, and how to count and calculate safely inside scripts.
