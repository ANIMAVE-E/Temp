# Multi-Layer Crypto Triage

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Output Redirection, Security Controls, File Viewing, Security Objectives, Remediation Validation, Text Pattern Searching, Command Execution |
| Lab page | [https://labex.io/labs/multi-layer-crypto-triage-657547](https://labex.io/labs/multi-layer-crypto-triage-657547) |

> In this challenge, you will decode a clue, verify file integrity, identify the symmetric encryption algorithm in use, and recover the final plaintext from an encrypted artifact.

## Steps

1. Introduction
2. Classify the Protected Artifacts *(checked)*
3. Verify Integrity Clues *(checked)*
4. Identify the Required Algorithms *(checked)*
5. Recover the Final Plaintext *(checked)*
6. Summary

---

## 1. Introduction

The cryptography labs in Module 17 separated three ideas that beginners often confuse: encoding, hashing, and encryption. This challenge asks you to use all three correctly instead of treating every protected artifact the same way.

You will decode a Base64 clue, verify a SHA-256 integrity file, identify the encryption mode used for a protected message, and then decrypt the final artifact with OpenSSL.

## 2. Classify the Protected Artifacts

Start with the simplest protection layer. Base64 is encoding, not encryption. Decode the clue first so you can reuse the recovered value later in the challenge.

### Tasks

- Decode `passphrase.b64`.
- Save the decoded value to `decoded_clue.txt`.

### Requirements

- Work in the `~/project` directory.
- Use a decoding command rather than typing the answer manually.
- Read from `~/project/passphrase.b64`.
- Save the decoded value to `~/project/decoded_clue.txt`.
- `decoded_clue.txt` must contain only `LabExCrypto!`.

### Examples

One valid command is:

```bash
cd ~/project
base64 -d passphrase.b64 > decoded_clue.txt
```

The final file should look like:

```plaintext
LabExCrypto!
```

### Hints

<details>
<summary>Hint: Encoding is reversible without a secret key</summary>

That is exactly why Base64 should be decoded, not “cracked.”

</details>

<details>
<summary>Hint: Save the decoded value for later reuse</summary>

This clue becomes useful when you reach the encrypted artifact.

</details>

*This step is checked by the lab.*

## 3. Verify Integrity Clues

The next artifact is about integrity, not secrecy. Use the supplied SHA-256 checksum file to confirm whether the reference file is intact, then save the verification result.

### Tasks

- Verify `integrity_target.txt` against `integrity_target.txt.sha256`.
- Save the verification output to `integrity_check.txt`.
- Save the integrity status to `integrity_status.txt`.

### Requirements

- Work in the `~/project` directory.
- Use `sha256sum -c`.
- Verify `~/project/integrity_target.txt` with `~/project/integrity_target.txt.sha256`.
- Save the command output to `~/project/integrity_check.txt`.
- Save the final status token to `~/project/integrity_status.txt`.
- `integrity_status.txt` must contain only `OK`.

### Examples

One valid workflow is:

```bash
cd ~/project
sha256sum -c integrity_target.txt.sha256 > integrity_check.txt
grep -o "OK" integrity_check.txt > integrity_status.txt
```

The final status file should look like:

```plaintext
OK
```

### Hints

<details>
<summary>Hint: Let the checksum tool do the verification</summary>

This step is about using the stored hash to validate integrity, not comparing strings by hand.

</details>

<details>
<summary>Hint: Save only the final status token</summary>

That keeps the verification artifact short and easy to test.

</details>

*This step is checked by the lab.*

## 4. Identify the Required Algorithms

Now move to the encrypted artifact. Before decrypting, identify which symmetric algorithm the earlier operator used so your OpenSSL command matches the artifact correctly.

### Tasks

- Inspect `algorithm_hint.txt`.
- Save the symmetric encryption algorithm to `crypto_algorithm.txt`.

### Requirements

- Work in the `~/project` directory.
- Read the algorithm clue from `~/project/algorithm_hint.txt`.
- Save only the algorithm name to `~/project/crypto_algorithm.txt`.
- `crypto_algorithm.txt` must contain only `aes-256-cbc`.

### Examples

The final file should look like:

```plaintext
aes-256-cbc
```

### Hints

<details>
<summary>Hint: Focus on the OpenSSL mode flag</summary>

In an `openssl enc` command, the algorithm appears directly after `enc -`.

</details>

<details>
<summary>Hint: Save only the algorithm name</summary>

You do not need the full command in this artifact.

</details>

*This step is checked by the lab.*

## 5. Recover the Final Plaintext

You now have everything required for decryption: the recovered passphrase and the algorithm name. Use OpenSSL to decrypt the protected file and save the plaintext.

### Tasks

- Decrypt `final_message.enc` with OpenSSL.
- Use the passphrase saved in `decoded_clue.txt`.
- Save the recovered plaintext to `final_plaintext.txt`.

### Requirements

- Work in the `~/project` directory.
- Use `openssl enc -d`.
- Read the passphrase from `~/project/decoded_clue.txt`.
- Decrypt `~/project/final_message.enc`.
- Save the plaintext to `~/project/final_plaintext.txt`.
- `final_plaintext.txt` must contain `Attack chains depend on correct crypto triage.`

### Examples

One valid command is:

```bash
cd ~/project
openssl enc -d -aes-256-cbc -pbkdf2 \
  -in final_message.enc \
  -out final_plaintext.txt \
  -pass file:decoded_clue.txt
```

The final file should look like:

```plaintext
Attack chains depend on correct crypto triage.
```

### Hints

<details>
<summary>Hint: Reuse the recovered passphrase as a file</summary>

OpenSSL can read the password directly from a file, which avoids quoting mistakes.

</details>

<details>
<summary>Hint: Match the algorithm exactly</summary>

The decryption command must use the same algorithm that was used to create the encrypted file.

</details>

*This step is checked by the lab.*

## 6. Summary

In this challenge, you decoded a Base64 clue, verified a SHA-256 integrity file, identified the correct symmetric algorithm, and decrypted the final protected message. That sequence reinforces the practical difference between encoding, integrity verification, and encryption.

