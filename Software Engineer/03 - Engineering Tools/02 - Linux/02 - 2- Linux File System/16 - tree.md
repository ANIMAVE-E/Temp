# tree

*Linux › 2: Linux File System*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/tree

`ls` shows you one directory at a time. To understand how a project is laid out you end up running it over and over and holding the shape in your head.

`tree` draws the whole thing at once.

---

## 1. The Whole Shape in One Command

![A project drawn as a nested tree](../images/tree/1785520297825-996085986.png)

```bash
tree

project/
├── src/
│   ├── main.py
│   └── util.py
└── docs/
    └── readme.md
```

Same information as several `ls` runs. Far easier to take in, because the nesting is drawn instead of remembered.

---

## 2. You May Need to Install It

Unlike almost everything else in this module, `tree` is not always present.

```bash
sudo apt install tree     # Debian and Ubuntu
sudo dnf install tree     # Fedora and Red Hat
```

It is a small package and worth installing on any machine you use often.

---

## 3. Controlling the Depth

Run it in a large project and it will print thousands of lines. Limit it.

```bash
tree -L 2        # only two levels deep
tree -d          # directories only, no files
tree -a          # include hidden files
```

`tree -L 2` is the form you will use most. It gives you the structure without drowning you in leaf files.

---

## 4. A Real-Life Analogy

A floor plan against walking room to room.

Walking tells you what is in each room. The floor plan tells you how the building is arranged. You need both and they answer different questions.

---

## 5. Skipping the Noise

Real projects contain folders nobody wants to see. `node_modules` and `.git` can hold tens of thousands of files.

```bash
tree -I 'node_modules|.git|__pycache__' -L 3
```

`-I` takes a pattern to ignore. Without it, `tree` on a JavaScript project is unusable.

---

## 6. Sharing Structure

`tree` output is plain text, so it pastes cleanly into documentation and issue reports.

```bash
tree -L 2 > structure.txt    # save it to a file
```

A project readme that shows its layout this way saves every newcomer the same twenty minutes of exploring.

---

