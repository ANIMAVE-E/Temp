# case

*Bash › 5: Conditional Statements*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/case

`case` matches one value against several patterns. For anything more than two options it is far more readable than a chain of `elif`.

---

## 1. The Shape

![One value matched against several patterns](../images/case/1785573688097-199985000.png)

```bash
case "$1" in
    start)
        start_service
        ;;
    stop)
        stop_service
        ;;
    restart)
        stop_service
        start_service
        ;;
    *)
        echo "Usage: $0 {start|stop|restart}" >&2
        exit 1
        ;;
esac
```

Each branch ends with `;;`. The `*` branch catches everything else and should always be there.

---

## 2. Patterns Not Just Values

```bash
case "$file" in
    *.txt)        echo "text file" ;;
    *.jpg|*.png)  echo "image" ;;
    /etc/*)       echo "system config" ;;
    [0-9]*)       echo "starts with a digit" ;;
    *)            echo "something else" ;;
esac
```

The patterns are shell globs. The pipe means or, which is how one branch handles several extensions.

---

## 3. A Real-Life Analogy

A sorting desk with labelled trays.

Each item is compared against the tray labels in order and dropped into the first that fits. The last tray is labelled everything else.

---

## 4. Always Include a Default

```bash
*)
    echo "Unknown option: $1" >&2
    exit 1
    ;;
```

Without it, an unexpected value falls through and nothing happens. The script exits successfully having done nothing, which is a bug that hides itself.

---

## 5. Falling Through

```bash
case "$level" in
    debug)
        echo "debug enabled"
        ;&                    # fall through to the next branch
    info)
        echo "info enabled"
        ;;
esac
```

`;&` continues into the next branch and `;;&` retests the remaining patterns. Both are Bash extensions and rarely needed.

---

## 6. Case Insensitive Matching

```bash
case "${answer,,}" in
    y|yes)  echo "confirmed" ;;
    n|no)   echo "cancelled" ;;
    *)      echo "please answer y or n" ;;
esac
```

`${answer,,}` lowercases the value first. That is simpler than listing every capitalisation as a pattern.

---

## 7. The Standard Service Script

```bash
#!/bin/bash
case "$1" in
    start)   start_service ;;
    stop)    stop_service ;;
    restart) stop_service; start_service ;;
    status)  service_status ;;
    *)
        echo "Usage: $0 {start|stop|restart|status}" >&2
        exit 1
        ;;
esac
```

This shape appears in thousands of init scripts. Recognising it means you can read almost any service script you find on a server.

---

