# Linux File Joining

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Text Field Extraction, File Viewing, Text Stream Editing, Command Help |
| Lab page | [https://labex.io/labs/linux-linux-file-joining-271313](https://labex.io/labs/linux-linux-file-joining-271313) |

> In this lab, you will learn how to use the `join` command in Linux to combine data from two files based on a common field. You'll explore different options to merge data, handle field separators, and understand file joining principles. This is valuable for data processing and analysis.

## Steps

1. Introduction
2. Understanding the Basic Join Command *(checked)*
3. Joining Files with Different Field Separators *(checked)*
4. Advanced Join Options *(checked)*
5. Summary

---

## 1. Introduction

This lab introduces you to the `join` command in Linux, a powerful utility that allows you to combine data from two files based on a common field. Similar to joining tables in a database, this command is particularly useful for data processing and analysis tasks in Linux environments.

Throughout this lab, you will learn how to use the `join` command with different options to merge data from separate files, handle different field separators, and understand the basic principles of file joining operations in Linux. These skills will prove valuable when working with structured data in text files, a common task in system administration and data analysis.

## 2. Understanding the Basic Join Command

In this step, you will learn the basic syntax and usage of the `join` command. The `join` command in Linux combines lines from two files based on a common field, similar to joining tables in a database.

Let's create two sample files to work with. We'll create files containing weather data - specifically dates of storm events and their corresponding wind directions.

First, create a file called `storms.txt` with storm IDs and dates:

```bash
echo -e "1:2023-04-01\n2:2023-04-15\n3:2023-05-02" > ~/project/storms.txt
```

Now, create another file called `winds.txt` with storm IDs and wind directions:

```bash
echo -e "1:NW\n2:SE\n3:NE" > ~/project/winds.txt
```

Let's examine the contents of these files to understand their structure:

```bash
cat ~/project/storms.txt
```

You should see the following output:

```
1:2023-04-01
2:2023-04-15
3:2023-05-02
```

Now, let's look at the winds file:

```bash
cat ~/project/winds.txt
```

You should see the following output:

```
1:NW
2:SE
3:NE
```

Notice that both files have a common first field (the storm ID) that can be used to join them. Now, let's use the `join` command to combine these files based on this common field:

```bash
join -t: ~/project/storms.txt ~/project/winds.txt
```

The `-t:` option tells the `join` command that the field separator in both files is a colon (:). By default, `join` looks for the common field in the first column of each file.

You should see the following output:

```
1:2023-04-01:NW
2:2023-04-15:SE
3:2023-05-02:NE
```

This output shows the joined data from both files. Each line contains:

- The storm ID (the common field)
- The date (from the first file)
- The wind direction (from the second file)

The `join` command matched the lines with the same storm ID and combined them into single lines in the output.

*This step is checked by the lab.*

## 3. Joining Files with Different Field Separators

In real-world scenarios, you often encounter files that use different characters as field separators. This step shows you how to join such files using the `join` command with additional text processing.

Let's create two files with different field separators:

First, create a file called `storms_dash.txt` with storm IDs and dates, using a dash (-) as the separator:

```bash
echo -e "1-2023-04-10\n2-2023-04-20\n3-2023-05-05" > ~/project/storms_dash.txt
```

Next, create another file called `winds_comma.txt` with storm IDs and wind directions, using a comma (,) as the separator:

```bash
echo -e "1,NW\n2,SE\n3,NE" > ~/project/winds_comma.txt
```

Let's examine the contents of these files:

```bash
cat ~/project/storms_dash.txt
```

You should see:

```
1-2023-04-10
2-2023-04-20
3-2023-05-05
```

Now, let's look at the winds_comma file:

```bash
cat ~/project/winds_comma.txt
```

You should see:

```
1,NW
2,SE
3,NE
```

The challenge here is that the `join` command expects both files to use the same field separator. To solve this problem, we need to preprocess one of the files to match the separator of the other. We can use the `tr` command to translate characters:

```bash
join -t- ~/project/storms_dash.txt <(tr ',' '-' < ~/project/winds_comma.txt)
```

This command performs the following operations:

1. `tr ',' '-' < ~/project/winds_comma.txt` - Converts all commas to dashes in the contents of `winds_comma.txt`
2. `<(...)` - Process substitution, which treats the output of the enclosed command as a file
3. `join -t- ~/project/storms_dash.txt` - Joins the `storms_dash.txt` file with the transformed data, using dash (-) as the field separator

You should see the following output:

```
1-2023-04-10-NW
2-2023-04-20-SE
3-2023-05-05-NE
```

This output shows the joined data from both files, with the dash (-) as the field separator throughout. Process substitution is a powerful feature in bash that allows you to treat the output of a command as a file, without needing to create temporary files.

*This step is checked by the lab.*

## 4. Advanced Join Options

In real data processing tasks, you often need more advanced join operations, such as handling unpaired data or selecting specific fields. This step introduces you to these advanced options of the `join` command.

Let's create two more complex files for our examples:

```bash
echo -e "1:2023-04-01:Thunderstorm\n2:2023-04-15:Hurricane\n3:2023-05-02:Tornado\n4:2023-05-10:Blizzard" > ~/project/storms_types.txt
echo -e "1:High\n2:Medium\n5:Low" > ~/project/severity.txt
```

Let's examine the contents of these files:

```bash
cat ~/project/storms_types.txt
```

You should see:

```
1:2023-04-01:Thunderstorm
2:2023-04-15:Hurricane
3:2023-05-02:Tornado
4:2023-05-10:Blizzard
```

```bash
cat ~/project/severity.txt
```

You should see:

```
1:High
2:Medium
5:Low
```

Notice that these files don't have a perfect match of IDs:

- `severity.txt` has an entry for storm ID 5, which doesn't exist in `storms_types.txt`
- `storms_types.txt` has entries for storm IDs 3 and 4, which don't exist in `severity.txt`

By default, `join` only outputs lines where the join field matches in both files:

```bash
join -t: ~/project/storms_types.txt ~/project/severity.txt
```

You should see:

```
1:2023-04-01:Thunderstorm:High
2:2023-04-15:Hurricane:Medium
```

Only storm IDs 1 and 2 appear in the output because they're the only ones that exist in both files.

### Handling Unpaired Lines

To include unpaired lines in the output, you can use the `-a` option:

```bash
join -t: -a 1 -a 2 ~/project/storms_types.txt ~/project/severity.txt
```

The `-a 1` option tells `join` to include unpaired lines from the first file, and `-a 2` does the same for the second file.

You should see:

```
1:2023-04-01:Thunderstorm:High
2:2023-04-15:Hurricane:Medium
3:2023-05-02:Tornado:
4:2023-05-10:Blizzard:
5::Low
```

Notice how unpaired lines have empty fields where data from the other file would be.

### Selecting Specific Fields

You can also select specific fields from each file to include in the output using the `-o` option:

```bash
join -t: -o 1.1,1.3,2.2 ~/project/storms_types.txt ~/project/severity.txt
```

The `-o 1.1,1.3,2.2` option specifies which fields to output:

- `1.1`: First field from the first file (storm ID)
- `1.3`: Third field from the first file (storm type)
- `2.2`: Second field from the second file (severity)

You should see:

```
1:Thunderstorm:High
2:Hurricane:Medium
```

This output includes only the storm ID, storm type, and severity level, omitting the date information. This is particularly useful when working with files that have many fields but you only need specific ones in your output.

*This step is checked by the lab.*

## 5. Summary

In this lab, you have learned how to use the `join` command in Linux to combine data from different files based on a common field. This is an essential skill for data processing and analysis in Linux environments.

You practiced using the `join` command with various options:

- The basic syntax for joining files with the same field separator
- Handling files with different field separators using process substitution and the `tr` command
- Using the `-a` option to include unpaired lines in the output
- Using the `-o` option to select specific fields from each file for the output

The `join` command is particularly useful when working with structured text data, log files, or any situation where you need to combine information from different sources based on a common identifier. This skill complements other Linux text processing commands like `grep`, `sed`, and `awk`, giving you a powerful toolkit for data manipulation in the command line.

