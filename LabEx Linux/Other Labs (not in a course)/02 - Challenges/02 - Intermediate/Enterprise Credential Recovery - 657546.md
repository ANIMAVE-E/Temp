# Enterprise Credential Recovery

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Password Security, Output Redirection, Text Field Extraction, File Viewing, Command Execution, Text Pattern Searching |
| Lab page | [https://labex.io/labs/enterprise-credential-recovery-657546](https://labex.io/labs/enterprise-credential-recovery-657546) |

> In this challenge, you will identify a live hash format, build a targeted wordlist from contextual clues, crack the priority account hash with John the Ripper, and recover the final credential.

## Steps

1. Introduction
2. Identify the Hash Format *(checked)*
3. Build the Contextual Wordlist *(checked)*
4. Apply the Cracking Strategy *(checked)*
5. Recover the Priority Credential *(checked)*
6. Summary

---

## 1. Introduction

Module 18 introduced the standard offline cracking workflow: identify the hash type first, build a targeted wordlist from real context, then run the cracking tool against the recovered material. This challenge asks you to apply that exact sequence instead of working from prewritten cracking notes.

You will identify a live hash, create a focused wordlist from organization-specific clues, run John the Ripper against the priority account, and recover the final credential pair.

## 2. Identify the Hash Format

Never start cracking before you know what you are attacking. Use a hash identification tool against the recovered hash file, then save the algorithm family you plan to use with John.

### Tasks

- Analyze `priority_hash.txt` with a hash identification tool.
- Save the identification output to `hashid_report.txt`.
- Save the selected hash family to `hash_type.txt`.

### Requirements

- Work in the `~/project` directory.
- Use `hashid` or an equivalent hash identification tool.
- Read the recovered hash from `~/project/priority_hash.txt`.
- Save the identification output to `~/project/hashid_report.txt`.
- Save the selected John format name to `~/project/hash_type.txt`.
- `hash_type.txt` must contain only `md5crypt`.

### Examples

One valid workflow is:

```bash
cd ~/project
cut -d: -f2 priority_hash.txt | hashid > hashid_report.txt
echo "md5crypt" > hash_type.txt
```

The final file should look like:

```plaintext
md5crypt
```

### Hints

<details>
<summary>Hint: Feed the raw hash string into the identifier</summary>

The username field is useful later, but the identification tool only needs the hash itself.

</details>

<details>
<summary>Hint: Save the family name that matches John's cracking format</summary>

Choose the format name that corresponds to the recovered hash and is accepted by John for this cracking run.

</details>

*This step is checked by the lab.*

## 3. Build the Contextual Wordlist

Blind wordlists waste time. Use the organization and password pattern clues to build a small targeted list that includes the likely priority password candidate.

### Tasks

- Build `examplecorp_custom.txt` from the clues in `context_clues.txt`.
- Make sure the list includes the likely password candidate for the CEO account.

### Requirements

- Work in the `~/project` directory.
- Build the list from the clues stored in `~/project/context_clues.txt`.
- Save the wordlist to `~/project/examplecorp_custom.txt`.
- `examplecorp_custom.txt` must include `Winter2027!`.

### Examples

One valid targeted list could look like:

```plaintext
ExampleCorp
Winter2027!
ExampleCorp2027!
```

### Hints

<details>
<summary>Hint: Combine the observed password pieces</summary>

The clues already tell you the season keyword, year suffix, and symbol pattern.

</details>

<details>
<summary>Hint: Keep the list small and relevant</summary>

This step is about context-driven cracking, not generating millions of guesses.

</details>

*This step is checked by the lab.*

## 4. Apply the Cracking Strategy

With the hash type and targeted wordlist ready, run John the Ripper against the priority account hash. Save the cracking session output so you can review what happened.

### Tasks

- Use John the Ripper to crack `priority_hash.txt`.
- Use `examplecorp_custom.txt` as the wordlist.
- Save the cracking session output to `john_run.txt`.

### Requirements

- Work in the `~/project` directory.
- Use John the Ripper.
- Use `~/project/examplecorp_custom.txt` as the wordlist.
- Save the cracking session output to `~/project/john_run.txt`.
- The cracking workflow must target `priority_hash.txt`.

### Examples

One valid command is:

```bash
cd ~/project
john --wordlist=examplecorp_custom.txt --format=md5crypt priority_hash.txt > john_run.txt
```

### Hints

<details>
<summary>Hint: Match the John format to the identified hash type</summary>

The `md5crypt` format is the John setting that fits this recovered hash.

</details>

<details>
<summary>Hint: Keep the cracking output</summary>

Even if the final credential is extracted later with `--show`, the run log is useful evidence that the crack actually happened.

</details>

*This step is checked by the lab.*

## 5. Recover the Priority Credential

The final step is to display the recovered credential in a clean operator-friendly format. Use John's `--show` mode so you capture the cracked account and its plaintext password together.

### Tasks

- Use John the Ripper to display the cracked result.
- Save the recovered priority credential to `priority_credential.txt`.

### Requirements

- Work in the `~/project` directory.
- Use John the Ripper `--show`.
- Use the same John format that you used during the cracking step.
- Save the recovered credential line to `~/project/priority_credential.txt`.
- `priority_credential.txt` must include `ceo:Winter2027!`.

### Examples

One valid workflow is:

```bash
cd ~/project
john --show --format=md5crypt priority_hash.txt | grep '^ceo:' > priority_credential.txt
```

The final file should look like:

```plaintext
ceo:Winter2027!
```

### Hints

<details>
<summary>Hint: Use the same format you used for cracking</summary>

John's `--show` command should match the format you used in the cracking run.

</details>

<details>
<summary>Hint: Filter out the status footer</summary>

The account line is the evidence you want, not the summary count at the bottom.

</details>

*This step is checked by the lab.*

## 6. Summary

In this challenge, you identified the hash type, built a targeted wordlist from contextual clues, cracked the priority account with John the Ripper, and saved the recovered credential. That mirrors the practical offline password audit workflow from Module 18.

