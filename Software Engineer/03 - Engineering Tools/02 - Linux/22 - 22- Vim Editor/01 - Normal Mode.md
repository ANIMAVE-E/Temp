# Normal Mode

*Linux › 22: Vim Editor*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/normal-mode

Vim starts in normal mode, and that is why it confuses people. Typing does not insert text. Every key is a command.

---

## 1. The Mode You Start In

![Vim moving between normal insert visual and command modes](../images/normal-mode/1785570536910-196172398.png)

Open a file and press `d`. Nothing appears. Press `d` again and you have deleted a line.

That is normal mode. The keyboard is a set of commands rather than an input device, which is the whole design of the editor.

---

## 2. Moving Around

![The normal mode keys worth learning first](../images/normal-mode/1785570536912-197205100.png)

```bash
h j k l     # left, down, up, right
w           # forward one word
b           # back one word
0           # start of the line
$           # end of the line
gg          # top of the file
G           # bottom of the file
:42         # go to line 42
```

The arrow keys work too. `hjkl` exists because your hands never leave the home row, and after a week it is genuinely faster.

---

## 3. A Real-Life Analogy

A remote control against a typewriter.

Pressing a button on a remote does something. It does not print the letter on the button. Vim's normal mode is the remote and insert mode is the typewriter.

---

## 4. Editing Without Insert Mode

```bash
x       # delete the character under the cursor
dd      # delete the whole line
dw      # delete to the end of the word
yy      # copy (yank) the line
p       # paste after the cursor
u       # undo
Ctrl-r  # redo
```

A large amount of editing happens without ever entering insert mode. Deleting, moving and duplicating lines are all normal mode operations.

---

## 5. Counts and Repeats

```bash
5dd     # delete five lines
3w      # move forward three words
10j     # down ten lines
.       # repeat the last change
```

Almost every command takes a number in front. That composability is the point of Vim and it is what people mean when they call it a language.

The dot command is the one to learn early. Make a change, move somewhere, press `.` and it happens again.

---

## 6. Escape Is Home

Whenever you are unsure which mode you are in, press `Esc`. It always returns you to normal mode.

Pressing it twice is harmless. Getting into the habit removes most of the confusion beginners have with Vim.

---

## 7. Searching

```bash
/word       # search forward
?word       # search backward
n           # next match
N           # previous match
*           # search for the word under the cursor
```

`*` is excellent for reading code. Put the cursor on a variable name, press it, and jump through every use of it.

---

