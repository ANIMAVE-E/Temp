# Quoting Variables

*Bash › 17: Best Practices*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/quoting-variables

Quote every variable. It is the single most valuable habit in shell scripting and the source of most bugs when it is missing.

---

## 1. What Unquoted Means

![An unquoted variable splitting into two arguments](../images/quoting-variables/1785574693443-873206112.png)

```bash
file="my notes.txt"
rm $file          # rm my notes.txt, two arguments
rm "$file"        # rm 'my notes.txt', one argument
```

Unquoted, Bash splits the value on whitespace and expands any glob characters in it. Quoted, the value is passed through exactly as it is.

---

## 2. A Real-Life Analogy

Reading out a name with a space in it to someone taking notes.

Without a pause they write down two names. The information was correct and the way it was handed over was not.

---

## 3. Single Against Double

```bash
name="Asha"
echo "Hello $name"        # Hello Asha
echo 'Hello $name'         # Hello $name
```

Double quotes allow expansion. Single quotes are completely literal, which is what you want for a regex, an awk program or anything with a dollar sign in it.

---

## 4. Where It Matters Most

```bash
[[ -f $file ]]              # breaks on a space
[[ -f "$file" ]]            # correct

for f in "${files[@]}"      # correct
cp "$src" "$dst"            # correct
cd "$dir" || exit 1         # correct
```

Every file test, every array expansion and every command taking a path. If a variable might hold a filename, it gets quotes.

---

## 5. Command Substitution Too

```bash
content=$(cat file.txt)
echo $content          # newlines collapse into spaces
echo "$content"        # layout preserved
```

The output of a command is expanded the same way. Quoting is what keeps its shape.

---

## 6. Where Quotes Are Not Needed

```bash
if [[ $count -eq 5 ]]              # fine, [[ ]] does not word split
count=$other                        # fine, a plain assignment
case $x in ...                      # fine

echo "$count"                       # still no harm
```

There are places quotes are unnecessary. Working out which ones takes longer than typing them, so quote everything and move on.

---

## 7. At Against Star

```bash
"$@"        # each argument stays separate, correct
"$*"        # all arguments joined into one string
$@          # splits on whitespace, breaks on spaces
```

Passing arguments through a wrapper is the case where the difference is most visible. `"$@"` is what you want essentially always.

> **Check your scripts**
> 
> shellcheck script.sh flags every unquoted variable and most other common mistakes. Running it once on an old script is usually eye opening.

---

