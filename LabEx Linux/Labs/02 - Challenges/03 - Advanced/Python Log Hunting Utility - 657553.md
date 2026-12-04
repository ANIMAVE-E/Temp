# Python Log Hunting Utility

| | |
|---|---|
| Type | Challenge |
| Level | Advanced |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Reading and Writing, JSON Data, Command Execution, Regular Expressions, Security Logging, Dictionaries, Alert Triage |
| Lab page | [https://labex.io/labs/python-log-hunting-utility-657553](https://labex.io/labs/python-log-hunting-utility-657553) |

> In this challenge, you will build a Python log hunting utility that reads web logs, extracts suspicious indicators, flags repeated attack attempts, and generates an analyst summary.

## Steps

1. Introduction
2. Read the Log Source *(checked)*
3. Extract Indicators of Compromise *(checked)*
4. Flag Suspicious Events *(checked)*
5. Summary

---

## 1. Introduction

Defenders quickly lose time when they have to hunt through logs manually for the same patterns over and over. A small Python utility can reduce that friction, but only if it can actually read logs, extract suspicious indicators, and summarize what matters.

In this challenge, you will complete a real Python log hunting script that parses a lab access log, finds SQL injection-style indicators, flags repeated attacks, and writes an analyst summary.

## 2. Read the Log Source

The first task is making the utility ingest the log file correctly. Complete `read_log_lines()` so it loads the access log and returns a list of stripped lines.

Run the script to generate `log_summary.json`.

### Tasks

- Edit `log_hunter.py`.
- Implement `read_log_lines()`.
- Run `python3 log_hunter.py`.

### Requirements

- Work in the `~/project` directory.
- Edit `~/project/log_hunter.py`.
- Read the log file from the predefined `LOG_PATH`.
- The script must create `log_summary.json`.
- The JSON must include `"line_count": 6`.

### Examples

The summary should look like:

```json
{
  "line_count": 6
}
```

### Hints

<details>
<summary>Hint: Strip trailing newlines</summary>

Return clean strings so the later regex and parsing steps behave predictably.

</details>

<details>
<summary>Hint: Read from LOG_PATH</summary>

The file path is already defined for you at the top of the script.

</details>

*This step is checked by the lab.*

## 3. Extract Indicators of Compromise

Next, isolate the suspicious SQL injection-style requests. Complete `extract_iocs()` so it uses the provided regex pattern and returns the matching log lines.

Run the script again to generate `ioc_hits.txt`.

### Tasks

- Edit `log_hunter.py`.
- Implement `extract_iocs(lines)`.
- Run `python3 log_hunter.py`.

### Requirements

- Work in the `~/project` directory.
- Edit `~/project/log_hunter.py`.
- Use the predefined regex in `PATTERN`.
- The script must create `ioc_hits.txt`.
- The file must include `UNION%20SELECT`.

### Examples

A matching IOC hit line will look like:

```plaintext
10.10.20.77 - - [18/Mar/2026:08:10:04 +0000] "GET /search?q=UNION%20SELECT HTTP/1.1" 200 210
```

### Hints

<details>
<summary>Hint: Use re.search</summary>

You already have a regex pattern defined. Check each line and keep the ones that match.

</details>

<details>
<summary>Hint: Return the full lines</summary>

That preserves the attacking IP and request context for later alerting.

</details>

*This step is checked by the lab.*

## 4. Flag Suspicious Events

An IOC is only useful if you can decide when it should trigger an alert. Complete `flag_suspicious_events()` so it counts the attacking source IPs in the IOC hits and returns only the ones whose count exceeds the threshold.

Run the script again to generate `alerts.json`.

### Tasks

- Edit `log_hunter.py`.
- Implement `flag_suspicious_events(iocs)`.
- Run `python3 log_hunter.py`.

### Requirements

- Work in the `~/project` directory.
- Edit `~/project/log_hunter.py`.
- Count IOC hits by source IP from the lines returned by `extract_iocs()`.
- The script must create `alerts.json`.
- The JSON must include `10.10.20.77`.

### Examples

The alert structure could look like:

```json
[
  {
    "source_ip": "10.10.20.77",
    "count": 4,
    "reason": "threshold exceeded"
  }
]
```

### Hints

<details>
<summary>Hint: Extract the source IP from each line</summary>

In this log format, the source IP is the first space-separated field.

</details>

<details>
<summary>Hint: Compare against THRESHOLD</summary>

Only keep IPs whose IOC count is greater than the threshold, not equal to it.

</details>

*This step is checked by the lab.*

## 5. Summary

In this challenge, you completed a real Python log hunting utility. You implemented file ingestion, regex-based IOC extraction, and threshold-based alerting.

This reflects practical defender automation: parse raw logs once, find the repeated malicious pattern, and convert it into alert data that can drive follow-up investigation.

