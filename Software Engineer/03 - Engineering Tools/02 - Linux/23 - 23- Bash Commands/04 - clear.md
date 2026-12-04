# clear

*Linux › 23: Bash Commands*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/clear

`clear` empties the terminal screen. It is the simplest command in this module and there is one thing about it worth knowing.

---

## 1. Clearing

```bash
clear
Ctrl-l        # the same, without typing
```

`Ctrl-l` is faster and works even when a command is running, because the shell handles it directly.

---

## 2. It Does Not Delete Anything

![clear blanking the screen against reset reinitialising the terminal](../images/clear/1785570757646-635868365.png)

The output is still in the scrollback buffer. Scroll up and it is all there.

```bash
clear && printf '\033[3J'      # also clear the scrollback
reset                          # full terminal reset
```

`reset` is the one to remember for a different problem. After accidentally running `cat` on a binary file, the terminal displays garbage and `reset` restores it.

---

## 3. A Real-Life Analogy

Wiping a whiteboard against throwing away the notes.

The board is blank. The notebook where you copied everything is untouched, which is usually what you wanted.

---

## 4. In Scripts

```bash
#!/bin/bash
clear
echo "=== Backup Utility ==="
```

Fine for an interactive menu script. Avoid it in anything whose output might be redirected to a file, because the escape sequences end up in the file.

```bash
[ -t 1 ] && clear      # only clear when output is a terminal
```

---

## 5. When It Does Not Work

```bash
clear
TERM environment variable not set.
```

`clear` looks up how to clear this terminal type in the terminfo database. Without `TERM` set it does not know what to send.

```bash
export TERM=xterm-256color
```

This comes up inside minimal containers, which often have no `TERM` at all.

---

## 6. Related Terminal Fixes

| Command | Fixes |
|---|---|
| clear | A cluttered screen |
| reset | A terminal showing garbage after binary output |
| stty sane | Broken input such as no echo of what you type |
| Ctrl-l | Same as clear without a command |

`stty sane` is worth remembering. If your typing stops appearing on screen, type it blind and press Enter.

---

