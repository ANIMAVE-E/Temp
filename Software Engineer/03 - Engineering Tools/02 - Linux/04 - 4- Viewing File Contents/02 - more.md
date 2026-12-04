# more

*Linux › 4: Viewing File Contents*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/more

`more` shows a file one screen at a time. It is the older of the two pagers and you will still meet it on minimal systems.

---

## 1. One Screen at a Time

![more showing a screen at a time and only moving forward](../images/more/1785567066473-76704350.png)

```bash
more /var/log/syslog
```

Press Space for the next screen. Press Enter for one more line. Press `q` to quit.

At the bottom it shows how far through the file you are, which is a small thing that `cat` never gives you.

---

## 2. It Only Goes Forward

This is the defining limitation. Once a screen has scrolled past you cannot get it back.

Newer versions of `more` can scroll back a little, but the original could not and the behaviour is not something to rely on.

---

## 3. A Real-Life Analogy

A slide projector with no reverse.

You click forward through the deck. Miss something and your only option is to start the deck again from the beginning.

---

## 4. Why less Replaced It

`less` was written specifically to fix this. The name is a joke, because less is more.

|  | more | less |
|---|---|---|
| Scroll backward | Barely or not at all | Freely |
| Search | Limited | Full search with n and N |
| Loads the file | Reads ahead | Only what it needs |
| Always installed | Yes | Almost always |

---

## 5. Where You Still Meet It

Minimal container images and rescue environments sometimes ship `more` and not `less`.

Some programs also pipe their own output through it. If you find yourself in a pager that will not scroll back, that is what happened.

```bash
which less || echo "only more here"
```

---

## 6. Reading From a Pipe

```bash
ls -l /usr/bin | more     # page through a long listing
dmesg | more              # kernel messages a screen at a time
```

Any command producing more output than fits on screen can be piped into a pager. This works with `less` too and `less` is the better choice whenever it is available.

---

