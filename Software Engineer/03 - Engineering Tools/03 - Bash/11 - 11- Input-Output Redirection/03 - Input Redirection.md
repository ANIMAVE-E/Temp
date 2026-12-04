# Input Redirection

*Bash › 11: Input/Output Redirection*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/input-redirection

Output redirection changes where results go. Input redirection changes where a command reads from.

---

## 1. Feeding a File In

![A file fed into a command as if typed](../images/input-redirection/1785574094213-418218108.png)

```bash
sort < names.txt              # same as sort names.txt
wc -l < file.txt              # count lines
mysql mydb < schema.sql       # run a SQL file
```

The command behaves as though you had typed the file's contents at the keyboard.

---

## 2. Why It Exists

```bash
sort names.txt                # sort accepts a filename
tr 'a-z' 'A-Z' names.txt      # tr does not
tr 'a-z' 'A-Z' < names.txt    # so you redirect
```

Most commands take a filename argument. Some, like `tr`, only read standard input, and redirection is the only way to give them a file.

---

## 3. A Small Difference

```bash
wc -l file.txt        # 120 file.txt
wc -l < file.txt      # 120
```

With a filename, `wc` knows the name and prints it. With redirection it only sees a stream. In a script the second is often what you want.

---

## 4. A Real-Life Analogy

Handing someone a written list instead of reading it aloud.

They do the same job with the same information and never know where the paper came from.

---

## 5. Here Documents

```bash
cat << EOF > config.txt
server=localhost
port=8080
EOF

cat << 'EOF' > script.sh
echo "$HOME is not expanded because EOF is quoted"
EOF
```

A here document feeds several literal lines in. Quoting the marker stops variable expansion, which matters when writing out a script or a config template.

---

## 6. Here Strings

```bash
grep "error" <<< "$logline"
tr ':' '\n' <<< "$PATH"
read -r a b c <<< "one two three"
```

`<<<` feeds a single string as input. It saves an `echo` and a pipe and reads much better in a script.

---

## 7. Combining Directions

```bash
sort < input.txt > output.txt
tr 'a-z' 'A-Z' < in.txt > out.txt 2> errors.txt

while read -r line; do echo "$line"; done < input.txt
```

Input and output redirection are independent and can appear in any order. The shell sets all of them up before the command starts.

---

