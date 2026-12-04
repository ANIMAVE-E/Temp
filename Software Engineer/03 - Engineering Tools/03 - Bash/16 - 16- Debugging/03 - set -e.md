# set -e

*Bash › 16: Debugging*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/set-e

By default a script carries on after a command fails. `set -e` makes it stop, which is almost always what you meant.

---

## 1. Stop on the First Failure

![A failing command stopping the script when set -e is on](../images/set-e/1785574693442-454013959.png)

```bash
#!/bin/bash
set -e

cd /var/www
rm -rf build
make install
```

Without `set -e`, a failed `cd` leaves you in the wrong directory and the `rm -rf` runs there instead. That is how a build script deletes the wrong thing.

---

## 2. A Real-Life Analogy

A production line that halts when a part is missing.

The alternative is assembling the rest of the product around a gap and discovering it at the end, by which point every later step also has to be redone.

---

## 3. Where It Does Not Apply

```bash
set -e

if failing_command; then ... fi        # not triggered
failing_command || echo "handled"      # not triggered
failing_command && echo "ok"           # not triggered
! failing_command                       # not triggered
```

A command whose status is already being tested does not stop the script. That is deliberate and it is how you allow an expected failure.

---

## 4. The Traps It Has

```bash
set -e

count=$(grep -c pattern file.txt)        # exits if grep finds nothing
count=$(grep -c pattern file.txt || true)

local result=$(risky)                     # status of local, not risky
```

`grep` returning 1 for no matches is normal behaviour, not an error. With `set -e` it kills the script, which surprises people.

The `local` case is worse, because the failure is silently swallowed and nothing stops.

---

## 5. Pipelines Need pipefail

```bash
set -e
failing_command | tee log.txt        # does not stop, tee succeeded

set -eo pipefail
failing_command | tee log.txt        # stops
```

A pipeline reports the last stage's status. Without `pipefail`, `set -e` never sees the earlier failure.

---

## 6. The Standard Header

```bash
#!/bin/bash
set -euo pipefail
IFS=$'\n\t'
```

This is sometimes called strict mode. The `IFS` line stops word splitting on spaces, which prevents a whole family of filename bugs.

> **It is not a safety net**
> 
> set -e catches commands that report failure. A command that quietly does the wrong thing and exits 0 still slips through so it does not remove the need to check important steps yourself.

---

## 7. Clean Up on Exit

```bash
set -e
tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT

work_in "$tmpdir"
```

`set -e` means the script can stop anywhere, so cleanup written at the bottom may never run. An `EXIT` trap runs whichever way the script ends.

---

