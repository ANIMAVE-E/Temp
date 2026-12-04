# User-Defined Variables

*Bash › 2: Variables*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/user-defined-variables

A variable holds a value you want to reuse. Bash's syntax has one rule that catches everybody on their first script.

---

## 1. No Spaces

![Assignment without a dollar sign and reading with one](../images/user-defined-variables/1785573687617-587550694.png)

```bash
name="Asha"        # correct
name = "Asha"      # name: command not found
```

With spaces, Bash reads `name` as a command. There is no assignment at all and the error message says nothing about variables.

---

## 2. Reading a Variable

```bash
name="Asha"
echo $name          # Asha
echo ${name}        # the same, clearer
echo "${name}s"     # Ashas
```

Braces matter when the variable name runs into other text. Without them, `$names` is a different variable that does not exist.

---

## 3. Always Quote

```bash
file="my notes.txt"
rm $file        # tries to delete two files
rm "$file"      # deletes the right one
```

Unquoted, Bash splits the value on spaces. This is the single most common source of bugs in shell scripts.

> **One habit worth building**
> 
> Quote every variable expansion. There is essentially no case where you want word splitting and the failure only appears when a value happens to contain a space.

---

## 4. A Real-Life Analogy

A labelled box.

Writing the label is assignment. Saying fetch me the box labelled name is the dollar sign. Both refer to the same box and only one needs the marker.

---

## 5. Naming

```bash
user_count=10        # good
USER_COUNT=10        # convention for constants and environment
2fast=x              # invalid, cannot start with a digit
my-var=x             # invalid, hyphens are not allowed
```

Lowercase for your own variables and uppercase for exported ones is the usual convention. It keeps your names from colliding with environment variables such as `PATH`.

---

## 6. Capturing Command Output

```bash
today=$(date +%F)
file_count=$(ls | wc -l)
echo "$file_count files on $today"
```

`$( )` runs the command and substitutes its output. This is how a script gets values from the system rather than having them written in.

---

## 7. Defaults

```bash
echo "${name:-guest}"       # use guest if name is unset or empty
name="${name:-guest}"       # set it if it was unset
echo "${name:?is required}" # fail with a message
```

The last form is worth putting at the top of a script. It stops immediately with a clear message rather than continuing with an empty value.

---

