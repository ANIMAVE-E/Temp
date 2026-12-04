# Visual Mode

*Linux › 22: Vim Editor*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/visual-mode

Visual mode selects text so you can see what you are about to operate on. It is the friendliest part of Vim for anyone coming from a normal editor.

---

## 1. Three Kinds of Selection

![Character line and block visual selection](../images/visual-mode/1785570536913-909677387.png)

```bash
v         # select by character
V         # select whole lines
Ctrl-v    # select a rectangular block
```

Enter one of these, move with the normal keys, and the selection extends as you go.

---

## 2. Doing Something With It

```bash
d      # delete the selection
y      # copy it
c      # change it, delete and enter insert mode
>      # indent it
<      # unindent it
u      # lowercase it
U      # uppercase it
```

Select first, then act. This is the reverse of normal mode, where you name the operation and then the range.

---

## 3. A Real-Life Analogy

Highlighting a passage before deciding what to do with it.

You can see exactly what is covered before acting. In normal mode you describe the range from memory and find out afterwards whether you got it right.

---

## 4. Block Mode Is the Special One

```bash
Ctrl-v      # start a block
j j j       # extend down three lines
I           # insert at the start of every line
#           # type the comment character
Esc         # it appears on all of them
```

This comments out several lines at once. There is no equivalent in most editors and it is the feature people miss most when they leave Vim.

```bash
Ctrl-v, select, then $A to append to the end of every line
```

---

## 5. Selecting Structures

```bash
vi"      # inside the quotes
va"      # including the quotes
vi(      # inside the parentheses
vip      # the whole paragraph
vit      # inside an HTML tag
```

These are text objects and they are the most useful thing in Vim once you know them. `ci"` changes what is between quotes without you positioning the cursor precisely.

---

## 6. Reselecting

```bash
gv      # reselect whatever you had last time
```

Useful after an operation that cleared the selection when you wanted to do a second thing to the same range.

---

## 7. Working on the Selection With a Command

```bash
# select some lines, then
:'<,'>s/old/new/g       # substitute within the selection
:'<,'>!sort             # pipe the selection through sort
:'<,'>!column -t        # align it into columns
```

The `'<,'>` appears automatically when you press colon with a selection active. Piping through an external command is genuinely powerful and few people know it exists.

---

