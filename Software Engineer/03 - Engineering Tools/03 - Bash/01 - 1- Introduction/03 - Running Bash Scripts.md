# Running Bash Scripts

*Bash › 1: Introduction*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/running-bash-scripts

There are three ways to run a script and they behave differently. Knowing which is which saves a lot of confusion.

---

## 1. Three Ways

![The three ways to run a script and what each requires](../images/running-bash-scripts/1785573687615-443505298.png)

```bash
bash script.sh        # hand it to bash directly
./script.sh           # run it as a program
source script.sh      # run it in your current shell
```

The first works whatever the file's permissions are. The second needs the executable bit and a shebang line.

---

## 2. Making It Executable

```bash
chmod +x script.sh
./script.sh
```

Without the executable bit you get `Permission denied`. It is the most common first error and it has nothing to do with your script's contents.

---

## 3. Why the Dot Slash

```bash
script.sh        # command not found
./script.sh      # works
```

Bash searches `PATH` for commands. Your current directory is deliberately not in `PATH`, because a file called `ls` in a shared folder would otherwise run instead of the real one.

`./` says explicitly that you mean the file here.

---

## 4. A Real-Life Analogy

Handing someone a recipe against telling them to cook it themselves.

`bash script.sh` hands the file to an interpreter. `./script.sh` asks the system to work out who should read it, which is what the shebang line answers.

---

## 5. source Is Different

![Running in a subshell against running in your current shell](../images/running-bash-scripts/1785573687617-580275371.png)

```bash
# script.sh contains: cd /tmp
./script.sh && pwd        # still where you were
source script.sh && pwd   # now in /tmp
```

A normal run starts a new shell. Anything it changes, including the directory and variables, disappears when it exits.

`source` runs the lines in your own shell, so the changes stick. That is why activating a Python virtual environment uses it.

---

## 6. Passing Arguments

```bash
./script.sh input.txt output.txt
bash script.sh --verbose /data
```

Arguments work the same whichever form you use. Inside the script they arrive as `$1`, `$2` and so on.

---

## 7. Common Failures

| Error | Cause |
|---|---|
| Permission denied | Missing executable bit |
| command not found | Missing ./ prefix |
| bad interpreter | Windows line endings in the file |
| No such file or directory | The shebang names a missing interpreter |

```bash
file script.sh          # reveals CRLF line terminators
dos2unix script.sh      # fix them
```

The bad interpreter error is a classic. The script looks perfect and it was saved on Windows, so every line ends with an invisible carriage return.

---

