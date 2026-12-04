# Password Policy Weakness Review

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Password Security, Output Redirection, File Viewing, File Creation, Command Execution, Text Counting |
| Lab page | [https://labex.io/labs/password-policy-weakness-review-657548](https://labex.io/labs/password-policy-weakness-review-657548) |

> In this challenge, you will analyze recovered password patterns, generate mutated candidates from predictable base words, measure how many accounts crack quickly, and identify the policy gap.

## Steps

1. Introduction
2. Analyze the Cracked Password Patterns *(checked)*
3. Apply Mutation Rules *(checked)*
4. Measure the Weak Accounts *(checked)*
5. Summary

---

## 1. Introduction

Recovering a single password is useful, but a real password audit asks a bigger question: what pattern made several accounts fall quickly? This challenge focuses on that policy-level view.

You will review organization-specific base words, generate predictable password mutations, use them to crack multiple weak hashes, and then summarize the policy flaw those results reveal.

## 2. Analyze the Cracked Password Patterns

Start by identifying the organization-specific base word that makes this audit especially dangerous for the company. A targeted attacker would use that word as a seed for later mutations.

### Tasks

- Inspect `base_words.txt`.
- Save the organization-specific example to `pattern_example.txt`.

### Requirements

- Work in the `~/project` directory.
- Read the candidate words from `~/project/base_words.txt`.
- Save the organization-specific base word to `~/project/pattern_example.txt`.
- `pattern_example.txt` must contain only `ExampleCorp`.

### Examples

The final file should look like:

```plaintext
ExampleCorp
```

### Hints

<details>
<summary>Hint: Look for the company-specific base word</summary>

That term is much more useful to an attacker than a generic seasonal word.

</details>

<details>
<summary>Hint: Save only the base word</summary>

You will reuse it when you build mutated candidates.

</details>

*This step is checked by the lab.*

## 3. Apply Mutation Rules

Now turn the base words into likely passwords. In this lab, the weak pattern is simple: users append a predictable numeric or seasonal suffix and a symbol. Generate a small mutated candidate list that reflects that habit.

### Tasks

- Build `mutated_candidates.txt` from the words in `base_words.txt`.
- Include candidates that append `2027!` and `123!` where appropriate.

### Requirements

- Work in the `~/project` directory.
- Build the list from the words in `~/project/base_words.txt`.
- Save the candidate list to `~/project/mutated_candidates.txt`.
- `mutated_candidates.txt` must include `Winter2027!`.
- `mutated_candidates.txt` must include `Welcome2027!`.
- `mutated_candidates.txt` must include `ExampleCorp123!`.

### Examples

A valid candidate file could look like:

```plaintext
Winter2027!
Welcome2027!
ExampleCorp123!
```

### Hints

<details>
<summary>Hint: You are generating password mutations, not random guesses</summary>

The candidates should follow a clear human pattern rather than brute-force noise.

</details>

<details>
<summary>Hint: Small focused candidate lists crack faster</summary>

The goal is to test a realistic policy weakness, not build a giant wordlist.

</details>

*This step is checked by the lab.*

## 4. Measure the Weak Accounts

With the mutated list ready, test how many accounts fall immediately. Run John the Ripper against the audit hashes, then count how many credential lines were recovered.

### Tasks

- Crack `policy_hashes.txt` with John the Ripper using `mutated_candidates.txt`.
- Save the cracking output to `policy_john_run.txt`.
- Save the number of cracked accounts to `weak_account_count.txt`.

### Requirements

- Work in the `~/project` directory.
- Use John the Ripper.
- Crack `~/project/policy_hashes.txt` with `~/project/mutated_candidates.txt`.
- Save the cracking session output to `~/project/policy_john_run.txt`.
- Save the recovered account count to `~/project/weak_account_count.txt`.
- `weak_account_count.txt` must contain only `3`.

### Examples

One valid workflow is:

```bash
cd ~/project
john --wordlist=mutated_candidates.txt --format=md5crypt policy_hashes.txt > policy_john_run.txt
john --show --format=md5crypt policy_hashes.txt | grep -c '^[^:]*:' > weak_account_count.txt
```

The final count file should look like:

```plaintext
3
```

### Hints

<details>
<summary>Hint: Crack first, then count</summary>

John's `--show` mode only reports recovered credentials that already exist in the pot file.

</details>

<details>
<summary>Hint: Count account lines, not summary lines</summary>

Use a pattern that matches only credential entries with usernames.

</details>

*This step is checked by the lab.*

## 5. Summary

In this challenge, you generated realistic password mutations from organization-specific base words, used them to crack multiple weak accounts, and measured how many accounts fell immediately.

