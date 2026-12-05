# Routine Task Automation

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Conditional Branching, User Accounts, Elevated Privileges, Parameter Expansion, Script Arguments, Input Validation, Permission Modification, Standard Streams, Error Handling, Directory Creation, File Ownership, Output Redirection, Time Synchronization, Command Substitution |
| Lab page | [https://labex.io/labs/routine-task-automation-636709](https://labex.io/labs/routine-task-automation-636709) |

> In this challenge, you will automate the user onboarding process by creating a Bash script that handles user creation, directory setup, and logging.

## Steps

1. Introduction
2. Script Initialization and Input Validation *(checked)*
3. Pre-flight Logic: Check User Existence *(checked)*
4. Core Task: Provisioning the Account *(checked)*
5. Environment Setup: The 'Work' Directory *(checked)*
6. Audit Compliance: Logging *(checked)*
7. Summary

---

## 1. Introduction

You are a Junior DevOps Engineer at a rapidly growing startup. The engineering team is expanding, and your CTO has noticed that the manual process of onboarding new developers is becoming a bottleneck. Currently, senior admins are wasting time manually creating users, setting up folders, and updating spreadsheets.

To demonstrate your scripting skills and improve team efficiency, you volunteered to automate this workflow. Your task is to build a robust Bash tool named `onboard.sh`. This tool will standardizes how new accounts are created, ensuring every new developer gets the exact same setup and that every action is automatically logged for compliance.

This challenge will test your ability to combine variables, conditional logic, exit codes, and file operations into a cohesive automation script.

## 2. Script Initialization and Input Validation

Your first step is to establish the script's entry point. A robust automation script must be "safe by default," meaning it should not run if it doesn't have the necessary information. In this case, your script cannot function without a target username.

### Tasks

1. **Create the Script File**: Create a new file named `onboard.sh` in the `~/project` directory.
2. **Make it Executable**: specific permissions are needed to run the script.
3. **Check for Arguments**: Add logic to check if the user provided *exactly one* argument (the username).
4. **Handle Missing Arguments**: If the argument is missing, print a usage message (e.g., `Usage: ./onboard.sh <username>`) and exit with a non-zero code (e.g., `exit 1`).
5. **Store and Display Input**: If the argument is present, assign it to a variable named `USER_NAME` and print a confirmation message (e.g., `User to be created: <username>`).

### Requirements

- The script must be executable.
- Validate that exactly one argument is passed.
- If the argument is missing, print a usage message and `exit 1`.
- Store the first argument in a variable named `USER_NAME`.
- Print the username to confirm it was captured.
- Create the script at `~/project/onboard.sh`.

### Examples

Run the script without arguments:

```bash
./onboard.sh
```

**Expected Output:**

```plaintext
Usage: ./onboard.sh <username>
```

Run the script with a username:

```bash
./onboard.sh johndoe
```

**Expected Output:**

```plaintext
User to be created: johndoe
```

### Hints

<details>
<summary>Hint: Checking Argument Count</summary>

Recall that `$#` holds the number of arguments passed to the script. You can compare this value using `-eq` inside an `if` statement.

</details>

<details>
<summary>Hint: Exit Codes</summary>

Using `exit 1` stops the script and signals to the system that an error occurred. This is a best practice for error handling.

</details>

*This step is checked by the lab.*

## 3. Pre-flight Logic: Check User Existence

Automation scripts must be "idempotent" or at least smart enough not to crash if run twice. Before you try to create a user, you must verify if that user already exists on the system. Attempting to create an existing user will cause the `useradd` command to fail and dirty your output.

### Tasks

1. **Check for Existing User**: Use the `id` command to check if the username provided in the argument already exists on the system.
2. **Handle Duplicate Users**: If the user *does* exist, print a warning message (e.g., `User <username> already exists`) and exit the script with an error code.
3. **Silence Output**: Ensure the output of your check command (both standard output and error) is redirected to `/dev/null`.
4. **Confirm Non-Existence**: If the user does not exist, print a message indicating the script is proceeding (e.g., `User <username> does not exist, proceeding...`).

### Requirements

- Use `id` check for the user.
- If the user exists, print a message and exit.
- Silence the output of your check command so it doesn't clutter the terminal (send standard output and error to `/dev/null`).
- Print a confirmation message if the user does not exist.
- Check the username stored in `USER_NAME`, not a hard-coded name.

### Examples

Test with an existing user (e.g., `root`):

```bash
./onboard.sh root
```

**Expected Output:**

```plaintext
User root already exists.
```

Test with a new user:

```bash
./onboard.sh newuser
```

**Expected Output:**

```plaintext
User newuser does not exist, proceeding...
```

### Hints

<details>
<summary>Hint: Silencing Output</summary>

You can redirect both standard output (1) and standard error (2) to `/dev/null` using `&> /dev/null` or `> /dev/null 2>&1`.

</details>

<details>
<summary>Hint: Logic Flow</summary>

`if id "$1" ...; then` means "if the user exists". Ensure your logic correctly handles the "exists" case to exit, and continues otherwise.

</details>

*This step is checked by the lab.*

## 4. Core Task: Provisioning the Account

Now that safety checks are in place, implement the core functionality. You need to create the system user using standard administrative commands.

### Tasks

1. **Execute User Creation**: If the user does *not* exist, proceed to create the account using `sudo useradd`.
2. **Create Home Directory**: Ensure the command includes the flag to automatically create the user's home directory.
3. **Set Default Shell**: Specify `/bin/bash` as the default shell for the new user.
4. **Use Variables**: Ensure you use the `USER_NAME` variable you defined earlier.
5. **Add Feedback**: Print messages indicating when user creation starts and finishes (e.g., "Creating user..." and "User created successfully.").

### Requirements

- Use `sudo useradd`.
- Include the flag to create a home directory (`-m`).
- Include the flag to set the shell to bash (`-s /bin/bash`).
- Use the username variable you defined earlier.
- Print status messages.

### Examples

Run the script to create a new user `developer1`:

```bash
./onboard.sh developer1
```

**Expected Output:**

```plaintext
Creating user developer1...
User developer1 created successfully.
```

Verify the user was created:

```bash
id developer1
```

**Expected Output:**

```plaintext
uid=...(developer1) gid=...(developer1) groups=...(developer1)
```

### Hints

<details>
<summary>Hint: Useradd Flags</summary>

The command structure is `sudo useradd -m -s /bin/bash <username>`. Ensure you replace `<username>` with your variable (e.g., `$USER_NAME`).

</details>

*This step is checked by the lab.*

## 5. Environment Setup: The 'Work' Directory

A raw user account isn't enough. The development team convention mandates that every engineer has a dedicated `work` folder directly inside their home directory to organize code repositories.

### Tasks

1. **Create Directory**: Use `sudo mkdir` to create a `work` directory inside the new user's home folder (e.g., `/home/<username>/work`).
2. **Fix Ownership**: Since the directory was created with `sudo` (making it owned by root), use `sudo chown` to change the ownership of this new directory to the new user and their group.
3. **Add Feedback**: Print messages indicating the directory setup (e.g., "Setting up work directory..." and "User setup complete.").

### Requirements

- Create the directory using `mkdir`.
- The path must be dynamic: `/home/$USER_NAME/work`.
- Change ownership using `chown` to `$USER_NAME:$USER_NAME`.
- Print status messages.

### Examples

Run the script with a new user `developer2`:

```bash
./onboard.sh developer2
```

**Expected Output:**

```plaintext
Creating user developer2...
Setting up work directory...
User setup complete.
```

Verify the directory and ownership:

```bash
sudo ls -ld /home/developer2/work
```

**Expected Output:**

```plaintext
drwxr-xr-x 2 developer2 developer2 ... /home/developer2/work
```

### Hints

<details>
<summary>Hint: Permission Fixes</summary>

After `sudo mkdir ...`, the folder belongs to root. Immediately run `sudo chown $USER_NAME:$USER_NAME /home/$USER_NAME/work` to assign it to the new user.

</details>

*This step is checked by the lab.*

## 6. Audit Compliance: Logging

The security team requires an audit trail for all account creations. Your final task is to ensure that every successful execution of your script leaves a permanent record.

### Tasks

1. **Define Log File**: Identify the log file location as `~/project/onboard.log`.
2. **Append Log Entry**: at the end of the script, append a new line to this file.
3. **Format Log Message**: The log entry should include the current timestamp (using `date`) and a confirmation message (e.g., `User <username> created.`).

### Requirements

- Target file: `~/project/onboard.log`.
- Use the append operator `>>` (not `>`).
- Format: `[Tue Oct 24 10:00:00 UTC 2023] User <username> created.`

### Examples

Run the script with a new user `developer3`:

```bash
./onboard.sh developer3
```

**Expected Output:**

```plaintext
Creating user developer3...
Setting up work directory...
User setup complete.
```

Verify the log entry:

```bash
cat /home/labex/project/onboard.log
```

**Expected Output:**

```plaintext
[Sat Jan  3 16:38:35 CST 2026] User developer3 created.
```

**Note:** The date and time will match when you ran the script.

### Hints

<details>
<summary>Hint: Generating Timestamps</summary>

You can insert the output of a command into a string using `$(command)`. For example: `echo "Current time is $(date)"`.

</details>

*This step is checked by the lab.*

## 7. Summary

Congratulations! You have successfully built a production-ready automation tool.

In this challenge, you simulated a real-world DevOps task: taking a manual, error-prone process and turning it into a reliable, one-command solution. You practiced:

- **Input Validation:** Preventing the script from running blindly with missing info.
- **Idempotency Checks:** Verifying state (does the user exist?) before acting.
- **System Provisioning:** Automating admin commands (`useradd`, `mkdir`, `chown`).
- **Audit Logging:** Maintaining records for compliance.

These patterns—Validate, Check, Act, Log—are the pillars of robust system automation scripting.

