# Saving and Quitting

*Linux › 22: Vim Editor*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/saving-and-quitting

Leaving Vim is famously difficult for beginners. It is three commands and knowing which one you want.

---

## 1. The Three Commands

![The three ways out of Vim](../images/saving-and-quitting/1785570536914-62403917.png)

```bash
:wq      # save and quit
:q!      # quit without saving
:q       # quit, only works if nothing changed
```

If you are stuck, press `Esc` first. You may be in insert mode, where colon is just a character.

---

## 2. Shorter Forms

```bash
ZZ       # save and quit, same as :wq
ZQ       # quit without saving, same as :q!
:x       # save and quit, but only writes if something changed
```

`:x` differs from `:wq` in one useful way. It leaves the modification time alone when nothing changed, which matters for build tools that watch timestamps.

---

## 3. A Real-Life Analogy

Leaving a room with a door that asks a question.

It will not let you walk out with the tap running. You either turn it off or say explicitly that you meant to leave it.

---

## 4. Saving Without Quitting

```bash
:w                  # save
:w newname.txt      # save as a different name
:w >> other.txt     # append to another file
:wa                 # save every open file
```

`:w` on its own is the one to use while working. Save often and quit at the end.

---

## 5. When the File Is Read Only

```bash
:w
E45: 'readonly' option is set

:w!                        # force it, if permissions allow
:w !sudo tee % > /dev/null  # save through sudo
```

That last command is the answer to opening a system file and forgetting `sudo`. It pipes the buffer through `sudo tee`, which writes the file as root.

You then have to reload with `:e!` because Vim still thinks it is read only.

---

## 6. Swap Files

```bash
E325: ATTENTION
Found a swap file by the name ".config.yml.swp"
```

Vim writes a swap file while editing. This message means either the file is open elsewhere, or Vim crashed and there are unsaved changes to recover.

```bash
vim -r config.yml      # recover from the swap file
rm .config.yml.swp     # or discard it, if you are sure
```

---

## 7. Several Files at Once

```bash
vim file1 file2 file3
:n          # next file
:prev       # previous file
:wqa        # save and quit everything
:qa!        # quit everything, discarding changes
```

`:wqa` is what you want after editing several files, and `:qa!` is the emergency exit when you have made a mess across all of them.

---

