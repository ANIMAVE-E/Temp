# Bash vs Shell

*Bash › 1: Introduction*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/bash-vs-shell

People use "shell" and "Bash" as if they mean the same thing. They do not, and the difference causes real bugs, usually the kind where a script works perfectly on your laptop and fails on a server with a confusing error.

The distinction takes one sentence: **shell is the category, Bash is one member of it**.

---

## 1. The Category and the Member

A shell is any program that reads commands and runs them. That is the whole definition. Any program doing that job is a shell.

Bash is one such program. So are `sh`, `zsh`, `fish` and `ksh`. They all do the same core job and differ in features, syntax extras, and comfort.

![Shell as a category with sh bash zsh and fish as members](../images/bash-vs-shell/1785477405353-102415926.png)

It is the same relationship as "browser" and "Chrome." Chrome is a browser, but so is Firefox, and code that relies on a Chrome-only feature breaks in Firefox. Shells work exactly like that.

---

## 2. Meet the Family

| Shell | What it is known for |
|---|---|
| sh | The original Bourne shell. Minimal present on essentially every Unix system. |
| bash | Bourne Again Shell. The default on most Linux distributions feature-rich. |
| zsh | Bash-like with better completion and theming. Default on modern macOS. |
| fish | Friendly defaults and good suggestions but deliberately not Bash-compatible. |
| ksh | KornShell. Older still common in enterprise Unix environments. |

You can see which one you are in right now:

```bash
echo $SHELL     # your login shell
echo $0         # the shell running this very session
cat /etc/shells # every shell installed on the machine
```

---

## 3. Where This Bites

Here is the failure that catches almost everyone once.

You write a script using a Bash feature such as arrays, or `[[ ]]` for tests. It works fine on your machine. You copy it to a server, run it, and get `Syntax error: unexpected token`.

Nothing is wrong with your script. It was simply run by `sh` rather than Bash, and `sh` does not have those features. On many systems `/bin/sh` is a smaller, stricter shell, so Bash-only syntax is genuinely invalid there.

![A script running under Bash or the default shell depending on its shebang](../images/bash-vs-shell/1785477405354-806087910.png)

---

## 4. The Line That Fixes It

This is what the shebang is for: the first line of a script, starting with `#!`, naming the program that should run it.

```bash
#!/bin/bash
# This line is not a comment. It tells the system: run me with Bash.

fruits=("apple" "banana")   # an array, which Bash has and plain sh does not
echo "${fruits[1]}"
```

With that line present, the script runs under Bash no matter which shell you were sitting in when you launched it. Leave it out and you are at the mercy of whatever the system picks.

> **Rule of thumb**
> 
> If your script uses anything beyond the plainest syntax start it with #!/bin/bash. If you genuinely need it to run anywhere including systems without Bash use #!/bin/sh and stick strictly to POSIX features.

---

## 5. Portable or Convenient Pick One

There is a real trade-off here, and it is worth making deliberately rather than by accident.

- **Writing for sh** gives you maximum portability. Your script runs on minimal containers and embedded systems where Bash is not installed. You give up arrays, `[[ ]]`, and several conveniences.
- **Writing for Bash** gives you a far nicer language to work in. You give up running on the small set of systems that do not ship Bash.

For most people most of the time, Bash is the right answer, since it is present nearly everywhere that matters. Just say so explicitly with a shebang instead of hoping.

---

## 6. What to Take Away

Three things worth holding on to.

"Shell" is the category and Bash is one member of it, so "shell scripting" and "Bash scripting" are not interchangeable terms. Which shell runs your script is decided by the shebang, not by the shell you happened to type the command in. And when a script mysteriously fails on another machine, checking which shell actually ran it should be your first move, not your last.

---

