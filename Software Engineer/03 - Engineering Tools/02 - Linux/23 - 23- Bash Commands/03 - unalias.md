# unalias

*Linux › 23: Bash Commands*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/unalias

`unalias` removes an alias. It is a small command with one situation where it genuinely matters.

---

## 1. Removing

![unalias affecting only the current shell](../images/unalias/1785570757644-258702380.png)

```bash
unalias ll           # remove one
unalias -a           # remove all of them
```

This affects the current shell only. The alias comes back in a new terminal because `.bashrc` defines it again.

---

## 2. When It Is Needed

```bash
alias grep='grep --color=auto'
grep pattern file > out.txt    # colour codes end up in the file
```

An alias that adds colour is fine on screen and wrong when the output goes into a file or a pipe.

```bash
\grep pattern file > out.txt     # bypass it once
command grep pattern file        # the same
unalias grep                     # or remove it for this session
```

The backslash is usually the better answer, since it does not change anything for the rest of your session.

---

## 3. A Real-Life Analogy

Removing a shortcut from a keyboard.

The underlying action still exists. You have only stopped the key from triggering it.

---

## 4. Permanent Removal

```bash
grep -n "alias ll" ~/.bashrc
# delete or comment the line
source ~/.bashrc
```

`unalias` alone never survives a new terminal. To remove it properly, take it out of the file that defines it.

Aliases can also come from `/etc/bash.bashrc` or `/etc/profile.d/`, which is worth checking when one keeps returning and you cannot find it in your own files.

---

## 5. Finding Where One Came From

```bash
type ll
ll is aliased to `ls -lah'

grep -rn "alias ll" ~/.bashrc ~/.bash_aliases /etc/profile.d/ 2>/dev/null
```

---

## 6. Aliases in a Script

```bash
#!/bin/bash
shopt -s expand_aliases
alias ll='ls -lah'
ll
```

If you genuinely want aliases in a script you have to enable expansion first. It is usually clearer to define a function instead.

---

## 7. Removing Everything

```bash
unalias -a
source ~/.bashrc     # bring them back
```

`unalias -a` is useful when testing whether an alias is causing strange behaviour. Sourcing your `.bashrc` restores them all.

---

