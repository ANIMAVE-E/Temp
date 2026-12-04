# Error Redirection

*Linux › 14: Redirection*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/error-redirection

Errors go to their own stream. Keeping them separate from normal output is what makes shell pipelines usable.

---

## 1. Two Separate Outputs

![Normal output and errors going to different destinations](../images/error-redirection/1785569350969-633074816.png)

```bash
find / -name config > found.txt 2> errors.txt
```

Results land in one file and permission messages in another. Neither interferes with the other.

The number before the arrow selects the stream. `1>` is stdout and is the default, so it is usually written as just `>`. `2>` is stderr.

---

## 2. The Most Common Use

```bash
find / -name "*.conf" 2>/dev/null
grep -r pattern / 2>/dev/null
```

As a normal user, `find` on the whole system produces far more permission errors than results. Sending stream 2 to `/dev/null` leaves only the answers.

---

## 3. A Real-Life Analogy

Two out trays on a desk.

Finished work goes in one and problems go in the other. Anyone can pick up either without sorting through the other, which is the entire benefit.

---

## 4. Why Errors Bypass Pipes

```bash
./script.sh | grep result
```

A pipe carries stdout only. Errors go straight to your terminal, appearing in the middle of the filtered output.

That is deliberate and it is usually what you want. An error should be visible even when you are filtering for something specific.

```bash
./script.sh 2>&1 | grep -i error     # to filter errors, redirect them into stdout first
```

---

## 5. Keeping Errors and Discarding Output

```bash
make > /dev/null           # only show problems
command 1>/dev/null        # the same, written explicitly
```

This is the right way to run a noisy build. Success is silent and anything printed is worth reading.

---

## 6. Checking Whether Anything Failed

```bash
if ./script.sh 2> errors.txt; then
    echo "ok"
else
    echo "failed, see errors.txt"
fi
```

Writing to stderr does not by itself mean failure. The exit status is what says whether a command succeeded, and many programs print warnings on stderr while exiting cleanly.

---

## 7. Sending Your Own Errors

```bash
#!/bin/bash
if [ ! -f config.yml ]; then
    echo "config.yml not found" >&2
    exit 1
fi
```

`>&2` sends a message to stderr. Scripts should do this for anything that is a problem.

It means someone can pipe your script's real output somewhere and still see the error, which is exactly how every well behaved Unix tool works.

---

