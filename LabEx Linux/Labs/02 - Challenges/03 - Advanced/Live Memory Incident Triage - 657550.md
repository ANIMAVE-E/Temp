# Live Memory Incident Triage

| | |
|---|---|
| Type | Challenge |
| Level | Advanced |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Digital Forensics, Output Redirection, Text Pattern Searching, Command Execution, Process Inspection, Network Connection Inspection, Security Reporting, File Viewing |
| Lab page | [https://labex.io/labs/live-memory-incident-triage-657550](https://labex.io/labs/live-memory-incident-triage-657550) |

> In this challenge, you will preserve a volatile memory capture, search the dump with strings, isolate the suspicious process, identify its network destination, and summarize the triage findings.

## Steps

1. Introduction
2. Capture the Memory Evidence *(checked)*
3. Enumerate Active Processes *(checked)*
4. Trace Suspicious Network Connections *(checked)*
5. Summarize Triage Findings *(checked)*
6. Summary

---

## 1. Introduction

The memory forensics labs showed two practical habits that matter during an active incident: preserve the volatile evidence first, and use fast string-based triage to surface obvious process and network clues before deeper analysis. This challenge follows that same rapid-response workflow.

You are given a live capture buffer from a compromised server. Your job is to preserve it as a memory image, search it for readable evidence, identify the suspicious process, isolate its network destination, and summarize the findings for another responder.

## 2. Capture the Memory Evidence

Before you analyze anything, preserve the volatile capture as a working memory image. Use a low-level copy command so you keep a direct byte-for-byte evidence file.

### Tasks

- Copy `live_capture.mem` to `server.mem`.
- Save the SHA-256 hash of `server.mem` to `server.mem.sha256`.

### Requirements

- Work in the `~/project` directory.
- Use `dd` to create `server.mem`.
- Copy `~/project/live_capture.mem` to `~/project/server.mem`.
- Save the SHA-256 hash to `~/project/server.mem.sha256`.

### Examples

After this step, your project directory should contain:

```plaintext
server.mem
server.mem.sha256
```

### Hints

<details>
<summary>Hint: Preserve the capture before searching it</summary>

That keeps your working image separate from the original volatile capture buffer.

</details>

<details>
<summary>Hint: Record a hash for the preserved image</summary>

Even during triage, integrity documentation still matters.

</details>

*This step is checked by the lab.*

## 3. Enumerate Active Processes

Now perform rapid triage on the memory image. Use `strings` to surface readable process clues and isolate the suspicious process name and PID.

### Tasks

- Extract readable strings from `server.mem`.
- Save the full output to `memory_strings.txt`.
- Save the suspicious process clue to `suspicious_process.txt`.

### Requirements

- Work in the `~/project` directory.
- Use `strings`.
- Extract strings from `~/project/server.mem`.
- Save the full output to `~/project/memory_strings.txt`.
- Save the suspicious process clue to `~/project/suspicious_process.txt`.
- `suspicious_process.txt` must include `updaterd pid 771`.

### Examples

The suspicious process file should look like:

```plaintext
PROC: updaterd pid 771
```

### Hints

<details>
<summary>Hint: Save the full strings output once</summary>

That gives you a reusable evidence file for both the process and network steps.

</details>

<details>
<summary>Hint: Keep the process name and PID together</summary>

That makes later correlation with the network clue much easier.

</details>

*This step is checked by the lab.*

## 4. Trace Suspicious Network Connections

The memory image becomes much more actionable once you connect the suspicious process to a remote destination. Reuse the strings output and extract the beacon address and port.

### Tasks

- Extract the remote beacon address from `memory_strings.txt`.
- Save it to `network_indicator.txt`.

### Requirements

- Work in the `~/project` directory.
- Extract the value from `~/project/memory_strings.txt`.
- Save the remote beacon address and port to `~/project/network_indicator.txt`.
- `network_indicator.txt` must contain only `185.199.110.153:443`.

### Examples

The final file should look like:

```plaintext
185.199.110.153:443
```

### Hints

<details>
<summary>Hint: Focus on the remote side of the connection</summary>

The internal source address is less useful than the external beacon destination for triage.

</details>

<details>
<summary>Hint: Save only the IP and port</summary>

That keeps the result immediately reusable for blocking or searching elsewhere.

</details>

*This step is checked by the lab.*

## 5. Summarize Triage Findings

The final deliverable is a concise triage summary. Another responder should be able to see the memory image name, the suspicious process, and the beacon destination immediately.

### Tasks

- Create `memory_triage_summary.txt`.
- Include the memory image name.
- Include the suspicious process clue.
- Include the network indicator.

### Requirements

- Work in the `~/project` directory.
- Build the summary from `server.mem`, `suspicious_process.txt`, and `network_indicator.txt`.
- Save the summary to `~/project/memory_triage_summary.txt`.
- The file must include `server.mem`.
- The file must include `updaterd pid 771`.
- The file must include `185.199.110.153:443`.

### Examples

A valid summary could look like:

```plaintext
Memory Image: server.mem
Suspicious Process: PROC: updaterd pid 771
Network Indicator: 185.199.110.153:443
```

### Hints

<details>
<summary>Hint: Reuse the artifacts you already saved</summary>

You already isolated the exact clues you need in the earlier steps.

</details>

<details>
<summary>Hint: Keep the summary short and operational</summary>

The point is to help another responder act quickly, not to write a long report.

</details>

*This step is checked by the lab.*

## 6. Summary

In this challenge, you preserved a volatile capture as a memory image, extracted readable strings from it, identified the suspicious process, isolated the beacon destination, and summarized the live triage findings.

