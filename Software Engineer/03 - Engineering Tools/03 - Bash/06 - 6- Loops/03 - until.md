# until

*Bash › 6: Loops*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/until

`until` is `while` with the condition inverted. It runs until something becomes true.

---

## 1. The Difference

![while running on true and until running on false](../images/until/1785573688373-831808166.png)

```bash
while [[ $count -lt 5 ]]; do ... done      # while it is less than 5
until [[ $count -ge 5 ]]; do ... done      # until it reaches 5
```

These two are equivalent. Which reads better depends on how you would say it out loud.

---

## 2. Where It Reads Better

```bash
until ping -c1 server &>/dev/null; do
    echo "Waiting for server..."
    sleep 5
done
echo "Server is up"
```

Wait until the server responds is a natural sentence. The `while ! ping` version says the same thing with an extra negation to parse.

---

## 3. A Real-Life Analogy

Keep knocking until someone answers.

The instruction names the stopping condition rather than the continuing one. Both descriptions work and one matches how you were thinking.

---

## 4. Waiting for a File

```bash
until [[ -f /tmp/ready.flag ]]; do
    sleep 1
done
process_data
```

A common pattern when one process signals another. Always pair it with a timeout so a missing flag does not hang forever.

```bash
timeout=60
until [[ -f /tmp/ready.flag ]] || (( timeout-- == 0 )); do sleep 1; done
[[ -f /tmp/ready.flag ]] || { echo "timed out" >&2; exit 1; }
```

---

## 5. Retry With a Limit

```bash
attempt=0
max=5
until curl -sf https://api.example.com/health; do
    (( attempt++ ))
    if (( attempt >= max )); then
        echo "Failed after $max attempts" >&2
        exit 1
    fi
    sleep $(( attempt * 2 ))
done
```

The sleep grows with each attempt, which is exponential backoff. It stops a retry loop hammering a service that is already struggling.

---

## 6. The Condition Is Tested First

```bash
until true; do echo "never runs"; done
```

Like `while`, the test comes before the body. If the condition already holds, the body runs zero times.

---

## 7. Which to Choose

| Situation | Reads better as |
|---|---|
| Counting up to a limit | while |
| Waiting for something to become ready | until |
| Processing while items remain | while |
| Retrying until success | until |

There is no functional difference. Pick whichever makes the sentence shorter and needs no negation.

---

