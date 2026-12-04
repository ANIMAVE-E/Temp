# less

*Linux › 4: Viewing File Contents*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/less

`less` is the pager you should use. It handles files of any size, lets you move in both directions and has a proper search.

It is also the program that shows you manual pages, so learning its keys pays off twice.

---

## 1. Opening a File

```bash
less /var/log/syslog
command | less           # page through any output
```

Nothing is printed to your terminal. `less` takes over the screen and gives it back untouched when you quit.

---

## 2. The Keys Worth Memorising

![The four less controls you will use constantly](../images/less/1785567066474-892526774.png)

| Key | Does |
|---|---|
| Space or f | Forward one screen |
| b | Back one screen |
| g | Jump to the start |
| G | Jump to the end |
| /word | Search forward for word |
| n and N | Next and previous match |
| q | Quit |

`G` is the one you will use most on logs. The newest lines are at the end and that is where the problem usually is.

---

## 3. It Does Not Load the File

![less reading only what it needs while cat reads the whole file](../images/less/1785567066474-402064629.png)

This is why it can open a ten gigabyte log instantly. It reads the part it is showing and nothing more.

`cat` on the same file would try to push all of it through your terminal, which takes minutes and achieves nothing.

---

## 4. A Real-Life Analogy

Reading a book against photocopying it.

You open the book at a page. You flip forward and back. You use the index to jump. Nobody copies a thousand pages in order to read one of them.

---

## 5. Following a Live File

```bash
less +F /var/log/syslog
```

Press `Shift-F` inside `less` and it starts following the file like `tail -f`. Press `Ctrl-C` and you are back to normal browsing with everything still there.

That combination is genuinely better than `tail -f`, because you can stop, scroll back to read what just went past and resume.

---

## 6. Searching Properly

```bash
/error        # find the next error
?error        # search backward instead
&error        # show ONLY lines containing error
```

That last one is not widely known and it is excellent. `&` filters the view down to matching lines, which turns a huge log into a short list without leaving the pager.

---

## 7. It Is Already Everywhere

`man` pages open in `less`. So does `git log` and `git diff`. Many tools page their output through it automatically.

So the keys above are not one command's worth of learning. They apply every time text fills more than a screen.

---

