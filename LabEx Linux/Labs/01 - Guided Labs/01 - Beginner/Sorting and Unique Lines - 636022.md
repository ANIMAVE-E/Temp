# Sorting and Unique Lines

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Output Redirection, Text Deduplication, Text Sorting, File Viewing |
| Lab page | [https://labex.io/labs/sorting-and-unique-lines-636022](https://labex.io/labs/sorting-and-unique-lines-636022) |

> In this lab, you will learn how to process text data in Linux. You will practice sorting file contents alphabetically and filtering out duplicate lines to analyze data effectively.

## Steps

1. Introduction
2. Sort Text *(checked)*
3. Remove Duplicates *(checked)*
4. Count Occurrences (-c) *(checked)*
5. Summary

---

## 1. Introduction

Imagine you have a messy stack of index cards with names written on them. Some names appear multiple times. You want to count how many unique people you have.

You would probably:

1. **Sort the cards** so identical names are together.
2. **Remove duplicates** by keeping one card for each name.

In Linux, we use `sort` and `uniq` for this.

These commands are foundational because a lot of Linux data is plain text. Once data is in text form, commands like `sort` and `uniq` let you reorganize and summarize it very quickly.

In this lab, you will take a messy list, organize it, remove duplicates, and generate a summary report.

## 2. Sort Text

We have prepared `fruit.txt`. It contains a messy list of fruit with duplicates.

First, look at the mess:

```bash
cat fruit.txt
```

To fix this, we use `sort`.

Run this command:

```bash
sort fruit.txt
```

The output is now ordered from A to Z.

Much better! `sort` only prints to the screen. To save the list:

```bash
sort fruit.txt > sorted_fruit.txt
```

Verify your work:

```bash
cat sorted_fruit.txt
```

You have organized the data. **Important**: The next tool, `uniq`, is shortsighted. It can only spot duplicates if they are adjacent. So, **sorting must always come before de-duplicating**.

That relationship between `sort` and `uniq` is a classic Linux pattern. One command prepares the data so the next command can work correctly.

*This step is checked by the lab.*

## 3. Remove Duplicates

Now that the list is sorted, `uniq` can do its job.

`uniq` collapses adjacent identical lines into a single line.

Run this:

```bash
uniq sorted_fruit.txt
```

Output:

```plaintext
apple
banana
cherry
date
```

The duplicates are gone!

`uniq` is not really a "find every duplicate anywhere" tool. It is a "collapse repeated neighboring lines" tool. That is why understanding the preparation step matters.

Let's save this clean list:

```bash
uniq sorted_fruit.txt > unique_fruit.txt
```

*This step is checked by the lab.*

## 4. Count Occurrences (-c)

Simply removing duplicates is great, but sometimes you want to know *how many* duplicates there were.

The `uniq` command has a handy option for this: `-c` (count).

Let's try it on our sorted file:

```bash
uniq -c sorted_fruit.txt
```

Result:

```plaintext
      3 apple
      2 banana
      1 cherry
      1 date
```

This tells you the frequency of every item.

Counting frequency is a small but powerful kind of analysis. It lets you turn raw repeated data into a summary that humans can read much faster.

Let's save this summary report:

```bash
uniq -c sorted_fruit.txt > counted_fruit.txt
```

You have turned messy data into a clean report!

*This step is checked by the lab.*

## 5. Summary

In this lab, you learned how to organize and analyze text files using a two-step process:

1. **`sort`**: Groups identical lines together like organizing a deck of cards.
2. **`uniq`**: Filters out the duplicates from those groups.

You also learned that `uniq -c` can tell you exactly how many duplicates were found. This `sort | uniq` combination is a classic Linux "power move" for data processing.

