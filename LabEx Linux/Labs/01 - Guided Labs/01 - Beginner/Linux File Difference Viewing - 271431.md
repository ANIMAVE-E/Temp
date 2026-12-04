# Linux File Difference Viewing

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Comparison, Terminal File Editing, File Creation, Directory Creation |
| Lab page | [https://labex.io/labs/linux-linux-file-difference-viewing-271431](https://labex.io/labs/linux-linux-file-difference-viewing-271431) |

> In this lab, you'll learn how to compare files in Linux using the `diff` command and `vimdiff`. You'll create sample files, perform basic comparisons, use `vimdiff` for visual comparison, and navigate/edit within `vimdiff` to identify and understand file differences.

## Steps

1. Introduction
2. Creating Sample Files for Comparison *(checked)*
3. Basic File Comparison with diff *(checked)*
4. Using vimdiff for Visual Comparison *(checked)*
5. Navigating and Editing in vimdiff *(checked)*
6. Summary

---

## 1. Introduction

The ability to compare files is a crucial skill for developers, system administrators, and anyone working with configuration files or code. When managing multiple versions of files, identifying differences between them can help in debugging, tracking changes, and merging content efficiently.

In this lab, you will learn how to use file comparison tools in Linux to identify differences between text files. You will start with basic file comparison using the `diff` command and then explore the more powerful `vimdiff` tool, which provides a visual interface for comparing and editing files side by side.

These skills are essential for version control, code reviews, and troubleshooting configuration issues in Linux environments.

## 2. Creating Sample Files for Comparison

In this step, you will create two similar text files that we will later compare using different tools. Creating sample files with small differences will help you understand how comparison tools highlight these differences.

First, let's create a project directory and navigate to it:

```bash
mkdir -p ~/project
cd ~/project
```

This command creates a directory named `project` in your home directory (if it doesn't already exist) and changes your current working directory to it.

Now, let's create two sample text files named `file1.txt` and `file2.txt` with slightly different content:

```bash
echo "The quick brown fox jumps over the lazy dog" > file1.txt
echo "The quick brown lynx jumps over the lazy dog" > file2.txt
```

These commands use the `echo` command to write text to files. The `>` symbol redirects the output to the specified file.

Let's verify the content of each file:

```bash
cat file1.txt
```

You should see the output:

```
The quick brown fox jumps over the lazy dog
```

Now check the second file:

```bash
cat file2.txt
```

You should see the output:

```
The quick brown lynx jumps over the lazy dog
```

Notice that the two files are identical except for one word: `file1.txt` contains "fox" while `file2.txt` contains "lynx". This small difference will be easily identifiable when we use comparison tools.

*This step is checked by the lab.*

## 3. Basic File Comparison with diff

Before diving into `vimdiff`, let's start with the basic `diff` command. The `diff` command is a standard Linux utility for comparing files line by line.

Run the following command to compare the two files we created:

```bash
diff file1.txt file2.txt
```

You should see output similar to:

```
1c1
< The quick brown fox jumps over the lazy dog
---
> The quick brown lynx jumps over the lazy dog
```

Let's understand what this output means:

- `1c1` indicates that line 1 in the first file needs to be changed (c) to match line 1 in the second file
- The line prefixed with `<` shows content from the first file
- The three dashes `---` separate the content from the two files
- The line prefixed with `>` shows content from the second file

The `diff` command has several useful options. For example, to see the differences side by side:

```bash
diff -y file1.txt file2.txt
```

You should see output like:

```
The quick brown fox jumps over the lazy dog      |    The quick brown lynx jumps over the lazy dog
```

For a more unified and context-aware view:

```bash
diff -u file1.txt file2.txt
```

This produces output in a format commonly used in patches and version control systems.

While `diff` is useful for quick comparisons, it has limitations for interactive work. This is where `vimdiff` comes in, which we'll explore in the next step.

*This step is checked by the lab.*

## 4. Using vimdiff for Visual Comparison

Now let's explore a more visual way to compare files using `vimdiff`. The `vimdiff` command opens Vim with multiple files, displaying them side by side with differences highlighted.

Execute the following command to compare our two files with `vimdiff`:

```bash
vimdiff file1.txt file2.txt
```

You should see both files opened in Vim, displayed side by side. The differences between the files are highlighted, making it easy to spot the change from "fox" to "lynx".

`vimdiff` is particularly useful because:

1. It provides a visual representation of differences
2. It allows you to edit the files while comparing them
3. It offers navigation tools to jump between differences

If you're new to Vim, here are some basic things to know:

- Vim has different modes (normal, insert, visual)
- When you first open Vim, you're in normal mode
- To exit Vim without saving changes, type `:q!` and press Enter
- To save and exit, type `:wq` and press Enter

For now, take a moment to observe how the differences are highlighted in `vimdiff`. When you're ready to exit, type `:q!` and press Enter. If you're prompted for confirmation to quit all files, type `:qa!` and press Enter.

```bash
:qa!
```

This command tells Vim to quit all open files without saving changes.

*This step is checked by the lab.*

## 5. Navigating and Editing in vimdiff

Now that you've seen how `vimdiff` displays file differences, let's learn how to navigate between differences and make edits.

Open the files again with `vimdiff`:

```bash
vimdiff file1.txt file2.txt
```

### Navigating Between Differences

In `vimdiff`, you can use the following commands to move between differences:

- `]c` - Jump to the next difference
- `[c` - Jump to the previous difference

Try navigating to the difference in our files by typing `]c` in normal mode (press Escape first if you're not in normal mode).

### Copying Text Between Files

One of the powerful features of `vimdiff` is the ability to copy text from one file to another. You can do this with the following commands:

- `do` (diff obtain) - Get the change from the other file to the current file
- `dp` (diff put) - Put the change from the current file to the other file

Try positioning your cursor on the difference in the left file and type `do` to get the text from the right file. Then, try positioning your cursor on the right file and type `dp` to put the text from the right file to the left.

### Making Direct Edits

You can also edit files directly in `vimdiff` just like you would in regular Vim:

1. Press `i` to enter insert mode
2. Make your changes
3. Press Escape to return to normal mode
4. Type `:w` to save changes

### Exiting vimdiff

When you're done exploring `vimdiff`, exit without saving changes:

```bash
:qa!
```

If you want to save changes before exiting, use:

```bash
:wq
```

for each file, or use:

```bash
:wqa
```

to save and exit all files at once.

`vimdiff` is a powerful tool that combines the capabilities of Vim with file comparison features, making it excellent for code reviews, troubleshooting, and merging changes.

*This step is checked by the lab.*

## 6. Summary

In this lab, you have learned how to compare files in a Linux environment using two different tools:

1. **diff** - A command-line utility for basic file comparison that shows differences line by line. This tool is excellent for quick comparisons and can output differences in various formats.

2. **vimdiff** - A more advanced visual comparison tool based on the Vim text editor. It provides side-by-side comparison with highlighted differences and allows for interactive editing and merging of files.

These file comparison skills are essential for many tasks in software development and system administration, including:

- Debugging code changes
- Reviewing configuration file differences
- Managing version control conflicts
- Comparing output logs or results

By mastering these tools, you can more efficiently identify and resolve differences between files, saving time and reducing errors in your work.

For further practice, try comparing larger files or creating more complex differences between files to see how these tools handle various scenarios.

