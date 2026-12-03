# Comparison Operators

*Scripting › Data Types & Operators*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-comparison-operators

Dhruv was a platform engineer at a payments startup in Gurugram. Every release went out as a canary: 5% of traffic hit the new build for ten minutes, and a Bash step in the GitLab CI pipeline checked the error count before promoting it to everyone. The rule was simple. Fewer than 50 errors in the last minute meant promote. Anything more meant roll back.

For months the canary never had more than 40 errors, and the gate worked. Then on a Friday evening a bad config made the canary throw 120 errors a minute. The gate said promote. For 14 minutes every user was on the broken build, and about 2,300 UPI payments failed before someone rolled back by hand. The line responsible was `if [[ $errors < 50 ]]`. Inside `[[ ]]`, `<` compares text, not numbers, and as text, "120" comes before "50" because 1 comes before 5.

![Map of this topic. A black header node named Comparison Operators points to a dashed box with six parts. In yellow: numbers with -eq, -ne, -lt and -gt, and strings with =, !=, -z and -n. In white: three test styles, single brackets, double brackets and double parentheses; quoting and empty variables and the unary operator expected error; and patterns and versions with glob, regex and sort -V. In grey: Dhruv's gate and interviews.](../images/scripting-comparison-operators/1796026168098-434189964.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Comparison Operators Do

> 💡 **In one line**
> 
> A comparison operator checks how two values relate, as numbers or as text, and the test command that holds it sets exit status 0 for true or 1 for false, which if, while, && and || then act on.

Bash has no true or false values. Every test is a command, and its **exit status** is the answer: 0 means true, anything else means false. You can see it with `$?` right after the test.

```bash
a=5
b=10
[ "$a" -lt "$b" ]; echo $?
[ "$a" -eq "$b" ]; echo $?
```

```plaintext
0
1
```

The most important idea in this topic: Bash has **separate operators for numbers and for text**. `-lt` compares values, so 9 is less than 10. `<` compares characters, so "10" is less than "9". Pick the wrong family and the script runs without any error, just with the wrong answer.

---

## 2. Comparing Numbers

Inside `[ ]` and `[[ ]]`, numbers use letter operators borrowed from the original `test` command. Inside `(( ))`, you write the familiar maths symbols.

| Meaning | In [ ] or [[ ]] | In (( )) | Example that is true |
|---|---|---|---|
| Equal | -eq | == | [ "$code" -eq 0 ] |
| Not equal | -ne | != | [ "$code" -ne 1 ] |
| Less than | -lt | < | (( retries < 5 )) |
| Less or equal | -le | <= | [ "$load" -le 4 ] |
| Greater than | -gt | > | (( free_gb > 10 )) |
| Greater or equal | -ge | >= | [ "$ready" -ge 3 ] |

These are whole number operators only. Give them anything else and Bash complains. Typed into an interactive Bash terminal:

```bash
[ "abc" -eq 5 ]
[ 3.5 -gt 2 ]
```

```plaintext
bash: [: abc: integer expression expected
bash: [: 3.5: integer expression expected
```

The test then returns status 2, which `if` treats as false. So a typo in a variable can quietly send a script down the wrong branch. Section 8 shows how to check that a value really is a number before comparing it.

---

## 3. Comparing Strings

Text comparisons check characters, not meaning. These are the ones you will use most:

```bash
env=prod
[ "$env" = "prod" ]; echo $?
[ "$env" != "staging" ]; echo $?
[ -z "$DEPLOY_TOKEN" ]; echo $?
[ -n "$env" ]; echo $?
```

*Run in a shell where DEPLOY_TOKEN is not set.*

```plaintext
0
0
0
0
```

- **= and ==:** equal. Use `=` inside `[ ]` because it is the POSIX form; `==` is fine inside `[[ ]]`.
- **!=:** not equal.
- **-z:** true when the string is empty, great for checking that a required variable was set.
- **-n:** true when the string is not empty.
- **< and >:** dictionary order. Inside `[ ]` they must be escaped as `\<`, or the shell treats them as redirection and creates a file.

String comparison is case sensitive: `Prod` and `prod` are different. If input might come in any case, normalise it first with `${env,,}`, which lowercases the value in Bash 4 and newer.

---

## 4. Three Test Styles: [ ], [[ ]] and (( ))

All three appear in real scripts, and each has a job.

|  | [ ] | [[ ]] | (( )) |
|---|---|---|---|
| What it is | The test command, POSIX | Bash keyword | Bash arithmetic |
| Numbers | -eq, -lt, -gt | -eq, -lt, -gt | ==, <, > |
| Strings | =, !=, escaped \< | ==, !=, <, > | Not for strings |
| Unquoted empty variable | Breaks the test | Safe | Treated as 0 |
| Patterns and regex | No | == with glob, =~ regex | No |
| && and \|\| inside | No, use separate tests | Yes | Yes |
| Works in sh and dash | Yes | No | No |

Dhruv's bug sits exactly in this table. Inside `[[ ]]`, `<` is a string operator. Inside `(( ))`, the same character is a number operator.

```bash
errors=120
[[ $errors < 50 ]] && echo "string test: promote"
(( errors < 50 )) || echo "number test: block"
[ "$errors" -lt 50 ] || echo "test command: block"
```

```plaintext
string test: promote
number test: block
test command: block
```

![Two ways to test the same values, errors equals 120 and a limit of 50, shown in a black node asking whether the canary should go out. Left path: a string test, double brackets with less than, which compares characters, and 1 sorts before 5, shown in grey. It returns true, so the canary is promoted and the failing build hits users. Right path in yellow: a number test with double parentheses, which compares values, and 120 is more than 50. It ends in black: false, so the canary is blocked and users stay on the old build.](../images/scripting-comparison-operators/1796026168912-682572919.png)

*The same less than sign means different things in different brackets. Only the number test gets the right answer.*

> 💡 **Rule of thumb**
> 
> For numbers in Bash scripts, use (( )). For text, use [[ ]] with quoted values. Use [ ] only when the script must also run under plain sh.

---

## 5. Quoting and Empty Variables

Most broken tests in the wild come from unquoted variables inside `[ ]`. Bash expands the variable first, then `[` sees whatever words are left.

```bash
env=
[ $env = prod ]
list="web1 web2"
[ $list = web1 ]
```

*Typed into an interactive terminal.*

```plaintext
bash: [: =: unary operator expected
bash: [: too many arguments
```

With `env` empty, the test became `[ = prod ]`, which is broken. With two words in `list`, it became `[ web1 web2 = web1 ]`, which has too many arguments. Quoting fixes both: `[ "$env" = prod ]` always passes exactly three words. Inside `[[ ]]` Bash does not split variables, so these errors cannot happen, but quoting is still a good habit.

> **Note**
> 
> A sneaky one: `[ 08 -eq 8 ]` is true because `test` reads plain decimal, while `[[ 08 -eq 8 ]]` fails with *value too great for base* because `[[ ]]` evaluates numbers as arithmetic, where a leading 0 means octal. Strip leading zeros or use `10#$var` with values from dates.

---

## 6. Patterns, Regex, Versions and Decimals

#### Glob patterns and regex in [[ ]]

Inside `[[ ]]`, an unquoted right side of `==` is a glob pattern, and `=~` takes an extended regular expression. Captured groups land in the `BASH_REMATCH` array.

```bash
branch="release-2.4"
[[ $branch == release-* ]] && echo "release branch"
[[ $branch == "release-*" ]] || echo "quoted means literal"
tag="v2.14.3"
if [[ $tag =~ ^v([0-9]+)\.([0-9]+)\.([0-9]+)$ ]]; then
  echo "major=${BASH_REMATCH[1]} minor=${BASH_REMATCH[2]}"
fi
```

```plaintext
release branch
quoted means literal
major=2 minor=14
```

#### Versions and decimals

Neither family handles versions. As strings, `1.10` sorts before `1.9`, and `-lt` rejects both because of the dot. Use `sort -V`, which understands version numbers, and `awk` for decimals.

```bash
min="1.9"
cur="1.10"
if [ "$(printf '%s\n' "$min" "$cur" | sort -V | head -n1)" = "$min" ]; then
  echo "$cur is at least $min"
fi
if awk -v a=0.75 -v b=0.5 'BEGIN { exit !(a > b) }'; then
  echo "cpu ratio above limit"
fi
```

*`sort -V` puts the lower version first. The awk program exits 0 when the comparison is true, so `if` can use it directly.*

```plaintext
1.10 is at least 1.9
cpu ratio above limit
```

![Decision diagram. A black node asks what you are comparing. Three branches. Whole numbers such as counts, codes and ports, in yellow, lead to double parentheses with less than, or -lt inside single brackets. Text such as names, branches and environments leads to double brackets with double equals, or single equals inside single brackets, always quoted. Versions or decimals such as 1.10 versus 1.9 or 0.75, in grey, lead to sort -V or awk, never a string test.](../images/scripting-comparison-operators/1796026169645-182617656.png)

*Choose the operator by the type of data, then the bracket style.*

---

## 7. Dhruv's Canary Gate, Rewritten

The postmortem produced a short list of changes, and Dhruv rewrote the gate the next Monday.

1. **Read the metric** from Prometheus and keep only the whole number part.
2. **Validate it** with a regex, so a failed query blocks the release instead of passing it.
3. **Compare numbers with (( ))**, never with a string operator.
4. **Default empty values** with `${ready:-0}` so a missing field counts as zero.
5. **Exit non zero to block**, so GitLab CI stops the pipeline.
6. **Test and lint the gate** with 0, 49, 50 and 120 errors, and run ShellCheck, which flags the old string test as SC2071.

```bash
#!/usr/bin/env bash
set -euo pipefail

max_errors=50
min_ready=3
prom="http://prometheus.monitoring:9090/api/v1/query"
query='sum(increase(http_requests_total{app="payments",track="canary",code=~"5.."}[1m]))'

errors=$(curl -fsS "$prom" --data-urlencode "query=$query" \
  | jq -r '.data.result[0].value[1] // "0"' | cut -d. -f1)
ready=$(kubectl get deploy payments-canary -n payments -o jsonpath='{.status.readyReplicas}')

if [[ ! $errors =~ ^[0-9]+$ ]]; then
  echo "BLOCK: could not read the error count ($errors)" >&2
  exit 2
fi

if (( errors >= max_errors )); then
  echo "BLOCK: canary had $errors errors in the last minute (limit $max_errors)"
  exit 1
fi

if (( ${ready:-0} < min_ready )); then
  echo "BLOCK: only ${ready:-0} canary pods ready (need $min_ready)"
  exit 1
fi

echo "PROMOTE: $errors errors, $ready pods ready"
```

*canary-gate.sh: passes ShellCheck. `// "0"` in jq returns 0 when Prometheus has no samples yet.*

Replaying the Friday numbers against the new gate in a CI job printed:

```plaintext
BLOCK: canary had 120 errors in the last minute (limit 50)
```

Three weeks later another bad build reached the canary. The gate blocked it at 87 errors a minute, the pipeline turned red, and only the 5% canary traffic ever saw it. Nobody had to roll back anything by hand.

---

## 8. Common Myths

**✅ Pros**

- Reality: < and > in [ ] and [[ ]] compare text, so use -lt or (( )) for numbers.
- Reality: a failed test only returns a non zero status, so wrong operators fail silently.
- Reality: [[ ]] and (( )) are safer in Bash, and [ ] is for portable sh scripts.
- Reality: versions need sort -V and decimals need awk or bc.

**❌ Cons**

- Myth: < and > work for numbers in any kind of bracket.
- Myth: if the operator is wrong, Bash will stop with an error.
- Myth: [ ] and [[ ]] are the same thing with different spelling.
- Myth: version numbers can be compared like normal strings or integers.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| [[ $n < 50 ]] for numbers | Text order, so 120 counts as less than 50 | (( n < 50 )) or [ "$n" -lt 50 ] |
| Unquoted variables in [ ] | unary operator expected, too many arguments | Quote every variable: "$var" |
| Unescaped < inside [ ] | Creates a file named after the right side | Use \< or switch to [[ ]] |
| -eq on decimals or text | integer expression expected, test is false | Validate with =~ first, use awk for decimals |
| Quoting a glob in [[ ]] | release-* is matched literally | Leave the pattern side unquoted |
| String compare on versions | 1.10 sorts before 1.9 | Use sort -V |

---

## 10. Interview Questions on This Topic

Expect at least one of these in a shell scripting round, often as a short script with a bug hidden in a test.

| Question | What a strong answer includes |
|---|---|
| Difference between -lt and <? | -lt compares numbers, < compares text in dictionary order |
| [ ] vs [[ ]]? | [ is a POSIX command, [[ is a Bash keyword with no word splitting, patterns, regex and && inside |
| Why unary operator expected? | An unquoted empty variable left [ with a missing operand; quote it |
| How do you check a variable is set and not empty? | [ -n "$var" ] or [[ -z $var ]] for the opposite |
| How do you compare versions? | sort -V, or a tool like dpkg --compare-versions on Debian systems |
| How do you test a regex? | [[ $x =~ regex ]] with the regex unquoted, groups in BASH_REMATCH |

#### A weak answer and a strong one

> You compare numbers with -eq and strings with ==.

> Bash has two families of operators. -eq, -lt and -gt compare integers, while =, != and < compare text, so [[ 120 < 50 ]] is true because 1 sorts before 5. In Bash scripts I use (( )) for numbers and [[ ]] for strings, and I quote variables inside [ ] to avoid unary operator errors. For versions I use sort -V. I once fixed a canary gate that promoted a broken build because it compared an error count as text.

The strong answer explains why the two families exist, shows a concrete trap, gives a clear habit and closes with a real incident.

---

## 11. Try This Today

About 15 minutes in any Linux terminal, WSL, or the free Google Cloud Shell.

- **See the trap:** run `[[ 120 < 50 ]] && echo wrong` and then `(( 120 < 50 )) || echo right`.
- **Break a test:** run `x=; [ $x = prod ]`, read the error, then fix it with quotes.
- **Regex:** match your own Git tags with `[[ $tag =~ ^v([0-9]+)\.([0-9]+) ]]` and print `${BASH_REMATCH[1]}`.
- **Versions:** run `printf '%s\n' 1.9 1.10 2.0 | sort -V` and compare it with plain `sort`.
- **Build a gate:** write a script that takes an error count as `$1`, blocks at 50 or more, and test it with 0, 49, 50 and 120.

---

## 12. Key Takeaways

- Every test returns an exit status: 0 is true, anything else is false.
- -eq, -ne, -lt, -le, -gt and -ge compare whole numbers; =, !=, < and > compare text.
- In Bash, use (( )) for numbers and [[ ]] for strings; keep [ ] for portable sh scripts and quote every variable in it.
- [[ ]] adds glob matching with == and regex matching with =~.
- Compare versions with sort -V and decimals with awk, never with a string or integer test.
- Next up is **Logical Operators**, which shows how to combine several tests with &&, || and !, so one if can check errors, readiness and the branch name together.
