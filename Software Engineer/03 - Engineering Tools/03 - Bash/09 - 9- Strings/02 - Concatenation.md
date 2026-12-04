# Concatenation

*Bash › 9: Strings*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/concatenation

Joining strings in Bash needs no operator. Putting them next to each other is enough.

---

## 1. Just Adjacent

![Two variables joined by writing them together](../images/concatenation/1785574093672-681817590.png)

```bash
a="hello"
b="world"
c="$a$b"              # helloworld
c="$a $b"             # hello world
c="${a}_${b}"         # hello_world
```

There is no plus sign and no concat function. Adjacency is the operator.

---

## 2. Braces When Text Follows

```bash
name="file"
echo "$name_backup"      # empty, looks for $name_backup
echo "${name}_backup"    # file_backup
```

Underscores are valid in variable names, so Bash reads `$name_backup` as one name. Braces mark where the variable ends.

---

## 3. A Real-Life Analogy

Writing two words next to each other on a line.

Nobody needs an instruction to join them. What matters is whether you left a space, which is the only decision being made.

---

## 4. Appending

```bash
msg="Hello"
msg+=" world"          # Hello world
msg="$msg!"            # the same thing

list=""
for f in *.txt; do
    list+="$f "
done
```

`+=` appends in place. For building a long string in a loop it avoids re-reading the variable each time.

---

## 5. Building Paths

```bash
dir="/var/log"
file="app.log"
path="$dir/$file"                # /var/log/app.log
path="${dir%/}/$file"            # safe if dir already ends in a slash
```

`${dir%/}` removes a trailing slash if present. Without it you can end up with a double slash, which usually works and looks wrong in logs.

---

## 6. Joining an Array

```bash
arr=(a b c)
joined=$(IFS=,; echo "${arr[*]}")    # a,b,c

printf -v joined '%s,' "${arr[@]}"
joined="${joined%,}"                  # remove the trailing comma
```

`${arr[*]}` joins using the first character of `IFS`. Setting it inside a subshell keeps the change from leaking.

---

## 7. Multi Line Strings

```bash
text="line one
two"

text=$'line one\nline two'      # ANSI-C quoting

read -r -d '' text << 'EOF'
line one
line two
EOF
```

The here document form is the most readable for anything longer than two lines, and it does not require escaping.

---

