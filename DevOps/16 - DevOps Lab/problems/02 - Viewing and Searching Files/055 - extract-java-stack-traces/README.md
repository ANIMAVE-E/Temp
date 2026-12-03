# Extract Java Stack Traces

**Topic:** Viewing and Searching Files · **Level 3** (Hard) · **Problem #55** · Full Access

Source: https://algorithmxlr8.io/solve-devops/extract-java-stack-traces

## Task

`~/logs/orders.log` has normal log lines and Java exceptions. Each exception is one line containing `Exception`, followed by lines that start with a tab and `at`. Save every exception line together with its `at` lines, in order, to `~/traces.txt`. Leave out every other line.

## Checks

Your answer passes when all of these are true:

- [ ] `traces.txt` has both exceptions with their stack frames

## Hints

<details><summary>Hint 1</summary>

Match the exception line and the indented frame lines with one extended pattern.

</details>

<details><summary>Hint 2</summary>

Write a tab in a pattern with `$'\t'`, or match `^[[:space:]]+at `.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/orders.log` · mode `644` · 676 bytes

## Try it

```bash
./lab.sh start extract-java-stack-traces
```
