# Credential Recovery Operation

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Password Security, Output Redirection, File Viewing, Text Stream Editing, File Creation, Command Execution |
| Lab page | [https://labex.io/labs/linux-credential-recovery-operation-656190](https://labex.io/labs/linux-credential-recovery-operation-656190) |

> In this challenge, you act as a penetration tester who has dumped an Active Directory password database. You will generate a contextual wordlist, identify the hash type, apply mutation rules, and recover the Domain Administrator's password.

## Steps

1. Introduction
2. Generate Target Context Wordlist *(checked)*
3. Identify Enterprise Hash Algorithm *(checked)*
4. Apply Mutation Rules *(checked)*
5. Recover the Admin Credential *(checked)*
6. Summary

---

## 1. Introduction

You are a lead penetration tester engaged in a red team assessment for a large, highly secure organization. During your simulated attack, you successfully breached the internal network and extracted a critical password hash belonging to the Domain Administrator from the Active Directory server.

The client's IT department boasts that their password policy is unbreakable, requiring complex combinations of corporate keywords and years. Your mission is to prove them wrong by recovering the plaintext password.

You have gathered some corporate literature and know their naming conventions. To succeed, you must dynamically build a custom contextual wordlist from their public profile, identify the exact cryptographic hash algorithm used in their environment, configure advanced mutation rules to mimic their password policy, and finally, crack the hash to gain ultimate domain control. The clock is ticking, and the red team is counting on you.

## 2. Generate Target Context Wordlist

As a seasoned penetration tester, you know that users often base their passwords on familiar words, such as their company name or corporate values. A local company profile page is available for you to scrape.

Your first objective is to scrape this page and extract potential base words to build a custom dictionary. This contextual wordlist will serve as the foundation for your password cracking attempt.

### Tasks

- Scrape the local company profile page for useful words.
- Save the formatted word list to `/home/labex/project/base_words.txt`.

### Requirements

- All operations must be performed within the `/home/labex/project` directory.
- The final output file must be named `base_words.txt`.
- Use the same website word-scraping approach you practiced in the first lab of this module.

### Examples

After completing this step, `base_words.txt` should contain individual words such as:

```plaintext
Global
Enterprise
corporate
security
```

### Hints

<details>
<summary>Hint: Reuse the earlier scraping workflow</summary>

You already practiced generating a contextual wordlist from a website in the first lab of this module. The same tool can scrape a local page served over HTTP.
  
</details>

<details>
<summary>Hint: Local target URL</summary>

The local profile page is available on `http://localhost:8080`. Save the scraped words directly into `base_words.txt`.

</details>

*This step is checked by the lab.*

## 3. Identify Enterprise Hash Algorithm

With your base wordlist ready, you must now turn your attention to the dumped credential. The hash is stored in a file named `admin.hash` in your working directory.

Before you can attempt to crack a hash, you must identify the cryptographic algorithm used to generate it. Different systems use different hashing algorithms. Since you extracted this from a Windows Active Directory environment, you need to determine the specific hash type and find its corresponding module number in your cracking tool.

### Tasks

- Inspect the contents of the `admin.hash` file to analyze the hash string.
- Determine the hash algorithm typically used in modern Windows Active Directory environments.
- Identify the specific numeric "hash mode" used by Hashcat for this algorithm.
- Write only this numeric mode to `/home/labex/project/hash_mode.txt`.

### Requirements

- All operations must be performed within the `/home/labex/project` directory.
- The file `hash_mode.txt` must contain only the numeric value of the Hashcat mode.

### Examples

If you determine the hash is MD5 (which uses Hashcat mode 0), your file should contain:

```plaintext
0
```

### Hints

<details>
<summary>Hint: Analyzing the hash</summary>

Count the characters in the hash string. It is 32 hexadecimal characters long, which equals 128 bits. This is a common length for several older algorithms, including MD5 and NTLM.
  
</details>

<details>
<summary>Hint: Active Directory Hashes</summary>

Windows Active Directory environments predominantly use the NTLM algorithm for storing passwords. You can use `hashcat --help` and search for "NTLM" to find the correct mode number.

</details>

*This step is checked by the lab.*

## 4. Apply Mutation Rules

You have the base words and you know the hash type. However, the target organization enforces a strict password policy. Employees are required to append the current year to their base passwords.

To simulate this policy, you need to create a custom mutation rule. Hashcat uses rule files to dynamically modify words from a dictionary during the cracking process. You will write a rule that appends the string `2026` to every word in your base wordlist.

### Tasks

- Create a Hashcat rule file named `custom.rule`.
- Write a rule using Hashcat syntax that appends the characters `2`, `0`, `2`, and `6` to the end of a word.
- Save the rule file to `/home/labex/project/custom.rule`.

### Requirements

- The rule file must be located at `/home/labex/project/custom.rule`.
- You must use the correct Hashcat rule syntax for appending characters.

### Examples

If your base word is `Password`, applying your rule should mutate it to `Password2026`.

### Hints

<details>
<summary>Hint: Hashcat rule syntax</summary>

In Hashcat, the rule to append a single character is `$`. For example, to append the letter 'A', the rule is `$A`.
  
</details>

<details>
<summary>Hint: Appending multiple characters</summary>

To append multiple characters, you must chain the append rules together separated by spaces. For example, to append "12", the rule would be `$1 $2`.

</details>

*This step is checked by the lab.*

## 5. Recover the Admin Credential

The final phase of your operation has arrived. You have successfully gathered all the necessary components: the target hash (`admin.hash`), the contextual wordlist (`base_words.txt`), the identified hash mode, and the custom mutation rule (`custom.rule`).

It is time to launch the cracking tool and recover the Domain Administrator's plaintext password. Since you are operating in a simulated environment without dedicated GPU hardware, you will need to instruct your tool to utilize the CPU.

### Tasks

- Execute Hashcat against the `admin.hash` file.
- Utilize the `base_words.txt` dictionary and apply your `custom.rule` file.
- Ensure you specify the correct hash mode you identified earlier.
- Once the password is recovered, save only the plaintext password to `/home/labex/project/cracked_password.txt`.

### Requirements

- All operations must be performed within the `/home/labex/project` directory.
- Use the `--force` flag with Hashcat to allow it to run on the CPU in this environment.
- The final recovered password must be saved exactly as it appears into `/home/labex/project/cracked_password.txt`.

### Examples

In this challenge, the recovered password should be:

```plaintext
Enterprise2026
```

### Hints

<details>
<summary>Hint: Hashcat command structure</summary>

The basic structure for a Hashcat dictionary attack with rules is: `hashcat -m [mode] -a 0 [hash_file] [wordlist] -r [rule_file] --force`.
  
</details>

<details>
<summary>Hint: Viewing the result</summary>

After Hashcat successfully cracks the hash, use `--show` to extract just the recovered plaintext password and save it into your output file.

</details>

*This step is checked by the lab.*

## 6. Summary

Congratulations! You have successfully completed the Credential Recovery Operation.

In this challenge, you demonstrated the critical skills of a penetration tester by dynamically generating a contextual wordlist from corporate literature, identifying an enterprise-grade cryptographic hash algorithm, and crafting custom mutation rules to bypass complex password policies. By combining these techniques, you successfully recovered a highly privileged credential.

These skills are essential in real-world red team engagements and security audits, highlighting the importance of not only enforcing password complexity but also avoiding predictable corporate patterns. Excellent work!

