# Live Triage Challenge

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Digital Forensics, Output Redirection, Text Pattern Searching, Command Execution, Process Inspection, Network Connection Inspection |
| Lab page | [https://labex.io/labs/linux-live-triage-challenge-656199](https://labex.io/labs/linux-live-triage-challenge-656199) |

> In this challenge, you act as an incident responder handling an active breach. Capture a live memory dump, perform rapid string triage, analyze the image with Volatility, and extract the attacker's C2 address.

## Steps

1. Introduction
2. Capture Live Memory Dump *(checked)*
3. Perform Rapid String Triage *(checked)*
4. Identify the Profile and Suspicious Process *(checked)*
5. Extract the C2 Address and Dump the Malicious Process *(checked)*
6. Summary

---

## 1. Introduction

You are the lead incident responder for a critical server. Standard monitoring has already shown enough warning signs to justify live memory triage, but the attacker may still be connected. If the system is rebooted too early, the most valuable evidence in RAM will disappear.

Your mission is to capture a memory dump, perform a fast string-based triage pass, identify the correct Volatility profile, examine suspicious processes and network connections, and recover the C2 address used by the attacker.

## 2. Capture Live Memory Dump

The first priority in live memory triage is to preserve volatile evidence before it disappears. In this challenge, you will use `avml`, the same acquisition tool you practiced earlier, to save the system's memory into a file for offline analysis.

### Tasks

- Use the `avml` tool to capture the system's memory.
- Save the memory dump to a file named `evidence.raw`.

### Requirements

- All work must be performed in the `~/project` directory.
- The dump file must be named exactly `evidence.raw`.

### Examples

When the command succeeds, the output should look similar to this:

```plaintext
Acquiring volatile memory...
Memory dump saved to evidence.raw
```

### Hints

<details>
<summary>Hint: Reuse the acquisition workflow</summary>

You already practiced using `avml` to create a memory dump. The same tool works here with a different output filename.

</details>

*This step is checked by the lab.*

## 3. Perform Rapid String Triage

Before using a full forensic framework, it is often useful to do a rapid triage pass with `strings` and `grep`. This helps you quickly spot obvious indicators such as download URLs or plaintext credentials.

### Tasks

- Extract readable text from `evidence.raw` and save it to `extracted_strings.txt`.
- Filter that output for lines containing `http` or `password` and save the result to `triage_hits.txt`.

### Requirements

- All work must be performed in the `~/project` directory.
- The full `strings` output must be saved to `extracted_strings.txt`.
- The filtered results must be saved to `triage_hits.txt`.

### Examples

If the triage step works correctly, `triage_hits.txt` should look similar to this:

```plaintext
http://malicious-domain.com/payload.exe
operator=svc-backup&password=MemoryPass2026
```

### Hints

<details>
<summary>Hint: Reuse the strings workflow</summary>

You already practiced using `strings` to turn a memory dump into searchable text and `grep` to isolate suspicious lines.

</details>

*This step is checked by the lab.*

## 4. Identify the Profile and Suspicious Process

Once you have quick triage clues, move to structured analysis with Volatility. First determine the suggested memory profile, then list the running processes to identify the suspicious executable.

### Tasks

- Use `vol.py -f evidence.raw imageinfo` and save the output to `imageinfo.txt`.
- Use `vol.py -f evidence.raw --profile=WinXPSP2x86 pslist` and save the output to `pslist.txt`.

### Requirements

- Work in the `~/project` directory.
- You must use the `-f` flag with `vol.py`.
- The profile output must be saved to `imageinfo.txt`.
- The process list output must be saved to `pslist.txt`.

### Examples

Your process list should include a suspicious entry similar to this:

```plaintext
0x820e8da0 alg.exe                1648    652      7      104      0      0 2012-07-22 02:43:01 UTC+0000
```

### Hints

<details>
<summary>Hint: Reuse the Volatility workflow</summary>

You already practiced `imageinfo` and `pslist` in the Volatility lab. Use the same `vol.py -f <dump> ...` pattern here.

</details>

*This step is checked by the lab.*

## 5. Extract the C2 Address and Dump the Malicious Process

You now know the suspicious PID. The final step is to pull out the network evidence tied to that process and dump the suspicious executable for later malware analysis.

### Tasks

- Use `vol.py -f evidence.raw --profile=WinXPSP2x86 netscan` and save the output to `netscan.txt`.
- Extract the suspicious foreign address into a file named `c2.txt`.
- Use `vol.py -f evidence.raw --profile=WinXPSP2x86 procdump -p 1648 -D .` to dump the suspicious process.

### Requirements

- Work in the `~/project` directory.
- The network output must be saved to `~/project/netscan.txt`.
- The extracted address must be saved to `~/project/c2.txt`.
- `c2.txt` must contain only the suspicious foreign address.
- The dumped executable must appear as `executable.1648.exe` in `~/project`.

### Examples

Your saved C2 address should look similar to this:

```plaintext
41.168.106.16:8080
```

### Hints

<details>
<summary>Hint: Reuse netscan and procdump</summary>

You already practiced `netscan` and `procdump` in the Volatility lab. After saving the network output, use `grep` to isolate the foreign address you care about.

</details>

*This step is checked by the lab.*

## 6. Summary

You successfully completed a compact live-triage workflow.

By capturing volatile memory first, performing quick string triage, identifying the image profile, reviewing suspicious processes, extracting network artifacts, and dumping the suspicious executable, you followed a realistic forensic sequence that builds directly on the earlier labs. These memory forensics skills are valuable during incident response because they help you preserve evidence and move from raw data to actionable indicators quickly.

