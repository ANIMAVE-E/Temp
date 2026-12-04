# Input

*Linux › 15: Shell Scripting*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/input

A script that always does the same thing is a shortcut. A script that asks or accepts input is a tool.

---

## 1. Reading From the User

![read pausing the script until the user types something](../images/input/1785569601816-937685309.png)

```bash
read -p "Your name: " name
echo "Hello, $name"
```

`read` waits for a line and stores it. `-p` prints a prompt first without needing a separate `echo`.

---

## 2. Hidden Input

```bash
read -sp "Password: " pass
echo    # read -s leaves no newline
```

`-s` stops the characters appearing on screen. Use it for anything sensitive, and remember to print a newline afterwards or your next output lands on the same line.

---

## 3. A Real-Life Analogy

A form with blanks against a printed notice.

The notice says the same thing to everyone. The form adapts to whoever fills it in, which is the difference between a note and a tool.

---

## 4. Reading a File Line by Line

```bash
while IFS= read -r line; do
    echo "Line: $line"
done < input.txt
```

Three details make this correct. `IFS=` stops leading and trailing whitespace being stripped. `-r` stops backslashes being interpreted. The redirect feeds the file in.

Copy this shape exactly. Every variation of it that people write from memory has a subtle bug.

---

## 5. Defaults and Timeouts

```bash
read -p "Continue? [y/N] " answer
answer=${answer:-N}

read -t 10 -p "Answer within 10 seconds: " reply || echo "Timed out"
```

A default means pressing Enter does the safe thing. A timeout stops an unattended script hanging forever on a prompt nobody will answer.

---

## 6. Confirming Before Something Destructive

```bash
read -p "Delete all logs? [y/N] " ok
if [[ "$ok" =~ ^[Yy]$ ]]; then
    rm -f /var/log/myapp/*.log
else
    echo "Cancelled"
fi
```

Note the capital N in the prompt. The convention is that the capital letter is the default, so an accidental Enter cancels rather than deletes.

---

## 7. Piped Input

```bash
cat data.txt | ./script.sh
./script.sh < data.txt
```

A script can read stdin the same way any command does. That makes it usable in a pipeline, which is what turns a script into something other people can build on.

---

