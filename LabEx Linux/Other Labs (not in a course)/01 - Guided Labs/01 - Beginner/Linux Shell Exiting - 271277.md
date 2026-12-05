# Linux Shell Exiting

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Exit Status, Script Execution, Terminal Sessions, Conditional Branching |
| Lab page | [https://labex.io/labs/linux-linux-shell-exiting-271277](https://labex.io/labs/linux-linux-shell-exiting-271277) |

> In this lab, you will learn how to use the `exit` command in Linux shell scripting. You'll explore exit status codes, create simple scripts, and use exit status in conditional execution. This hands-on experience will enhance your Docker environment scripting skills.

## Steps

1. Introduction
2. Understanding the Exit Command Basics *(checked)*
3. Creating a Simple Script with Exit *(checked)*
4. Using Exit Status Codes *(checked)*
5. Using Exit Status in Conditional Execution *(checked)*
6. Summary

---

## 1. Introduction

In Linux shell scripting, properly terminating scripts is essential for efficient system resource management and reliable application behavior. The `exit` command is a fundamental tool that enables programmers to end script execution at specific points and communicate the script's execution status to the calling process.

This lab will introduce you to the concept of shell script exiting, the importance of exit status codes, and how to implement them in your scripts. By mastering the `exit` command, you will write more robust shell scripts that properly release system resources and communicate their execution status to other programs.

## 2. Understanding the Exit Command Basics

The `exit` command is used to terminate a shell script and return control to the calling process. When a script reaches the `exit` command, it immediately stops executing all subsequent lines of code.

The basic syntax of the `exit` command is:

```bash
exit [status]
```

Where `[status]` is an optional numeric value between 0 and 255 that indicates the exit status of the script. If no status is provided, the exit status will be the exit status of the last command executed.

Let's explore the `exit` command by running a few simple tests in your terminal. First, navigate to your project directory:

```bash
cd ~/project
```

Now, let's try a simple command line exit. Type the following in your terminal:

```bash
echo "This will print" && exit && echo "This will not print"
```

You'll notice that the terminal shows "This will print" but not "This will not print" because the `exit` command terminated the shell session immediately after it was executed.

To continue with the lab, you'll need to open a new terminal or start a new shell session. You can do this by typing:

```bash
bash
```

This will start a new bash shell session within your current terminal.

*This step is checked by the lab.*

## 3. Creating a Simple Script with Exit

Now that you understand the basic concept of the `exit` command, let's create a simple shell script that uses it.

First, create a new file called `simple_exit.sh` in your project directory:

```bash
cd ~/project
touch simple_exit.sh
```

Open the file with the nano text editor:

```bash
nano simple_exit.sh
```

Add the following content to the file:

```bash
#!/bin/bash
## Simple script demonstrating the exit command

echo "Script start"
echo "This line will be executed"

## Exit the script
exit

echo "This line will never be executed"
echo "Script end"
```

Save the file by pressing `Ctrl+O`, then `Enter`, and exit nano by pressing `Ctrl+X`.

Now, make the script executable:

```bash
chmod +x simple_exit.sh
```

Run your script:

```bash
./simple_exit.sh
```

You should see the following output:

```
Script start
This line will be executed
```

Notice that the lines after the `exit` command are never executed. The script terminates immediately when it reaches the `exit` command.

The `exit` command is particularly useful when you want to stop execution early based on certain conditions, as you'll see in the next steps.

*This step is checked by the lab.*

## 4. Using Exit Status Codes

Exit status codes are numerical values returned by a command or script to indicate whether it completed successfully. In Linux and Unix-like systems:

- An exit status of `0` indicates success
- A non-zero exit status (1-255) indicates an error or other exceptional condition

Let's create a script that uses different exit status codes based on certain conditions.

First, create a new script file:

```bash
cd ~/project
touch status_codes.sh
```

Open the file with nano:

```bash
nano status_codes.sh
```

Add the following content:

```bash
#!/bin/bash
## Demonstrating exit status codes

## Check if a filename was provided as an argument
if [ $# -eq 0 ]; then
  echo "Error: No filename provided"
  echo "Usage: $0 <filename>"
  # Exit with status 1 (general error)
  exit 1
fi

filename=$1

## Check if the file exists
if [ ! -f "$filename" ]; then
  echo "Error: File '$filename' not found"
  # Exit with status 2 (file not found)
  exit 2
fi

## Check if the file is readable
if [ ! -r "$filename" ]; then
  echo "Error: File '$filename' is not readable"
  # Exit with status 3 (permission denied)
  exit 3
fi

## If we get here, everything is fine
echo "File '$filename' exists and is readable"
## Exit with status 0 (success)
exit 0
```

Save the file (`Ctrl+O`, `Enter`) and exit nano (`Ctrl+X`).

Make the script executable:

```bash
chmod +x status_codes.sh
```

Now, let's test this script with different scenarios.

First, run the script without any arguments:

```bash
./status_codes.sh
```

You should see:

```
Error: No filename provided
Usage: ./status_codes.sh <filename>
```

The script exited with status code 1. You can check the exit status of the last command using the special variable `$?`:

```bash
echo $?
```

You should see:

```
1
```

Now, let's create a test file and run the script again:

```bash
echo "This is a test file" > testfile.txt
./status_codes.sh testfile.txt
```

You should see:

```
File 'testfile.txt' exists and is readable
```

Check the exit status:

```bash
echo $?
```

You should see:

```
0
```

This indicates that the script completed successfully.

Finally, try with a non-existent file:

```bash
./status_codes.sh nonexistent_file.txt
```

You should see:

```
Error: File 'nonexistent_file.txt' not found
```

Check the exit status:

```bash
echo $?
```

You should see:

```
2
```

This demonstrates how you can use different exit status codes to indicate different types of errors.

*This step is checked by the lab.*

## 5. Using Exit Status in Conditional Execution

In shell scripting, exit status codes are often used to control the flow of command execution. Linux provides two special operators for this purpose:

- `&&` (AND operator): The command after `&&` will only run if the command before it succeeded (exit status 0)
- `||` (OR operator): The command after `||` will only run if the command before it failed (non-zero exit status)

Let's create a script that demonstrates how to use these operators with exit status codes.

Create a new script file:

```bash
cd ~/project
touch conditional_exit.sh
```

Open the file with nano:

```bash
nano conditional_exit.sh
```

Add the following content:

```bash
#!/bin/bash
## Demonstrating conditional execution using exit status

echo "Starting conditional execution test"

## Create a test directory
mkdir -p test_dir && echo "Directory created successfully" || echo "Failed to create directory"

## Try to create it again (this should "fail" since it already exists)
mkdir test_dir && echo "Directory created successfully" || echo "Failed to create directory"

## Check if a file exists and create it if it doesn't
[ -f test_file.txt ] && echo "File exists" || (echo "Creating file" && touch test_file.txt)

## Check again - now the file should exist
[ -f test_file.txt ] && echo "File exists" || echo "File doesn't exist"

## Example of using exit status with functions
check_number() {
  if [ $1 -gt 10 ]; then
    echo "Number is greater than 10"
    return 0 # Success
  else
    echo "Number is less than or equal to 10"
    return 1 # Failure
  fi
}

## Test the function with different values
check_number 5 && echo "Success case" || echo "Failure case"
check_number 15 && echo "Success case" || echo "Failure case"

echo "Test completed"
```

Save the file (`Ctrl+O`, `Enter`) and exit nano (`Ctrl+X`).

Make the script executable:

```bash
chmod +x conditional_exit.sh
```

Run the script:

```bash
./conditional_exit.sh
```

You should see output similar to this:

```
Starting conditional execution test
Directory created successfully
Failed to create directory
Creating file
File exists
Number is less than or equal to 10
Failure case
Number is greater than 10
Success case
Test completed
```

Let's examine what happened:

1. The first `mkdir -p test_dir` succeeded, so "Directory created successfully" was printed.
2. The second `mkdir test_dir` failed (since the directory already existed), so "Failed to create directory" was printed.
3. The file check `[ -f test_file.txt ]` initially failed, so the file was created.
4. The second file check succeeded because the file now exists.
5. The `check_number` function returns success (0) for numbers > 10 and failure (1) otherwise.
   - With input 5, it returned 1 (failure), so "Failure case" was printed.
   - With input 15, it returned 0 (success), so "Success case" was printed.

This demonstrates how exit status codes can be used with conditional operators to create more sophisticated control flows in your scripts.

*This step is checked by the lab.*

## 6. Summary

In this lab, you have learned the essential concepts of the `exit` command in Linux shell scripting:

1. The `exit` command terminates script execution immediately, preventing any subsequent code from running.

2. Exit status codes provide a standardized way for scripts to communicate their completion status:
   - Exit status 0 indicates successful execution
   - Non-zero exit statuses (1-255) indicate various error conditions

3. You can check the exit status of the last command using the special variable `$?`.

4. Exit status codes can be used with conditional operators (`&&` and `||`) to control script flow based on command success or failure.

These concepts are fundamental to creating robust shell scripts that handle errors gracefully and communicate their status effectively to other programs. By properly using exit commands and status codes, you ensure your scripts are reliable, maintainable, and play well with other components in a Linux system.

Some best practices to remember:

- Always provide appropriate exit status codes for your scripts
- Use descriptive error messages along with specific exit codes
- Document the meaning of different exit codes your script might return
- Use conditional execution (`&&` and `||`) to create more concise scripts

With these skills, you can now write more professional and reliable shell scripts for a wide range of system administration and automation tasks.

