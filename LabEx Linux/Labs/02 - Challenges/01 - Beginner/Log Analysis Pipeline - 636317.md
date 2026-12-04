# Log Analysis Pipeline

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Command Pipelines, Text Sorting, Text Deduplication, Output Redirection |
| Lab page | [https://labex.io/labs/linux-log-analysis-pipeline-636317](https://labex.io/labs/linux-log-analysis-pipeline-636317) |

> In this challenge, you will role-play as a DevOps Engineer to analyze a suspicious traffic log. You will build a command pipeline to identify potential attackers by sorting and counting IP addresses.

## Steps

1. Introduction
2. Count IP Requests *(checked)*
3. Generate Traffic Report *(checked)*
4. Summary

---

## 1. Introduction

You are a **Junior DevOps Engineer**.

An unusual spike in traffic is slowing down the application. You have a raw log file of IP addresses (`suspicious_ips.txt`), but it is a chaotic mess.

Your manager assigned you a task: **Analyze the log to identify potential attackers.**

**Your Mission**:

1. **Count** frequency of requests per IP.
2. **Rank** the IPs by traffic volume.
3. **Save** a report.

**Concept**: Turn raw data into a clean, quantified report using pipes, sorting, and deduplication.

## 2. Count IP Requests

The file `suspicious_ips.txt` contains random IPs. Find out how many times each IP appears.

Remember: `uniq` only works on **sorted** data.

### Tasks

- Build a pipeline that reads `suspicious_ips.txt`, sorts the IP addresses, and counts repeated values.
- Print the result directly to the terminal instead of saving it to a file in this step.

### Requirements

- Run the pipeline against `suspicious_ips.txt`.
- Use `sort` before `uniq -c`.
- Combine the commands with a pipe `|`.
- Print the counted result to the terminal in this step instead of saving it to a file.

### Examples

Input:

```text
1.1.1.1
2.2.2.2
1.1.1.1
```

Output:

```text
  2 1.1.1.1
  1 2.2.2.2
```

### Hints

<details>
<summary>Hint: Pipeline</summary>

`uniq` can only count matching lines correctly after identical entries have been grouped together first.

</details>

*This step is checked by the lab.*

## 3. Generate Traffic Report

Now rank them. You need to identify the heavy hitters.

### Tasks

1. **Extend Pipeline**: Add another sort step to order by **count** (numeric).
2. **Save**: Redirect output to `ip_report.txt`.

### Requirements

- Start from the counting pipeline from Step 1.
- Add a final numeric sort with `sort -n`.
- Redirect the final output into `ip_report.txt` in `/home/labex/project`.

### Examples

Sorted output:

```text
  5 1.1.1.1
 20 2.2.2.2
```

### Hints

<details>
<summary>Hint: Numeric Sort</summary>

Once each IP has a count in front of it, sort by the numeric count field rather than alphabetically, then redirect that final report into the required file.

</details>

*This step is checked by the lab.*

## 4. Summary

Great work! You have solved a real-world log analysis problem.

In this challenge, you:

1. **Pipelined Data**: Connected tools with `|`.
2. **Pre-processed**: Used `sort` to prepare data.
3. **Analyzed**: Used `uniq -c` to count.
4. **Reported**: Used `sort -n` and `>` to finalize the report.

These simple tools—`sort`, `uniq`, pipes—are the bread and butter of Linux system administration.

