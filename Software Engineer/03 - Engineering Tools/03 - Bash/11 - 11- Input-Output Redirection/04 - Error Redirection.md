# Error Redirection

*Bash › 11: Input/Output Redirection*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/error-redirection

Errors go to their own stream. Keeping them separate from normal output is what makes shell pipelines usable.

---

## 1. Stream Two

```bash
find / -name config > found.txt 2> errors.txt
```

Results go in one file and permission messages in another. The number before the arrow selects the stream, and `1>` is the default so it is written as just `>`.

---

## 2. The Everyday Use

```bash
find / -name "*.conf" 2>/dev/null
grep -r pattern / 2>/dev/null
```

As a normal user these commands produce far more permission errors than results. Sending stream 2 to `/dev/null` leaves only the answers.

---

## 3. Errors Bypass Pipes

```bash
./script.sh | grep result        # errors still hit your terminal
```

A pipe carries stdout only. That is deliberate, since an error should stay visible even when you are filtering for something specific.

```bash
./script.sh 2>&1 | grep -i error        # to filter errors, merge them first
```

---

## 4. Order Matters

![The same two redirects in different order giving different results](../images/error-redirection/1785574094213-702006966.png)

```bash
command > all.log 2>&1        # both into the file
command 2>&1 > all.log        # errors stay on screen
```

Read it left to right. In the second version, stream 2 is pointed at wherever stream 1 currently goes, which is still the terminal. Then stream 1 moves to the file and stream 2 keeps the old destination.

---

## 5. A Real-Life Analogy

Two out trays on a desk.

Finished work in one and problems in the other. Anyone can pick up either without sorting through the other, which is the entire benefit.

---

## 6. Your Script Should Do It Too

```bash
echo "Processing complete"              # stdout
echo "Config file missing" >&2          # stderr

die() { echo "Error: $*" >&2; exit 1; }
```

A script that prints errors on stdout pollutes whatever the caller was collecting. Every well behaved Unix tool separates them and yours should too.

---

## 7. stderr Does Not Mean Failure

```bash
if ./script.sh 2> errors.txt; then
    echo "ok"
else
    echo "failed, see errors.txt"
fi
```

Many programs print warnings on stderr while exiting successfully. The exit status is what says whether a command worked, not whether it wrote to stderr.

---

