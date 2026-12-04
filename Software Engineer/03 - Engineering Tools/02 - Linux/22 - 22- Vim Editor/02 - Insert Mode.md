# Insert Mode

*Linux › 22: Vim Editor*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/insert-mode

Insert mode is where Vim behaves like an ordinary editor. Typing produces text. Getting in and out of it is the part worth learning properly.

---

## 1. Several Ways In

![The three common ways to enter insert mode](../images/insert-mode/1785570536913-847418409.png)

```bash
i     # insert before the cursor
a     # append after the cursor
I     # insert at the start of the line
A     # append at the end of the line
o     # open a new line below
O     # open a new line above
```

Beginners use `i` for everything and then spend time moving the cursor. Picking the right entry key puts you where you wanted to be already.

`A` and `o` are the two that save the most time in practice.

---

## 2. Getting Out

```bash
Esc          # back to normal mode
Ctrl-[       # the same, easier to reach
```

Every editing session is a loop. Enter insert mode, type, press `Esc`. Staying in insert mode and using arrow keys works and gives up most of what Vim offers.

---

## 3. A Real-Life Analogy

Taking the lid off a pen.

You do it to write and you put it back when you stop. Walking around with the lid off is possible and it is not how the pen was meant to be carried.

---

## 4. Replace Mode

```bash
R      # replace mode, typing overwrites
r      # replace exactly one character
cw     # change a word, deletes it and enters insert
```

`cw` is worth learning. It removes the word under the cursor and puts you in insert mode ready to type the replacement.

---

## 5. Editing While Inserting

```bash
Ctrl-w      # delete the word before the cursor
Ctrl-u      # delete to the start of the line
Ctrl-o      # run one normal mode command then return
```

`Ctrl-w` and `Ctrl-u` work in the shell as well, so learning them here pays off twice.

---

## 6. Autocomplete

```bash
Ctrl-n      # complete from words in the file
Ctrl-p      # the same, searching backward
```

Vim offers completions from words already present. In a config file full of long option names this saves a surprising amount of typing.

---

## 7. Pasting Without Mangling

```bash
:set paste
# paste your text
:set nopaste
```

Pasting into insert mode with auto indent enabled produces a staircase of increasing indentation.

Paste mode turns off the automatic formatting so the text arrives exactly as it was. Most modern Vim setups handle this automatically, and on a plain server it is still needed.

---

