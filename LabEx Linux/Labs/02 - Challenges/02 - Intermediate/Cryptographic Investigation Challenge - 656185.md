# Cryptographic Investigation Challenge

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Output Redirection, File Viewing, Security Controls, Command Execution, Security Objectives, Authentication, Security Reporting |
| Lab page | [https://labex.io/labs/linux-cryptographic-investigation-challenge-656185](https://labex.io/labs/linux-cryptographic-investigation-challenge-656185) |

> In this challenge, you will step into the shoes of a cybersecurity analyst to decode an intercepted multi-layered secure communication. You must decode messages, verify digital signatures, identify cryptographic algorithms, and decrypt the final payload.

## Steps

1. Introduction
2. Decode Initial Message *(checked)*
3. Verify Digital Signature *(checked)*
4. Identify Cryptographic Algorithm *(checked)*
5. Decrypt Final Payload *(checked)*
6. Summary

---

## 1. Introduction

You are a newly appointed cybersecurity analyst for a global intelligence network. Your monitoring systems have just intercepted a highly suspicious, multi-layered encrypted package from an unknown source. The package contains a locked archive, a digital signature, and an encoded message.

Your mission is to systematically break down these layers. You need to decode the initial text to find clues, verify the sender's digital signature to ensure the package hasn't been tampered with, identify the hidden cryptographic algorithms used to secure the core data, and finally, successfully decrypt the final payload to reveal the secret communication. The clock is ticking, and the security of the network depends on your cryptographic skills!

## 2. Decode Initial Message

The first layer of the intercepted package is a file named `intercepted_message.txt`. At first glance, it looks like a random string of characters. However, as an experienced analyst, you recognize the characteristic padding and character set of a common encoding scheme used to safely transmit binary data over text-based protocols.

Your task is to decode this file and save the readable output to a new file. This clue will be vital for the final decryption phase.

### Tasks

- Identify the encoding method used in `intercepted_message.txt`.
- Decode the contents of `intercepted_message.txt`.
- Save the decoded output to a new file named `decoded_clue.txt` in your working directory.

### Requirements

- Your working directory must be `/home/labex/project`.
- The output file must be exactly named `decoded_clue.txt`.
- `decoded_clue.txt` must contain the decoded readable message, not the original Base64 text.

### Examples

After completing this step, reading `decoded_clue.txt` should reveal a sentence that mentions an encryption algorithm and a password clue.

### Hints

<details>
<summary>Hint: Encoding Identification</summary>

Look at the characters in the file. Do they consist of uppercase letters, lowercase letters, numbers, and maybe an equals sign at the end? This is a classic sign of Base64 encoding.
  
</details>

<details>
<summary>Hint: Decoding Command</summary>

Linux has a built-in command line utility named after the encoding scheme that can be used with the `-d` flag to decode. You can use standard output redirection (`>`) to save the result to a file.

</details>

*This step is checked by the lab.*

## 3. Verify Digital Signature

Now that you have the clue, you must ensure the integrity and authenticity of the operational directive. The package contains a cleartext file `directive.txt`, its detached digital signature `directive.txt.sig`, and the sender's public key `public_key.asc`.

Before trusting the directive, you must import the sender's public key into your local keyring and verify the signature against the directive file to ensure it was not forged by an adversary.

### Tasks

- Import the provided public key (`public_key.asc`) into your GPG keyring.
- Verify the detached signature (`directive.txt.sig`) against the cleartext file (`directive.txt`).

### Requirements

- Your working directory must be `/home/labex/project`.
- Use the GNU Privacy Guard (`gpg`) tool for both importing and verifying.

### Examples

When the signature is valid, GPG will report a `Good signature` message for the imported sender identity. In lab environments, you may also see a warning that the key is not certified with a trusted signature. That warning is acceptable here as long as the `Good signature` result appears.

### Hints

<details>
<summary>Hint: Importing Keys</summary>

The GPG tool has an `--import` flag specifically designed for adding new keys from a file into your local keyring.
  
</details>

<details>
<summary>Hint: Verifying Signatures</summary>

To check a signature, you can use the `--verify` flag with the GPG tool. You typically provide the signature file followed by the data file it signs.

</details>

*This step is checked by the lab.*

## 4. Identify Cryptographic Algorithm

The signature is valid, meaning the communication is authentic. Now, turn your attention to the `decoded_clue.txt` you generated in the first step. This file contains critical intelligence about the final encrypted payload (`payload.enc`).

You need to extract the specific cryptographic algorithm and the password mentioned in the clue to prepare for the final breach.

### Tasks

- Read the contents of `decoded_clue.txt`.
- Identify the exact encryption algorithm mentioned in the text.
- Identify the password required for decryption.
- Create a new file named `algorithm_info.txt` and write the name of the algorithm on the first line, and the password on the second line.

### Requirements

- Your working directory must be `/home/labex/project`.
- The file `algorithm_info.txt` must contain exactly two lines: the algorithm (e.g., AES-128-ECB) and the password.

### Examples

After completing this step, `algorithm_info.txt` should look like this:

```plaintext
AES-256-CBC
SecretAgent007
```

### Hints

<details>
<summary>Hint: Reading Files</summary>

Use a standard command-line utility like `cat` to display the contents of the text file to your terminal so you can read the message.
  
</details>

<details>
<summary>Hint: Extracting Information</summary>

Carefully read the sentence in the decoded clue. The algorithm usually has a format like ALGO-KEYSIZE-MODE, and the password is explicitly stated within quotes. You can use `echo` with redirection (`>` for the first line, `>>` for the second line) to create the new file.

</details>

*This step is checked by the lab.*

## 5. Decrypt Final Payload

You have gathered all the necessary intelligence. You know the encryption algorithm and you have the password. The final step in your mission is to decrypt the `payload.enc` file to reveal the ultimate secret message.

You will use a robust, industry-standard toolkit for cryptography to perform the decryption and complete your investigation.

### Tasks

- Use the appropriate command-line tool to decrypt `payload.enc`.
- Apply the algorithm and password you discovered in the previous steps.
- Save the decrypted output to `/home/labex/project/unlocked_secret.txt`.

### Requirements

- Your working directory must be `/home/labex/project`.
- Use the `openssl` command with the `enc` module.
- Remember to use the `-d` flag for decryption and `-pbkdf2` as it is the modern standard for key derivation used during the encryption process.
- `unlocked_secret.txt` must contain the readable plaintext message, not binary ciphertext.

### Examples

After a successful decryption, `unlocked_secret.txt` should contain a readable mission message instead of binary ciphertext.

### Hints

<details>
<summary>Hint: Decryption Tool</summary>

The `openssl enc` command is your primary tool here. You will need to specify the cipher type you found (prefixed with a dash, like `-aes-128-cbc`).
  
</details>

<details>
<summary>Hint: Command Structure</summary>

A typical decryption command looks like this: `openssl enc -d -[algorithm] -in [input_file] -out [output_file] -k [password] -pbkdf2`. Replace the bracketed placeholders with your actual findings.

</details>

*This step is checked by the lab.*

## 6. Summary

Congratulations, Special Agent! You have successfully intercepted and dismantled a complex secure communication package.

By completing this mission, you have demonstrated practical skills in Base64 decoding, GPG digital signature verification, and OpenSSL file decryption. These are fundamental techniques used daily by cybersecurity professionals to analyze threats, verify data integrity, and secure sensitive information. Your analytical skills have proven invaluable to the network's security, and you are now better equipped to handle real-world cryptographic challenges.

