# killall

*Linux › 7: Process Management*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/killall

`kill` needs a process id. `killall` takes a name and stops everything matching it.

---

## 1. By Name Instead of Number

![kill targeting one process id and killall targeting every match by name](../images/killall/1785567735890-484660641.png)

```bash
killall firefox        # every firefox process
killall -9 firefox     # force them
killall -u asha        # everything owned by one user
```

This saves the usual dance of running `ps`, finding the id and copying it across.

---

## 2. The Danger Is In the Plural

`killall` stops every match. A browser with twenty tabs is twenty processes and all of them go.

That is usually what you meant. It is not what you meant when the name matches something you did not think about.

```bash
killall -i nginx     # ask about each one
pgrep -a nginx       # see exactly what would match, first
```

Running `pgrep` first is the same habit as running `ls` before `rm`. Look at the list before acting on it.

---

## 3. A Real-Life Analogy

Calling a name across an office.

If three people share that name, all three look up and all three stop what they were doing. You meant one of them.

---

## 4. It Matches Exactly

```bash
killall node        # works
killall node.js     # matches nothing
```

The name must match the process name and not the command line. This is the most common reason `killall` reports no process found while `ps` clearly shows something running.

```bash
pkill -f "node server.js"     # match against the full command line
```

`pkill -f` is the answer when you need to distinguish two processes that share a program name.

---

## 5. killall on Other Unix Systems

This is worth knowing before you touch a Solaris or AIX box.

On some traditional Unix systems `killall` means kill all processes, as in every process on the machine. On Linux it means kill by name. The command is the same word and the outcome is very different.

---

## 6. Related Tools

| Command | Targets |
|---|---|
| kill | One process id |
| killall | Every process with an exact name |
| pkill | Every process matching a pattern |
| pgrep | Lists matches without killing anything |

`pgrep` and `pkill` take the same arguments. Run `pgrep`, read the list, then rerun it as `pkill`. That habit turns a risky command into a checked one.

---

