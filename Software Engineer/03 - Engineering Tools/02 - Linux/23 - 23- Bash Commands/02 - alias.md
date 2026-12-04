# alias

*Linux › 23: Bash Commands*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/alias

An alias is a short name for a longer command. It is the simplest way to stop typing the same flags every day.

---

## 1. Creating One

![A short alias expanding into a longer command](../images/alias/1785570536914-468661060.png)

```bash
alias ll='ls -lah'
alias ..='cd ..'
alias gs='git status'
alias df='df -h'
```

Note there are no spaces around the equals sign, exactly as with variables.

---

## 2. Making Them Permanent

```bash
# in ~/.bashrc
alias ll='ls -lah'
alias grep='grep --color=auto'

source ~/.bashrc     # apply now
```

An alias defined in your terminal disappears when you close it. Anything you want to keep goes in `.bashrc`.

---

## 3. A Real-Life Analogy

A speed dial button.

The number has not changed. You just stopped dialling it digit by digit every time.

---

## 4. Safety Aliases

```bash
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'
```

These make destructive commands ask before overwriting or deleting. Many experienced people set them and it costs one keypress per operation.

> **Do not rely on them**
> 
> Aliases are not read by scripts by cron or by sudo. A habit built on rm asking first fails the moment you are somewhere it does not. Treat them as a convenience rather than a safety net.

---

## 5. They Do Not Apply in Scripts

![Aliases applying interactively and being ignored in scripts](../images/alias/1785570536914-965880998.png)

```bash
#!/bin/bash
ll        # command not found
```

Bash only expands aliases in interactive shells. A script must use the real command or define the alias itself and enable expansion.

This is deliberate. A script that behaved differently depending on the user's personal aliases would be impossible to reason about.

---

## 6. Seeing What Is Defined

```bash
alias                # every alias
alias ll             # just one
type ll              # what ll actually is
\ls                  # run the real ls, ignoring any alias
command ls           # the same
```

The backslash is useful when an alias is getting in your way for one command.

---

## 7. When You Need a Function Instead

```bash
alias mkcd='mkdir -p $1 && cd $1'     # does not work

mkcd() { mkdir -p "$1" && cd "$1"; }  # works
```

Aliases cannot take arguments in the middle. Anything that needs a parameter somewhere other than the end has to be a function.

---

