# Hashcat Rule-Based Attacks

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Password Security, Output Redirection, File Viewing, File Creation, Command Execution |
| Lab page | [https://labex.io/labs/linux-hashcat-rule-based-attacks-656193](https://labex.io/labs/linux-hashcat-rule-based-attacks-656193) |

> In this lab, you will combat complex password policies by applying Hashcat rule files to dynamically mutate wordlists in memory, drastically increasing your chances of cracking complex, real-world passwords.

## Steps

1. Introduction
2. Apply Standard Mutation Rules *(checked)*
3. Write a Custom Hashcat Rule *(checked)*
4. Crack Mutated Passwords *(checked)*
5. Summary

---

## 1. Introduction

In the real world, users rarely choose completely random passwords. Instead, they often take a base dictionary word and apply predictable modifications to meet password complexity requirements—such as capitalizing the first letter and adding a number or special character at the end (e.g., changing `password` to `Password123!`).

If a penetration tester only uses a standard dictionary wordlist, they will fail to crack these modified passwords. This is where **Rule-Based Attacks** come in.

Hashcat, an advanced password recovery utility, features a powerful rule engine. Instead of generating massive, multi-gigabyte text files containing every possible word variation, Hashcat can take a small list of base words and dynamically mutate them in memory using a set of rules. In this lab, you will learn how to apply standard Hashcat rules and write your own custom rules to crack complex passwords efficiently.

This is one of the most important ideas in practical password auditing: smart candidate generation beats naive scale. Rule-based attacks encode assumptions about how people modify familiar words, which is why they are often far more effective than either a plain dictionary or a pure brute-force search.

## 2. Apply Standard Mutation Rules

In this step, we will explore how Hashcat rules modify a base wordlist.

Think of a rule file as a compact description of human password behavior. Instead of storing every variation explicitly, you store the transformation logic. That saves disk space, reduces preprocessing, and lets you adjust attack strategy quickly.

Your lab environment has been pre-configured with a small dictionary file named `words.txt` located in your `~/project` directory. Let's first take a look at the contents of this base wordlist.

Run the following command in your terminal to view the file:

```bash
cat words.txt
```

You should see a simple list of common base words:

```plaintext
password
admin
qwerty
secret
```

Hashcat comes with several built-in rule files, typically located in `/usr/share/hashcat/rules/`. One of the most popular and effective rule files is `best64.rule`, which contains 64 of the most common password mutation patterns.

Instead of immediately trying to crack a password, we can use Hashcat's `--stdout` (standard output) feature to see exactly how a rule file mutates our wordlist. This is incredibly useful for understanding what the rules are doing behind the scenes.

Execute the following command to apply the `best64.rule` to your `words.txt` file and save the output to a new file called `standard_mutations.txt`:

```bash
hashcat --stdout -r /usr/share/hashcat/rules/best64.rule words.txt > standard_mutations.txt
```

Let's break down this command. The `hashcat` part calls the password cracking tool itself. The `--stdout` flag tells Hashcat to print the generated password candidates to the screen (or a file) instead of trying to crack hashes. We use `-r /usr/share/hashcat/rules/best64.rule` because the `-r` flag specifies the rule file to apply. The `words.txt` argument is our input base wordlist. Finally, `> standard_mutations.txt` redirects the output into a new text file.

Now, let's view the first 20 lines of the newly generated mutations:

```bash
head -n 20 standard_mutations.txt
```

You will notice that the original 4 words have been transformed into many variations, such as `Password`, `password123`, `admin1`, etc. This demonstrates how a small wordlist can be exponentially expanded using rules.

*This step is checked by the lab.*

## 3. Write a Custom Hashcat Rule

While built-in rules like `best64.rule` are excellent for general purposes, sometimes you need to target a specific password policy. For example, a company might require passwords to start with an uppercase letter and end with a specific sequence of numbers and a special character.

This is where policy awareness matters. Password complexity requirements often do not create truly random passwords. They usually push users toward predictable patterns, such as capitalizing the first letter and appending a year, digits, or punctuation. Custom rules let you model those predictable adaptations directly.

In this step, we will write a custom Hashcat rule to simulate this exact scenario.

Hashcat rules use a specific syntax. Here are a few basic rule functions to understand. The `c` function capitalizes the first letter of the word. The `$x` function appends the character `x` to the end of the word. The `^x` function prepends the character `x` to the beginning of the word.

We want to create a rule that takes a base word (like `password`), capitalizes the first letter (`Password`), and appends `123!` to the end (`Password123!`).

To achieve this, our rule will look like this: `c $1 $2 $3 $!`. Breaking it down: `c` capitalizes the word, `$1` appends '1', `$2` appends '2', `$3` appends '3', and `$!` appends '!'.

Let's create a custom rule file named `custom.rule` in our `~/project` directory. You can use the `echo` command to write this rule directly into the file:

```bash
echo 'c $1 $2 $3 $!' > custom.rule
```

Now, let's test our custom rule using the `--stdout` feature to ensure it works exactly as intended against our `words.txt` file:

```bash
hashcat --stdout -r custom.rule words.txt
```

You should see the following output:

```plaintext
Password123!
Admin123!
Qwerty123!
Secret123!
```

As you can see, our custom rule successfully transformed the simple lowercase words into complex passwords that satisfy strict password policies.

*This step is checked by the lab.*

## 4. Crack Mutated Passwords

Now that we have verified our custom rule works, it is time to use it in a real cracking scenario.

The conceptual payoff is that you are no longer limited to what is literally present in the base wordlist. The base list becomes raw material, and the rule engine turns it into many more realistic guesses during the attack itself.

In your `~/project` directory, there is a file named `hashes.txt`. This file contains MD5 hashes of passwords that were created by users who followed the exact password policy we modeled in the previous step.

Let's view the hashes:

```bash
cat hashes.txt
```

If we tried to crack these hashes using only our base `words.txt` file, Hashcat would fail because the exact strings (e.g., `Password123!`) do not exist in the base wordlist. However, by applying our `custom.rule` during the cracking process, Hashcat will generate the correct passwords in memory and successfully crack the hashes.

Run the following command to start the cracking process. We will use the `--force` flag to ensure Hashcat runs smoothly in our virtualized lab environment:

```bash
hashcat --force -m 0 -a 0 hashes.txt words.txt -r custom.rule
```

Let's break down the new flags in this command. The `--force` flag ignores warnings, which is useful in virtual machine environments without dedicated GPUs. The `-m 0` option specifies the hash type, where `0` is the code for MD5 hashes. The `-a 0` option specifies the attack mode, where `0` is the code for a Straight (dictionary) attack. The `hashes.txt` argument is the target file containing the hashes we want to crack, and `words.txt` is our base dictionary. Finally, `-r custom.rule` applies our custom mutation rule on the fly.

Hashcat will process the hashes quickly. Once it finishes, you can view the cracked passwords by appending the `--show` flag to your previous command and save the result to a file:

```bash
hashcat --force -m 0 -a 0 hashes.txt words.txt -r custom.rule --show > cracked_rules.txt
```

Now read the saved output:

```bash
cat cracked_rules.txt
```

You should see output similar to this, revealing the original plaintext passwords alongside their hashes:

```plaintext
8743b52063cd84097a65d1633f5c74f5:Password123!
3f2a2a4d41218568b2210d7911121411:Admin123!
...
```

Congratulations! You have successfully used a rule-based attack to crack complex passwords without needing a massive, multi-gigabyte wordlist.

*This step is checked by the lab.*

## 5. Summary

In this lab, you learned how to combat complex password policies using Hashcat's rule-based attacks. You started by applying standard, built-in rules to observe how base words are dynamically mutated. You then learned the syntax to write your own custom Hashcat rule to target a specific password policy pattern. Finally, you applied this custom rule in a live cracking scenario to successfully recover MD5 hashes.

Understanding and utilizing rule-based attacks is a critical skill for penetration testers, as it allows for highly efficient and targeted password cracking without relying on impractically large dictionary files.

