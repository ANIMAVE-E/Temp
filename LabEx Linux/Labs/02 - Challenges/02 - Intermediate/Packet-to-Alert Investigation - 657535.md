# Packet-to-Alert Investigation

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Output Redirection, Digital Forensics, Packet Navigation, IP Analysis, Follow Streams, HTTP Analysis, Packet Export, Password Security, Credential Exposure, Text Pattern Searching, Alert Triage, Security Reporting, File Viewing |
| Lab page | [https://labex.io/labs/packet-to-alert-investigation-657535](https://labex.io/labs/packet-to-alert-investigation-657535) |

> In this challenge, you will investigate suspicious network activity by capturing traffic, reconstructing a malicious conversation, extracting indicators, and preparing an analyst alert.

## Steps

1. Introduction
2. Capture the Suspicious Traffic *(checked)*
3. Filter and Reconstruct the Conversation *(checked)*
4. Extract Key Indicators *(checked)*
5. Escalate the Confirmed Incident *(checked)*
6. Summary

---

## 1. Introduction

You are working the early shift in a small Security Operations Center. Overnight monitoring flagged suspicious outbound activity from an internal Linux host, but the existing alert was too generic to be useful. Your team needs a quick but defensible answer: who connected, what protocol was involved, and what exactly should be escalated?

To answer that, you will capture traffic, filter the evidence, reconstruct the malicious exchange, and extract concrete indicators for the alert queue. This challenge is designed to feel like a real SOC triage task: you are not just running tools, you are turning noisy evidence into a decision.

## 2. Capture the Suspicious Traffic

Before you can analyze anything, you need a quick summary of the packet capture. The PCAP file has already been preserved for you, but raw packet data is useless until you inspect it with the right tool.

In this first step, focus on identifying the suspicious external host communicating with the internal server `192.168.56.10`. Ignore background traffic like public DNS or unrelated encrypted connections. Your job is to isolate the address that should become the centerpiece of the investigation.

### Tasks

- Review the `soc-incident.pcap` file with `tcpdump`.
- Identify the suspicious external IPv4 address communicating with `192.168.56.10`.
- Save only that IP address to `~/project/attacker_ip.txt`.

### Requirements

- Work in the `~/project` directory.
- Use `tcpdump` to inspect `soc-incident.pcap`.
- Create `attacker_ip.txt`.
- The file must contain only the suspicious IPv4 address.

### Examples

Your packet summary will include lines similar to:

```plaintext
IP 10.10.20.77.44444 > 192.168.56.10.80: Flags [P.], ...
IP 192.168.56.10.80 > 10.10.20.77.44444: Flags [P.], ...
```

### Hints

<details>
<summary>Hint: Reading the capture file</summary>

Use `tcpdump -r` to read a saved PCAP file. Adding `-n` keeps IP addresses readable by preventing hostname resolution.

</details>

<details>
<summary>Hint: Filtering noise mentally</summary>

The suspicious address is the one talking directly to the internal host over an application port relevant to this incident, not a public resolver or unrelated destination.

</details>

*This step is checked by the lab.*

## 3. Filter and Reconstruct the Conversation

Now that you know which host matters, the next step is to stop looking at packet noise and focus on the actual session. This is where protocol-aware analysis becomes valuable. Instead of only listing packets, you want to follow the suspicious TCP conversation and reconstruct the HTTP exchange in readable text.

Use `tshark` to follow the TCP stream between the suspicious host and the internal server. Your goal is to extract the authentication exchange into a file that your teammates can review without replaying the full PCAP.

### Tasks

- Identify the TCP stream used by the suspicious host.
- Reconstruct the readable conversation with `tshark`.
- Save the reconstructed conversation to `~/project/http_session.txt`.

### Requirements

- Work in the `~/project` directory.
- Use `tshark` against `soc-incident.pcap`.
- The output file must be named `http_session.txt`.
- The saved session must include the suspicious login activity and its credential data.

### Examples

A useful reconstructed session will include content similar to:

```plaintext
username=analyst&password=...
```

### Hints

<details>
<summary>Hint: Following conversations</summary>

If you are not sure which stream to follow, first list packets involving `10.10.20.77` and print the `tcp.stream` field. If the same number appears multiple times, that still means those packets belong to one conversation. Use the unique stream number with `-z follow,tcp,ascii,<stream_index>`.

</details>

<details>
<summary>Hint: Keep the result readable</summary>

The `follow` output is meant for human review. Save the ASCII stream to a plain text file instead of leaving it only in the terminal.

</details>

*This step is checked by the lab.*

## 4. Extract Key Indicators

An analyst alert is only useful if it contains concrete indicators. In this case, the most valuable indicator is the compromised credential exposed in cleartext within the suspicious login data.

Inspect the reconstructed evidence and extract the stolen password. Keep the result clean and separate so another analyst or responder can immediately reuse it in follow-on triage without re-reading the full session.

### Tasks

- Locate the credential string in the reconstructed login data.
- Extract only the password value.
- Save the password to `~/project/stolen_password.txt`.

### Requirements

- Work in the `~/project` directory.
- Use the evidence you collected from the packet capture.
- Create `stolen_password.txt`.
- The file must contain only the password value.

### Examples

If the reconstructed session contains:

```plaintext
username=analyst&password=BlueTeam123!
```

then the output file should contain:

```plaintext
BlueTeam123!
```

### Hints

<details>
<summary>Hint: Focus on the credential line</summary>

The value you need appears in the login form data, not in the HTTP response.

</details>

<details>
<summary>Hint: Save only the needed value</summary>

Do not save the whole parameter string. Extract only the password so the output can be reused directly.

</details>

*This step is checked by the lab.*

## 5. Escalate the Confirmed Incident

You now have enough evidence to create a clean escalation artifact. A useful SOC escalation should not be a wall of raw output. It should summarize the core facts that another analyst can act on immediately: the suspicious host, the protocol involved, and the compromised credential.

Create a short alert summary file from the evidence you already collected. This is the bridge between raw analysis and coordinated incident response.

### Tasks

- Create a summary file named `alert_summary.txt`.
- Record the attacker IP, the protocol, and the stolen password.
- Keep the summary short and readable.

### Requirements

- Work in the `~/project` directory.
- Save the file as `alert_summary.txt`.
- The file must include the attacker IP `10.10.20.77`.
- The file must include the protocol name `HTTP`.
- The file must include the stolen password value.

### Examples

A valid summary could look like:

```plaintext
Attacker IP: 10.10.20.77
Protocol: HTTP
Stolen Password: BlueTeam123!
```

### Hints

<details>
<summary>Hint: Reuse your evidence files</summary>

You already created separate files for the attacker IP and password. Use them to build the final summary instead of redoing the investigation.

</details>

<details>
<summary>Hint: Keep it analyst-friendly</summary>

This file should be short enough for another responder to understand in seconds.

</details>

*This step is checked by the lab.*

## 6. Summary

In this challenge, you moved from raw packet evidence to a concise SOC escalation artifact. You used `tcpdump` to identify the suspicious external host, used `tshark` to follow the relevant TCP stream, extracted the exposed password from the reconstructed session, and summarized the incident in a short analyst-friendly report.

This workflow mirrors a real Tier 1 SOC task: separate noise from the meaningful conversation, preserve the indicator values cleanly, and hand off evidence that another analyst can act on immediately.

