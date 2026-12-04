# history

*Linux › 23: Bash Commands*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/history

Bash remembers what you typed. `history` shows that list, and using it well is the difference between typing a long command once and typing it every time.

---

## 1. The List

![The history list and the two ways to recall from it](../images/history/1785570536914-569584909.png)

```bash
history              # everything
history 20           # the last twenty
history | grep ssh   # find something specific
```

Each line has a number, which is how you run it again.

---

## 2. Recalling Commands

```bash
!42          # run history entry 42
!!           # run the previous command
!ssh         # run the last command starting with ssh
!$           # the last argument of the previous command
sudo !!      # rerun the last command with sudo
```

`sudo !!` is the one everybody ends up using. You run something, get permission denied, and this reruns it correctly.

---

## 3. Searching Interactively

```bash
Ctrl-r       # start searching
# type part of the command
Ctrl-r       # cycle to older matches
Enter        # run it
Esc          # edit it first
```

This is far better than scrolling with the up arrow. Type three characters of a command you ran last week and it appears.

---

## 4. A Real-Life Analogy

A notebook of everything you have said.

You do not have to remember exactly. You flip back, find roughly the right page and reuse it.

---

## 5. Where It Is Stored

```bash
echo $HISTFILE       # usually ~/.bash_history
echo $HISTSIZE       # entries kept in memory
echo $HISTFILESIZE   # entries kept in the file
```

History is written when the shell exits, which is why a session killed abruptly loses its commands.

```bash
# in ~/.bashrc
HISTSIZE=10000
HISTFILESIZE=20000
PROMPT_COMMAND='history -a'    # write after every command
```

---

## 6. Keeping Secrets Out

```bash
 mysql -u root -psecret     # a leading space keeps it out of history
export HISTCONTROL=ignorespace
```

With `ignorespace` set, any command starting with a space is not recorded. Useful for anything containing a password.

```bash
history -d 42        # delete one entry
history -c           # clear the current session's history
```

Passwords typed on a command line are also visible in the process list while the command runs, so this is a partial protection rather than a complete one.

---

## 7. Timestamps

```bash
export HISTTIMEFORMAT="%F %T "
history | tail
  1042  2026-08-01 14:22:10 systemctl restart nginx
```

Worth adding on any server. Knowing when a command was run turns history into a record of what happened, which is exactly what you want after something breaks.

---

