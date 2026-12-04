# Advanced Log Processor

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Script Execution, Text Pattern Searching, Text Stream Editing, Text Field Extraction, Command Pipelines, Output Redirection, Permission Modification |
| Lab page | [https://labex.io/labs/advanced-log-processor-641154](https://labex.io/labs/advanced-log-processor-641154) |

> In this challenge, you will build a powerful log processing tool using sed and awk. You will filter sensitive data and transform raw logs into structured reports for analysis.

## Steps

1. Introduction
2. Build the Log Processor *(checked)*
3. Summary

---

## 1. Introduction

In **Phase 3: Advanced Log Processor**, you will create a tool to clean and structure messy log files. Raw logs often contain "noise" (like debug messages) or sensitive data that needs to be masked before analysis.

Your goal is to build `process_logs.sh`, which uses `sed` and `awk` to transform raw logs into a clean, structured summary.

**Goals:**

1. **Filter Noise**: Remove all lines containing `DEBUG` levels.
2. **Mask Data**: Replace IP addresses with `[REDACTED]` for privacy.
3. **Extract Fields**: Reformat the log to show the `Timestamp`, the `[REDACTED]` tag, and the `Message`.

## 2. Build the Log Processor

Messy logs need a powerful transformation engine. You will develop a processing script that uses advanced stream editing and field manipulation to filter out noise, protect sensitive IPs, and format the final report.

### Tasks

Create `/home/labex/ops-toolkit/process_logs.sh` so it removes `DEBUG` lines, replaces every IP address with `[REDACTED]`, reformats the remaining fields, and writes the result to `/home/labex/ops-toolkit/clean_report.txt`.

### Requirements

* The script must be executable.
* `clean_report.txt` must not contain "DEBUG".
* `clean_report.txt` must not contain IP addresses.
* `clean_report.txt` must have the format: `YYYY-MM-DD HH:MM:SS [REDACTED] Message...`

### Examples

After processing, a line such as `2026-01-29 10:00:01 INFO 192.168.1.5 User login successful` should become `2026-01-29 10:00:01 [REDACTED] User login successful`.

### Hints

<details>
<summary>Hint: sed and awk</summary>

Build the pipeline in three stages: remove `DEBUG` lines, mask IPv4 addresses, then use field-based formatting to keep the date, time, redacted IP field, and message text.

</details>

*This step is checked by the lab.*

## 3. Summary

Phase 3 complete! You have:

1. Leveraged `sed` for stream-based line deletion and pattern substitution.
2. Used `awk` for complex field extraction and reformatting.
3. Combined tools into a data pipeline to generate clean, professional reports.

