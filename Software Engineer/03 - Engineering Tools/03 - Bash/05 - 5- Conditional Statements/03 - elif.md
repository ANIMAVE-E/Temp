# elif

*Bash › 5: Conditional Statements*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/elif

`elif` chains several conditions. The first one that holds wins and the rest are not evaluated.

---

## 1. A Chain

![Conditions tested in order until one matches](../images/elif/1785573688097-963080505.png)

```bash
if [[ "$score" -ge 90 ]]; then
    grade="A"
elif [[ "$score" -ge 80 ]]; then
    grade="B"
elif [[ "$score" -ge 70 ]]; then
    grade="C"
else
    grade="F"
fi
```

Note that the later conditions do not need a lower bound. A score of 85 fails the first test and passes the second, so the chain does the work.

---

## 2. Order Matters

```bash
if [[ "$score" -ge 70 ]]; then
    grade="C"
elif [[ "$score" -ge 90 ]]; then
    grade="A"        # never reached
```

A score of 95 matches the first test. The A branch is unreachable, and Bash gives no warning about it.

Order from most specific to least, which usually means highest threshold first.

---

## 3. A Real-Life Analogy

Sorting post into pigeonholes by the first matching rule.

Once a letter fits a rule it goes in that hole and the remaining rules are never consulted. Putting the broadest rule first means everything lands there.

---

## 4. Not the Same as Nesting

```bash
if A; then
    ...
elif B; then
    ...
fi

# is not the same as

if A; then
    ...
else
    if B; then
        ...
    fi
fi
```

They behave identically and one of them is readable. `elif` exists to keep a chain flat rather than nesting one level per condition.

---

## 5. When to Use case Instead

```bash
if [[ "$1" == "start" ]]; then
    start_service
elif [[ "$1" == "stop" ]]; then
    stop_service
elif [[ "$1" == "restart" ]]; then
    restart_service
fi
```

Comparing one value against several options is what `case` is for. It is shorter and makes the intent obvious.

```bash
case "$1" in
    start)   start_service ;;
    stop)    stop_service ;;
    restart) restart_service ;;
esac
```

---

## 6. Always Have an else

```bash
if [[ "$env" == "prod" ]]; then
    deploy_prod
elif [[ "$env" == "staging" ]]; then
    deploy_staging
else
    echo "Unknown environment: $env" >&2
    exit 1
fi
```

Without the else, an unexpected value silently does nothing. The script exits successfully having deployed nowhere, which is worse than failing.

---

## 7. Keeping It Readable

A chain of more than four or five branches is usually a sign that something else fits better.

Consider `case` for matching one value, an associative array for a lookup table, or splitting the logic into functions with clear names.

---

