# Analyze PCAP Files with tcpdump

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Capture File Handling, File Creation, Traffic Conversations, Suspicious Traffic, Capture Filters, Output Redirection, Packet Details, Credential Exposure, Text Pattern Searching |
| Lab page | [https://labex.io/labs/linux-analyze-pcap-files-with-tcpdump-656112](https://labex.io/labs/linux-analyze-pcap-files-with-tcpdump-656112) |

> In this challenge, you will act as a Security Analyst investigating a potential breach. Use tcpdump to analyze a noisy PCAP file, identify the attacker, and extract stolen credentials.

## Steps

1. Introduction
2. Isolate Suspicious Host *(checked)*
3. Filter for Authentication Protocols *(checked)*
4. Extract the Stolen Credentials *(checked)*
5. Summary

---

## 1. Introduction

You are a newly hired Security Analyst for a fast-growing tech startup. It's 2:00 AM, and your pager just went off. An automated intrusion detection system has flagged a potential data exfiltration event on a critical internal server (`192.168.1.50`).

The incident response team managed to capture a network packet dump (PCAP) during the anomaly, but the file is full of background noise and routine traffic. Your mission is to sift through this digital haystack using `tcpdump`, pinpoint the attacker's origin, and figure out exactly what sensitive information was compromised.

The captured file, `incident.pcap`, has been placed in your workspace. Time is of the essence—you need to identify the breach details before the attacker can do more damage!

## 2. Isolate Suspicious Host

Your first task is to analyze the provided packet capture file and identify the IP address of the attacker. The internal server's IP is `192.168.1.50`. You need to find the external IP address that is interacting suspiciously with this server.

By default, `tcpdump` listens to live network interfaces. However, as an analyst, you will often work with pre-recorded traffic saved in PCAP (Packet Capture) files. You can instruct `tcpdump` to read from a file instead of a live network interface.

### Tasks

- Use `tcpdump` to read `~/project/incident.pcap` from the saved capture file rather than from a live interface.
- Inspect the packet summary and identify the suspicious external IPv4 address communicating with `192.168.1.50`.
- Save only that IPv4 address to `~/project/attacker_ip.txt`.

### Requirements

- You must operate within the `~/project` directory.
- Use `tcpdump` to read the `incident.pcap` file from disk.
- Create `attacker_ip.txt` in the `~/project` directory.
- The `attacker_ip.txt` file must contain *only* the IPv4 address of the attacker (e.g., `1.2.3.4`).

### Examples

If you successfully read the file, you will see output similar to this:

```plaintext
02:00:00.000000 IP 192.168.1.50.54321 > 8.8.8.8.53: Flags [none], ...
02:00:00.000000 IP <ATTACKER_IP>.45678 > 192.168.1.50.21: Flags [none], ...
```

### Hints

<details>
<summary>Hint: Reading a PCAP file</summary>

You can use the `-r` flag with `tcpdump` to read a file. For example: `tcpdump -r filename.pcap`. Adding the `-n` flag prevents `tcpdump` from resolving IP addresses to hostnames, making it easier to spot the raw IP.
  
</details>

<details>
<summary>Hint: Identifying the attacker</summary>

Look for an IP address that is not the internal server (`192.168.1.50`) and not a common public DNS server (like `8.8.8.8`). The attacker's IP will be the one initiating a connection to a specific service port on the internal server.
  
</details>

*This step is checked by the lab.*

## 3. Filter for Authentication Protocols

Now that you have identified the attacker's IP address, you need to understand what they were targeting. The PCAP file contains various types of traffic, including background noise like DNS queries.

To focus your investigation, you should filter the traffic to show only the packets related to the service the attacker was interacting with. Based on the port number observed in the previous step, the attacker was targeting an unencrypted file transfer protocol.

### Tasks

- Use `tcpdump` to read `~/project/incident.pcap` and filter the traffic to the targeted authentication service on port `21`.
- Save the filtered packet summary output to `~/project/ftp_traffic.txt`.

### Requirements

- You must operate within the `~/project` directory.
- Use `tcpdump` with a port filter to isolate the relevant traffic from `incident.pcap`.
- Redirect the standard output of your `tcpdump` command to `ftp_traffic.txt` in the `~/project` directory.
- `ftp_traffic.txt` must contain the filtered packet summaries, not shell prompts or extra notes.

### Examples

The contents of your `ftp_traffic.txt` should look similar to this:

```plaintext
02:00:00.000000 IP <ATTACKER_IP>.45678 > 192.168.1.50.21: Flags [none], ...
02:00:00.000000 IP 192.168.1.50.21 > <ATTACKER_IP>.45678: Flags [none], ...
```

### Hints

<details>
<summary>Hint: Filtering by port</summary>

`tcpdump` allows you to append Berkeley Packet Filter (BPF) expressions to the end of your command. To filter for a specific port, you can simply add `port <number>` at the end of your command.
  
</details>

<details>
<summary>Hint: Redirecting output</summary>

In Linux, you can save the output of a command to a file using the `>` operator. For example: `command > output.txt`.
  
</details>

*This step is checked by the lab.*

## 4. Extract the Stolen Credentials

You have successfully isolated the malicious traffic. Because the attacker targeted an older, unencrypted protocol (FTP), the data payload of the packets is transmitted in cleartext. This means any usernames and passwords sent over the network can be read directly from the packet capture.

Your final task is to inspect the actual payload of these packets, locate the authentication exchange, and extract the compromised password.

### Tasks

- Use `tcpdump` to read `~/project/incident.pcap` and print the packet payloads in ASCII format.
- Find the password value sent during the FTP authentication exchange.
- Save only that password to `~/project/compromised_password.txt`.

### Requirements

- You must operate within the `~/project` directory.
- Use `tcpdump` output from `incident.pcap`; do not type a guessed password manually.
- Create `compromised_password.txt` in the `~/project` directory.
- The file must contain *only* the exact password string used during the login attempt.

### Examples

When viewing the ASCII payload, you will see the raw protocol commands mixed with the packet headers:

```plaintext
...
E..D..@.@..m
.
c...2..V...P...P.USER admin
...
```

### Hints

<details>
<summary>Hint: Viewing ASCII payloads</summary>

By default, `tcpdump` only shows packet headers. To print the payload of each packet in ASCII, use the `-A` flag.
  
</details>

<details>
<summary>Hint: Finding the password</summary>

In the FTP protocol, the client sends separate commands for the username and password. Find the command that carries the password value, then save only the value itself rather than the entire line.
  
</details>

*This step is checked by the lab.*

## 5. Summary

Congratulations! You have successfully completed the Network Traffic Investigation challenge.

By stepping into the shoes of a Security Analyst, you learned how to leverage `tcpdump` to analyze pre-recorded network traffic. You successfully filtered out background noise, identified a malicious actor's IP address, and extracted unencrypted credentials directly from the packet payloads.

These skills are fundamental in incident response, network troubleshooting, and understanding the critical importance of using encrypted protocols (like SSH or SFTP) in modern infrastructure. Keep practicing your packet analysis skills, as they are invaluable in the cybersecurity field!

