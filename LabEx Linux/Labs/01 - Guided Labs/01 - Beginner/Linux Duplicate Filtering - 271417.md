# Linux Duplicate Filtering

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Text Deduplication, Text Sorting, File Creation, Text Field Extraction |
| Lab page | [https://labex.io/labs/linux-linux-duplicate-filtering-271417](https://labex.io/labs/linux-linux-duplicate-filtering-271417) |

> In this lab, you'll master Linux duplicate filtering techniques using `uniq` and `sort`. Learn to identify and remove duplicate lines, explore advanced `uniq` options, and apply these skills in practical scenarios. Enhance your Docker skills by efficiently managing data within containers.

## Steps

1. Introduction
2. Understanding the uniq Command *(checked)*
3. Combining sort and uniq for Complete Duplicate Removal *(checked)*
4. Advanced uniq Options and Practical Applications *(checked)*
5. Summary

---

## 1. Introduction

Welcome to the Linux Duplicate Filtering lab. In this lab, you will learn how to use the `uniq` command in Linux, which is an essential tool for filtering duplicate data in text files. This command is particularly useful when working with log files, data processing tasks, and text manipulation.

The goal of this lab is to teach you how to identify and remove duplicate lines from files effectively. You will learn how to use the `uniq` command independently and how to combine it with other commands like `sort` to achieve more powerful filtering capabilities. These skills are fundamental for system administrators, data analysts, and anyone who needs to process text data in Linux environments.

## 2. Understanding the uniq Command

In this step, you will learn the basics of the `uniq` command, which is used to filter out duplicate lines in text files. The `uniq` command is particularly important when working with logs, configuration files, and other data where duplicates need to be identified or removed.

Let's start by creating a sample text file to work with. We'll make a file called `duel_log.txt` in the `~/project` directory:

```bash
echo -e "sword\nsword\nshield\npotion\npotion\nshield" > ~/project/duel_log.txt
```

This command creates a file with the following content:

```
sword
sword
shield
potion
potion
shield
```

Notice that there are duplicate lines in this file - "sword" appears twice, "potion" appears twice, and "shield" appears twice (but not consecutively).

Now, let's use the `uniq` command to filter out adjacent duplicate lines:

```bash
uniq ~/project/duel_log.txt
```

You should see the following output:

```
sword
shield
potion
shield
```

Notice something interesting here: The `uniq` command removed the second "sword" and the second "potion" because they were adjacent duplicates. However, "shield" still appears twice because its duplicates were not adjacent to each other.

This is a key concept to understand: **The `uniq` command only removes duplicate lines that are adjacent to each other (consecutive duplicates)**. If the same content appears elsewhere in the file, but not adjacent to its duplicate, `uniq` will not filter it out.

To confirm this behavior, let's check the original file again:

```bash
cat ~/project/duel_log.txt
```

Compare this with the output of the `uniq` command, and you can clearly see that only adjacent duplicates were removed.

*This step is checked by the lab.*

## 3. Combining sort and uniq for Complete Duplicate Removal

In the previous step, you learned that the `uniq` command only removes adjacent duplicate lines. However, in many real-world scenarios, you need to remove all duplicates regardless of their position in the file. To achieve this, you can combine the `sort` command with the `uniq` command.

The `sort` command arranges lines in alphabetical or numerical order, which brings duplicate lines together. After sorting, all duplicate lines become adjacent, allowing the `uniq` command to effectively remove all duplicates.

Let's start by creating a new file to store our results:

```bash
touch ~/project/sorted_duel_log.txt
```

Now, let's use the `sort` command to arrange the lines in our original file alphabetically:

```bash
sort ~/project/duel_log.txt
```

You should see the following output:

```
potion
potion
shield
shield
sword
sword
```

Notice how the `sort` command has grouped all duplicate lines together. Now, let's pipe this sorted output to the `uniq` command to remove the duplicates:

```bash
sort ~/project/duel_log.txt | uniq
```

The output should be:

```
potion
shield
sword
```

Perfect! Now we have a list with all duplicates removed. Let's save this output to our `sorted_duel_log.txt` file:

```bash
sort ~/project/duel_log.txt | uniq > ~/project/sorted_duel_log.txt
```

Let's verify the content of our new file:

```bash
cat ~/project/sorted_duel_log.txt
```

You should see:

```
potion
shield
sword
```

This combination of `sort` and `uniq` is a powerful technique for data processing in Linux. It allows you to efficiently find and remove all duplicate entries in a file, which is essential for data cleaning and analysis tasks.

*This step is checked by the lab.*

## 4. Advanced uniq Options and Practical Applications

Now that you understand the basic usage of `uniq` and how to combine it with `sort`, let's explore some additional options of the `uniq` command that make it even more powerful for data processing tasks.

### Counting Occurrences with -c

The `-c` option counts the number of occurrences of each line. This is useful when you want to know how many times each unique line appears in your file:

```bash
sort ~/project/duel_log.txt | uniq -c
```

You should see output like this:

```
      2 potion
      2 shield
      2 sword
```

This shows that each item appears twice in our original file.

### Finding Only Duplicate Lines with -d

If you're only interested in finding duplicate lines (lines that appear more than once), you can use the `-d` option:

```bash
sort ~/project/duel_log.txt | uniq -d
```

Output:

```
potion
shield
sword
```

Since all items in our file have duplicates, all of them are listed in the output.

### Creating a File with Unique Entries Only

Let's create a new file with more varied content to better demonstrate the `uniq` command:

```bash
echo -e "apple\napple\napple\nbanana\ncherry\ncherry\ngrape" > ~/project/fruits.txt
```

Let's examine this file:

```bash
cat ~/project/fruits.txt
```

Output:

```
apple
apple
apple
banana
cherry
cherry
grape
```

Now let's use the `-u` option to find entries that appear exactly once:

```bash
sort ~/project/fruits.txt | uniq -u
```

Output:

```
banana
grape
```

This shows that "banana" and "grape" appear only once in our file.

### Real-world Application: Log Analysis

Let's create a simple log file to simulate a real-world application:

```bash
echo -e "INFO: System started\nERROR: Connection failed\nINFO: User logged in\nWARNING: Low memory\nERROR: Connection failed\nINFO: System started" > ~/project/system.log
```

Now, let's analyze this log file to find out which types of messages appear and how many times:

```bash
cat ~/project/system.log | sort | uniq -c
```

Output should be similar to:

```
      2 ERROR: Connection failed
      2 INFO: System started
      1 INFO: User logged in
      1 WARNING: Low memory
```

This gives you a quick overview of the types of events in your log file and their frequencies.

You can also extract just the message types (INFO, ERROR, WARNING) using the `cut` command:

```bash
cat ~/project/system.log | cut -d: -f1 | sort | uniq -c
```

Output:

```
      2 ERROR
      3 INFO
      1 WARNING
```

This analysis shows that out of 6 log entries, 3 are INFO messages, 2 are ERROR messages, and 1 is a WARNING message.

These examples demonstrate how combining simple commands like `sort`, `uniq`, and `cut` can create powerful data processing pipelines in Linux.

*This step is checked by the lab.*

## 5. Summary

In this lab, you have learned how to use the `uniq` command in Linux to filter duplicate lines in text files. Here are the key concepts and skills you have developed:

1. **Basic `uniq` Usage**: You learned that the `uniq` command removes adjacent duplicate lines from a file. This is useful for basic duplicate filtering but has limitations.

2. **Combining `sort` and `uniq`**: You discovered that to remove all duplicates regardless of their position in a file, you need to first sort the file with the `sort` command, and then filter it with `uniq`.

3. **Advanced `uniq` Options**:
   - The `-c` option to count occurrences of each line
   - The `-d` option to show only duplicate lines
   - The `-u` option to show only unique lines (lines that appear exactly once)

4. **Practical Applications**: You saw how these commands can be applied to real-world scenarios such as:
   - Analyzing log files
   - Finding and counting unique entries
   - Data cleaning and preparation

These skills are fundamental for working with text data in Linux environments and serve as a foundation for more advanced data processing tasks. The combination of simple commands like `sort` and `uniq` creates powerful data processing pipelines that can help you efficiently manage and analyze text data.

