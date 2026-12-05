# Automated Health Check Script

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Modules and Imports, Subprocesses, JSON Data, File Reading and Writing, Text Encoding, Disk Usage Analysis, Runtime Environment, Connectivity Testing, Dictionaries, File Objects, Context Managers, Exceptions |
| Lab page | [https://labex.io/labs/automated-health-check-script-636766](https://labex.io/labs/automated-health-check-script-636766) |

> In this challenge, you will act as a DevOps engineer to build a robust Python script that monitors system disk usage and service availability, generating a JSON report.

## Steps

1. Introduction
2. Check Disk Usage *(checked)*
3. Check Web Service *(checked)*
4. Structure Data *(checked)*
5. Save Report *(checked)*
6. Implement Error Handling *(checked)*
7. Summary

---

## 1. Introduction

You are a Junior DevOps Engineer at a fast-growing tech startup. The Site Reliability Engineering (SRE) team is currently overwhelmed with manual server checks every morning. To improve efficiency, your team lead has tasked you with creating a lightweight, automated "Health Check" tool.

This tool needs to run on any server in the fleet, gather vital statistics—specifically disk usage and web server availability—and output a machine-readable report. If you succeed, this script will be deployed across the entire infrastructure to automate monitoring!

Your goal is to write a robust Python script named `health_check.py` that interacts with the Linux system, checks web service connectivity, and handles data serialization.

## 2. Check Disk Usage

Your first mission is to gather system information. The SRE team relies heavily on the `df -h` command to check for full disks, as a full disk can crash the application.

You need to write a Python script that executes this Linux command and captures its output. This will allow us to process the disk usage data programmatically later on.

### Tasks

1. Create or edit the file `~/project/health_check.py`.
2. Import the necessary Python module to run system commands (`subprocess`).
3. Write code to execute the command `df -h`.
4. Capture the command's standard output (`stdout`) into a variable. ensure you decode it to a string.

### Requirements

- The script must be named `health_check.py` and located in `~/project`.
- You must use the `subprocess.run()` function.
- You must capture the output (don't just print it directly to the screen).
- The output must be decoded to a text string (not bytes).

### Examples

If you print the captured variable, it should look like a string containing the disk usage info:

```plaintext
Filesystem      Size  Used Avail Use% Mounted on
overlay         100G   10G   90G  10% /
tmpfs            64M     0   64M   0% /dev
...
```

### Hints

<details>
<summary>Importing the subprocess module</summary>

Use `import subprocess`.

</details>

<details>
<summary>Decoding bytes to string</summary>

Convert bytes to string using `text=True` or `.decode('utf-8')`.

```python
result = subprocess.run(['df', '-h'], capture_output=True, text=True)
output = result.stdout
```

</details>

*This step is checked by the lab.*

## 3. Check Web Service

Now that we have disk stats, the SRE team needs to know if the web server is alive. A simple way to check this is to send an HTTP request to the local server.

You need to extend your script to check if the web service at `http://localhost` is responding with a 200 OK status.

### Tasks

1. Edit `~/project/health_check.py`.
2. Import the module `urllib.request`.
3. Write code that attempts to open the URL `http://localhost` using `urlopen`.
4. Retrieve the HTTP status code (e.g., 200).
5. Determine if the service is "online" (status code is 200) or "offline" (any other code or connection failure).

### Requirements

- You must use the `urllib.request` module.
- The check must target `http://localhost`.
- You should set a timeout (e.g., 1-5 seconds) for the request to avoid hanging.

### Examples

```python
import urllib.request

## ... previous code ...

## Check localhost
response = urllib.request.urlopen("http://localhost", timeout=2)
print(response.getcode())
```

### Hints

<details>
<summary>Using urllib.request.urlopen</summary>

Use `urllib.request.urlopen(url, timeout=5)`.

</details>

<details>
<summary>Getting the HTTP status code</summary>

The response object has a `.getcode()` method that returns the integer status code.

</details>

*This step is checked by the lab.*

## 4. Structure Data

Raw data is messy. The monitoring dashboard that will consume your report expects data in a specific format: JSON (JavaScript Object Notation).

You need to take the disk usage output and the service status you obtained in the previous steps and combine them into a single Python dictionary. Then, you will prepare this dictionary to be converted into a JSON string.

### Tasks

1. Edit `~/project/health_check.py`.
2. Import the `json` module.
3. Create a Python dictionary containing two keys:
   - `disk_usage`: The string output from the `df -h` command.
   - `service_status`: A string indicating if the service is "online" or "offline".

### Requirements

- The script must import the `json` module.
- You must organize the data into a dictionary structure before saving or printing.

### Examples

```python
data = {
    "key1": "value1",
    "key2": 100
}
```

### Hints

<details>
<summary>Selecting the JSON format</summary>

You need a standard data interchange format that is easy for both humans and machines to read. Python has a built-in library for this.

</details>

<details>
<summary>Creating a Python dictionary</summary>

A Python dictionary is defined using curly braces `{}` with key-value pairs. For example: `data = {"key1": value1, "key2": value2}`.

</details>

*This step is checked by the lab.*

## 5. Save Report

Data in memory is lost when the script ends. To make this tool useful, we need to persist the report to a file so other tools can read it.

Your task is to write the JSON-structured data to a file located at `/tmp/health_report.json`.

### Tasks

1. Edit `~/project/health_check.py`.
2. Open the file `/tmp/health_report.json` for writing.
3. Use the `json.dump()` function to write your dictionary to the file.
4. Use indentation (`indent=4`) to make it readable.

### Requirements

- The output file must be exactly `/tmp/health_report.json`.
- The file content must be valid JSON.
- The JSON output should be pretty-printed with an indentation of 4 spaces.

### Examples

```python
import json

data = {"name": "test"}
with open('output.json', 'w') as f:
    json.dump(data, f, indent=4)
```

### Hints

<details>
<summary>Opening file for writing</summary>

When opening a file for writing, ensure you use the correct mode (`'w'`) that allows creating or overwriting content.

</details>

<details>
<summary>Using json.dump</summary>

The `json.dump()` function writes directly to a file object.

</details>

*This step is checked by the lab.*

## 6. Implement Error Handling

Production environments are unpredictable. Commands might fail, or permissions might be denied. A good DevOps tool handles these situations gracefully rather than crashing with a messy traceback.

Your final task is to wrap your logic in `try...except` blocks to handle potential errors.

### Tasks

1. Edit `~/project/health_check.py`.
2. Add `try` and `except` blocks around the critical parts of your code (subprocess execution, network check, file writing).
3. Ensure that if an error occurs, the script handles it (e.g., sets a default value or prints an error) instead of crashing.

### Requirements

- The script must contain exception handling logic.
- The script should still function correctly under normal conditions.

### Examples

```python
try:
    # Risky operation
    result = subprocess.run(...)
except Exception as e:
    print(f"An error occurred: {e}")
```

### Hints

<details>
<summary>Catching specific exceptions</summary>

You can catch specific exceptions like `subprocess.CalledProcessError`, `urllib.error.URLError`, or `IOError`.

</details>

<details>
<summary>Catching general exceptions</summary>

A general `except Exception as e:` block is a catch-all way to prevent crashes if you aren't sure which specific exception to expect.

</details>

*This step is checked by the lab.*

## 7. Summary

Congratulations! You have successfully built a robust automated health check tool.

In this challenge, you learned how to:

- **Execute System Commands**: Used `subprocess` to gather disk usage statistics.
- **Check Service Availability**: Used `urllib.request` to verify web service status.
- **Structure Data**: Created a JSON report for interoperability.
- **Handle Errors**: Implemented `try...except` blocks to make your script production-ready.

This script forms the foundation of many monitoring agents used in real-world DevOps environments. You can now extend it to check memory usage, CPU load, or other critical services!

