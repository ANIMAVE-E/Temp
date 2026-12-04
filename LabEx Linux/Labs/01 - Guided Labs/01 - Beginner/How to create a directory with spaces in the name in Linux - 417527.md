# How to create a directory with spaces in the name in Linux

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Directory Creation, Quoting, Directory Navigation, Directory Listing, File Copying, File Searching, File Moving and Renaming |
| Lab page | [https://labex.io/labs/linux-how-to-create-a-directory-with-spaces-in-the-name-in-linux-417527](https://labex.io/labs/linux-how-to-create-a-directory-with-spaces-in-the-name-in-linux-417527) |

> Learn how to create directories with spaces in the name on the Linux operating system, including practical examples and applications.

## Steps

1. 
2. Understanding Linux Directory Basics *(checked)*
3. Creating Directories with Spaces in Their Names *(checked)*
4. Navigating to and Working with Directories Containing Spaces *(checked)*
5. Practical Applications and Examples *(checked)*
6. 

---

## 1. Introduction

This tutorial provides a comprehensive understanding of how to create and manage directories with spaces in their names in the Linux operating system. While spaces in filenames are common in other operating systems, they require special handling in Linux due to how the command line interprets spaces. By the end of this guide, you will understand how to properly create, navigate to, and work with directories that contain spaces in their names. These skills are essential for effective file organization and management in Linux environments.

## 2. Understanding Linux Directory Basics

Before we dive into creating directories with spaces, it is important to understand how Linux handles directories and file paths.

In Linux, everything is organized in a hierarchical directory structure starting from the root directory, represented by a forward slash `/`. Your user's home directory is typically located at `/home/username` - in our case, `/home/labex`.

Let us start by exploring our current directory. Open your terminal and run:

```bash
pwd
```

This command shows your present working directory. You should see:

```
/home/labex/project
```

Next, let us see what files and directories are in our current location:

```bash
ls
```

You might see various files or directories, or the directory might be empty if no files have been created yet.

Now, let us try to create a simple directory using the `mkdir` (make directory) command:

```bash
mkdir TestDirectory
```

To verify that the directory was created, run the list command again:

```bash
ls
```

You should now see `TestDirectory` in the output.

Linux allows you to use various characters in directory names, including spaces. However, spaces in directory names require special handling because the shell (command-line interpreter) uses spaces to separate command arguments. Without proper handling, spaces in directory names can cause confusion for the shell.

For example, if we try to create a directory named "My Documents" without any special handling:

```bash
mkdir My Documents
```

The shell interprets this as two separate arguments: "My" and "Documents", and creates two separate directories instead of one. Let us verify this:

```bash
ls
```

You will see both `My` and `Documents` listed as separate directories, which is not what we intended.

*This step is checked by the lab.*

## 3. Creating Directories with Spaces in Their Names

To properly create a directory with spaces in its name, we need to use one of the following methods to tell the shell to treat the space as part of the directory name rather than as a separator between arguments.

### Method 1: Using Quotes

The most common and readable way to handle spaces in directory names is to enclose the entire directory name in quotes. You can use either single quotes (`'`) or double quotes (`"`):

```bash
mkdir "My Documents"
```

Let us verify that the directory was created correctly:

```bash
ls
```

You should now see `My Documents` listed as a single directory.

### Method 2: Using Escape Characters

Another way to handle spaces is to use a backslash (`\`) before the space to "escape" it, which tells the shell to treat the space as a literal character rather than a separator:

```bash
mkdir My\ Photos
```

Let us verify that this directory was created correctly:

```bash
ls
```

You should now see `My Photos` listed among the directories.

### Method 3: Using Tab Completion

Linux shells also provide tab completion, which automatically handles spaces and special characters. Let us create another directory and demonstrate this feature:

First, create a directory with a space:

```bash
mkdir "Family Videos"
```

Now, to reference this directory, you can type the first few letters and press Tab:

```bash
cd Fam
```

Press the Tab key after typing "Fam", and the shell should autocomplete to:

```bash
cd "Family Videos"/
```

Tab completion is especially useful when working with existing directories that have spaces in their names.

Let us verify our work by listing all directories we have created so far:

```bash
ls -l
```

You should see output similar to:

```
drwxr-xr-x 2 labex labex 4096 Jul 10 12:34 Documents
drwxr-xr-x 2 labex labex 4096 Jul 10 12:34 Family Videos
drwxr-xr-x 2 labex labex 4096 Jul 10 12:34 My
drwxr-xr-x 2 labex labex 4096 Jul 10 12:34 My Documents
drwxr-xr-x 2 labex labex 4096 Jul 10 12:34 My Photos
drwxr-xr-x 2 labex labex 4096 Jul 10 12:34 TestDirectory
```

*This step is checked by the lab.*

## 4. Navigating to and Working with Directories Containing Spaces

Now that we have created directories with spaces in their names, let us learn how to navigate to these directories and work with them.

### Changing to a Directory with Spaces

To change to a directory with spaces in its name, use the same quoting or escaping methods we used when creating the directory:

```bash
cd "My Documents"
```

Let us verify our current location:

```bash
pwd
```

You should see:

```
/home/labex/project/My Documents
```

### Creating Files in a Directory with Spaces

Now let us create a simple text file in this directory:

```bash
echo "This is a test file" > test.txt
```

To verify the file was created, list the contents of the current directory:

```bash
ls
```

You should see `test.txt` in the output.

### Returning to the Parent Directory

To navigate back to the parent directory:

```bash
cd ..
```

Verify that you are back in the project directory:

```bash
pwd
```

You should see:

```
/home/labex/project
```

### Copying Files to a Directory with Spaces

Let us create a file in the current directory and then copy it to "My Photos":

```bash
echo "Another test file" > another_test.txt
cp another_test.txt "My Photos"/
```

To verify the file was copied:

```bash
ls "My Photos"
```

You should see `another_test.txt` in the output.

### Common Issues and Solutions

When working with directories containing spaces, you might encounter some common issues:

1. **Command Not Found**: This occurs when you use a command without properly quoting or escaping the spaces:

   ```bash
   # This will not work:
   cd My Documents
   
   # Use this instead:
   cd "My Documents"
   ```

2. **File Not Found**: Similarly, if you try to reference a file inside a directory with spaces without proper quotes or escaping:

   ```bash
   # This will not work:
   cat My Documents/test.txt
   
   # Use one of these instead:
   cat "My Documents/test.txt"
   cat My\ Documents/test.txt
   ```

3. **Tab Completion**: Remember to use tab completion to avoid typing errors when working with directories containing spaces. Type the first few characters and press Tab for the shell to complete the path.

*This step is checked by the lab.*

## 5. Practical Applications and Examples

Now that we understand how to create and work with directories containing spaces, let us explore some practical applications where this knowledge is useful.

### Creating a Project Directory Structure

Let us create a more complex directory structure for a hypothetical web development project:

```bash
mkdir "Web Project"
cd "Web Project"
mkdir "Source Code"
mkdir "Design Files"
mkdir "Client Documents"
```

Now, let us create some placeholder files in these directories:

```bash
touch "Source Code/index.html"
touch "Source Code/style.css"
touch "Design Files/logo.png"
touch "Client Documents/requirements.txt"
```

Let us verify our directory structure:

```bash
ls -la
```

You should see:

```
drwxr-xr-x 2 labex labex 4096 Jul 10 12:34 Client Documents
drwxr-xr-x 2 labex labex 4096 Jul 10 12:34 Design Files
drwxr-xr-x 2 labex labex 4096 Jul 10 12:34 Source Code
```

We can also explore the entire directory structure using the `find` command:

```bash
find . -type f
```

This will show all files in the current directory and its subdirectories:

```
./Source Code/index.html
./Source Code/style.css
./Design Files/logo.png
./Client Documents/requirements.txt
```

### Command Line Shortcuts for Directories with Spaces

Working with spaces in directory names might seem cumbersome, but there are several shortcuts and techniques to make it more efficient:

1. **Use the `~` shortcut for your home directory**:

   ```bash
   cd ~/project/"Web Project"
   ```

2. **Use tab completion**: Type the first few characters and press Tab:

   ```bash
   # Automatically expands to: cd "Web Project"/
   ```

3. **Use wildcards**: When the directory name has a unique part, you can use wildcards:
   ```bash
   cd Web*
   # Takes you to "Web Project" if it's the only directory starting with "Web"
   ```

### Renaming Directories with Spaces

If you need to rename a directory that contains spaces, you can use the `mv` (move) command:

```bash
## Navigate back to the project directory
cd ~/project

## Rename "My Documents" to "Important Documents"
mv "My Documents" "Important Documents"
```

To verify the renaming:

```bash
ls
```

You should see that `My Documents` is now `Important Documents`.

These practical examples demonstrate how to effectively work with directories containing spaces in real-world scenarios. The techniques you have learned in this lab will help you organize your files and projects in a more intuitive and user-friendly way, even when directory names contain spaces.

*This step is checked by the lab.*

## 6. Summary

In this tutorial, you have learned how to work with directories that contain spaces in their names in Linux. Here are the key concepts we covered:

1. Understanding the challenge of using spaces in directory names in Linux
2. Three methods for creating directories with spaces:
   - Using quotes (single or double)
   - Using escape characters (backslash)
   - Using tab completion
3. Navigating to and working with directories containing spaces
4. Creating files inside directories with spaces
5. Practical applications with real-world examples for organizing project files

These skills are essential for efficient file management in Linux, especially when organizing files in a way that is intuitive and user-friendly. By properly handling spaces in directory names, you can create a more organized file structure that is easier to navigate and manage.

Remember that while Linux allows spaces in directory names, it requires special handling due to how the shell interprets spaces as argument separators. Always use quotes, escape characters, or tab completion when working with directories that contain spaces to avoid errors and ensure your commands execute as intended.

