# Command Mode

*Linux › 22: Vim Editor*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/command-mode

Pressing colon in normal mode opens a command line at the bottom. That is where saving, quitting, searching and replacing all happen.

---

## 1. The Command Line

![The colon key opening a command line at the bottom of the screen](../images/command-mode/1785570536913-97338457.png)

```bash
:w          # write the file
:q          # quit
:wq         # write and quit
:q!         # quit, throwing away changes
:e file     # open another file
```

These five cover most of what anyone needs from command mode.

---

## 2. Search and Replace

```bash
:s/old/new/          # first match on this line
:s/old/new/g         # every match on this line
:%s/old/new/g        # every match in the file
:%s/old/new/gc       # ask before each one
```

The `%` means the whole file and `g` means every match on a line. The `c` asks for confirmation, which is worth using on anything you have not tested.

---

## 3. A Real-Life Analogy

The menu bar of a normal editor.

Everything that is not typing or selecting lives there. File operations, find and replace, settings. Vim puts it behind one key instead of at the top of the window.

---

## 4. Ranges

```bash
:10,20d              # delete lines 10 to 20
:1,5s/foo/bar/g      # substitute in the first five lines
:.,$d                # from here to the end
:g/pattern/d         # delete every line matching a pattern
:v/pattern/d         # delete every line NOT matching
```

`:g` and `:v` are very powerful for cleaning up a file. Removing every comment line or keeping only the lines that mention one thing is a single command.

---

## 5. Settings

```bash
:set number          # show line numbers
:set nonumber        # hide them
:set ignorecase      # case insensitive search
:set paste           # stop auto indent while pasting
:syntax on           # syntax highlighting
```

These last for the session. To make them permanent they go in `~/.vimrc`.

```bash
# ~/.vimrc
set number
set expandtab
set tabstop=4
syntax on
```

---

## 6. Running Shell Commands

```bash
:!ls                 # run a command and come back
:r !date             # insert the output at the cursor
:%!sort              # pipe the whole file through sort
:!chmod +x %         # % is the current filename
```

That last one is a small trick worth knowing. You write a script, and `:!chmod +x %` makes it executable without leaving the editor.

---

## 7. When You Cannot Quit

```bash
:q
E37: No write since last change

:q!      # discard the changes
:wq      # or save them
```

![Choosing between saving discarding and plain quitting](../images/command-mode/1785570536914-62403917.png)

This is the message that traps people. Vim refuses to lose your work silently, so it stops and asks you to be explicit.

```bash
:w /tmp/backup.txt    # save it somewhere else first if unsure
```

---

