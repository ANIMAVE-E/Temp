# Network Connectivity Troubleshooting

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Output Redirection, Connectivity Testing, Standard Streams, Network Interface Inspection, File Creation |
| Lab page | [https://labex.io/labs/linux-network-connectivity-troubleshooting-636420](https://labex.io/labs/linux-network-connectivity-troubleshooting-636420) |

> In this challenge, you will act as a DevOps Engineer tasked with diagnosing a service outage. You will learn to use ping, curl, and ip to distinguish between network and application failures.

## Steps

1. Introduction
2. Reachability Check (Ping) *(checked)*
3. Port Check (Curl) *(checked)*
4. Interface Inspection (ip addr) *(checked)*
5. Root Cause Analysis *(checked)*
6. Summary

---

## 1. Introduction

**Scenario:** Users can't access the internal dashboard.
**Question:** Is it the Network or the Service?

**Your Mission:**

1. Check Network (`ping`).
2. Check Application (`curl`).
3. Check Interface (`ip`).
4. Diagnose the root cause.

## 2. Reachability Check (Ping)

Verify the "wires" are working.

### Tasks

1. **Run the Connectivity Test**: Send exactly 4 ICMP echo requests to `127.0.0.1`.
2. **Save the Output**: Write the ping result to `~/project/ping_result.txt`.

### Requirements

- Ping the exact address `127.0.0.1`.
- Send exactly 4 packets.
- Save the command output to `~/project/ping_result.txt`.

### Examples

One valid pattern is to run `ping` with the option that limits the packet count, then redirect the output into a file under `~/project/`.

### Hints

<details>
<summary>Hint: Limit the packet count</summary>

Use the ping option that sends an exact number of packets, then redirect the output into the required file.

</details>

*This step is checked by the lab.*

## 3. Port Check (Curl)

Network is OK. Is the Web Server listening on Port 80?

### Tasks

1. **Test the Port**: Try to connect to `127.0.0.1:80` with `curl`.
2. **Capture the Result**: Save both standard output and error output to `~/project/port_check.txt`.

### Requirements

- Connect to the exact target `127.0.0.1:80`.
- Save the result to `~/project/port_check.txt`.
- Capture both normal output and error messages in that file.

### Examples

One valid pattern is to test the required target with `curl`, save the result into a file under `~/project/`, and use `2>&1` so error output is captured too.

### Hints

<details>
<summary>Hint: Save both success and error output</summary>

Run `curl` against the exact host and port, and redirect both standard output and standard error into the same file.

</details>

*This step is checked by the lab.*

## 4. Interface Inspection (ip addr)

Confirm interface configuration.

### Tasks

1. **Show Interface Details**: Display the system IP address configuration.
2. **Save the Output**: Write the result to `~/project/ip_config.txt`.

### Requirements

- Use `ip addr`.
- Save the full command output to `~/project/ip_config.txt`.
- The saved output must include the loopback address information.

### Examples

One valid pattern is to print the full interface address listing with `ip` and redirect that output into a file under `~/project/`.

### Hints

<details>
<summary>Hint: Save the full interface listing</summary>

Use the command that prints all interface address information and redirect the complete output into `~/project/ip_config.txt`.

</details>

*This step is checked by the lab.*

## 5. Root Cause Analysis

**Evidence:**

- Ping: Success (Network OK).
- Curl: Connection Refused (Port Closed).

### Tasks

1. **Decide the Cause**: Based on your earlier checks, decide whether the failure is `NETWORK` or `SERVICE`.
2. **Record the Conclusion**: Save exactly one uppercase word into `~/project/cause.txt`.

### Requirements

- Write the result to `~/project/cause.txt`.
- The file must contain exactly `SERVICE`.

### Examples

The final file should contain exactly one uppercase word that matches your diagnosis.

### Hints

<details>
<summary>Hint: Decide between network path and application listener</summary>

If ping works but the port test returns connection refused, the network path is available and the problem is with the service listening on that port.

</details>

*This step is checked by the lab.*

## 6. Summary

Congratulations! You have successfully identified the root cause of the outage.

In this troubleshooting challenge, you practiced the standard isolation workflow:

1. **Layer 3 Check**: `ping` verified that the server itself is running and the network stack is functional.
2. **Layer 7 Check**: `curl` revealed "Connection Refused," proving that the web server process was not running or not listening on the expected port.
3. **Conclusion**: By eliminating network issues, you pinpointed the failure to the **Service** itself.

This ability to distinguish "unreachable" (Network) from "refused" (Service) is a critical skill for any DevOps or System Engineer.

