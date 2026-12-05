# Log Analysis Forensics

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Text Field Extraction, Text Sorting, Text Deduplication, Command Pipelines, Output Redirection, Security Logging |
| Lab page | [https://labex.io/labs/log-analysis-forensics-641151](https://labex.io/labs/log-analysis-forensics-641151) |

> In this challenge, you will investigate a suspicious surge in traffic. You will use text processing tools to extract and analyze IP addresses from the web server access logs to identify potential threats.

## Steps

1. Introduction
2. Identify the Top Talker *(checked)*
3. Summary

---

## 1. Introduction

**Phase 3: Log Analysis Forensics** starts with an alert. Your new web server is experiencing a flood of requests. The security team suspects a brute-force attack or a misconfigured crawler.

You need to dive into the logs to find the "Top Talker"—the IP address making the most requests.

**Goals:**

1. **Locate** the Nginx access logs.
2. **Extract** the IP address column.
3. **Count** and **Sort** the requests per IP.
4. **Identify** the malicious IP.

## 2. Identify the Top Talker

The server's performance is being impacted by a heavy surge in requests. You will build a text-processing pipeline to analyze the raw access logs, aggregating and sorting the traffic to find the source of the flood.

### Tasks

Analyze `/var/log/nginx/access.log` to find the IP address with the highest request count, then save only that IP address to `/home/labex/attacker_ip.txt`.

### Requirements

- `/home/labex/attacker_ip.txt` must contain exactly the IP address `203.0.113.42`.

### Examples

Your analysis pipeline should produce a sorted report where the busiest IP appears at the top, and the final file should contain only the IP address with no extra text.

### Hints

<details>
<summary>Hint: Command Pipeline</summary>

Build the pipeline in stages: extract the first field, group identical IPs together, count them, and sort the counts from highest to lowest.

</details>

*This step is checked by the lab.*

## 3. Summary

Phase 3 complete! You have:

1. Utilized `awk` to parse structured log data.
2. Constructed a command pipeline with `sort` and `uniq` to generate a traffic report.
3. Isolated a malicious source, providing evidence for potential firewall blocking.

