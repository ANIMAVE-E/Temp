# Here Documents

*Bash › 18: Advanced*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/here-documents

A here document feeds a block of literal text into a command. It is how a script writes a config file or sends a multi line message without a pile of escaping.

---

## 1. The Shape

![A block of lines fed in until a marker](../images/here-documents/1785574694001-130876854.png)

```bash
cat << EOF > config.yml
server: localhost
port: 8080
EOF
```

Everything between the marker and its next appearance on a line of its own becomes input. `EOF` is only a convention and any word works.

---

## 2. Quoting the Marker Changes Everything

```bash
name="Asha"

cat << EOF
Hello $name
EOF
# Hello Asha

cat << 'EOF'
Hello $name
EOF
# Hello $name
```

Unquoted, variables and command substitutions are expanded. Quoted, the text is completely literal, which is what you need when writing out another script.

---

## 3. A Real-Life Analogy

Dictating a paragraph and saying that is all at the end.

Everything up to those words is the message. The listener does not have to guess where it stops.

---

## 4. Indenting the Block

```bash
if true; then
    cat <<- EOF
	indented with tabs
	still works
	EOF
fi
```

`<<-` strips leading tabs so the block can sit at the right indentation. It only strips tabs and not spaces, which trips people up in an editor set to convert them.

---

## 5. Real Uses

```bash
mysql mydb << 'SQL'
SELECT count(*) FROM users;
SQL

ssh server << 'REMOTE'
cd /var/www
git pull
systemctl restart app
REMOTE

mail -s "Report" team@example.com << EOF
Backup finished at $(date).
EOF
```

Anything that reads a script from standard input is a candidate. It keeps the content readable instead of buried in escaped quotes.

---

## 6. Into a Variable

```bash
read -r -d '' message << 'EOF'
line one
line two
EOF

text=$(cat << EOF
value is $x
EOF
)
```

`read -d ''` reads until end of input rather than end of line. It returns non-zero at the end, so with `set -e` you need `|| true`.

---

## 7. The Marker Must Be Alone

```bash
cat << EOF
text
  EOF        # indented, not recognised
EOF
```

The closing marker needs to start at column one, with nothing after it. An indented one is treated as ordinary text and the script hangs waiting for the real end.

`<<-` is the exception, and only for tabs.

---

