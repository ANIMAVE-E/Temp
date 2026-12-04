# Output

*Linux › 15: Shell Scripting*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/output

Printing is how a script talks. Doing it well means the right things go to the right stream and the format is predictable.

---

## 1. echo and printf

![echo being simple and printf being predictable](../images/output/1785569601816-795400431.png)

```bash
echo "Hello"
printf "Hello\n"
printf "%-10s %5d\n" "Files" 42
```

`echo` is fine for a plain line. `printf` gives you formatting and behaves the same everywhere, while `echo` handles flags and escapes differently between shells.

---

## 2. Errors Go to stderr

```bash
echo "Processing complete"          # stdout
echo "Config file missing" >&2      # stderr
```

This matters more than it looks. Someone piping your script's output should not have your error messages mixed into their data.

```bash
die() { echo "Error: $*" >&2; exit 1; }
[ -f config.yml ] || die "config.yml not found"
```

A small helper function like that is worth putting at the top of any script you will use more than once.

---

## 3. A Real-Life Analogy

Speaking to the room against passing a note to the supervisor.

Results are for whoever asked. Problems are for whoever is responsible. Sending both to the same place makes it impossible to act on either automatically.

---

## 4. Formatting a Table

```bash
printf "%-20s %10s\n" "NAME" "SIZE"
printf "%-20s %10s\n" "app.log" "4.2M"
```

`%-20s` is a left aligned string in twenty columns. `%10s` is right aligned in ten. That is all you need for readable output.

---

## 5. Multi Line Output

```bash
cat << EOF
Usage: $0 [options] <file>

Options:
  -h    Show this help
  -v    Verbose output
EOF
```

A here document is far more readable than a series of `echo` lines for anything longer than two or three lines. Help text should always be written this way.

---

## 6. Suppressing Output

```bash
command > /dev/null           # hide normal output
command > /dev/null 2>&1      # hide everything
[ "$VERBOSE" = 1 ] && echo "Detail"
```

A verbose flag is a small thing that makes a script much more pleasant. Quiet by default, detailed when asked.

---

## 7. Colour

```bash
RED='\033[0;31m'
NC='\033[0m'
printf "${RED}Error:${NC} something failed\n"
```

Colour helps when a human is watching and becomes noise when output is redirected to a file, where the codes appear as garbage.

```bash
if [ -t 1 ]; then RED='\033[0;31m'; NC='\033[0m'; else RED=''; NC=''; fi
```

`[ -t 1 ]` is true only when stdout is a terminal. That one check makes colour appear for people and disappear in logs.

---

