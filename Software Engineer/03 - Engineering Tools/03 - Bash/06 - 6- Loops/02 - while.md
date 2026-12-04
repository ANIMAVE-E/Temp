# while

*Bash › 6: Loops*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/while

`while` repeats as long as a condition holds. Use it when you do not know in advance how many times the body should run.

---

## 1. The Shape

![A while loop testing before each iteration](../images/while/1785573688098-62130603.png)

```bash
count=0
while [[ $count -lt 5 ]]; do
    echo "count is $count"
    (( count++ ))
done
```

The condition is tested before each iteration, so a condition that starts false means the body never runs.

---

## 2. Reading a File

```bash
while IFS= read -r line; do
    echo "Line: $line"
done < input.txt
```

This is the correct way to read a file line by line, and the most common use of `while` in practice.

`IFS=` preserves leading whitespace and `-r` stops backslash interpretation. Both matter more often than people expect.

---

## 3. A Real-Life Analogy

Keep stirring until it thickens.

Nobody says stir forty times. The instruction is a condition, and you check it before each stir.

---

## 4. Waiting for Something

```bash
while ! curl -sf http://localhost:8080/health >/dev/null; do
    echo "Waiting for the service..."
    sleep 2
done
echo "Service is up"
```

A polling loop like this appears in every deployment script. Always add a timeout, or a service that never starts hangs the pipeline forever.

```bash
timeout 60 bash -c 'until curl -sf http://localhost:8080/health; do sleep 2; done'
```

---

## 5. The Subshell Trap

```bash
count=0
cat file.txt | while read line; do (( count++ )); done
echo $count        # still 0
```

A loop on the right of a pipe runs in a subshell, so variables it sets are lost when it ends.

```bash
count=0
while read line; do (( count++ )); done < file.txt
echo $count        # correct
```

Redirecting instead of piping keeps the loop in the current shell. This bug is subtle and the symptom is a counter that is always zero.

---

## 6. Infinite Loops

```bash
while true; do
    check_something
    sleep 60
done

while :; do ... done      # the same, : is a no-op that succeeds
```

Useful for a monitoring loop. Always include a way out, whether that is a `break` on a condition or a signal handler.

---

## 7. Reading From a Command

```bash
while IFS= read -r line; do
    echo "$line"
done < <(find . -name '*.log')
```

`< <(command)` is process substitution. It feeds the command's output in as a file, which keeps the loop out of a subshell.

This is how you read command output without hitting the variable scope problem above.

---

