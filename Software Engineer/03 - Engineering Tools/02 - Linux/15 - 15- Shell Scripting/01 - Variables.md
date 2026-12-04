# Variables

*Linux › 15: Shell Scripting*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/variables

A variable holds a value you want to reuse. In Bash the syntax is unforgiving in one specific way that catches everyone on their first script.

---

## 1. No Spaces Around the Equals

![Assignment working without spaces and failing with them](../images/variables/1785569601814-857112841.png)

```bash
name="Asha"       # correct
name = "Asha"     # error: name: command not found
```

With spaces, Bash reads `name` as a command and `=` as its argument. There is no assignment happening at all.

This is the first error almost every beginner hits and the message gives no hint about the real cause.

---

## 2. Reading a Variable

```bash
name="Asha"
echo $name        # Asha
echo ${name}      # same, braces are clearer
echo "${name}s"   # Ashas, without braces this would look for a variable called names
```

The dollar sign is only used when reading. Assignment never has one.

---

## 3. Always Quote Them

![An unquoted variable splitting into two arguments](../images/variables/1785569601815-312606446.png)

```bash
file="my notes.txt"
rm $file        # tries to delete 'my' and 'notes.txt'
rm "$file"      # deletes the right file
```

Without quotes, Bash splits the value on spaces. A filename with a space becomes two arguments and the command does something you did not ask for.

> **The single most useful habit**
> 
> Quote every variable expansion. There is almost no case where you want word splitting and forgetting it is behind a large share of script bugs.

---

## 4. A Real-Life Analogy

A label on a box against the box itself.

Writing on the label is assignment. Reading the label to find the box is the dollar sign. Both refer to the same thing and only one of them needs the marker.

---

## 5. Command Substitution

```bash
today=$(date +%F)
files=$(ls | wc -l)
echo "There are $files files on $today"
```

`$( )` runs a command and captures its output into a variable. The older backtick form does the same thing and does not nest cleanly, so use the parentheses.

---

## 6. Environment Against Shell Variables

```bash
name="Asha"           # this shell only
export name="Asha"    # this shell and anything it starts
```

Without `export`, a program you run does not see the variable. This is why a script sometimes cannot find a value that is clearly set in your terminal.

---

## 7. Defaults and Checks

```bash
echo "${name:-guest}"      # use guest if name is unset
name="${name:-guest}"      # set it if it was unset
echo "${name:?not set}"    # fail with a message if unset
```

The last form is worth using at the top of a script. It stops immediately with a clear message instead of continuing with an empty value and doing something strange.

---

