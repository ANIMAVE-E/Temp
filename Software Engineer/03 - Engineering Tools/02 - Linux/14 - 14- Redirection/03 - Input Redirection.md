# Input Redirection

*Linux › 14: Redirection*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/input-redirection

Output redirection changes where results go. Input redirection changes where a command reads from.

---

## 1. Feeding a File as Input

![A file fed into a command as if it were typed](../images/input-redirection/1785569350969-390559738.png)

```bash
sort < names.txt        # same as sort names.txt
wc -l < file.txt        # count lines
mysql mydb < schema.sql # run a SQL file
```

The command behaves as though you typed the file's contents at the keyboard.

---

## 2. Why It Exists at All

```bash
sort names.txt      # sort accepts a filename
tr 'a-z' 'A-Z' names.txt   # tr does not
tr 'a-z' 'A-Z' < names.txt # so you redirect
```

Most commands take a filename argument and do not need this. Some, like `tr`, only read standard input, and redirection is the only way to give them a file.

---

## 3. A Small Difference That Matters

```bash
wc -l file.txt      # 120 file.txt
wc -l < file.txt    # 120
```

With a filename, `wc` knows the name and prints it. With redirection it only sees a stream, so the output is just the number.

In a script that is often exactly what you want, since you do not then have to strip the filename off.

---

## 4. A Real-Life Analogy

Handing someone a written list instead of reading it out.

They do the same job with the same information. You just gave it to them in a different way, and they never knew where the paper came from.

---

## 5. Here Documents

```bash
cat << EOF > config.txt
server=localhost
port=8080
EOF
```

A here document feeds several literal lines into a command. Everything between the marker and its repeat becomes the input.

It is the tidiest way for a script to write a multi line file without a chain of `echo` commands.

```bash
cat << 'EOF' > script.sh
echo "$HOME is not expanded because EOF is quoted"
EOF
```

Quoting the marker stops variable expansion. Without the quotes, `$HOME` would be replaced before the file is written.

---

## 6. Here Strings

```bash
grep "error" <<< "$logline"
tr ':' '\n' <<< "$PATH"
wc -w <<< "count these words"
```

`<<<` feeds a single string as input. It saves an `echo` and a pipe, and it is much easier to read in a script.

---

## 7. Combining Directions

```bash
sort < input.txt > output.txt
tr 'a-z' 'A-Z' < in.txt > out.txt 2> errors.txt
```

Input and output redirection are independent and can appear in any order. The shell sets all of them up before the command starts.

---

