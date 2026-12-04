# Open Port Discovery

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Network Connection Inspection, Connectivity Testing, Command Execution, Network Security, Web Application Risks |
| Lab page | [https://labex.io/labs/linux-open-port-discovery-596222](https://labex.io/labs/linux-open-port-discovery-596222) |

> In this challenge, you'll act as a junior security analyst tasked with investigating a server. You will use common Linux tools to discover an unusual open port and retrieve a hidden flag to resolve a security alert.

## Steps

1. Introduction
2. Open Port Discovery Challenge (Advanced Version) *(checked)*
3. Open Port Discovery Challenge (Beginner Version) *(checked)*
4. Summary

---

## 1. Introduction

You are a junior System Administrator at a fast-growing tech company. This morning, the automated monitoring system triggered an alert for unusual network activity on one of the internal development servers. It's your first real investigation!

Your mission is to identify any unauthorized services running on the server. A senior engineer has left you a note: "If you find a rogue service, it might contain a flag. Retrieve it to confirm the breach." This is your chance to prove your skills in a real-world scenario. Let's get to work!

## 2. Open Port Discovery Challenge (Advanced Version)

Investigate the local machine for suspicious open ports and retrieve a hidden flag. This challenge is designed for advanced users who know their way around network reconnaissance, with no hints provided to test your expertise.

### Your Mission

**Retrieve the flag from the hidden service running on an unusual port.**

**Flag Format: `FLAG{...}`**

If you're finding this challenge too difficult, don't worry! You can always skip to the next step for a beginner-friendly version with detailed guidance.

*This step is checked by the lab.*

## 3. Open Port Discovery Challenge (Beginner Version)

> **Reminder:** If you have already completed Step 1, you can directly click "Continue" to proceed.

Your mission is to investigate the local machine (`localhost`) for any suspicious open ports. Once you find one, you'll need to interact with the service running on it to find and retrieve a hidden flag.

#### Tasks

1. Use a port scanning tool to scan `localhost` for open TCP ports.
2. Identify the unusual, non-standard open port from the scan results.
3. Use a command-line tool to interact with the service running on the discovered port.
4. Find and access the `/flag` endpoint on the service to retrieve the flag.

#### Requirements

- You must use the `nmap` command to perform the port scan.
- You must use the `curl` command to interact with the web service and retrieve the flag.
- The flag is located at the `/flag` path on the discovered service.

#### Examples

An attempt to scan ports with `nmap` will show open ports. You should find an unusual port.

Once you find an open port (e.g., `9000`), you can use `curl` to see what it's serving:

```bash
curl http://localhost:9000
```

The final output after accessing the `/flag` endpoint should look like this, revealing the flag:

```plaintext
FLAG{xxxx}
```

#### Hints

- To see how to use `nmap` to scan the local machine, you can check its manual page with the command `man nmap`. A basic scan is often enough.
- Once you find an open port (e.g., `9000`), you can use `curl` to see what it's serving. For example: `curl http://localhost:9000`.
- Web services have different pages, or "endpoints". If the main page doesn't have the flag, remember that your goal is to check the `/flag` endpoint.

*This step is checked by the lab.*

## 4. Summary

In this challenge, you learned how to use `nmap` to scan for open ports and `curl` to interact with web services. You also learned how to retrieve a hidden flag from a service running on an unusual port.

