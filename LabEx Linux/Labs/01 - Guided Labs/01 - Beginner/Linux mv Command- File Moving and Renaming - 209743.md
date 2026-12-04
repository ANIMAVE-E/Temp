# Linux mv Command: File Moving and Renaming

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | Linux Commands Practice Online |
| Skills | File Moving and Renaming, Directory Listing, Directory Creation, Filesystem Paths, File Creation, Glob Patterns, File Viewing |
| Lab page | [https://labex.io/labs/linux-linux-mv-command-file-moving-and-renaming-209743](https://labex.io/labs/linux-linux-mv-command-file-moving-and-renaming-209743) |

> Learn how to use the Linux mv command for moving and renaming files and directories. This tutorial covers basic usage, moving multiple files, and using options like -i for interactive mode and -u for updating. Practice essential file management skills in a Linux environment.

## Steps

1. Introduction
2. Exploring the Project Directory *(checked)*
3. Moving a File *(checked)*
4. Renaming a File *(checked)*
5. Moving Multiple Files *(checked)*
6. Using the -i Option for Safe Moves *(checked)*
7. Summary

---

## 1. Introduction

This tutorial provides an overview of the `mv` command in Linux. The `mv` command is a versatile tool used for moving or renaming files and directories within a Linux environment. Understanding its basic usage and various options is essential for efficient file management.

In this lab, you will take on the role of a junior system administrator tasked with organizing files for a small web development company. You'll use the `mv` command to manage project files, update content, and maintain an organized file structure.

## 2. Exploring the Project Directory

Let's start by examining the contents of our project directory.

1. Open your terminal. You should be in the `/home/labex/project` directory by default. To confirm this, you can use the `pwd` command, which you've learned previously. It will display your current working directory.

2. Use the `ls` command to list the contents of the current directory:

```bash
ls
```

You should see several files and directories related to web development projects. The output might look something like this:

```
index.html  styles.css  script.js  utils.js  images
```

Don't worry if you see additional files or if some of these are missing. The important thing is to understand what files and directories are present in your working environment.

*This step is checked by the lab.*

## 3. Moving a File

Now, let's move a file to organize our project structure better. We'll move the `styles.css` file into a new directory called `css`.

1. First, we need to create the `css` directory. Use the `mkdir` command, which you've learned previously:

```bash
mkdir css
```

This command creates a new directory named `css` in your current location.

2. Now, let's use the `mv` command to move `styles.css` into the `css` directory:

```bash
mv styles.css css/
```

Let's break down this command:

- `mv` is the command we're using to move files
- `styles.css` is the source file we want to move
- `css/` is the destination directory where we want to move the file

The forward slash after `css` indicates that it's a directory. Including the slash is optional but can help clarify that we're moving the file into a directory.

3. To verify that the file has been moved, we can use the `ls` command again, this time to look inside the `css` directory:

```bash
ls css
```

You should see `styles.css` listed in the output. If you don't see it, don't worry - we'll check this in our verification step.

*This step is checked by the lab.*

## 4. Renaming a File

Sometimes, we need to rename files to follow naming conventions or update versions. The `mv` command can also be used to rename files.

1. Let's rename `index.html` to `home.html`. We'll use the `mv` command again, but this time both the source and destination will be in the same directory:

```bash
mv index.html home.html
```

In this command:

- `index.html` is the current name of the file (the source)
- `home.html` is the new name we want to give the file (the destination)

When the source and destination are in the same directory, `mv` understands that we want to rename the file rather than move it.

2. To verify the change, use the `ls` command:

```bash
ls
```

You should see `home.html` in the list, but `index.html` should no longer be present. If both files are present, or if you only see `index.html`, don't worry - our verification step will help us check this.

*This step is checked by the lab.*

## 5. Moving Multiple Files

Often, you'll need to move multiple files at once. Let's organize our JavaScript files by moving them into a `scripts` directory.

1. First, create a new directory for scripts using the `mkdir` command:

```bash
mkdir scripts
```

2. Now, we'll use the `mv` command to move all `.js` files into the `scripts` directory:

```bash
mv *.js scripts/
```

Let's break down this command:

- `mv` is our command to move files
- `*.js` is a pattern that matches all files ending with `.js`. The `*` is a wildcard that means "match any characters"
- `scripts/` is our destination directory

This command will move all JavaScript files (files ending with .js) into the `scripts` directory.

3. To verify the move, use the `ls` command to check the contents of the `scripts` directory:

```bash
ls scripts
```

You should see all the JavaScript files listed. If you don't see any files, or if you see some `.js` files still in the main project directory, don't worry - our verification steps will help us check this.

*This step is checked by the lab.*

## 6. Using the -i Option for Safe Moves

When moving files, it's good practice to use the `-i` option to prevent accidental overwrites. The `-i` option stands for "interactive" and will prompt you before overwriting an existing file.

1. Let's create a test file to experiment with. We'll use a new command called `echo` to do this. Don't worry about understanding `echo` fully - we're just using it to create a file with some content:

   ```bash
   echo "Test content" > test.txt
   ```

   This command creates a new file named `test.txt` with the content "Test content".

   Make sure `home.html` exists before running the next command. You can check with:

   ```bash
   ls home.html
   ```

   If it doesn't, create it with the following command:

   ```bash
   echo "Home page" > home.html
   ```

2. Now, let's try to move this file to overwrite an existing file, using the `-i` option:

   ```bash
   mv -i test.txt home.html
   ```

3. You will be prompted with a message similar to:

   ```plaintext
   mv: overwrite 'home.html'?
   ```

This is asking if you want to overwrite the existing `home.html` file with `test.txt`. Type `n` and press Enter to cancel the operation.

The `-i` option is very useful when you're not sure if you might be overwriting important files. It gives you a chance to reconsider before making changes.

*This step is checked by the lab.*

## 7. Summary

In this lab, you've learned how to use the `mv` command to organize files in a web development project. You've practiced moving files, renaming them, working with multiple files, and using the `-i` options for safer file operations.

Here are some additional `mv` command options not covered in the lab:

- `-f`: Force move without prompting for confirmation
- `-n`: Do not overwrite an existing file
- `-v`: Verbose mode, explaining what is being done

