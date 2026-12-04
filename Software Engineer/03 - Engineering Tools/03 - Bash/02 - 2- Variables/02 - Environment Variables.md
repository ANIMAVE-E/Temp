# Environment Variables

*Bash › 2: Variables*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/environment-variables

An environment variable is one that child processes can see. The difference from an ordinary variable is one keyword.

---

## 1. Export Makes the Difference

![A shell variable against an exported environment variable](../images/environment-variables/1785573687617-912606110.png)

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
./deploy.sh              # the script sees nothing

export API_KEY="abc123"
./deploy.sh              # now it does

API_KEY="abc123" ./deploy.sh   # for this one command only
```

That last form sets the variable only for that command, which is tidy and leaves nothing behind in your shell.

---

## 3. A Real-Life Analogy

A note on your desk against one on the noticeboard.

Both are written down. Only one is visible to everyone who comes after you.

---

## 4. The Ones That Already Exist

| Variable | Holds |
|---|---|
| PATH | Where commands are looked for |
| HOME | Your home directory |
| USER | Your username |
| PWD | The current directory |
| SHELL | Your login shell |
| LANG | Language and encoding |

```bash
printenv           # everything exported
printenv PATH      # just one
env | sort | head
```

---

## 5. Extending PATH

```bash
export PATH="$HOME/bin:$PATH"     # yours searched first
export PATH="$PATH:$HOME/bin"     # searched last
export PATH="$HOME/bin"           # breaks everything
```

The third line replaces `PATH` entirely. Nothing works afterwards, not even `ls`, until you open a new terminal.

Always include `$PATH` when setting it.

---

## 6. Making It Permanent

```bash
# in ~/.bashrc
export EDITOR=vim
export PATH="$HOME/bin:$PATH"

source ~/.bashrc
```

`.bashrc` is read by every new interactive shell. For a system wide setting, a file in `/etc/profile.d/` is the right place.

---

## 7. Not for Secrets

```bash
cat /proc/PID/environ | tr '\0' '\n'
```

Environment variables are readable by the process owner and by root. They can also end up in crash dumps and in process listings.

Fine for configuration. For a real credential on a shared machine, a file with restrictive permissions or a secrets manager is the right answer.

---

