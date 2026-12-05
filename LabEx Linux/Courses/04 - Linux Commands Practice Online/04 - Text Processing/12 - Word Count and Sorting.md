# Word Count and Sorting

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | Linux Commands Practice Online |
| Skills | Output Redirection, Text Counting, Text Sorting, Input Redirection, Text Field Extraction, Text Deduplication, Command Pipelines, Glob Patterns, File Viewing |
| Lab page | [https://labex.io/labs/linux-word-count-and-sorting-388125](https://labex.io/labs/linux-word-count-and-sorting-388125) |

> Learn the essential Linux text processing tools wc (word count) and sort in this hands-on challenge. Learn to count lines, words, and characters, find frequent patterns, and sort data efficiently for various text analysis tasks.

## Steps

1. Introduction
2. Counting Lines with wc *(checked)*
3. Finding Frequent Patterns with sort and uniq *(checked)*
4. Counting Words Across Multiple Files *(checked)*
5. Sorting Numerical Data *(checked)*
6. Summary

---

## 1. Introduction

In the realm of text processing and data analysis, the `wc` (word count) and `sort` commands are indispensable tools in a Linux user's toolkit. These commands enable efficient analysis and organization of text data, which is crucial when working with log files, datasets, or any text-based information. This challenge will test your ability to apply these commands to analyze and manipulate various text files, simulating real-world scenarios encountered by system administrators and data analysts.

## 2. Counting Lines with wc

In this step, you'll learn to use the `wc` (word count) command to count lines in a file. The `wc` command is one of the most fundamental text processing tools in Linux.

### Objective

Count the number of lines in the access log file and save the result to a text file.

### Background

The `wc` command can count lines (`-l`), words (`-w`), and characters (`-c`) in files. When analyzing log files, counting lines is often the first step to understand the volume of data you're working with.

### Task

Count the number of lines in the file `/home/labex/project/access.log` and save the result to `task1_output.txt`.

### Requirements

1. Navigate to the `/home/labex/project/` directory
2. Use the `wc` command with the appropriate option to count lines
3. Save only the number (not the filename) to `task1_output.txt`
4. Do not modify the original `access.log` file

### Hints

- The `wc -l` command counts lines in a file
- Use input redirection (`<`) to avoid showing the filename in output
- Use output redirection (`>`) to save the result to a file

### Expected Output

Your `task1_output.txt` should contain a single number:

```bash
$ cat task1_output.txt
1562
```

Note: The actual number may differ due to random data generation.

*This step is checked by the lab.*

## 3. Finding Frequent Patterns with sort and uniq

In this step, you'll learn to combine multiple commands using pipes to analyze patterns in log data. This is a common task in system administration and data analysis.

### Objective

Find the top 5 most frequent IP addresses in the access log file.

### Background

Log analysis often involves finding patterns and frequencies. By combining `cut`, `sort`, `uniq`, and other commands, you can extract meaningful insights from text data. This technique is valuable for identifying traffic patterns, detecting anomalies, or understanding user behavior.

### Task

Find the top 5 most frequent IP addresses in `/home/labex/project/access.log` and save only the IP addresses (without counts) to `task2_output.txt`.

### Requirements

1. Work in the `/home/labex/project/` directory
2. Extract IP addresses from the first field of the log file
3. Count the frequency of each IP address
4. Sort by frequency in descending order
5. Take the top 5 results
6. Save only the IP addresses (not the counts) to `task2_output.txt`

### Hints

- Use `cut -d' ' -f1` to extract the first field (IP addresses)
- Use `sort` to group identical items together
- Use `uniq -c` to count occurrences
- Use `sort -rn` to sort numerically in reverse (descending) order
- Use `head -n 5` to get the top 5 results
- Use `awk '{print $2}'` to extract only the IP addresses from the count output

### Expected Output

Your `task2_output.txt` should contain 5 IP addresses:

```bash
$ cat task2_output.txt
255.1.2.3
255.4.2.9
255.4.1.9
255.4.1.1
255.1.4.5
```

Note: The actual IP addresses may differ due to random data generation.

*This step is checked by the lab.*

## 4. Counting Words Across Multiple Files

In this step, you'll learn to use the `wc` command with wildcards to process multiple files simultaneously.

### Objective

Count the total number of words in all text files within a directory.

### Background

When working with multiple files, you often need to aggregate data across all files. The `wc` command can process multiple files at once and provide totals, which is useful for analyzing document collections, code bases, or data sets.

### Task

Count the total number of words in all `.txt` files in the `/home/labex/project/documents/` directory and save only the total count to `task3_output.txt`.

### Requirements

1. Work in the `/home/labex/project/` directory
2. Use the `wc` command to count words in all `.txt` files in the `documents/` subdirectory
3. Extract only the total number (not the word "total")
4. Save the result to `task3_output.txt`

### Hints

- Use `wc -w` to count words
- Use `documents/*.txt` to target all `.txt` files in the documents directory
- When `wc` processes multiple files, it shows a "total" line at the end
- Use `tail -n 1` to get the last line (total)
- Use `awk '{print $1}'` to extract only the number from the total line

### Expected Output

Your `task3_output.txt` should contain a single number:

```bash
$ cat task3_output.txt
526
```

Note: The actual number may differ due to random data generation.

*This step is checked by the lab.*

## 5. Sorting Numerical Data

In this final step, you'll learn to sort numerical data and extract the top values, which is essential for data analysis and reporting.

### Objective

Sort numerical data in descending order and extract the highest values.

### Background

Sorting is a fundamental operation in data processing. When dealing with numerical data, you often need to find the highest or lowest values. The `sort` command with numerical sorting options makes this task straightforward.

### Task

Sort the content of `/home/labex/project/numbers.txt` in descending order and save the top 10 numbers to `task4_output.txt`.

### Requirements

1. Work in the `/home/labex/project/` directory
2. Sort the numbers in `numbers.txt` in descending (highest to lowest) order
3. Take only the top 10 numbers
4. Save the results to `task4_output.txt`

### Hints

- Use `sort -nr` for numerical sorting in reverse (descending) order
  - `-n` treats the content as numbers (not text)
  - `-r` reverses the order (descending instead of ascending)
- Use `head -n 10` to get the first 10 lines (top 10 numbers)

### Expected Output

Your `task4_output.txt` should contain 10 numbers in descending order:

```bash
$ cat task4_output.txt
997
994
994
993
992
992
990
989
989
985
```

Note: The actual numbers may differ due to random data generation.

*This step is checked by the lab.*

## 6. Summary

In this challenge, you have applied various `wc` and `sort` techniques to analyze and manipulate text files:

1. Counting lines in a file
2. Finding and sorting frequent occurrences
3. Counting words across multiple files
4. Sorting numerical data

These skills are essential for data analysis, log processing, and general text manipulation in Linux environments. The ability to quickly extract, count, and sort information from text files is crucial for system administrators, data analysts, and anyone working with large volumes of text-based data.

