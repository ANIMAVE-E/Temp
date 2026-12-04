# env

*Linux › 21: Environment Variables*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/env

`env` prints the environment, which is the set of variables every program you start inherits.

---

## 1. Seeing the Environment

![Exported variables passing down to child processes](../images/env/1785570110155-629638933.png)

```bash
env               # everything
env | sort        # easier to read
env | grep -i path
```

You will see `PATH`, `HOME`, `USER`, `SHELL`, `LANG` and whatever your shell startup files added.

---

## 2. Running With a Changed Environment

```bash
env EDITOR=vim crontab -e
env PATH=/usr/bin:/bin ./script.sh
env -i /bin/bash              # start with nothing at all
```

This changes the variable for that one command without affecting your shell.

`env -i` is the important one. It starts with an empty environment, which is how you reproduce the conditions a cron job runs under.

---

## 3. A Real-Life Analogy

Standing instructions handed to everyone who starts work.

Nobody asks for them. They arrive with the job, and anyone you bring in gets the same set unless you deliberately change theirs.

---

## 4. Debugging a Cron Job

```bash
env -i /bin/bash -c '/home/asha/backup.sh'
```

If a script works in your terminal and fails under cron, this reproduces the failure immediately.

The cause is almost always `PATH`. Your shell has a long one from `.bashrc` and cron has a very short one.

---

## 5. It Is Also a Shebang Trick

```bash
#!/usr/bin/env python3
#!/usr/bin/env bash
```

This finds the interpreter through `PATH` rather than hardcoding a location.

It matters because Python may be at `/usr/bin/python3` on one machine and in a virtual environment on another. `env` finds whichever is active.

---

## 6. Common Variables

| Variable | Holds |
|---|---|
| PATH | Directories searched for commands |
| HOME | Your home directory |
| USER | Your username |
| SHELL | Your login shell |
| PWD | The current directory |
| LANG | Language and character encoding |
| TERM | Terminal type that affects colours |

---

## 7. Secrets in the Environment

```bash
env | grep -i -E 'key|token|password|secret'
cat /proc/PID/environ | tr '\0' '\n'
```

Environment variables are a common way to pass credentials to an application. They are readable by the process owner and by root through `/proc`.

That is acceptable for most purposes and it is not a secure store. Anything genuinely sensitive belongs in a secrets manager, not in a variable.

---

