# Analyzing Memory with Strings

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Digital Forensics, Output Redirection, Text Pattern Searching, File Metadata, File Viewing, Password Security |
| Lab page | [https://labex.io/labs/linux-analyzing-memory-with-strings-656200](https://labex.io/labs/linux-analyzing-memory-with-strings-656200) |

> In this lab, you will learn how to perform rapid triage on memory dumps using basic Linux command-line utilities like strings and grep to extract highly visible indicators of compromise.

## Steps

1. Introduction
2. Extract Readable Strings *(checked)*
3. Search for Suspicious URLs *(checked)*
4. Extract Plaintext Passwords *(checked)*
5. Summary

---

## 1. Introduction

Memory forensics is a critical skill in incident response and malware analysis. When a system is compromised, the system's Random Access Memory (RAM) often contains valuable evidence that is not written to the hard drive, such as active network connections, running processes, and even plaintext passwords or malicious URLs.

While advanced frameworks like Volatility are powerful for deep memory analysis, they can be complex and time-consuming to set up. In many cases, you can perform a rapid triage of a memory dump using basic Linux command-line utilities.

That distinction between triage and deep analysis is important. Triage aims to answer urgent questions quickly, such as whether the host contacted a suspicious domain or whether plaintext credentials are visible. Deep analysis aims to reconstruct structure and behavior more completely.

In this lab, you will learn how to use the `strings` and `grep` commands to quickly search through a raw memory image and extract highly visible indicators of compromise (IOCs).

## 2. Extract Readable Strings

In this step, you will learn how to extract human-readable text from a binary file.

The `strings` command does not understand processes, sockets, or memory structures. It simply pulls printable text out of the binary blob. That simplicity is also its strength: it is fast, widely available, and often enough to reveal obvious clues early in an investigation.

When you capture a memory dump, the resulting file is a massive binary blob containing everything that was in the system's RAM. You cannot simply open this file in a text editor because the non-printable binary characters will cause the editor to crash or display gibberish.

The Linux `strings` command is designed specifically for this problem. It scans a file and prints out any sequence of printable characters that is at least four characters long (by default). This allows you to filter out the binary noise and focus on the readable text.

First, let's verify that our simulated memory dump file exists in your current working directory (`~/project`). Use the `ls` command to list the files:

```bash
ls -l memory.dmp
```

You should see an output similar to this:

```plaintext
-rw-r--r-- 1 labex labex 3145903 Sep 15 10:00 memory.dmp
```

Now, use the `strings` command to extract all readable text from `memory.dmp`. Since the output can be very long, we will use the `>` operator to redirect the output into a new text file named `extracted_strings.txt`. This makes it much easier to search through the data later.

```bash
strings memory.dmp > extracted_strings.txt
```

This command might take a few seconds to complete depending on the size of the file. Once it finishes, you can use the `head` command to view the first 10 lines of the newly created text file to confirm it worked:

```bash
head -n 10 extracted_strings.txt
```

The output will look like random fragments of text, which is normal since it is extracting random printable sequences from the binary data:

```plaintext
#Qp
t$!
...
```

You have successfully converted the binary memory dump into a searchable text format.

*This step is checked by the lab.*

## 3. Search for Suspicious URLs

In this step, you will search the extracted strings for suspicious URLs. Malware often leaves traces of web addresses in memory when it downloads additional payloads or communicates with a Command and Control (C2) server.

Searching for URLs is a practical IOC-first approach. Instead of trying to understand all memory contents at once, you begin with concrete indicators that can be blocked, searched in logs, or pivoted on in other systems such as proxies, DNS records, or firewall telemetry.

To find these URLs, we will use the `grep` command. `grep` is a powerful text-search utility that looks for specific patterns within a file.

We want to search for any web links, which typically start with "http" or "https". We will use the `-i` option with `grep` to make our search case-insensitive, ensuring we catch variations like "HTTP" or "Http".

Run the following command to search for "http" in your extracted strings file and save the results to a new file named `suspicious_urls.txt`:

```bash
grep -i "http" extracted_strings.txt > suspicious_urls.txt
```

Now, let's view the contents of the `suspicious_urls.txt` file using the `cat` command:

```bash
cat suspicious_urls.txt
```

You should see the malicious URLs that were hidden within the memory dump:

```plaintext
http://malicious-domain.com/payload.exe
https://suspicious-login.net/auth
```

By isolating these URLs, an incident responder can quickly block these domains on the network firewall or investigate them further to understand the nature of the attack.

*This step is checked by the lab.*

## 4. Extract Plaintext Passwords

In this step, you will search the memory dump for plaintext passwords. When users log into applications, websites, or databases, their credentials are often temporarily stored in RAM. If a system is compromised, attackers can dump the memory to steal these passwords.

This is one reason memory compromise is so serious. Even if passwords are stored safely on disk, they may still appear temporarily in plaintext during authentication or application runtime. Memory analysis therefore helps incident responders judge credential exposure, not just malware presence.

We will use the `grep` command again, but this time we will search for common keywords associated with credentials, such as "password".

Run the following command to search for the word "password" (case-insensitive) in the extracted strings file, and save the output to a file named `passwords.txt`:

```bash
grep -i "password" extracted_strings.txt > passwords.txt
```

Next, use the `cat` command to display the contents of the `passwords.txt` file:

```bash
cat passwords.txt
```

You should see the extracted credentials:

```plaintext
user=admin&password=SuperSecretPassword123
db_password=Admin@2026
```

Finding plaintext passwords in a memory dump is a critical discovery during an investigation. It tells the incident response team exactly which accounts have been compromised, allowing them to immediately reset those passwords and secure the affected systems.

*This step is checked by the lab.*

## 5. Summary

Congratulations! You have successfully completed the Analyzing Memory with Strings lab.

In this lab, you learned how to perform a rapid triage of a raw memory dump without needing complex forensic frameworks. You used the `strings` command to extract human-readable text from a binary file, and then utilized the `grep` command to filter that text for critical indicators of compromise, such as malicious URLs and plaintext passwords. These fundamental Linux command-line skills are essential for quick and effective incident response.

