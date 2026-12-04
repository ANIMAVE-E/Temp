# The Manuscript Mystery

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 10 min |
| Access | Free |
| Content here | Full |
| In courses | Quick Start with Linux |
| Skills | File Viewing, File Comparison |
| Lab page | [https://labex.io/labs/linux-the-manuscript-mystery-384742](https://labex.io/labs/linux-the-manuscript-mystery-384742) |

> In this challenge, you'll play the role of a junior editor investigating two versions of a manuscript. Using Linux commands like cat, head, tail, and diff, you'll examine file contents and uncover the differences between the documents.

## Steps

1. Introduction
2. Examining File Contents *(checked)*
3. Comparing the Files *(checked)*
4. Summary

---

## 1. Introduction

As a junior editor at a publishing house, you've stumbled upon two versions of a crucial page from an upcoming mystery novel. Your task is to examine these files using the Linux commands you've just learned in the File Contents and Comparing lab.

### Achievements

Upon completing this challenge, you will demonstrate your ability to:

- Use `cat` to view file contents
- Use `head` and `tail` to examine specific parts of files
- Compare files using the `diff` command

## 2. Examining File Contents

In this step, you'll use `cat`, `head`, and `tail` to inspect two mysterious files.

### Tasks

1. Use `cat` to view the contents of `/home/labex/project/manuscript_v1.txt`.
2. Use `head` to view the **first two lines** of `/home/labex/project/manuscript_v2.txt`.
3. Use `tail` to view **the last line** of both files.

### Requirements

- Use only the commands learned in the File Contents and Comparing lab (`cat`, `head`, `tail`).
- Do not modify the contents of the files.

### Hints

- The line-count option controls how many lines `head` and `tail` display.

*This step is checked by the lab.*

## 3. Comparing the Files

Now that you've examined the files individually, it's time to compare them directly.

### Tasks

1. Use the `diff` command to compare `/home/labex/project/manuscript_v1.txt` and `/home/labex/project/manuscript_v2.txt`.

### Requirements

- Use the `diff` command as demonstrated in the File Contents and Comparing lab.
- Analyze the output to understand the differences between the two files.

### Example

After completing the task, you should see output similar to the following:

```
2c2
< A shadow moved across the room.
---
> A figure darted behind the curtains.
```

This output indicates that the second line differs between the two files.

### Hints

- Give `diff` the paths of the two files you want to compare.

*This step is checked by the lab.*

## 4. Summary

Congratulations, junior editor! You've successfully applied your newly learned Linux file examination skills to uncover the differences between two versions of a manuscript page. Your ability to use `cat`, `head`, `tail`, and `diff` has proven invaluable in this editorial mystery.

By viewing file contents with `cat`, examining specific parts with `head` and `tail`, and comparing files with `diff`, you've demonstrated a solid grasp of basic file manipulation in Linux. These skills will serve you well as you continue your journey in the publishing world and in your Linux adventures.

Remember, attention to detail and the right tools can unravel any mystery – whether in novels or in code!

