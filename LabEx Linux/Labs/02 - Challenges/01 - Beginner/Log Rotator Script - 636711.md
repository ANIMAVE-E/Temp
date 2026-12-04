# Log Rotator Script

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Glob Patterns, Output Redirection, Archive Operations, Directory Listing, Data Compression, File Removal |
| Lab page | [https://labex.io/labs/log-rotator-script-636711](https://labex.io/labs/log-rotator-script-636711) |

> In this challenge, you will role-play as a DevOps Engineer to build a robust log management script. You will use functions, arrays, string manipulation, and trap to create a professional-grade automation tool.

## Steps

1. Introduction
2. Implement Automatic Cleanup *(checked)*
3. Create the Archiving Function *(checked)*
4. Define the List of Logs *(checked)*
5. Process the Logs *(checked)*
6. Summary

---

## 1. Introduction

You have joined the DevOps team as a Site Reliability Engineer (SRE). Your Team Lead has identified a critical gap in the server management workflow: application logs are not being backed up consistently, and previous manual attempts have left a trail of temporary files cluttering the system.

Your goal is to build a robust Bash tool named `log_manager.sh` to professionalize this process. This script will automatically back up specific log files using a new naming convention and record the completed backups in a persistent report. Crucially, it must adhere to "clean coding" practices by automatically cleaning up temporary working files, even if the script is interrupted.

This challenge will test your ability to combine:

- **Traps** for error handling.
- **Functions** for modular logic.
- **String Manipulation** for dynamic naming.
- **Arrays** for managing lists of files.

## 2. Implement Automatic Cleanup

A professional script should clean up temporary working files without deleting useful output. The final backup report must remain available after the script exits, so you will use a separate temporary file for this exercise. Your first task is to ensure that temporary file is deleted when the script exits, regardless of whether it finishes successfully or crashes. This is done using a `trap`.

### Tasks

1. **Create the Script**: Create a new file named `log_manager.sh` in the `~/project` directory.
2. **Make it Executable**: Set the correct permissions to allow the script to run.
3. **Define Global Variables**: Define `REPORT_FILE` as `report.txt` for the persistent backup report and `TEMP_FILE` as `log_manager.tmp` for temporary working data.
4. **Create a Cleanup Function**: Write a function named `cleanup` that prints a message (e.g., "Cleaning up...") and deletes the file specified by `TEMP_FILE`.
5. **Set a Trap**: Use the `trap` command to ensure the `cleanup` function is executed automatically when the script receives the `EXIT` signal.

### Requirements

- The script must be executable.
- Define `REPORT_FILE="report.txt"`.
- Define `TEMP_FILE="log_manager.tmp"`.
- The `cleanup` function must remove `$TEMP_FILE` without removing `$REPORT_FILE`.
- The `trap` must catch the `EXIT` signal and call `cleanup`.
- Create the script at `~/project/log_manager.sh`.

### Examples

Run the script. Since it doesn't do much yet, you will mostly see the cleanup message.

```bash
./log_manager.sh
```

**Expected Output:**

```plaintext
Cleaning up...
```

### Hints

<details>
<summary>Hint: Trap Syntax</summary>

`trap function_name SIGNAL` tells Bash to run `function_name` when `SIGNAL` occurs. `EXIT` is a pseudo-signal that covers any script termination (both successful and error).

</details>

<details>
<summary>Hint: Cleanup Logic</summary>

Use `rm -f "$TEMP_FILE"` to avoid warnings if the temporary file doesn't exist. Keep `REPORT_FILE` separate because later steps use it as a durable record of completed backups.

</details>

*This step is checked by the lab.*

## 3. Create the Archiving Function

To keep the main logic clean, we need a dedicated tool to handle the archiving process. This function will take a log file, generate a backup name, and copy the content.

### Tasks

1. **Define Function**: Add a function named `archive_log` to your script.
2. **Local Variables**: Inside the function, use the `local` keyword to capture the first argument as `file_path`.
3. **String Substitution**: Define another `local` variable named `new_name`. Use string manipulation syntax to derive this name from `file_path` by replacing the extension `.log` with `.backup`.
4. **Perform Backup**: If the file exists, copy (`cp`) it to the `new_name` location.
5. **Log Activity**: Append a success message (e.g., "Backed up: app1.log") to `REPORT_FILE`.

### Requirements

- Function name: `archive_log`.
- Use `local` variables for scope safety.
- Use pattern substitution `${var/pattern/replacement}`.
- Append log messages to `$REPORT_FILE`.
- The backup filename must be derived from the original `.log` filename by replacing `.log` with `.backup`.

### Examples

*(Note: You cannot run this function directly from the command line yet. Use the solution verification to check your code).*

### Hints

<details>
<summary>Hint: String Replacement</summary>

The syntax `${variable/find/replace}` replaces the first occurrence of `find` with `replace`.

Example:

```bash
file="data.txt"
echo ${file/.txt/.bak} # Outputs: data.bak
```

</details>

<details>
<summary>Hint: Local Scope</summary>

Always use `local var_name` inside functions to prevent overwriting global variables or leaking data.

</details>

*This step is checked by the lab.*

## 4. Define the List of Logs

Hardcoding file names directly into commands is brittle. If the list of logs changes, you want to update it in one central place. We will use a Bash Array to store the list of files to process.

### Tasks

1. **Define Array**: Create a global array named `LOG_FILES` at the top of your script.
2. **Add Targets**: Populate the array with the absolute paths of the logs created during the setup:
    - `/home/labex/project/logs/app1.log`
    - `/home/labex/project/logs/db.log`
    - `/home/labex/project/logs/auth.log`

### Requirements

- Variable name: `LOG_FILES`.
- It must be an array (using round parentheses `()`).
- Include the three specified paths.

### Examples

A Bash array that stores file paths looks like this:

```bash
FILES=(
  "/var/log/app.log"
  "/var/log/db.log"
)
```

### Hints

<details>
<summary>Hint: Array Syntax</summary>

Bash arrays are defined using `variable=( "item1" "item2" )`. Spacing inside the parentheses is important.

```bash
MY_LIST=(
  "/path/to/one"
  "/path/to/two"
)
```

</details>

*This step is checked by the lab.*

## 5. Process the Logs

Now we perform the final orchestration: iterating through our target list and applying the archive function to each item.

### Tasks

1. **Iterate**: Write a `for` loop at the bottom of the script that iterates through every item in the `LOG_FILES` array.
2. **Validate**: Inside the loop, check if the file actually exists (`-f` test).
3. **Process**: If it exists, call `archive_log` with the file.
4. **Feedback**: If it does *not* exist, print a warning message (e.g., "File not found: /home/labex/project/logs/nonexistent.log").
5. **Verify Results**: Run the script and check that `.backup` files have been created in `~/project/logs/`.

### Requirements

- Use a `for` loop to iterate `"${LOG_FILES[@]}"`.
- Integrate the persistence check and function call.
- Run the script to verify functionality.

### Examples

Run the script:

```bash
./log_manager.sh
```

**Expected Result:**

Check the `logs` directory. It should contain the original logs plus the new backup files.

```bash
ls ~/project/logs/*.backup
```

Output:

```plaintext
app1.backup  auth.backup  db.backup
```

### Hints

<details>
<summary>Hint: Looping Arrays</summary>

The syntax to get all elements of an array is `"${ARRAY_NAME[@]}"`.

```bash
for item in "${ARRAY_NAME[@]}"; do
  # do something with "$item"
done
```

</details>

*This step is checked by the lab.*

## 6. Summary

Congratulations! You have successfully built a production-ready **Log Manager**.

In this challenge, you simulated a real-world DevOps task: automating a maintenance workflow while adhering to safety and quality standards. You practiced:

- **Reliability**: Using `trap` to remove temporary working data while preserving useful output, even if errors occur.
- **Modularity**: Encapsulating logic in functions with `local` variables to prevent conflicts.
- **Automation**: Using Arrays and String Manipulation to handle multiple files efficiently.

These are the core skills that differentiate a basic scripter from a true **DevOps Engineer**.

