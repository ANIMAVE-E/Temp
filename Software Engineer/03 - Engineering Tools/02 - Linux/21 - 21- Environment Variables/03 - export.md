# export

*Linux › 21: Environment Variables*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/export

`export` turns a shell variable into an environment variable, which means the programs you start can see it.

---

## 1. What Changes

![A plain variable staying local while an exported one passes down](../images/export/1785570110156-329114234.png)

```bash
name="Asha"           # this shell only
export name="Asha"    # this shell and everything it starts
export name           # export something already set
```

Without `export`, a script you run cannot see the value even though your shell clearly has it.

---

## 2. The Classic Confusion

```bash
API_KEY="abc123"
./script.sh          # the script sees nothing

export API_KEY="abc123"
./script.sh          # now it does

API_KEY="abc123" ./script.sh   # for this one command only
```

That last form sets the variable just for that command. It is the tidiest option when you do not want it hanging around in your shell.

---

## 3. A Real-Life Analogy

A note on your own desk against one pinned to the noticeboard.

Both are written down. Only one is visible to everyone who comes after you.

---

## 4. Making It Permanent

```bash
# ~/.bashrc for interactive shells
export EDITOR=vim
export PATH="$HOME/bin:$PATH"

source ~/.bashrc      # apply without opening a new terminal
```

Anything in `.bashrc` applies to every new terminal. For a system wide setting, `/etc/environment` or a file in `/etc/profile.d/` is the right place.

---

## 5. Extending PATH Correctly

```bash
export PATH="$HOME/bin:$PATH"     # your directory is searched first
export PATH="$PATH:$HOME/bin"     # searched last
export PATH="$HOME/bin"           # breaks everything
```

That third line replaces `PATH` entirely. Nothing works afterwards, not even `ls`, until you open a new terminal.

Always include `$PATH` when setting it.

---

## 6. It Only Goes Downward

```bash
# in script.sh
export RESULT="done"

./script.sh
echo $RESULT      # empty
```

A child process cannot change its parent's environment. The variable existed while the script ran and went away with it.

```bash
source ./script.sh    # runs in your shell, so the export sticks
echo $RESULT          # done
```

This is why activating a Python virtual environment uses `source`. Running the script normally would set the variables in a process that immediately exits.

---

## 7. Checking What Is Exported

```bash
export -p           # every exported variable
declare -x          # the same thing
export -n name      # stop exporting it, keep the value
```

---

