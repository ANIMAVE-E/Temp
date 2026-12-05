# AWK Filtering and Logic

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Output Redirection, Text Field Extraction, Text Pattern Searching |
| Lab page | [https://labex.io/labs/awk-filtering-and-logic-636491](https://labex.io/labs/awk-filtering-and-logic-636491) |

> In this lab, you will learn how to use awk to filter text data based on numerical values and string patterns. You will also explore built-in variables like NR and special blocks like BEGIN.

## Steps

1. Introduction
2. Filter by Value *(checked)*
3. Filter by String Pattern *(checked)*
4. Print Line Numbers (NR) *(checked)*
5. Use the BEGIN Block *(checked)*
6. Summary

---

## 1. Introduction

A key feature of `awk` is its ability to filter data. Instead of processing every line in a file, you can tell `awk` to only process lines that meet specific criteria.

This makes `awk` feel like a small programming language rather than just a text command. It can test conditions, use built-in variables, and decide which rows should be included in the result.

That is the core `awk` pattern: pattern, then action. If a line matches the pattern or condition, `awk` runs the associated action. This turns plain text processing into lightweight data programming.

In this lab, you will learn how to:

1. **Filter by Values**: Select rows where a numeric column meets a condition (e.g., Score > 100).
2. **Filter by Strings**: Select rows where a column contains a specific word pattern.
3. **Use Built-in Variables**: Use `NR` to track line numbers.
4. **Use Special Blocks**: Use `BEGIN` to perform actions before processing the file (like printing headers).

## 2. Filter by Value

Let's start by filtering rows based on a numerical condition. We want to list all students who achieved a score greater than 100.

Check the `data.txt` file first:

```bash
cat data.txt
```

We can see that the **Score** is in the 3rd column (`$3`).

The logic is: `Skip the header row, then print the entire line ($0) when the value in column 3 is greater than 100.`

Because `data.txt` starts with a header row, we should explicitly skip the first record with `NR > 1`. This keeps the comparison focused on numeric data rows instead of testing the text `Score` against `100`.

Run the following command:

```bash
awk 'NR > 1 && $3 > 100 {print $0}' data.txt > high_scores.txt
```

Now inspect the output:

```bash
cat high_scores.txt
```

You should see only the rows for Alice, Charlie, and Eve. Bob (85) and the others are excluded.

The header line (`ID Name Score Status`) is also excluded because `NR > 1` skips the first line before the score comparison runs.

*This step is checked by the lab.*

## 3. Filter by String Pattern

Now let's filter the file to find problems. We want to extract only the rows where the status indicates an "Error".

In `awk`, we can search for a string pattern by enclosing it in slashes `/.../`. This checks the entire line for a match.

This is different from comparing a specific field. A pattern like `/Error/` asks whether the current record contains that text anywhere. It is a quick way to filter lines by keyword before you need more detailed logic.

Run the following command:

```bash
awk '/Error/ {print $0}' data.txt > errors.txt
```

Check the results:

```bash
cat errors.txt
```

You should see Charlie, Eve, and Frank. This technique is incredibly useful for scanning log files for keywords like "Failed", "Warning", or "Error".

*This step is checked by the lab.*

## 4. Print Line Numbers (NR)

`awk` keeps track of the number of records (lines) it has processed in a built-in variable called `NR` (Number of Records).

Built-in variables like `NR` are part of what makes `awk` feel like a language rather than a simple formatter. They expose useful metadata about the current record while the file is being processed.

We can use `NR` to add line numbers to our output.

Run this command to print the line number followed by the full line content:

```bash
awk '{print NR, $0}' data.txt > numbered.txt
```

Check the numbered list:

```bash
cat numbered.txt
```

Output should look like: `1 ID Name...`
`2 1 Alice...`
`3 2 Bob...`

Each line is now prefixed with its line number.

*This step is checked by the lab.*

## 5. Use the BEGIN Block

Sometimes you want to perform an action *before* `awk` starts reading the file lines—for example, to print a custom report header.

`awk` provides a special `BEGIN` block for this purpose. Code inside `BEGIN { ... }` runs exactly once, before the first line is read.

Let's verify this by adding a "Report" title to our output:

```bash
awk 'BEGIN {print "--- User Status Report ---"} {print $0}' data.txt > report.txt
```

**How it works**:

1. **BEGIN**: `awk` executes the `print "..."` statement first.
2. **Main Loop**: Then, it iterates through `data.txt` line by line, executing `{print $0}` for each one.

`BEGIN` is the "before processing" phase of an `awk` program. Later you will also see `END`, which runs after all input has been processed. Together, these blocks let `awk` handle setup, per-line work, and final reporting.

Check the final report:

```bash
cat report.txt
```

It should start with `--- User Status Report ---` followed by the file content.

*This step is checked by the lab.*

## 6. Summary

In this lab, you learned how to use logic patterns in `awk`:

1. **Value Filtering**: Using conditions like `NR > 1 && $3 > 100` to select specific rows while skipping the header.
2. **String Matching**: Using patterns like `/Error/` to filter based on text content.
3. **Record Counting (`NR`)**: Using the built-in variable to track line numbers.
4. **BEGIN Block**: executing code before file processing begins, useful for initialization or headers.

These features make `awk` a complete programmable text processing language, not just a simple column extractor.

