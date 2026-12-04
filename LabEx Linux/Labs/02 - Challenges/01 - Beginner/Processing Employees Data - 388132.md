# Processing Employees Data

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | Linux Commands Practice Online |
| Skills | Text Field Extraction, Text Sorting, Command Pipelines, Output Redirection |
| Lab page | [https://labex.io/labs/linux-processing-employees-data-388132](https://labex.io/labs/linux-processing-employees-data-388132) |

> Learn the powerful Linux command-line utilities 'join' and 'awk' in this hands-on challenge. Learn to combine data from multiple sources, process it efficiently, and create meaningful output for employee data analysis.

## Steps

1. Introduction
2. Combining and Processing Data *(checked)*
3. Summary

---

## 1. Introduction

In the world of Linux command-line utilities, `join` and `awk` are powerful tools that can greatly enhance your data processing capabilities. This challenge will test your ability to use these commands effectively to process and combine data from multiple sources, dealing with a substantial dataset that requires automation.

## 2. Combining and Processing Data

### Tasks

1. Use the `join` command to combine data from two files: `employees.txt` and `departments.txt`.
2. Process the combined data using `awk` to create a formatted output.
3. Create lines in the format `LastName FirstName works in Department` and sort the output alphabetically by the employee's last name.

### Requirements

- All operations must be performed in the `~/project` directory.
- Use the `join` command to combine data from `employees.txt` and `departments.txt`.
- Use `awk` to format the output.
- The final output should be saved in a file named `employee_departments.txt`.
- Each output line must use the format `LastName FirstName works in Department`.
- The output should be sorted alphabetically by the first field, which is the employee's last name.

### Example

Input files (truncated for brevity):

`employees.txt`:

```
1 John Doe
2 Jane Smith
3 Bob Johnson
...
```

`departments.txt`:

```
1 Sales
2 Marketing
3 Engineering
...
```

Expected output in `employee_departments.txt` (truncated for brevity):

```
Allen Barbara works in Marketing
Anderson Emily works in Resources
Bailey Michelle works in Marketing
...
```

In other words, move the last name to the first column before sorting.

*This step is checked by the lab.*

## 3. Summary

In this challenge, you've explored the powerful combination of `join` and `awk` commands in Linux, working with a substantial dataset of 50 employees. By joining data from two separate files, processing it with `awk`, and sorting the results, you've created a formatted output that combines information in a useful way. This exercise demonstrates how these commands can be used to efficiently process and combine data from multiple sources, a common task in data manipulation and system administration. The scale of the data in this challenge emphasizes the importance of using command-line tools for automation, as manual processing would be time-consuming and error-prone.

