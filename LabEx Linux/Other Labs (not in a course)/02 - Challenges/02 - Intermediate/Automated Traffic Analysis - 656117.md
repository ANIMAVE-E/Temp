# Automated Traffic Analysis

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Output Redirection, Capture File Handling, Display Filtering, DNS Analysis, Text Sorting, Text Deduplication, Suspicious Traffic, File Viewing, HTTP Analysis |
| Lab page | [https://labex.io/labs/linux-automated-traffic-analysis-656117](https://labex.io/labs/linux-automated-traffic-analysis-656117) |

> In this challenge, you will act as a Threat Hunter. Given a packet capture containing malware activity, use tshark to extract DNS queries, pinpoint the C2 domain, and extract the malicious HTTP URI.

## Steps

1. Introduction
2. Extract Unique DNS Queries *(checked)*
3. Identify Malicious Domain *(checked)*
4. Extract Malicious URI *(checked)*
5. Summary

---

## 1. Introduction

You are a newly hired Threat Hunter for a global cybersecurity response team. A critical alert just flashed across your dashboard: a workstation in the finance department has been exhibiting suspicious network behavior, potentially communicating with a Command and Control (C2) server and downloading a malicious payload.

You have been provided with a packet capture file (`suspicious_traffic.pcap`) retrieved from the compromised machine's network segment. Your mission is to analyze this traffic programmatically using command-line tools. You need to extract all unique DNS queries to find the anomaly, identify the exact malicious domain, and extract the malicious HTTP URI used to download the malware.

Time is of the essence—the longer the malware remains unidentified, the greater the risk to the entire corporate network. Grab your terminal and start hunting!

## 2. Extract Unique DNS Queries

Your first task as a Threat Hunter is to understand what external resources the compromised machine was trying to contact. Malware often relies on DNS to resolve the IP address of its Command and Control (C2) server before initiating a connection.

By extracting a list of all unique domains queried in the packet capture, you can establish a baseline of normal traffic and spot any anomalies.

### Tasks

- Analyze the packet capture file `/home/labex/project/suspicious_traffic.pcap`.
- Extract the queried DNS domain names from the capture and remove duplicates.
- Save the final unique domain list to `/home/labex/project/dns_queries.txt`.

### Requirements

- Work in the `~/project` directory.
- You must use `tshark` to read the PCAP file and extract the data.
- The output file `/home/labex/project/dns_queries.txt` must contain only the domain names (e.g., `example.com`), with one domain per line.
- The final list must be sorted and contain no duplicate entries.

### Examples

If the machine queried `google.com` twice and `github.com` once, your output file should look like this:

```plaintext
github.com
google.com
```

### Hints

<details>
<summary>Hint: Reading PCAP and Filtering</summary>

You can use the `-r` flag in `tshark` to read a file, and the `-Y` flag to apply a display filter. To filter for DNS queries, you can use the filter `"dns.flags.response == 0"` or simply extract the `dns.qry.name` field.
</details>

<details>
<summary>Hint: Extracting Specific Fields</summary>

To print only the domain names without the rest of the packet details, use the `-T fields` option combined with `-e dns.qry.name`.
</details>

<details>
<summary>Hint: Sorting and Deduplicating</summary>

Pipe the output of your `tshark` command into standard Linux text processing tools like `sort` and `uniq` to ensure the list is unique before redirecting it (`>`) to the text file.
</details>

*This step is checked by the lab.*

## 3. Identify Malicious Domain

Now that you have a clean list of all domains queried by the compromised machine, it is time to put on your analytical hat. Most of the traffic will likely be benign background noise—routine checks to common services or legitimate websites.

However, one of these domains is the Command and Control (C2) server used by the attacker. You need to identify this anomaly.

### Tasks

- Review the contents of `/home/labex/project/dns_queries.txt`.
- Identify the single domain that appears to be the suspicious C2 host.
- Write only that exact domain name to `/home/labex/project/malicious_domain.txt`.

### Requirements

- Work in the `~/project` directory.
- The file `/home/labex/project/malicious_domain.txt` must contain exactly one line with the malicious domain name.
- Do not include any extra spaces, quotes, or additional text in the file.

### Examples

If you determine that `bad-actor-site.net` is the malicious domain, your file should contain exactly:

```plaintext
bad-actor-site.net
```

### Hints

<details>
<summary>Hint: Spotting the Anomaly</summary>

Use the `cat` command to view the contents of your `dns_queries.txt` file. Look for a domain name that stands out from typical legitimate traffic (e.g., domains that are not well-known like example.com or labex.io).
</details>

<details>
<summary>Hint: Writing to a File</summary>

You can use a simple `echo` command combined with a redirection operator (`>`) to write the identified domain into the text file. For example: `echo "domain.com" > filename.txt`.
</details>

*This step is checked by the lab.*

## 4. Extract Malicious URI

Having identified the C2 domain, the final step in your investigation is to determine exactly what the compromised machine downloaded from it. Attackers often use HTTP to pull down secondary payloads or executable files.

Your objective is to extract the HTTP Request URI associated with this malicious download so you can identify the filename of the payload.

### Tasks

- Use `tshark` to read `/home/labex/project/suspicious_traffic.pcap` and isolate the HTTP request traffic.
- Extract only the HTTP request URI field from the matching packet.
- Save that exact URI string to `/home/labex/project/malicious_uri.txt`.

### Requirements

- Work in the `~/project` directory.
- You must use `tshark`'s display filters to isolate the HTTP request.
- You must use `tshark`'s field extraction features to output only the requested URI.
- The output file must contain exactly one line with the URI (e.g., `/malware.exe`).

### Examples

If the compromised machine requested a file named `backdoor.sh`, your output file should contain exactly:

```plaintext
/backdoor.sh
```

### Hints

<details>
<summary>Hint: Filtering HTTP Requests</summary>

You can use the `-Y` flag in `tshark` to apply a display filter. To filter for HTTP requests, you can use the filter `"http.request"`.
</details>

<details>
<summary>Hint: Extracting the URI Field</summary>

To print only the request URI, use the `-T fields` option combined with `-e http.request.uri`.
</details>

<details>
<summary>Hint: Saving to a File</summary>

Pipe or redirect the output of your `tshark` command to the required text file using the `>` operator.
</details>

*This step is checked by the lab.*

## 5. Summary

Congratulations, Threat Hunter! You have successfully analyzed a suspicious packet capture and uncovered a simulated cyber attack.

In this challenge, you demonstrated your ability to:

- Programmatically extract and deduplicate DNS queries from raw network traffic using `tshark`.
- Analyze network artifacts to identify anomalous and malicious Command and Control domains.
- Extract specific HTTP fields such as the Request URI to identify downloaded malicious payloads.

These skills are fundamental to incident response and network forensics. By mastering command-line traffic analysis, you can rapidly triage alerts, automate your hunting workflows, and defend networks against emerging threats. Keep up the excellent work!

