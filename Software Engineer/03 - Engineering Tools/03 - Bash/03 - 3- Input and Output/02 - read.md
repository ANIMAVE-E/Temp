# read

*Bash › 3: Input and Output*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/read

`read` takes a line of input and puts it in a variable. It is what turns a script into something interactive.

---

## 1. Asking a Question

![read pausing the script until a line is typed](../images/read/1785573687618-293470909.png)

```bash
read -p "Your name: " name
echo "Hello, $name"
```

`-p` prints a prompt without needing a separate `echo`. Without it the script waits with no indication of what it wants.

---

## 2. Hidden Input

```bash
read -sp "Password: " pass
echo          # -s leaves no newline
```

`-s` stops the characters appearing. Use it for anything sensitive and remember the newline afterwards, or your next output lands on the same line.

---

## 3. A Real-Life Analogy

A form with a blank against a printed notice.

The notice says the same thing to everyone. The form adapts to whoever fills it in.

---

## 4. Reading a File Line by Line

```bash
while IFS= read -r line; do
    echo "Line: $line"
done < input.txt
```

Three details make this correct. `IFS=` stops leading and trailing whitespace being stripped, `-r` stops backslashes being interpreted, and the redirect feeds the file in.

Copy this shape exactly. Almost every variation written from memory has a subtle bug.

---

## 5. Defaults and Timeouts

```bash
read -p "Continue? [y/N] " answer
answer=${answer:-N}

read -t 10 -p "Answer within 10s: " reply || echo "Timed out"
```

A default means pressing Enter does the safe thing. A timeout stops an unattended script hanging on a prompt nobody will answer.

---

## 6. Several Variables at Once

```bash
read -p "First and last name: " first last
echo "$last, $first"

read -a parts <<< "a b c"      # into an array
echo "${parts[1]}"             # b
```

Given several variable names, `read` splits the line between them. The last one receives everything remaining.

---

## 7. Confirming a Destructive Action

```bash
read -p "Delete all logs? [y/N] " ok
if [[ "$ok" =~ ^[Yy]$ ]]; then
    rm -f /var/log/myapp/*.log
else
    echo "Cancelled"
fi
```

The capital N in the prompt is a convention meaning that is the default. An accidental Enter cancels rather than deletes.

---

