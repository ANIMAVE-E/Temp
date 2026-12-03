# Arithmetic Operators

*Scripting › Data Types & Operators*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-arithmetic-operators

Ira was the only DevOps engineer at an edtech company in Hyderabad that ran online mock tests for engineering entrance exams. The database lived on a 500 GB volume, and Ira wrote a small Bash script that ran from cron every 5 minutes. If the volume crossed 85%, it was supposed to page whoever was on call. Ira tested it by faking the used size to equal the total. The script printed 100 and the alert fired, so it went live.

Three weeks later, on a Sunday morning, 18,000 students were halfway through a full length mock test when the database volume hit 100% and writes stopped. The portal was down for 35 minutes. The alert never fired. The script calculated the percentage as `$(( used / total * 100 ))`, and in Bash, 437 divided by 500 is 0, not 0.874. Zero times 100 is still zero. The only value that could ever trigger the alert was a completely full disk, which is exactly the case Ira had tested.

![Map of this topic. A black header node named Arithmetic Operators points to a dashed box with six parts. In yellow: the operators, plus, minus, multiply, divide, modulo and power, and counters with ++, += and set -e. In white: four ways, $(( )), (( )), let and expr; number traps, octal and decimals; and integer division and why order matters. In grey: Ira's fix and interviews.](../images/scripting-arithmetic-operators/1796026001836-809849935.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Arithmetic Means in Bash

> 💡 **In one line**
> 
> Bash arithmetic is whole number maths written inside $(( )) or (( )), where Bash treats variables as signed 64 bit integers, throws away any fraction, and uses the same operators and precedence as C.

Every Bash variable is stored as a string. If you write `a=5; b=3; echo $a+$b`, Bash prints `5+3`, because nothing told it to do maths. Arithmetic only happens inside an **arithmetic context**, and the most common one is arithmetic expansion: `$(( expression ))`.

```bash
a=5
b=3
echo $a+$b
echo $(( a + b ))
echo $(( a * b - 1 ))
```

```plaintext
5+3
8
14
```

Inside the double parentheses you can drop the `$` before variable names, spaces are allowed anywhere, and `*` is never treated as a file glob. A variable that is unset or empty counts as 0, which is convenient but also hides typos, so ShellCheck and `set -u` are worth using.

---

## 2. The Operators

These are the operators you will use daily. Results below are what Bash 5.2 prints on Ubuntu 24.04, and Bash 3.2 on a Mac gives the same answers.

| Operator | Meaning | Example | Result |
|---|---|---|---|
| + | Addition | $(( 7 + 2 )) | 9 |
| - | Subtraction | $(( 7 - 2 )) | 5 |
| * | Multiplication | $(( 7 * 2 )) | 14 |
| / | Integer division, fraction dropped | $(( 7 / 2 )) | 3 |
| % | Remainder (modulo) | $(( 7 % 2 )) | 1 |
| ** | Power | $(( 2 ** 10 )) | 1024 |
| ( ) | Grouping | $(( (2 + 3) * 4 )) | 20 |

Precedence follows normal maths: `**` first, then `*`, `/` and `%` from left to right, then `+` and `-`. So `$(( 2 + 3 * 4 ))` is 14, and `$(( 2 ** 3 ** 2 ))` is 512 because power groups from the right. When in doubt, add parentheses. They cost nothing and make the intent obvious to the next reader.

Modulo is more useful than it looks. `$(( n % 2 ))` tells you if a number is odd, and `$(( build_number % 3 ))` is a simple way to spread jobs across three runners.

---

## 3. Four Ways to Calculate

You will meet all four in real scripts. Only the first two belong in new code.

```bash
total=$(( 512 * 1024 ))
(( retries += 1 ))
let "timeout = 30 * 2"
sum=$(expr 5 \* 3)
echo "$total $retries $timeout $sum"
```

*Run with retries starting unset, so it counts as 0 before the += adds 1.*

```plaintext
524288 1 60 15
```

| Form | What it does | When to use it |
|---|---|---|
| $(( expr )) | Calculates and substitutes the result as text | Any time you need a value: assignments, echo, arguments |
| (( expr )) | Calculates for side effects, sets exit status 0 if the result is non zero | Updating counters and numeric conditions |
| let "expr" | Older Bash builtin, same rules as (( )) | Reading old scripts; prefer (( )) in new ones |
| expr 5 \* 3 | External program, needs spaces and an escaped * | Only for very old POSIX sh scripts |

> **Note**
> 
> `$(( ))` is part of POSIX, so it also works in dash and plain `sh`. The `(( ))` command, `let` and the `**` operator are Bash features.

---

## 4. Integer Division and Why Order Matters

Bash only knows whole numbers. Division drops the fraction and rounds toward zero, so `$(( 7 / 2 ))` is 3 and `$(( -7 / 2 ))` is -3. That rule is what broke Ira's alert.

```bash
used=437
total=500
echo $(( used / total * 100 ))
echo $(( used * 100 / total ))
```

```plaintext
0
87
```

![Two ways to calculate a disk percentage from the same numbers, used 437 GB and total 500 GB, shown in a black node at the top. Left path: divide first, used divided by total times 100. 437 divided by 500 equals 0 because the fraction is thrown away, shown in grey. Then 0 times 100 equals 0, so the alert never fires. Right path in yellow: multiply first, used times 100 divided by total. 43700 divided by 500 equals 87 with precision kept. It ends in black: 87 is above 85, so on call gets paged.](../images/scripting-arithmetic-operators/1796026002739-788780115.png)

*Same numbers, same operators. Multiplying before dividing keeps the precision Bash would otherwise throw away.*

> 💡 **The rule to remember**
> 
> When you calculate a percentage or ratio in Bash, multiply first and divide last. Dividing first loses everything after the decimal point before the multiplication can use it.

Bash integers are 64 bit and signed, so the largest value is 9223372036854775807. Going past it wraps around silently: `$(( 2 ** 63 ))` prints -9223372036854775808. Disk sizes in bytes are nowhere near that, but multiplying several large numbers together can get there.

---

## 5. Counters, Updates and a set -e Trap

Scripts constantly count things: retries, failed hosts, processed files. The C style operators make that short.

```bash
i=5
echo $(( i++ )) $i
echo $(( ++i )) $i
(( i += 10 ))
(( i *= 2 ))
(( i-- ))
echo $i
```

```plaintext
5 6
7 7
33
```

`i++` returns the old value and then adds one. `++i` adds one first and returns the new value. The compound operators `+=`, `-=`, `*=`, `/=` and `%=` update the variable in place.

#### The trap

`(( ))` returns exit status 1 when the expression evaluates to 0. With `set -e`, that non zero status ends the script. And `(( count++ ))` evaluates to the *old* value, so the very first increment from 0 kills the script on Bash 4.1 and newer.

```bash
#!/usr/bin/env bash
set -e
failed=0
(( failed++ ))
echo "never printed"
```

Use one of these safe forms instead:

```bash
failed=$(( failed + 1 ))
(( ++failed ))
(( failed++ )) || true
```

*The first is the clearest. `++failed` evaluates to the new value, which is at least 1 when counting up from 0.*

---

## 6. Leading Zeros, Other Bases and Decimals

Inside arithmetic, a number that starts with 0 is read as **octal**. Values like 08 and 09 are not valid octal, which bites anyone who does maths on times and dates. Typed into an interactive terminal:

```bash
hour=$(date +%H)
echo $(( hour + 1 ))
```

*At 8 or 9 in the morning, `date +%H` returns 08 or 09.*

```plaintext
bash: 08: value too great for base (error token is "08")
```

In a script, this error stops the script on the spot. The fix is to force base 10 with `10#`, or to ask GNU `date` for an unpadded hour with `%-H`:

```bash
echo $(( 10#$hour + 1 ))
echo $(( 0x1F )) $(( 2#1010 ))
```

*`0x` means hexadecimal and `base#digits` works for any base from 2 to 64.*

```plaintext
9
31 10
```

#### When you need decimals

Bash cannot produce 87.4. For that, hand the maths to `awk`, which is on every Linux server, or `bc`, which you may need to install on slim container images.

```bash
awk -v u=437 -v t=500 'BEGIN { printf "%.1f\n", u / t * 100 }'
echo "scale=2; 7 / 2" | bc
```

```plaintext
87.4
3.50
```

![Decision diagram. A black node asks what kind of number you have. Three branches. Whole numbers such as counts, ports, bytes and seconds, in yellow, lead to Bash itself with $(( )) and (( )). Decimals such as percentages, averages and rates lead to awk or bc using printf with %.1f. Exact money or big maths, such as rupees or high precision, in grey, leads to bc with scale or a Python script.](../images/scripting-arithmetic-operators/1796026003386-525170386.png)

*Pick the tool by the kind of number, not by habit.*

---

## 7. Ira's Disk Alert, Rewritten

After the incident review, Ira rebuilt the check in six steps.

1. **Read raw numbers** from `df -P -k`, which gives stable POSIX columns in kilobytes.
2. **Multiply before dividing** so the percentage keeps its precision.
3. **Use awk only for the display value** with one decimal place.
4. **Compare with (( ))** against a threshold stored in one variable.
5. **Test with real numbers** at 50%, 84%, 86% and 100%, not just the full disk case.
6. **Run ShellCheck**, which flags divide first maths like the old line as SC2017, and keep the script in Git.

```bash
#!/usr/bin/env bash
set -euo pipefail

mount_point="${1:-/data}"
threshold=85

read -r total used < <(df -P -k "$mount_point" | awk 'NR == 2 { print $2, $3 }')

pct=$(( used * 100 / total ))
exact=$(awk -v u="$used" -v t="$total" 'BEGIN { printf "%.1f", u / t * 100 }')
free_gb=$(( (total - used) / 1024 / 1024 ))

echo "$mount_point is ${exact}% full, ${free_gb} GB free"

if (( pct >= threshold )); then
  echo "ALERT: $mount_point above ${threshold}%" >&2
  exit 2
fi
```

*disk-check.sh: passes ShellCheck. Exit code 2 tells the cron wrapper to page on call.*

On the database server with the same 437 GB used, the output is:

```plaintext
/data is 87.4% full, 63 GB free
ALERT: /data above 85%
```

Ira also added a test that runs the calculation with fixed numbers. Two weeks later the alert fired at 86% on a Thursday afternoon, and the team expanded the volume to 750 GB before the weekend tests. No student noticed anything.

---

## 8. Common Myths

**✅ Pros**

- Reality: Bash does real maths, but only with whole numbers inside $(( )) or (( )).
- Reality: the order of * and / changes the answer, so multiply first for ratios.
- Reality: awk and bc are standard tools for decimals and are perfectly fine in scripts.
- Reality: expr is a slow external program kept only for old scripts.

**❌ Cons**

- Myth: Bash cannot do arithmetic, you always need another language.
- Myth: used / total * 100 and used * 100 / total give the same result.
- Myth: needing decimals means rewriting the script in Python.
- Myth: expr is the proper way to do maths in Bash.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing echo $a+$b | Prints 5+3 as text | Use $(( a + b )) |
| Dividing before multiplying | Percentages come out as 0 | Write used * 100 / total |
| Doing maths on 08 or 09 | value too great for base error | Use 10#$var or date +%-H |
| (( count++ )) with set -e | Script exits on the first increment | Use count=$(( count + 1 )) |
| Expecting 7 / 2 to be 3.5 | Bash returns 3 | Use awk or bc for decimals |
| Using expr with * | The shell expands * into file names | Use $(( )) instead |

---

## 10. Interview Questions on This Topic

Arithmetic questions show up in shell scripting rounds, often as a small bug to spot in a monitoring script.

| Question | What a strong answer includes |
|---|---|
| How do you do maths in Bash? | $(( )) for values, (( )) for updates and conditions, integers only |
| What is $(( 7 / 2 ))? | 3, because division truncates toward zero |
| How do you get decimals? | awk with printf, or bc with scale, because Bash has no floating point |
| Why does this percentage always print 0? | Integer division happens before the multiply; multiply first |
| Why did set -e kill the script at (( i++ ))? | (( )) returns 1 when the result is 0, and i++ returns the old value |
| What is 10# for? | Forces base 10 so values like 08 are not read as octal |

#### A weak answer and a strong one

> You use $(( )) to add and subtract numbers in Bash.

> Bash does integer arithmetic inside $(( )) and (( )), using 64 bit signed numbers and C precedence. Division drops the fraction, so for a percentage I multiply first, used * 100 / total. For decimals I use awk or bc. I watch for two traps: numbers with leading zeros are read as octal, so I use 10#, and (( i++ )) can stop a set -e script when i starts at 0. I have fixed a disk alert that never fired because it divided before multiplying.

The strong answer covers the rules, the reason behind the most common bug, the tools for decimals and the traps, and ends with a real fix.

---

## 11. Try This Today

About 15 minutes on any Linux machine, WSL, or the free Google Cloud Shell.

- **Basics:** run `echo $(( 17 / 5 )) $(( 17 % 5 )) $(( 2 ** 16 ))` and explain each result.
- **Order bug:** calculate your root disk percentage both ways using the numbers from `df -P -k /`, and compare with the Capacity column, which can differ by a point because df counts reserved space differently.
- **Octal trap:** run `h=09; echo $(( h + 1 ))`, read the error, then fix it with `10#$h`.
- **set -e trap:** save the five line script from section 5 and run it, then switch to `failed=$(( failed + 1 ))` and run it again.
- **Decimals:** print your disk percentage to one decimal place with awk.

---

## 12. Key Takeaways

- Bash arithmetic happens inside $(( )) for values and (( )) for updates and checks, with whole numbers only.
- Division drops the fraction, so multiply before dividing when you calculate percentages.
- Leading zeros mean octal; use 10# when numbers come from dates or padded input.
- (( i++ )) returns the old value and can end a set -e script when that value is 0.
- Use awk or bc when you need decimals, and keep expr for reading old scripts only.
- Next up is **Comparison Operators**, which covers how to compare numbers and strings with -eq, -gt, =, != and friends, and why mixing them up gives wrong answers.
