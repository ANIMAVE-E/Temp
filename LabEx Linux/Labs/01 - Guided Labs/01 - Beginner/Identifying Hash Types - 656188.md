# Identifying Hash Types

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Password Security, Output Redirection, File Viewing, Text Field Extraction, Text Counting, Package Lifecycle, Command Execution |
| Lab page | [https://labex.io/labs/linux-identifying-hash-types-656188](https://labex.io/labs/linux-identifying-hash-types-656188) |

> In this lab, you will learn that before you can crack a stolen password hash, you must identify the algorithm that created it. You will analyze hash lengths manually and utilize automated tools like hashid to prepare unknown hashes for cracking.

## Steps

1. Introduction
2. Extract Hashes from Formats *(checked)*
3. Analyze Hash Lengths Manually *(checked)*
4. Use Automated Identifier Tools (hashid) *(checked)*
5. Prepare Hashes for Cracking *(checked)*
6. Summary

---

## 1. Introduction

In the world of cybersecurity and penetration testing, encountering stolen password hashes is a common scenario. However, before you can attempt to crack a hash to reveal the original plaintext password, you must first identify the cryptographic algorithm used to generate it. Different algorithms (like MD5, SHA-1, or bcrypt) require different cracking strategies and configurations.

That identification step is not optional. Password-cracking tools are not magic "decode" buttons. They need to know what transformation was originally applied so they can reproduce it correctly during guessing. If you choose the wrong algorithm or mode, even the correct password will not match.

In this lab, you will step into the shoes of a security analyst who has just obtained a mock database dump containing user credentials. You will learn how to extract these hashes, manually analyze their characteristics such as length and character sets, and use automated identification tools like `hashid`. Finally, you will learn how to map these identified hashes to specific modes required by popular password cracking software.

## 2. Extract Hashes from Formats

In this step, you will learn how to extract password hashes from a structured file. When you obtain a database dump or a system file, the hashes are usually mixed with other user data like IDs, usernames, and timestamps. To analyze and crack these hashes, you need to isolate them into a clean text file.

This is part of a larger workflow called data preparation. In real investigations, raw evidence is rarely handed to you in the exact format a tool wants. A large part of practical security work is turning messy source data into clean, focused input for the next stage of analysis.

Your current working directory is `/home/labex/project`. A mock database dump named `db_dump.txt` has been prepared for you. First, let's view the contents of this file to understand its structure.

Use the `cat` command to display the file:

```bash
cat db_dump.txt
```

You will see an output similar to this:

```plaintext
id,username,password_hash
1,admin,5f4dcc3b5aa765d61d8327deb882cf99
2,user1,b4b147bc522828731f1a016bfa72c073
3,user2,315f5bdb76d078c43b8ac0064e4a0164612b1fce77c869345bfc94c75894edd3
```

Notice that the file is formatted as comma-separated values (CSV). The first line is a header, and the actual hashes are located in the third column. To extract only the hashes, you can combine the `tail` and `cut` commands.

The `tail -n +2` command tells Linux to start reading from the second line, effectively skipping the header. The `cut -d',' -f3` command splits each line using a comma as the delimiter (`-d','`) and extracts the third field (`-f3`).

Run the following command to extract the hashes and save them into a new file named `extracted_hashes.txt`:

```bash
tail -n +2 db_dump.txt | cut -d',' -f3 > extracted_hashes.txt
```

Now, verify that the extraction was successful by viewing the new file:

```bash
cat extracted_hashes.txt
```

The output should now only contain the raw hash strings, ready for analysis:

```plaintext
5f4dcc3b5aa765d61d8327deb882cf99
b4b147bc522828731f1a016bfa72c073
315f5bdb76d078c43b8ac0064e4a0164612b1fce77c869345bfc94c75894edd3
```

*This step is checked by the lab.*

## 3. Analyze Hash Lengths Manually

In this step, you will learn how to manually identify potential hash algorithms by analyzing their character length. Cryptographic hash functions produce a fixed-length output regardless of the input size. By counting the number of characters in a hash, you can make an educated guess about the algorithm used.

The word "guess" matters here. Length and character set are fast clues, not final proof. Some formats share similar lengths, and some password storage schemes include salts, prefixes, or structured fields that change the visual pattern. Manual inspection is a useful first pass, but it should be treated as hypothesis building.

For example, an MD5 hash is always 128 bits long, which is represented as 32 hexadecimal characters. A SHA-256 hash is 256 bits long, represented as 64 hexadecimal characters.

Let's measure the length of the first hash from your extracted list. You can use the `echo` command with the `-n` flag (which prevents adding a new line character at the end) and pipe it to the `wc -c` command, which counts the number of characters.

Run the following command to count the characters of the first hash:

```bash
echo -n "5f4dcc3b5aa765d61d8327deb882cf99" | wc -c
```

You should see the following output:

```plaintext
32
```

A length of 32 characters consisting of hexadecimal digits (0-9 and a-f) strongly suggests that this is an MD5 hash.

Now, let's check the length of the third hash in your list. Run the following command:

```bash
echo -n "315f5bdb76d078c43b8ac0064e4a0164612b1fce77c869345bfc94c75894edd3" | wc -c
```

The output will be:

```plaintext
64
```

A length of 64 hexadecimal characters typically indicates a SHA-256 hash. Manual analysis is a great quick-check method, but it can sometimes be ambiguous because multiple algorithms might share the same output length. In the next step, you will use an automated tool to get more accurate results.

To complete the lab verification, you must save the two length results into a file named `hash_lengths.txt` in your project directory. Running the `wc -c` commands in the terminal is useful for learning, but the verification checks the saved file:

```bash
echo -n "5f4dcc3b5aa765d61d8327deb882cf99" | wc -c > hash_lengths.txt
echo -n "315f5bdb76d078c43b8ac0064e4a0164612b1fce77c869345bfc94c75894edd3" | wc -c >> hash_lengths.txt
```

You can confirm the file contents with:

```bash
cat hash_lengths.txt
```

The file should contain:

```plaintext
32
64
```

*This step is checked by the lab.*

## 4. Use Automated Identifier Tools (hashid)

In this step, you will learn how to use `hashid`, a popular automated tool written in Python that identifies the different types of hashes used to encrypt data. While manual analysis is useful, `hashid` evaluates the hash length, character set, and specific signatures to provide a prioritized list of possible algorithms.

Automated identification tools reduce guesswork, but they still give candidates rather than perfect truth. Analysts usually combine several sources of evidence: the hash format itself, where the hash came from, the operating system or application that produced it, and documentation about the target environment.

First, you need to install the `hashid` tool. Since you are using an Ubuntu-based environment, you can install it using the `apt-get` package manager.

Update your package list and install `hashid` by running the following commands:

```bash
sudo apt-get update
sudo apt-get install -y hashid
```

Once the installation is complete, you can use `hashid` by simply passing a hash string as an argument. Let's test it against the first hash you analyzed manually.

Run the following command:

```bash
hashid 5f4dcc3b5aa765d61d8327deb882cf99
```

The output will display a list of potential hash types, usually starting with the most likely candidates:

```plaintext
Analyzing '5f4dcc3b5aa765d61d8327deb882cf99'
[+] MD2
[+] MD5
[+] MD4
[+] Double MD5
[+] LM
[+] RIPEMD-128
...
```

As you can see, `hashid` confirms your manual analysis that MD5 is a highly probable algorithm for this hash.

You can also pass an entire file of hashes to `hashid`. This is extremely useful when dealing with large database dumps. Run the following command to analyze all the hashes you extracted earlier:

```bash
hashid extracted_hashes.txt
```

The tool will process each line in the file and output the possible algorithms for every individual hash, saving you a significant amount of time.

*This step is checked by the lab.*

## 5. Prepare Hashes for Cracking

In this final step, you will learn how to prepare your identified hashes for cracking software. Tools like Hashcat or John the Ripper require you to specify the exact algorithm mode before they can start cracking. If you provide the wrong mode, the tool will fail to crack the hash even if the password is in your wordlist.

This is the bridge between recognition and action. Hash identification answers "what am I looking at?" Mode selection answers "how should the cracking tool reproduce it?" Many beginners treat these as separate topics, but operationally they are one continuous workflow.

The `hashid` tool has built-in flags to display the specific mode numbers required by Hashcat (`-m`) and the format names required by John the Ripper (`-j`).

Let's find the Hashcat mode for the hashes in your extracted file. You will use the `-m` flag and redirect the output to a new file named `cracking_prep.txt` so you can reference it later when you actually perform the cracking.

Run the following command:

```bash
hashid -m extracted_hashes.txt > cracking_prep.txt
```

Now, view the contents of your preparation file:

```bash
cat cracking_prep.txt
```

You will see an output similar to this, which now includes the specific Hashcat mode numbers in brackets:

```plaintext
Analyzing '5f4dcc3b5aa765d61d8327deb882cf99'
[+] MD2 [Hashcat Mode: 3800]
[+] MD5 [Hashcat Mode: 0]
[+] MD4 [Hashcat Mode: 900]
...
Analyzing '315f5bdb76d078c43b8ac0064e4a0164612b1fce77c869345bfc94c75894edd3'
[+] SHA-256 [Hashcat Mode: 1400]
[+] Keccak-256 [Hashcat Mode: 5000]
...
```

From this output, you can determine that if you want to crack the first hash using Hashcat assuming it is MD5, you will need to use `-m 0`. For the third hash, assuming it is SHA-256, you will use `-m 1400`. Documenting these modes is a critical preparation step in any password auditing engagement.

*This step is checked by the lab.*

## 6. Summary

In this lab, you learned the essential pre-cracking steps required in password auditing. You started by extracting raw hashes from a structured database dump format. You then manually analyzed hash lengths to make educated guesses about their underlying algorithms. Recognizing the limitations of manual analysis, you installed and utilized `hashid` to automate the identification process. Finally, you learned how to extract specific Hashcat mode numbers, effectively bridging the gap between hash identification and the actual password cracking phase. These foundational skills are critical for any cybersecurity professional dealing with credential assessments.

