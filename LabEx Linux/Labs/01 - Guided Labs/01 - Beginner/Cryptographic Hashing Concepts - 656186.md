# Cryptographic Hashing Concepts

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Security Controls, File Creation, Command Execution, File Comparison, Remediation Validation, Output Redirection, File Viewing |
| Lab page | [https://labex.io/labs/linux-cryptographic-hashing-concepts-656186](https://labex.io/labs/linux-cryptographic-hashing-concepts-656186) |

> In this lab, you will explore one-way cryptographic hash functions used for data integrity and password storage. You will manually generate MD5, SHA-1, and SHA-256 file hashes, alter a single byte of file content, and observe the "avalanche effect" that completely changes the resulting hash.

## Steps

1. Introduction
2. Generate File Hashes *(checked)*
3. Observe the Avalanche Effect *(checked)*
4. Verify File Integrity *(checked)*
5. Summary

---

## 1. Introduction

Cryptographic hashing is a fundamental concept in cybersecurity. A hash function is a mathematical algorithm that takes an input (or "message") of any size and produces a fixed-size string of characters, which typically looks like a random sequence of letters and numbers. This output is called a "hash value" or "digest."

Hashes are designed to be a one-way function, meaning you cannot easily reverse the hash back into its original data. They act as a unique digital fingerprint for files. If even a single byte of the original file changes, the resulting hash will change completely. This makes hashing incredibly useful for verifying data integrity, securely storing passwords, and identifying malicious files.

It is important to keep the goal of hashing separate from encryption. Encryption is reversible if you have the key. Hashing is not meant to be reversed at all. Its job is not to hide the contents of a file, but to give you a compact value you can compare later to answer a different question: "Has this data changed?"

In this lab, you will learn how to generate various types of hashes (MD5, SHA-1, and SHA-256) using built-in Linux commands. You will also observe the "avalanche effect" by making a tiny change to a file and comparing the hashes, and finally, you will learn how to automate file integrity checks.

## 2. Generate File Hashes

In this step, you will create a simple text file and generate different types of cryptographic hashes for it. Linux provides several built-in utilities for hashing, named after the algorithm they use, such as `md5sum`, `sha1sum`, and `sha256sum`.

All three commands do the same kind of task, but the trust you place in the result depends on the algorithm. In modern security work, MD5 and SHA-1 still appear in old tools and legacy workflows, but they are no longer trusted for strong integrity guarantees against deliberate attackers. SHA-256 is the modern baseline in many environments.

First, ensure you are in your default project directory. Then, create a text file named `message.txt` containing a simple greeting.

```bash
cd ~/project
echo "Hello, LabEx" > message.txt
```

Now, let's generate an MD5 hash for this file. MD5 (Message Digest 5) is an older hashing algorithm that produces a 128-bit hash value. While it is no longer considered secure against intentional tampering (due to vulnerabilities to collision attacks), it is still widely used for basic file corruption checks.

Run the following command to generate the MD5 hash:

```bash
md5sum message.txt
```

You should see an output similar to this:

```plaintext
578b3be929fb93266b019cc4e71ce29f  message.txt
```

Next, generate a SHA-1 hash. SHA-1 (Secure Hash Algorithm 1) produces a 160-bit hash value. Like MD5, it is considered cryptographically broken but is still encountered in legacy systems.

```bash
sha1sum message.txt
```

Notice that the resulting hash is longer than the MD5 hash:

```plaintext
69c026a13c0836407ad620232dc5f0298aa3278f  message.txt
```

Finally, generate a SHA-256 hash. SHA-256 is part of the SHA-2 family and produces a 256-bit hash. It is currently considered highly secure and is the industry standard for most cryptographic applications, including SSL certificates and blockchain technology.

```bash
sha256sum message.txt
```

The output will be significantly longer, reflecting the 256-bit size:

```plaintext
f2cdbfe2e86abe59a1bcb4d189a159a14e30f0dd403a06e6d75c241aa469954d  message.txt
```

Take a moment to observe how the same input file produces completely different outputs depending on the algorithm used, and how the length of the hash increases with the complexity of the algorithm.

*This step is checked by the lab.*

## 3. Observe the Avalanche Effect

In this step, you will explore a critical property of cryptographic hash functions known as the "avalanche effect." The avalanche effect means that a tiny change in the input data (even just a single bit) should result in a drastically different hash output. This property ensures that attackers cannot guess the original data by looking for patterns in the hash.

This property also explains why hashes are so useful in forensics and change detection. If two files have the same secure hash, that is strong evidence they are identical. If the hashes differ, you know the files are different, even if the visible change seems tiny or is buried deep inside a large file.

To demonstrate this, you will create a second file that is almost identical to your first file, with only one character changed.

Create a new file named `message_altered.txt` and change the uppercase "H" to a lowercase "h":

```bash
echo "hello, LabEx" > message_altered.txt
```

Now, you have two files: `message.txt` containing "Hello, LabEx" and `message_altered.txt` containing "hello, LabEx". The difference between them is just a single byte.

Let's generate the SHA-256 hashes for both files simultaneously to compare them side-by-side. You can pass multiple filenames to the `sha256sum` command:

```bash
sha256sum message.txt message_altered.txt
```

Examine the output carefully:

```plaintext
f2cdbfe2e86abe59a1bcb4d189a159a14e30f0dd403a06e6d75c241aa469954d  message.txt
713985530287a417570b5dd9cf25fa2249544dc4aeec8ae17eb39815dd5d89eb  message_altered.txt
```

Notice that the two hashes look completely unrelated. They do not share a common prefix, suffix, or any recognizable pattern, despite the input files differing only in the capitalization of one letter. This drastic transformation is the avalanche effect in action, proving that the hash function effectively scrambles the data.

*This step is checked by the lab.*

## 4. Verify File Integrity

In this step, you will learn how to use hashes to verify that a file has not been tampered with or corrupted. This is a common practice when downloading software from the internet; developers often provide a SHA-256 hash alongside the download link so you can verify the file's authenticity.

This process is really about two separate checks. First, you check integrity: did the bytes change in transit or on disk? Second, in a broader workflow, you care about authenticity: did the hash itself come from a trusted source? A correct hash comparison proves matching data, but it only proves trustworthy origin if the published hash was obtained from a trustworthy place.

First, you need to save the known good hash of your original file into a text file. You can do this using the `>` redirection operator, which takes the output of a command and writes it to a file.

Run the following command to save the hash of `message.txt` into a file named `hashes.txt`:

```bash
sha256sum message.txt > hashes.txt
```

You can view the contents of `hashes.txt` using the `cat` command to confirm it was saved correctly:

```bash
cat hashes.txt
```

Now, imagine you just downloaded `message.txt` and want to verify it against the hash provided in `hashes.txt`. The `sha256sum` command has a built-in check flag (`-c`) that reads a file containing hashes and automatically verifies the corresponding files.

Run the verification command:

```bash
sha256sum -c hashes.txt
```

You should see an output confirming the file is intact:

```plaintext
message.txt: OK
```

To see what happens when a file is corrupted or tampered with, let's modify the original `message.txt` file. We will append the word "tampered" to the end of the file using the `>>` operator.

```bash
echo "tampered" >> message.txt
```

Now, run the verification command again:

```bash
sha256sum -c hashes.txt
```

This time, the command will calculate the hash of the newly modified `message.txt`, compare it to the original hash stored in `hashes.txt`, and realize they do not match. You will see a failure warning:

```plaintext
message.txt: FAILED
sha256sum: WARNING: 1 computed checksum did NOT match
```

This failure alert is exactly how system administrators and security professionals detect unauthorized modifications to critical system files or malicious tampering with software downloads.

*This step is checked by the lab.*

## 5. Summary

In this lab, you explored the fundamental concepts of cryptographic hashing. You learned how to use Linux command-line tools like `md5sum`, `sha1sum`, and `sha256sum` to generate unique digital fingerprints for files. You observed the avalanche effect firsthand, seeing how a single-byte change in a file results in a completely different hash output. Finally, you practiced saving hashes and using the `-c` flag to automatically verify file integrity, a crucial skill for detecting data corruption and unauthorized tampering.

