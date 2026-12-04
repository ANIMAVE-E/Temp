# Linux Text Editing

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Terminal File Editing, File Creation, Directory Navigation, Permission Modification, Text Pattern Searching |
| Lab page | [https://labex.io/labs/linux-linux-text-editing-271429](https://labex.io/labs/linux-linux-text-editing-271429) |

> In this lab, you will learn the fundamentals of Linux text editing using Vim. You'll cover opening and closing files, basic navigation, text editing techniques, and advanced features to enhance your efficiency in a Docker environment.

## Steps

1. Introduction
2. Opening and Closing Files in Vim *(checked)*
3. Basic Navigation in Vim *(checked)*
4. Editing Text in Vim *(checked)*
5. Advanced Vim Features *(checked)*
6. Summary

---

## 1. Introduction

Text editing is a fundamental skill for anyone working with Linux systems. System administrators, developers, and power users frequently need to create, modify, and manage text files for configurations, scripts, logs, and documentation.

Among the various text editors available in Linux, Vim stands out as one of the most powerful and widely used editors. While it has a steeper learning curve compared to other text editors, mastering Vim can significantly enhance your productivity when working with text files in Linux.

In this lab, you will learn essential Vim commands and techniques for efficient text editing in Linux. We will start with basic navigation and editing operations, then progress to more advanced features. By the end of this lab, you will have gained practical experience using Vim for common text editing tasks.

## 2. Opening and Closing Files in Vim

In this step, you will learn how to open and close files using Vim. Vim is a powerful text editor available on virtually all Linux systems. While it may initially seem complex, learning a few basic commands will help you become comfortable with this essential tool.

### Opening a File with Vim

Let's start by creating a new directory for our practice files. We'll work in the `~/project` directory, which is already set up for you.

First, let's create a simple text file using the `touch` command:

```bash
touch ~/project/notes.txt
```

This command creates an empty file named `notes.txt` in the project directory.

Now, let's open this file with Vim:

```bash
vim ~/project/notes.txt
```

After executing this command, you should see a new screen with the Vim editor. You might notice some tildes (`~`) along the left side of the screen. These indicate lines that are not part of the file (empty space).

### Understanding Vim Modes

One of the key concepts in Vim is that it has different modes:

1. **Normal mode**: The default mode when you start Vim. In this mode, keystrokes are interpreted as commands.
2. **Insert mode**: The mode for typing text into your file.
3. **Command mode**: Accessed by typing `:` in normal mode, allows you to execute commands.

### Exiting Vim

Before we start editing, let's learn how to exit Vim:

1. Press the `Esc` key to ensure you're in normal mode.
2. Type `:q` and press `Enter` to quit.

If you've made changes to the file and try to quit, Vim will prevent you from exiting without saving. You can:

- Type `:q!` and press `Enter` to quit without saving changes.
- Type `:wq` and press `Enter` to save changes and quit.
- Type `:w` and press `Enter` to save without quitting.

Let's practice this by opening the file again:

```bash
vim ~/project/notes.txt
```

Press `Esc` to ensure you're in normal mode, then type `:q` and press `Enter` to exit Vim.

### Creating Content in Vim

Now, let's open the file again and add some content:

```bash
vim ~/project/notes.txt
```

To start typing text:

1. Press `i` to enter insert mode. You should see "-- INSERT --" at the bottom of the screen.
2. Type the following text:

```
## My Linux Notes
- Vim is a powerful text editor
- Learning Vim improves productivity
- Vim has multiple modes for different tasks
```

3. Press `Esc` to return to normal mode.
4. Type `:wq` and press `Enter` to save and quit.

You can verify the content of the file with:

```bash
cat ~/project/notes.txt
```

You should see the text you entered displayed in the terminal.

Congratulations! You've learned the basics of opening, editing, and closing files with Vim.

*This step is checked by the lab.*

## 3. Basic Navigation in Vim

In this step, you will learn how to navigate through text files in Vim. Efficient navigation is essential for editing files quickly and precisely.

### Cursor Movement Keys

In Vim's normal mode, you can move the cursor using these keys:

- `h` - Move left
- `j` - Move down
- `k` - Move up
- `l` - Move right

These keys are known as the "home row" navigation keys because they're located under your fingers when your hands are in the standard typing position.

Let's practice navigation. First, create a new file with multiple lines:

```bash
vim ~/project/practice.txt
```

Press `i` to enter insert mode and type the following text:

```
Line 1: This is the first line of our practice file.
Line 2: We will use this file to practice navigation.
Line 3: Vim provides efficient ways to move around text.
Line 4: With practice, navigation becomes intuitive.
Line 5: The last line of our practice file.
```

Press `Esc` to return to normal mode.

Now practice moving around the file:

1. Use `j` to move down line by line
2. Use `k` to move up line by line
3. Use `h` to move left character by character
4. Use `l` to move right character by character

### Word Navigation

For faster navigation, Vim provides shortcuts to move by words:

- `w` - Move to the beginning of the next word
- `e` - Move to the end of the current word
- `b` - Move to the beginning of the previous word

Try these commands in normal mode to navigate through the text you've entered.

### Line Navigation

To navigate to specific positions within a line:

- `0` - Move to the beginning of the current line
- `$` - Move to the end of the current line
- `^` - Move to the first non-blank character of the line

### File Navigation

To navigate through larger portions of the file:

- `gg` - Move to the beginning of the file
- `G` - Move to the end of the file
- `:n` - Move to line number n (replace n with a number, e.g., `:3` to go to line 3)

Practice these navigation commands in your file. For example:

1. Press `gg` to go to the beginning of the file
2. Press `G` to go to the end of the file
3. Type `:3` and press `Enter` to go to line 3

When you've finished practicing, save the file:

1. Press `Esc` to ensure you're in normal mode
2. Type `:wq` and press `Enter` to save and exit

Let's check the content of the practice file:

```bash
cat ~/project/practice.txt
```

The output should display the text you've entered in the file.

### Creating a Configuration File

Now, let's apply what you've learned to create a simple configuration file. Configuration files are common in Linux systems, and knowing how to edit them is an important skill.

```bash
vim ~/project/config.ini
```

Enter insert mode with `i` and type the following content:

```
[Settings]
UserName=admin
Password=secure123
Port=8080
Debug=true
```

Use the navigation commands you've learned to move around the file and ensure everything is correct.

When you're satisfied, save the file and exit:

1. Press `Esc` to return to normal mode
2. Type `:wq` and press `Enter`

You can verify the content with:

```bash
cat ~/project/config.ini
```

You should see the configuration file content displayed in the terminal.

Great job! You've now learned and practiced basic navigation in Vim, which will make your editing more efficient.

*This step is checked by the lab.*

## 4. Editing Text in Vim

In this step, you will learn how to edit text effectively in Vim. We'll cover inserting, deleting, and changing text, which are operations you'll use frequently.

### Inserting Text

Vim provides several ways to enter insert mode:

- `i` - Insert text before the cursor
- `a` - Append text after the cursor
- `I` - Insert text at the beginning of the line
- `A` - Append text at the end of the line
- `o` - Open a new line below the current line
- `O` - Open a new line above the current line

Let's practice these commands. Create a new file:

```bash
vim ~/project/edit_practice.txt
```

Now try the following:

1. Press `i` and type "This is some text. "
2. Press `Esc` to return to normal mode
3. Press `a` and type "I am appending after the cursor."
4. Press `Esc` to return to normal mode
5. Press `o` to open a new line below and type "This is a new line below."
6. Press `Esc`
7. Press `O` to open a new line above and type "This is a new line above."
8. Press `Esc`

### Deleting Text

In normal mode, you can delete text using these commands:

- `x` - Delete the character under the cursor
- `dd` - Delete the entire current line
- `dw` - Delete from the cursor to the end of the word
- `d$` or `D` - Delete from the cursor to the end of the line
- `d0` - Delete from the cursor to the beginning of the line

Let's practice deletion. In your file, try:

1. Position your cursor on a character and press `x` to delete it
2. Position your cursor at the beginning of a line and press `dd` to delete the entire line
3. Position your cursor at the beginning of a word and press `dw` to delete the word

### Changing Text

Vim also provides commands to delete text and enter insert mode in one step:

- `cw` - Change from the cursor to the end of the word
- `c$` or `C` - Change from the cursor to the end of the line
- `cc` - Change the entire line

Try changing text:

1. Position your cursor at the beginning of a word
2. Press `cw`
3. Type a new word
4. Press `Esc`

### Undoing and Redoing Changes

Made a mistake? Vim allows you to undo and redo changes:

- `u` - Undo the last change
- `Ctrl+r` - Redo the last undone change

Try making some changes, then undo and redo them.

### Copying and Pasting Text

Vim uses the terms "yank" for copy and "put" for paste:

- `yy` - Yank (copy) the current line
- `yw` - Yank from the cursor to the end of the word
- `p` - Put (paste) after the cursor
- `P` - Put (paste) before the cursor

Let's practice copying and pasting:

1. Position your cursor at the beginning of a line
2. Press `yy` to copy the entire line
3. Move your cursor to another position
4. Press `p` to paste the copied line

### Creating a Practical Example

Now, let's apply what you've learned to create a simple shell script:

```bash
vim ~/project/hello.sh
```

Enter insert mode with `i` and type:

```bash
#!/bin/bash

## A simple hello world script
echo "Hello, World!"
echo "Today is $(date)"
echo "Welcome to Linux text editing with Vim"
```

Use the editing commands you've learned to modify the script if needed.

When you're satisfied, save the file and exit:

1. Press `Esc` to return to normal mode
2. Type `:wq` and press `Enter`

Let's make the script executable and run it:

```bash
chmod +x ~/project/hello.sh
~/project/hello.sh
```

You should see the output of your shell script in the terminal, displaying the greetings and current date.

Congratulations! You now know the essential text editing commands in Vim, which will help you edit files more efficiently.

*This step is checked by the lab.*

## 5. Advanced Vim Features

In this final step, you will learn some advanced features of Vim that can significantly boost your productivity. These include searching, replacing text, and working with multiple files.

### Searching for Text

To search for text in Vim:

1. In normal mode, press `/`
2. Type the search term
3. Press `Enter` to start the search
4. Press `n` to find the next occurrence
5. Press `N` to find the previous occurrence

Let's create a file to practice searching:

```bash
vim ~/project/search_example.txt
```

Enter insert mode with `i` and type the following text:

```
Linux is a family of open-source Unix-like operating systems.
The Linux kernel was first released by Linus Torvalds.
Linux is widely used in servers, desktops, and embedded systems.
Linux distributions include Ubuntu, Fedora, and CentOS.
Many server environments run on Linux due to its stability.
```

Now practice searching:

1. Press `Esc` to ensure you're in normal mode
2. Type `/Linux` and press `Enter`
3. Press `n` to move to the next occurrence of "Linux"
4. Press `N` to move to the previous occurrence

### Find and Replace

Vim allows you to replace text using the substitute command:

1. To replace the first occurrence of a pattern on the current line: `:s/old/new/`
2. To replace all occurrences on the current line: `:s/old/new/g`
3. To replace all occurrences in the entire file: `:%s/old/new/g`
4. To replace with confirmation: `:%s/old/new/gc`

Let's try a substitution:

1. Press `Esc` to ensure you're in normal mode
2. Type `:%s/Linux/GNU\/Linux/g` and press `Enter`
   - This will replace all occurrences of "Linux" with "GNU/Linux" throughout the file

Verify that the replacements were made by scrolling through the file.

Save and exit the file:

1. Type `:wq` and press `Enter`

### Visual Mode

Vim's visual mode allows you to select text before performing operations:

- `v` - Start character-wise visual selection
- `V` - Start line-wise visual selection
- `Ctrl+v` - Start block-wise visual selection (select columns)

Let's create a new file to practice visual mode:

```bash
vim ~/project/visual_example.txt
```

Enter insert mode with `i` and type:

```
Line 1: This is the first line for practicing visual mode.
Line 2: We can select parts of this text.
Line 3: Visual mode is very powerful.
Line 4: It allows for precise text manipulation.
Line 5: This is the last line of our example.
```

Press `Esc` to return to normal mode.

Now try these visual mode operations:

1. Move your cursor to the beginning of "Line 2"
2. Press `V` to start line-wise visual selection
3. Press `j` to extend the selection to include "Line 3"
4. Press `d` to delete the selected lines

You should see that Lines 2 and 3 have been deleted.

### Working with Multiple Files

You can edit multiple files in a single Vim session:

- To open multiple files at once: `vim file1.txt file2.txt`
- To switch to the next buffer: `:bn`
- To switch to the previous buffer: `:bp`
- To list all buffers: `:ls`
- To switch to a specific buffer: `:b number` or `:b name`

Let's create and work with multiple files:

```bash
vim ~/project/file1.txt ~/project/file2.txt
```

In the first file, enter insert mode with `i` and type:

```
This is the content of file1.txt.
We're practicing working with multiple files in Vim.
```

Save this file without exiting Vim:

1. Press `Esc` to ensure you're in normal mode
2. Type `:w` and press `Enter`

Now switch to the second file:

1. Type `:bn` and press `Enter`

Enter insert mode with `i` and type:

```
This is the content of file2.txt.
Switching between files in Vim is efficient.
```

Save this file and exit Vim:

1. Press `Esc` to ensure you're in normal mode
2. Type `:wq` and press `Enter`

### Creating a Configuration File with Comments

Let's apply the advanced features you've learned to create a more complex configuration file:

```bash
vim ~/project/advanced_config.conf
```

Enter insert mode with `i` and type:

```
## Server Configuration
## Last updated: 2023-10-20

[Database]
Host=localhost
Port=5432
User=dbuser
Password=secret
Database=myapp

[Web]
Host=0.0.0.0
Port=8080
Debug=true
LogLevel=info

[Security]
EnableSSL=true
SSLCert=/etc/ssl/certs/mycert.pem
SSLKey=/etc/ssl/private/mykey.pem
AllowedIPs=127.0.0.1,192.168.1.0/24
```

Now practice some advanced editing:

1. Search for "localhost" using `/localhost`
2. Replace "secret" with "db_password" using `:s/secret/db_password/`
3. Use visual mode to select and delete the "AllowedIPs" line
4. Add a new section at the end using `o` to enter insert mode on a new line:

```
[Monitoring]
Enabled=true
Interval=60
AlertEmail=admin@example.com
```

Save the file and exit:

1. Press `Esc` to ensure you're in normal mode
2. Type `:wq` and press `Enter`

Verify the content of your config file:

```bash
cat ~/project/advanced_config.conf
```

Excellent work! You've now learned and practiced advanced features of Vim that will help you be more productive when editing text in Linux.

*This step is checked by the lab.*

## 6. Summary

In this lab, you have gained foundational skills in text editing with Vim in Linux. Starting from the basics, you progressed through increasingly advanced operations that will enhance your efficiency when working with text files in a Linux environment.

Here's a summary of what you learned:

1. **Basic Vim Operations**:
   - Opening and closing files
   - Understanding Vim's different modes
   - Creating and saving text files

2. **Navigation in Vim**:
   - Moving through text using keyboard shortcuts
   - Navigating by characters, words, lines, and pages
   - Jumping to specific locations in a file

3. **Text Editing**:
   - Inserting and deleting text
   - Copying, cutting, and pasting
   - Undoing and redoing changes
   - Creating and editing practical files like scripts and configurations

4. **Advanced Features**:
   - Searching for text
   - Find and replace operations
   - Using visual mode for text selection
   - Working with multiple files in a single Vim session

These skills are essential for anyone working with Linux, whether you're managing servers, developing software, or simply need to create and edit text files efficiently. Vim's power lies in its speed and versatility – once you become proficient with its commands, you can edit text faster than with most graphical editors.

While it takes time to build muscle memory for Vim commands, the investment pays off with increased productivity. Continue practicing these techniques, and consider learning more advanced Vim features as you grow more comfortable with the editor.

Remember that you can always access Vim's built-in help by typing `:help` followed by the command or topic you're interested in. This extensive documentation is an excellent resource as you continue to explore Vim's capabilities.

