# System Report Generator

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Output Redirection, Text Field Extraction, Text Counting, Text Stream Editing, File Viewing, Text Pattern Searching |
| Lab page | [https://labex.io/labs/system-report-generator-636713](https://labex.io/labs/system-report-generator-636713) |

> In this challenge, you will act as a system administrator analyzing web server logs. You'll use sed and awk to clean data, extract status codes, and calculate error rates.

## Steps

1. Introduction
2. Clean Log Data with sed *(checked)*
3. Extract Status Codes with awk *(checked)*
4. Count Error Occurrences *(checked)*
5. Calculate Failure Percentage *(checked)*
6. Generate Final Report *(checked)*
7. Summary

---

## 1. Introduction

As a DevOps Engineer, you are responsible for monitoring monitoring the system health. The monitoring dashboard just warned of an increase in errors.

You have the server logs, but they are messy and filled with unnecessary characters, making them difficult to read.

Your task is to analyze these logs to generate an incident report. You will:

1. **Clean the Data**: Remove unnecessary quotes using `sed`.
2. **Isolate Status Codes**: Extract the Status Codes using `awk`.
3. **Count Failures**: Count the number of "404 Not Found" errors.
4. **Calculate Stats**: Determine the failure rate percentage.

This process simulates a standard log analysis workflow to troubleshoot production issues.

## 2. Clean Log Data with sed

The raw log file `web_server.log` is difficult to process because every field is wrapped in double quotes (`"`). To analyze it efficiently, we first need to strip these quotes.

### Tasks

1. View `web_server.log` to understand the format.
2. Use `sed` to find every `"` and delete it (replace with empty string).
3. Save the clean result to `cleaned.log`.

### Requirements

- **Input**: `~/project/web_server.log`
- **Output**: `~/project/cleaned.log`
- **Tool**: `sed` with substitution (`s///`) and global flag (`g`).
- `cleaned.log` must contain the same log entries without any double quotes.

### Examples

A cleaned line should keep the same fields but remove the quote characters, for example:

```plaintext
2026-01-29 GET /index.html 200
```

### Hints

<details>
<summary>How to delete a character?</summary>

To delete a character, you replace it with an empty string.

Syntax: `sed 's/pattern//g'` (replace "pattern" with nothing globally).

</details>

*This step is checked by the lab.*

## 3. Extract Status Codes with awk

Now that the data is clean, we need to focus on the Status Code to verify the server responses.

In `cleaned.log`, the Status Code (like 200 or 404) is in the **5th Column**.

### Tasks

1. Use `awk` to read `cleaned.log`.
2. Print only the 5th column (`$5`).
3. Save this list of numbers to `status.txt`.

### Requirements

- **Input**: `cleaned.log`
- **Output**: `status.txt` containing only the status codes.

### Examples

After extraction, `status.txt` should contain one status code per line, for example:

```plaintext
200
404
200
```

### Hints

<details>
<summary>How to print a specific column?</summary>

```bash
awk '{print $5}' filename > output.txt
```

</details>

*This step is checked by the lab.*

## 4. Count Error Occurrences

We have the list of codes. Now we need to count how many of them indicate a "Page Not Found" error (404).

### Tasks

1. Search `status.txt` for the text "404".
2. Count how many lines match.
3. Save the **number** (e.g., `2`) to `404_count.txt`.

### Requirements

- **Input**: `status.txt`
- **Output**: `404_count.txt` (This file should contain just the number).
- `404_count.txt` must contain only the total number of `404` entries.

### Examples

If there are two matching lines, the output file should contain:

```plaintext
2
```

### Hints

<details>
<summary>Counting matches</summary>

You can use `grep` with the `-c` count flag: `grep -c "pattern" file > output.txt`

</details>

*This step is checked by the lab.*

## 5. Calculate Failure Percentage

Management requires a failure percentage to assess the severity of the issue. Use the formula: `(Errors / Total Lines) * 100`.

### Tasks

1. Use `awk` to calculate this percentage from `status.txt`.
2. Count the number of 404s.
3. Count the total number of lines (`NR`).
4. Compute and print the result.
5. Save the result to `error_rate.txt`.

### Requirements

- **Input**: `status.txt`
- **Output**: `error_rate.txt` (e.g., containing `25` or `25.0`).

### Examples

If 2 out of 8 requests are `404`, the file could contain:

```plaintext
25
```

### Hints

<details>
<summary>Awk Logic</summary>

```bash
awk '
BEGIN {count=0}
$1 == "404" {count++}
END {print (count/NR)*100}
' status.txt > error_rate.txt
```

</details>

*This step is checked by the lab.*

## 6. Generate Final Report

Finally, you need to format this data into a clean, readable one-line status update.

### Tasks

Create a file `report.txt` containing exactly this sentence (filling in the numbers): `Total: [Total Requests], 404: [404 Count], Rate: [Percentage]%`

For example: `Total: 8, 404: 2, Rate: 25%`

### Requirements

- Use `awk` to calculate and print the values.
- **Do not** use `printf` (it was not covered). Use standard `print`.
- Save the output to `report.txt`.

### Examples

The final report should be a single line such as:

```plaintext
Total: 8, 404: 2, Rate: 25%
```

### Hints

<details>
<summary>How to format with commas?</summary>

In `awk`, you can join text and variables by placing them next to each other (string concatenation).

```bash
print "Total: " NR ", 404: " count ", Rate: " (count/NR)*100 "%"
```

Notice the spaces inside the quotes (e.g., `"Total: "`) to separate the values.

</details>

*This step is checked by the lab.*

## 7. Summary

You have successfully processed and analyzed the server logs.

In this challenge, you mastered:

- **Data Cleaning**: Using `sed` to strip junk syntax.
- **Column Extraction**: Using `awk` to isolate specific data points.
- **Statistical Analysis**: Using `awk` to calculate counts and percentages.
- **Reporting**: Formatting raw numbers into a human-readable summary.

These tools allow you to turn chaos into clarity in seconds.

