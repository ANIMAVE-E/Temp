# Numbers

*Scripting › Data Types & Operators*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-numbers

Aarav was an SRE at a food delivery startup in Hyderabad. The order API ran on 12 EC2 instances with 8 vCPUs each, and Aarav had written a small cron script that checked the load average every 5 minutes. If the load on any server went above 8, it posted to the team's Slack channel. The script was 5 lines long, it passed review, and everyone felt covered.

One Friday at 8:15 PM, right in the dinner rush, a stuck thread pool pushed the load on one server to 14.2. Response times went from 300 ms to 9 seconds, and about 2,300 orders were delayed over 40 minutes. The first alert the team got was angry customers tagging the company on social media. Slack had stayed silent the whole time.

Aarav opened the cron mail on the server and found the same line repeated thousands of times: `[: 14.20: integer expression expected`. The load average is a decimal, Bash integers cannot hold decimals, and the check had failed quietly on every run for seven months. The script had never sent a single alert. This lesson covers how Bash really handles numbers, so that never happens to you.

![Map of this topic. A black header node labelled Numbers points to a dashed box with six parts in two rows of three. Numbers are text until a math context, in yellow. Integer limits, truncation and overflow. Leading zeros and bases, the 08 trap, hex and 10 hash. Decimals with awk, bc and printf, in yellow. Validating input with regex, units and numfmt. Interview questions, what they really ask, in grey.](../images/scripting-numbers/1796034346288-729011510.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Number Is in Bash

> 💡 **In one line**
> 
> Bash has no real number type: every value is stored as text, and Bash reads that text as a signed 64 bit whole number only inside an arithmetic context such as $(( )), (( )) or the -eq family of tests, so decimals, units and stray characters all need handling before you do math.

When you write `retries=3`, Bash stores the character `3`. It is a string, exactly like the strings in the previous topic. The value only becomes a number at the moment you put it somewhere that expects one. Outside those places, `3` and `three` are treated the same way: as text.

This matters in DevOps because almost every number a script handles comes from text. Disk usage from `df`, load from `/proc/loadavg`, HTTP status codes from `curl`, replica counts from `kubectl`, and values from environment variables all arrive as strings. Some of them are clean integers. Many are not.

---

## 2. Where Bash Treats Text as a Number

| Context | Example | How the value is treated | Good for |
|---|---|---|---|
| $(( )) | echo $((count + 1)) | Integer math, result is printed text | Calculating a new value |
| (( )) | (( count > 5 )) | Integer math, only an exit status | Conditions in if and while |
| [ ] with -gt, -lt, -eq | [ "$a" -gt 5 ] | Integer compare, errors on decimals | Portable sh scripts |
| [[ ]] with > and < | [[ $a > $b ]] | String compare in dictionary order | Sorting names, not numbers |
| declare -i | declare -i n; n="5+3" | Every assignment is evaluated as math | Rarely worth it |
| awk | awk 'BEGIN { print 7.85 * 2 }' | Floating point | Decimals and averages |
| bc | echo "scale=2; 10/3" \| bc | Arbitrary precision decimals | Money and exact decimals |

The fourth row catches people. Inside `[[ ]]`, `>` compares text, so `10` is "smaller" than `9` because the character 1 sorts before 9.

```bash
a=10
b=9
[[ $a > $b ]] && echo "string greater" || echo "string not greater"
[ "$a" -gt "$b" ] && echo "number greater"
(( a > b )) && echo "arith greater"
```

*Use `-gt` or `(( ))` for numbers. Inside `(( ))` you can drop the `$` on variable names.*

```plaintext
string not greater
number greater
arith greater
```

`declare -i` looks handy but surprises people. With `declare -i n`, the assignment `n="5+3"` stores 8, and `n="abc"` silently stores 0 because `abc` is read as an unset variable name. Silent zeros are worse than errors, so most teams avoid it.

---

## 3. Integers Only, and How Big They Get

```bash
echo $((7 / 2))
echo $((-7 / 2))
echo $((7 % 3))
echo $((2 ** 10))
echo $((9223372036854775807 + 1))
```

*Division drops the fraction, rounding toward zero. `%` is the remainder and `**` is a power.*

On Bash 5 on Ubuntu 24.04, and on any 64 bit system, the output is:

```plaintext
3
-3
1
1024
-9223372036854775808
```

The last line is an **overflow**. Bash uses signed 64 bit integers, so the biggest value is 9,223,372,036,854,775,807. Go one past it and the number wraps around to a huge negative value, with no warning. You will not hit this counting files, but you can when multiplying byte counts or nanosecond timestamps, so keep big math in awk or bc.

The truncation in the first line is the everyday problem. Percentages need care: `$((used / total * 100))` gives 0 for 45 out of 60, because 45 / 60 is 0 before the multiply. Multiply first: `$((used * 100 / total))` gives 75. The **Arithmetic Operators** topic later in this module goes deeper into operator order.

---

## 4. Leading Zeros, Hex and Other Bases

In an arithmetic context, a number that starts with `0` is read as **octal** (base 8), and `0x` means hex. That turns innocent values like the hour `08` from `date +%H` into errors.

```bash
hour=08
echo $((hour + 1))
```

*Fails at 8 AM and 9 AM, because 8 and 9 are not valid octal digits.*

```plaintext
bash: 08: value too great for base (error token is "08")
```

```bash
hour=08
echo $((10#$hour + 1))
echo $((0x1F)) $((2#1010)) $((8#17))
printf '%x %o\n' 255 8
```

*`10#` forces base 10. `base#digits` works for any base from 2 to 64. `printf` converts the other way.*

```plaintext
9
31 10 15
ff 10
```

Values like `007` or `010` look harmless and pass a simple digits check, yet `$((010))` is 8. Whenever a number can have leading zeros, such as dates, build numbers or zero padded IDs, prefix it with `10#` before doing math. On GNU date you can also ask for no padding: `date +%-H` prints `8`.

---

## 5. Decimals: awk, bc and printf

Load averages, CPU percentages, latency in seconds and cost per hour are all decimals. Bash cannot hold them, so hand the math to a tool that can.

![Choosing how to handle a number, from top to bottom. A yellow decision node asks what kind of number is it. Three white options: whole number, use arithmetic expansion and double parentheses. Decimal, use awk or bc. Has a unit such as 91 percent, 512Mi or 2G, which first goes to a white node, strip or convert first, drop the percent sign or use numfmt. All paths end at a black node, validate then compare, never trust raw text.](../images/scripting-numbers/1796034347579-614571302.png)

*Decide what kind of number you have before you choose the tool.*

```bash
awk -v l="7.85" -v t="8" 'BEGIN { exit !(l + 0 > t + 0) }'; echo "exit $?"
awk -v l="14.20" -v t="8" 'BEGIN { exit !(l + 0 > t + 0) }'; echo "exit $?"
echo "scale=2; 1450 / 60" | bc
echo "scale=4; 3 / 7" | bc
printf '%.2f\n' "$(echo '1450 / 60' | bc -l)"
```

*awk exits 0 when the comparison is true, so it plugs straight into `if`. In bc, `scale` sets how many decimal places to keep.*

```plaintext
exit 1
exit 0
24.16
.4285
24.17
```

Two details are worth noticing. bc cuts digits instead of rounding, so 24.1666 becomes 24.16, and it drops the leading zero in `.4285`. When you need proper rounding for a report, pass the full result to `printf '%.2f'`, which gives 24.17. Also, bc is missing from many minimal images and containers, while awk is almost always present, so awk is the safer default inside scripts that run anywhere.

---

## 6. Validating and Cleaning Numeric Input

#### Is it a number at all?

```bash
for x in 42 -3 4.5 "" 12abc 007; do
  if [[ $x =~ ^[0-9]+$ ]]; then
    echo "[$x] ok"
  else
    echo "[$x] rejected"
  fi
done
```

*`^[0-9]+$` accepts only non negative whole numbers. Use `^-?[0-9]+$` to allow negatives and `^[0-9]+([.][0-9]+)?$` for decimals.*

```plaintext
[42] ok
[-3] rejected
[4.5] rejected
[] rejected
[12abc] rejected
[007] ok
```

Validate every number that comes from outside the script: arguments, environment variables, API responses and command output. A replica count of `abc` should stop the script with a clear message, not turn into 0 and scale a deployment down.

#### Numbers with units

```bash
pct="$(df --output=pcent / | tail -1 | tr -d ' ')"
echo "$pct"
echo "${pct%\%}"
numfmt --from=iec 2G
numfmt --from=iec-i 512Mi
numfmt --to=iec 536870912
```

*`${pct%\%}` removes a trailing percent sign. `numfmt` from GNU coreutils converts sizes like 2G and the Kubernetes style 512Mi into bytes and back.*

On an Ubuntu 24.04 server with a 91% full root disk, the output is:

```plaintext
91%
91
2147483648
536870912
512M
```

> **Note**
> 
> Clean the text first, validate it second, and only then do math. Every number bug in this lesson comes from skipping one of those three steps.

---

## 7. Aarav's Load Alert, Rewritten

This was the original script that stayed silent for seven months.

```bash
#!/bin/bash
load=$(cut -d ' ' -f1 /proc/loadavg)
if [ "$load" -gt 8 ]; then
  curl -s -X POST -d "{\"text\": \"High load $load on $(hostname)\"}" "$SLACK_WEBHOOK"
fi
```

*The test errors on 14.20, returns status 2, and `if` treats that as false.*

```plaintext
/usr/local/bin/load-alert.sh: line 3: [: 14.20: integer expression expected
```

Aarav fixed it in these steps:

1. **Read the value cleanly:** `read -r load1 _ < /proc/loadavg` takes the 1 minute load without an extra process.
2. **Make the limit configurable:** `${LOAD_LIMIT:-8}`, so bigger servers can use a higher limit.
3. **Validate both values:** a regex that allows digits with an optional decimal part, and a hard exit with status 2 if either fails.
4. **Compare decimals in awk:** awk's exit status drives the `if` directly.
5. **Add context:** load per core, calculated in awk with two decimals.
6. **Fail loudly:** `set -euo pipefail` and `curl -f`, so a broken webhook shows up as a failed cron run.
7. **Test it once on purpose:** run with `LOAD_LIMIT=0.01` to see a real alert arrive.

![Flow of the fixed load alert in two rows. Top row from left to right: a white node, /proc/loadavg showing 14.20 11.05 6.31. A white node, read -r load1, which takes the first field only. A yellow node, regex check, digits with optional decimals. Bottom row: a yellow node, awk compares, 14.20 greater than 8 is true. A black node, alert sent, where jq builds the payload and curl posts it.](../images/scripting-numbers/1796034349217-283637337.png)

*The fixed script cleans, validates and compares before it alerts.*

```bash
#!/usr/bin/env bash
set -euo pipefail

limit="${LOAD_LIMIT:-8}"
webhook="${SLACK_WEBHOOK:?SLACK_WEBHOOK is not set}"
number_re='^[0-9]+([.][0-9]+)?$'

read -r load1 _ < /proc/loadavg
cores="$(nproc)"

for value in "$limit" "$load1"; do
  if [[ ! $value =~ $number_re ]]; then
    echo "not a number: [$value]" >&2
    exit 2
  fi
done

if awk -v l="$load1" -v t="$limit" 'BEGIN { exit !(l + 0 > t + 0) }'; then
  per_core="$(awk -v l="$load1" -v c="$cores" 'BEGIN { printf "%.2f", l / c }')"
  msg="Load ${load1} on $(hostname), ${per_core} per core, limit ${limit}"
  payload="$(jq -cn --arg text "$msg" '{text: $text}')"
  curl -fsS -o /dev/null -X POST -H 'Content-Type: application/json' -d "$payload" "$webhook"
  echo "alert sent: $msg"
else
  echo "load ${load1} is under ${limit}"
fi
```

*load-alert.sh, which passes shellcheck with no warnings. The regex is kept in a variable so Bash reads it as a pattern.*

Replaying the Friday incident on a test instance with the same load, the script prints this, and the Slack message lands within a second:

```plaintext
alert sent: Load 14.20 on ip-10-0-4-17, 1.77 per core, limit 8
```

> 💡 **What changed**
> 
> Aarav did not need a monitoring product to fix this. The numbers were always there in /proc/loadavg. The fix was treating them as text that must be cleaned and checked before any math, and choosing awk because the value was a decimal. The next dinner rush spike was caught within 5 minutes and fixed before customers noticed.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: Bash stores every value as text and only does whole number math in arithmetic contexts.
- Reality: [[ $a > $b ]] compares text, so use -gt or (( )) for numbers.
- Reality: a failed test inside if is just false, so a broken comparison can stay silent for months.
- Reality: awk handles decimals anywhere Bash runs, so you rarely need another language for this.

**❌ Cons**

- Myth: if a variable holds digits, Bash knows it is a number.
- Myth: > means greater than everywhere in Bash, the same as in other languages.
- Myth: if a comparison is wrong, the script will crash and you will notice.
- Myth: you have to rewrite a script in Python the moment a decimal shows up.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using -gt on a decimal like 7.85 | integer expression expected, and the if is false | Compare decimals with awk or bc |
| Using > inside [[ ]] for numbers | 10 is treated as smaller than 9 | Use -gt or (( a > b )) |
| Doing math on 08 or 09 | value too great for base error | Prefix with 10#, as in $((10#$hour)) |
| Dividing before multiplying | 45 / 60 * 100 gives 0 | Multiply first: used * 100 / total |
| Trusting numbers from input | Garbage becomes 0 or an error at the wrong time | Check with a regex before any math |
| Doing math on 91% or 512Mi | Errors or wrong results | Strip with ${pct%\%} or convert with numfmt |

---

## 10. Interview Questions on This Topic

Interviewers like number questions because the wrong answers look so reasonable.

| Question | What a strong answer includes |
|---|---|
| Does Bash have a number type? | No, values are text; arithmetic contexts read them as signed 64 bit integers |
| What does $((7 / 2)) print and why? | 3, integer division truncates toward zero |
| How do you compare 7.85 with 8 in a script? | awk or bc, with awk's exit status inside if |
| Why does $((08 + 1)) fail? | Leading zero means octal; fix with 10#08 |
| How do you check that an argument is a positive integer? | [[ $x =~ ^[0-9]+$ ]] and a clear exit code when it fails |

#### A weak answer and a strong one

> Bash supports numbers with $(( )), and you can compare them with -gt. For decimals you use bc.

> Bash stores everything as strings and only does signed 64 bit integer math in contexts like $(( )), (( )) and the -gt style tests. Decimals fail there with integer expression expected, and inside an if that failure just looks like false. I learned that from a load alert that never fired. Now I validate input with a regex, compare decimals with awk because it exists on every image, and use 10# for values with leading zeros.

The strong answer shows the mechanism, the silent failure mode and a habit that prevents it, which is what separates someone who has run scripts in production from someone who has only read about them.

---

## 11. Try This Today

About 15 minutes on any Linux machine, WSL or a free tier cloud instance.

- **See the trap:** run `load="$(cut -d ' ' -f1 /proc/loadavg)"` then `[ "$load" -gt 0 ] && echo yes` and read the error.
- **Fix it:** replace the test with `awk -v l="$load" 'BEGIN { exit !(l + 0 > 0) }' && echo yes`.
- **Octal:** try `echo $((08))` and then `echo $((10#08))`.
- **Validate:** write a small `check-replicas.sh` that takes one argument, rejects anything that is not `^[0-9]+$` with exit code 2, and prints double the value.
- **Units:** run `numfmt --from=iec-i 512Mi` and `numfmt --to=iec $(( 3 * 1024 * 1024 * 1024 ))`.

---

## 12. Key Takeaways

- Bash stores numbers as text and does signed 64 bit integer math only in arithmetic contexts.
- Use -gt or (( )) to compare numbers; > inside [[ ]] compares text.
- Integer division truncates, overflow wraps silently, and leading zeros mean octal unless you add 10#.
- Use awk for decimals in scripts, bc for exact decimal places, and printf for rounding.
- Clean, validate, then calculate: strip units, check with a regex and only then do math.
- Next up is **Arrays**, which shows how to hold many values, such as server names or file paths, in one variable and loop over them safely.
