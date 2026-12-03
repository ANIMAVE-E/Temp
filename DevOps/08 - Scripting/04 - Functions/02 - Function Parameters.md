# Function Parameters

*Scripting › Functions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-function-parameters

Zara was a platform engineer at a logistics company in Pune that ran 38 sorting hubs across Maharashtra and Gujarat. Every night at 11:30 PM a bash script picked up each hub's daily CSV report and uploaded it to an S3 bucket. At 9 AM the finance team pulled those reports and raised invoices to the companies whose parcels the hubs had handled. The script had run without trouble for a year, and the last line always printed `uploaded 38 reports`.

In November the company opened two new hubs, and their report files were named `Navi Mumbai 2026-11-03.csv` and `Bhiwandi East 2026-11-03.csv`. The upload function was called as `upload_report $f $hub`, with no quotes. Bash split each file name at the spaces, so the function received three or four words instead of two, and the AWS CLI complained that a file called `Navi` did not exist. Nobody saw the error because the script never checked it and still printed a happy count of 40. For nine days the two hubs were invisible to finance. Invoices worth ₹6.8 lakh went out late, and one client disputed a whole week of charges. The fix was not a new tool. It was learning exactly how values travel into a function.

![Map of this topic. A black header node named Function Parameters points to a dashed box with six parts. Positional parameters, dollar 1, dollar 2 and dollar hash inside a call. Defaults and checks, using colon dash, colon question mark and a usage message. Quoting dollar at, so one value stays one word. Zara's upload fix, 40 hub reports with no misses. Script versus function arguments, who owns dollar 1. Interview questions, what they really ask.](../images/scripting-function-parameters/1796027318603-742730795.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Function Parameters Are

> 💡 **In one line**
> 
> Function parameters are the words you write after a function's name when you call it; inside the function they arrive as the positional parameters `$1`, `$2` and onwards, with `$#` holding how many there are.

In the previous topic you saw that a shell function's parentheses always stay empty. You never write `deploy(name, port)`. Instead, the function reads its inputs by position. Whatever words follow the name in a call become `$1`, `$2`, `$3` and so on for the length of that call, and the shell puts the caller's own values back the moment the function returns.

This sounds simple, and it is, but it has one sharp edge. The "words" are decided by the shell's normal expansion and quoting rules before the function ever runs. If a value contains a space and you forget the quotes, the function receives two parameters, not one. Most bugs with function parameters are really quoting bugs, which is exactly what bit Zara.

> A function does not receive variables. It receives words, and quoting decides where one word ends.

---

## 2. The Special Parameters at a Glance

These are the names you will use inside almost every function. They all refer to the current call.

| Parameter | What it holds | Example value for: deploy api 8080 "blue green" |
|---|---|---|
| $1 to $9 | The first nine arguments | $1 is api, $2 is 8080 |
| ${10} and above | Arguments ten and beyond; braces are required | Empty here, only three arguments |
| $# | How many arguments were passed | 3 |
| "$@" | Every argument, each kept as a separate word | api, 8080, blue green (three words) |
| "$*" | Every argument joined into one string with spaces | api 8080 blue green (one word) |
| $0 | The script's name, not the function's | ./deploy.sh |
| ${FUNCNAME[0]} | The name of the running function (bash only) | deploy |

Here is a small function that prints them. The output is from bash on Ubuntu 24.04, run as `bash show.sh`.

```bash
#!/usr/bin/env bash
show_args() {
  echo "function name: ${FUNCNAME[0]}"
  echo "script name:   $0"
  echo "count:         $#"
  echo "first:         $1"
  echo "second:        $2"
  echo "all:           $*"
}
show_args nginx 8080 "blue green"
```

*show.sh: the quoted "blue green" counts as one argument.*

```plaintext
function name: show_args
script name:   show.sh
count:         3
first:         nginx
second:        8080
all:           nginx 8080 blue green
```

One small trap with numbers above nine: `$10` is read as `$1` followed by a literal 0. Called with the letters a to j, `echo "$10"` prints `a0`, while `echo "${10}"` prints `j`. Always use braces from ten onwards.

---

## 3. Why "$@" Must Be Quoted

When a function passes its arguments on to another command, there are four ways to write it, and only one is right almost every time. Here is a test with a file name that contains spaces.

```bash
#!/usr/bin/env bash
count_args() {
  echo "$# args"
}
f="Navi Mumbai 2026-11-03.csv"
count_args $f
count_args "$f"
wrap_star() { count_args $*; }
wrap_quoted_star() { count_args "$*"; }
wrap_at() { count_args "$@"; }
wrap_star "$f" "Pune.csv"
wrap_quoted_star "$f" "Pune.csv"
wrap_at "$f" "Pune.csv"
```

*quoting.sh: shellcheck flags the unquoted lines with SC2086 and SC2048, which is the point of this demo.*

```plaintext
3 args
1 args
4 args
1 args
2 args
```

- **Unquoted $f:** split into three words at the spaces. This was Zara's bug.
- **Unquoted $*:** joins everything and splits it again, so two file names became four words.
- **Quoted "$*":** glues everything into one string. Useful for a log message, wrong for passing files.
- **Quoted "$@":** passes exactly what the caller passed: two files, two words. This is the one you want.

The same rule applies to arrays. To hand every element of an array to a function, write `"${files[@]}"` with the quotes, and each element arrives as its own parameter, spaces and all.

> **Note**
> 
> Unquoted variables also go through glob expansion. A value like `*.csv` passed without quotes is replaced by matching file names in the current directory before the function sees it. Quoting stops both splitting and globbing.

---

## 4. Function Arguments Hide the Script's Arguments

A script also has `$1`, `$2` and `$#`, filled from the command line. Inside a function, those names point to the function's own arguments instead. The script's values are not lost; they are hidden for the length of the call and come back afterwards.

```bash
#!/usr/bin/env bash
greet() {
  echo "inside greet, \$1 is: $1"
}
echo "script \$1 is: $1"
greet staging
echo "script \$1 again: $1"
```

*args.sh, run as `bash args.sh production`.*

```plaintext
script $1 is: production
inside greet, $1 is: staging
script $1 again: production
```

This is why the standard last line of a script is `main "$@"`. It forwards every command line argument, unchanged, into `main`. Without it, `main` would see `$#` as 0 and every `$1` would be empty, no matter what the user typed.

Also note that `$0` does not change inside a function. It stays the script's name, which makes it handy in usage messages. When you need the function's own name, bash gives you `${FUNCNAME[0]}`.

---

## 5. Default Values and Required Arguments

Real functions have some arguments that must be present and others that can fall back to a sensible value. Bash parameter expansion handles both in one line each.

```bash
#!/usr/bin/env bash
prune_logs() {
  local service=${1:?service name is required}
  local days=${2:-7}
  echo "pruning $service logs older than $days days"
}
prune_logs payments 14
prune_logs payments
prune_logs
echo "after"
```

*prune.sh: `${2:-7}` means "use $2, or 7 if it is empty or missing". `${1:?msg}` means "stop with this message if $1 is empty or missing".*

```plaintext
pruning payments logs older than 14 days
pruning payments logs older than 7 days
prune.sh: line 3: 1: service name is required
```

Notice that `after` never printed. In a script, a failed `${1:?}` exits the whole script with status 1, not just the function. That is right for a value nothing can work without. When you would rather let the caller decide what to do, check `$#` yourself and `return` a non zero status, as Zara's final script does in section 7.

| Expansion | If $1 is set and not empty | If $1 is empty or missing |
|---|---|---|
| ${1:-default} | Uses $1 | Uses default; $1 itself is unchanged |
| ${1:?message} | Uses $1 | Prints message to stderr and exits the script |
| ${1:+word} | Uses word | Uses nothing |
| ${1-default} (no colon) | Uses $1 | Uses default only if $1 is missing; an empty $1 stays empty |

---

## 6. shift, Flags and getopts Inside Functions

`shift` drops `$1` and moves every other argument down one place, reducing `$#` by one. It is the usual way to take a fixed first argument and then loop over the rest.

```bash
upload_all() {
  local bucket=$1
  shift
  echo "bucket: $bucket, files left: $#"
  local f
  for f in "$@"; do
    echo "upload: $f"
  done
}
upload_all hub-reports "Navi Mumbai.csv" Pune.csv Nagpur.csv
```

```plaintext
bucket: hub-reports, files left: 3
upload: Navi Mumbai.csv
upload: Pune.csv
upload: Nagpur.csv
```

#### Short flags with getopts

When a function takes options like `-n` for a dry run or `-d 14` for days, the `getopts` builtin parses them for you. Inside a function there is one extra rule: declare `OPTIND` as local, otherwise a second call starts parsing from where the first one stopped and silently ignores its flags.

```bash
rotate() {
  local OPTIND opt
  local days=7 dry_run=false
  while getopts ":d:n" opt; do
    case $opt in
      d) days=$OPTARG ;;
      n) dry_run=true ;;
      :) echo "rotate: -$OPTARG needs a value" >&2; return 2 ;;
      *) echo "rotate: unknown option -$OPTARG" >&2; return 2 ;;
    esac
  done
  shift $((OPTIND - 1))
  echo "service=$1 days=$days dry_run=$dry_run"
}
rotate -n -d 14 payments
rotate orders
rotate -d
```

*In the option string, `d:` means -d takes a value, and the leading colon lets the function print its own error messages.*

```plaintext
service=payments days=14 dry_run=true
service=orders days=7 dry_run=false
rotate: -d needs a value
```

After the loop, `shift $((OPTIND - 1))` removes the parsed flags so `$1` is the first real argument again. For long options like `--dry-run`, write a `while [ "$#" -gt 0 ]` loop with a `case` and `shift` instead, because getopts only handles single letter flags.

---

## 7. Zara's Upload Script, Fixed

Here is the original function that cost nine days of reports:

```bash
upload_report() {
  aws s3 cp $1 s3://hub-reports-prod/$2/
}
upload_report $f $hub
```

*Broken: unquoted at the call and inside the body, no argument check, no error handling.*

```plaintext
The user-provided path /srv/reports/today/Navi does not exist.
```

The call split `/srv/reports/today/Navi Mumbai 2026-11-03.csv` into three words. `$1` became the folder plus `Navi`, `$2` became `Mumbai`, and the date part landed in `$3`, which the function ignored.

![How a function call becomes parameters, from top to bottom. The call, upload_report with quoted file and quoted hub. Then expansion and quoting, highlighted in yellow, where each quoted value stays one word. Then parameters are set: dollar 1 is the file, dollar 2 is the hub, dollar hash is 2. Then the body runs and reads dollar 1 and dollar 2 by position. Finally, in black, the call ends and the caller's own dollar 1 and dollar 2 come back.](../images/scripting-function-parameters/1796027319984-637600135.png)

*The words are decided at the call, before the function body runs.*

Zara rewrote it with quoting everywhere, a count check, a default bucket and a real exit status:

```bash
#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "usage: upload_report FILE HUB [BUCKET]" >&2
}

upload_report() {
  if [ "$#" -lt 2 ]; then
    usage
    return 2
  fi
  local file=$1
  local hub=$2
  local bucket=${3:-hub-reports-prod}
  if [ ! -f "$file" ]; then
    echo "upload_report: no such file: $file" >&2
    return 1
  fi
  aws s3 cp "$file" "s3://$bucket/$hub/" --only-show-errors
}

main() {
  local report_dir=${1:-/srv/reports/today}
  local ok=0 failed=0
  local path hub
  for path in "$report_dir"/*.csv; do
    hub=$(basename "$path" .csv)
    hub=${hub% *}
    if upload_report "$path" "$hub"; then
      ok=$((ok + 1))
    else
      failed=$((failed + 1))
    fi
  done
  echo "uploaded: $ok, failed: $failed"
  [ "$failed" -eq 0 ]
}

main "$@"
```

*upload_reports.sh, clean under shellcheck. `${hub% *}` strips the date, so the hub folder is "Navi Mumbai".*

![Decision flow inside the fixed upload_report function. It is called, then checks in yellow whether dollar hash is at least 2. If no, it prints usage to stderr and returns 2, shown in grey. If yes, it applies defaults, taking the bucket from dollar 3 or hub-reports-prod. Then it checks in yellow whether the file exists. If no, it prints an error to stderr and returns 1. If yes, the black node runs aws s3 cp with every value quoted.](../images/scripting-function-parameters/1796027321018-165722872.png)

*Check the count first, fill defaults second, then do the work.*

On the reports server the nightly cron log now looks like this; your counts will differ:

```plaintext
uploaded: 40, failed: 0
```

> 💡 **What changed**
> 
> Every value now travels as exactly one word, so a hub name with spaces is just another hub. A wrong call prints a usage line instead of half working, and the final `[ "$failed" -eq 0 ]` makes the script exit non zero when any upload fails, which pages Zara instead of printing a cheerful lie. When a third hub called Vasai Virar opened in December, its reports reached finance on the first night.

---

## 8. Common Myths

**✅ Pros**

- Reality: parameters are positional; the parentheses in name() always stay empty.
- Reality: "$@" with quotes keeps every argument separate, spaces included.
- Reality: inside a function $1 is the function's argument; the script's $1 returns after the call.
- Reality: ${1:?msg} exits the whole script, so use a $# check when the caller should decide.

**❌ Cons**

- Myth: you can name parameters inside the parentheses like in Python.
- Myth: $* and $@ are the same thing, so either is fine.
- Myth: a function can read the script's command line arguments through $1.
- Myth: ${1:?msg} only stops the function and lets the script carry on.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Calling with unquoted variables | Values with spaces split into extra arguments | Quote every variable: fn "$file" "$hub" |
| Forwarding with $* or unquoted $@ | Arguments are re split or glued together | Always forward with "$@" |
| Writing $10 | You get $1 followed by a 0 | Use ${10} and above with braces |
| Forgetting main "$@" | main sees no arguments at all | End the script with main "$@" |
| Not making OPTIND local with getopts | The second call ignores its flags | Start the function with local OPTIND opt |
| Never checking $# | Missing arguments run commands with empty paths | Check $# and print a usage line |

---

## 10. Interview Questions on This Topic

Parameter questions often come with a small script on screen and the question "what does this print?"

| Question | What a strong answer includes |
|---|---|
| How does a bash function receive arguments? | Positional parameters $1, $2, $# for the call, empty parentheses, caller's values restored after |
| Difference between "$@" and "$*"? | "$@" keeps each argument as its own word; "$*" joins them into one string |
| How do you give a parameter a default? | ${2:-value}, and the difference between :- and - for empty values |
| How do you make an argument mandatory? | ${1:?msg} which exits the script, or a $# check with return 2 and a usage line |
| Why does main need "$@"? | Function parameters hide the script's; "$@" forwards them unchanged |

#### A weak answer and a strong one

> You use $1 and $2 to get the arguments, and $@ gives you all of them.

> Arguments arrive by position as $1, $2 and so on, with $# as the count, and they hide the script's own parameters until the call returns, which is why I end scripts with main "$@". I always forward with quoted "$@" because it keeps each argument as one word, while $* or unquoted $@ re split on spaces. Optional values get defaults like ${3:-hub-reports-prod}, and I check $# up front and return 2 with a usage message. I fixed a report upload where unquoted file names with spaces silently skipped two hubs for nine days.

The strong answer explains quoting, which is what the interviewer is really probing, and backs it with a real failure. Expect the follow up "how do you get a value back out of a function?", which is the next topic.

---

## 11. Try This Today

About 20 minutes on any Linux machine, WSL or a free tier cloud instance.

1. Create a folder with three files: `touch "Navi Mumbai.csv" Pune.csv "Bhiwandi East.csv"`.
2. Write `count_args() { echo "$# args"; }` and call it with `*.csv`, then with `$f` and `"$f"` for one of the names.
3. Write a `list_files` function that takes a label as `$1`, calls `shift`, and prints each remaining argument on its own line using `for f in "$@"`.
4. Add `${2:-7}` and `${1:?label is required}` to a function and call it with zero, one and two arguments.
5. Add a getopts loop with a `-n` dry run flag, call it twice, then remove `local OPTIND` and see the second call break.
6. Run `shellcheck` on your script and fix every SC2086 and SC2048 warning it reports.

---

## 12. Key Takeaways

- Function arguments arrive as $1, $2 and onwards, with $# as the count; use ${10} from ten upwards.
- Inside a function, its own parameters hide the script's, so end scripts with `main "$@"`.
- Quote every variable at the call, and forward arguments with quoted `"$@"`, never $* or bare $@.
- Use `${n:-default}` for optional values, and a $# check with a usage line for required ones.
- `shift` walks through arguments, and getopts inside a function needs `local OPTIND`.
- Next up is **Return Values**, which shows how a function reports success with `return` and hands data back through its output.
