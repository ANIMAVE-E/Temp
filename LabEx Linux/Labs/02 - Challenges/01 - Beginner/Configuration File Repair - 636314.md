# Configuration File Repair

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Terminal File Editing, File Viewing, Text Pattern Searching, Standard Streams |
| Lab page | [https://labex.io/labs/linux-configuration-file-repair-636314](https://labex.io/labs/linux-configuration-file-repair-636314) |

> In this challenge, you will act as a system administrator to locate a misconfigured file, increase the timeout setting, and enable logging to stabilize a critical service.

## Steps

1. Introduction
2. Verify Current Config *(checked)*
3. Open Configuration File *(checked)*
4. Update Timeout *(checked)*
5. Enable Logging *(checked)*
6. Verify Changes *(checked)*
7. Summary

---

## 1. Introduction

You have just started your shift as a Junior System Administrator. Suddenly, a critical background service starts failing.

The senior administrator left a note: "The service keeps crashing because the connection timeout is too short (currently 5s). Change `TIMEOUT` to 30s in `server/config/app.conf`. Also, enable logging."

Your mission:

1. **Confirm current settings**.
2. **Increase timeout** to prevent crashes.
3. **Enable logging** for debugging.

Time is ticking!

## 2. Verify Current Config

First, verify the current settings before making changes.

### Tasks

1. **Search**: Find the line containing "TIMEOUT" inside `server/config/app.conf`.
2. **Verify**: Confirm the value is currently `5`.

### Requirements

- Use `grep` to search `server/config/app.conf`.
- The output must show the `TIMEOUT` line so you can confirm the current value is `5`.

### Examples

To find "PORT":

```bash
grep "PORT" server/config/app.conf
```

### Hints

<details>
<summary>Hint: Command Name</summary>

Use the text-search tool introduced in the labs. It should display the line that contains the key name you are investigating.

</details>

*This step is checked by the lab.*

## 3. Open Configuration File

Now, fix the file. Use a text editor like **nano** or **vim**.

### Tasks

1. **Open Editor**: Open `server/config/app.conf` for editing.

### Requirements

- Open `server/config/app.conf` in `nano`, `vim`, or `vi`.
- Open the actual file for editing, not a copy or a different path.

### Examples

To open `notes.txt`:

```bash
nano notes.txt
```

### Hints

<details>
<summary>Hint: Editors</summary>

Use a terminal editor that can modify a plain-text configuration file in place. The beginner-friendly option from the labs is acceptable here.

</details>

*This step is checked by the lab.*

## 4. Update Timeout

Change the timeout value from 5 to 30.

### Tasks

1. **Find**: Locate the line starting with `TIMEOUT`.
2. **Edit**: Change `5` to `30`.
3. **Save**: Save the file.

### Requirements

- Change only the `TIMEOUT` setting.
- After saving, the line in `server/config/app.conf` must read exactly `TIMEOUT=30`.

### Examples

If a file contains:

```ini
RETRIES=2
```

and you are asked to increase it, you would edit only the value on that line and save the file.

### Hints

<details>
<summary>Hint: Nano Saving</summary>

Move to the line that starts with `TIMEOUT=`, replace only the numeric value, then save the file before leaving the editor.

</details>

*This step is checked by the lab.*

## 5. Enable Logging

Enable logging for future debugging.

### Tasks

1. **Navigate**: Go to the bottom of the file.
2. **Add**: Add a new line `ENABLE_LOGGING=yes`.
3. **Save & Exit**: Save and close the editor.

### Requirements

- Add a new line to `server/config/app.conf`.
- The new line must read exactly `ENABLE_LOGGING=yes`.

### Examples

```ini
DEBUG_MODE=true
```

### Hints

<details>
<summary>Hint: New Line</summary>

Add a brand-new key/value line instead of modifying one of the existing settings.

</details>

*This step is checked by the lab.*

## 6. Verify Changes

Double-check your work.

### Tasks

1. **Display**: Print the full content of `server/config/app.conf`.
2. **Verify**: Ensure `TIMEOUT` is 30 and `ENABLE_LOGGING` is present.

### Requirements

- Use `cat` to print `server/config/app.conf` to the terminal.
- The displayed file content must include both `TIMEOUT=30` and `ENABLE_LOGGING=yes`.

### Examples

```bash
cat filename.txt
```

### Hints

<details>
<summary>Hint: Command Name</summary>

Use the simple command that prints a file to standard output so you can inspect the final result from top to bottom.

</details>

*This step is checked by the lab.*

## 7. Summary

Congratulations! You have repaired the service configuration.

In this challenge, you demonstrated essential skills:

1. **Diagnose**: Using `grep` to check settings.
2. **Edit**: Using `nano` or `vim` to modify files.
3. **Verify**: Using `cat` to confirm changes.

These are the bread-and-butter skills of system administration.

