# Custom Wordlist Generation

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Password Security, Output Redirection, File Creation, Asset Identification, Command Pipelines, Text Sorting, Text Deduplication |
| Lab page | [https://labex.io/labs/linux-custom-wordlist-generation-656192](https://labex.io/labs/linux-custom-wordlist-generation-656192) |

> In this lab, you will learn that a password cracker is only as effective as the dictionary it uses. You will use tools like Crunch to generate exhaustive pattern-based wordlists, and use Cewl to scrape target corporate websites for unique keywords, combining them into highly targeted custom dictionaries.

## Steps

1. Introduction
2. Generate Pattern-based Wordlists (Crunch) *(checked)*
3. Scrape Websites for Keywords (Cewl) *(checked)*
4. Combine and Sort Dictionaries *(checked)*
5. Summary

---

## 1. Introduction

In the realm of cybersecurity and penetration testing, a password cracking attempt is only as effective as the dictionary (or wordlist) it relies upon. Generic wordlists downloaded from the internet might work for common passwords, but they often fail against targets that use company-specific terms, local jargon, or specific password policies.

This is why password cracking is not only a compute problem. It is also a modeling problem. The better you can predict how real people choose passwords, the smaller and smarter your candidate list can be. Good wordlists reflect human habits, organizational culture, and password policy side effects.

In this lab, you will learn how to create highly targeted, custom wordlists. You will use `Crunch` to generate exhaustive lists based on specific character patterns and lengths. Then, you will use `Cewl` (Custom Word List generator) to scrape a target website for unique keywords. Finally, you will combine and refine these lists using standard Linux text manipulation tools to create a powerful, customized dictionary ready for security auditing.

## 2. Generate Pattern-based Wordlists (Crunch)

In this step, you will learn how to use `Crunch` to generate a wordlist based on specific patterns. `Crunch` is a wordlist generator where you can specify a standard character set or a character set you specify. It can generate all possible combinations and permutations.

Pattern-based generation is useful when you know something concrete about how passwords are formed, such as required length, prefixes, years, or character classes. It is much more targeted than blind brute force because you are shrinking the search space using clues instead of testing everything.

Imagine you are auditing a system where you know the password policy requires exactly 6 characters, and you suspect the password starts with the word "pass" followed by two lowercase letters. Generating every possible combination of this pattern is a perfect job for `Crunch`.

To generate this specific wordlist, you will use the `crunch` command. The basic syntax requires you to specify the minimum length, the maximum length, and any specific patterns or character sets.

Run the following command in your terminal to generate the wordlist and save it to a file named `crunch_words.txt` in your project directory:

```bash
crunch 6 6 -t pass@@ -o ~/project/crunch_words.txt
```

Let's break down the command you just executed:

`6 6`: These numbers represent the minimum and maximum length of the generated words. Since we want exactly 6 characters, both are set to 6.
`-t pass@@`: The `-t` flag allows you to specify a pattern. The `@` symbol is a special character in Crunch that represents any lowercase letter. So, `pass@@` means the word must start with "pass" and end with any two lowercase letters (e.g., passaa, passab, passac).
`-o ~/project/crunch_words.txt`: The `-o` flag specifies the output file where the generated words will be saved.

You should see an output similar to this, indicating how many words were generated:

```plaintext
Crunch will now generate the following amount of data: 4732 bytes
4 MB
0 GB
0 TB
0 PB
Crunch will now generate the following number of lines: 676
```

You can verify the contents of the file by viewing the first few lines using the `head` command:

```bash
head ~/project/crunch_words.txt
```

This will display the first 10 combinations, starting from `passaa` to `passaj`.

*This step is checked by the lab.*

## 3. Scrape Websites for Keywords (Cewl)

In this step, you will use `Cewl` to scrape a target website for unique keywords. People often use words related to their company, products, or environment in their passwords. `Cewl` is a Ruby app that spiders a given URL to a specified depth, optionally following external links, and returns a list of words which can then be used for password crackers.

This is a form of intelligence gathering. Instead of starting with abstract guesses, you collect vocabulary that is specific to the target organization. Brand names, internal project names, slogans, sports teams, and product lines often appear in passwords because they are memorable to employees.

For this lab, a local dummy corporate website has been set up and is running on your machine at `http://localhost:8080`. You will scrape this site to extract potential password candidates.

Run the following command to spider the local website and extract words that are at least 5 characters long:

```bash
cewl http://localhost:8080 -m 5 -w ~/project/cewl_words.txt
```

Here is an explanation of the flags used in the command:

`http://localhost:8080`: This is the target URL you are scraping.
`-m 5`: This flag sets the minimum word length. Words shorter than 5 characters are often too common or too short to be useful in a targeted dictionary, so we filter them out.
`-w ~/project/cewl_words.txt`: This flag tells Cewl to write the output to the specified file instead of printing it to the terminal.

Once the command completes (it should be nearly instantaneous for this small local site), you can view the extracted keywords using the `cat` command:

```bash
cat ~/project/cewl_words.txt
```

You will see an output containing words extracted from the website's text, such as:

```plaintext
CorpTech
Solutions
Welcome
specialize
cybersecurity
infrastructure
enterprise
software
Contact
support
corptech
local
visit
portal
Keywords
Innovation
Synergy
Blockchain
Quantum
Cyber2026
```

These company-specific terms are highly valuable when attempting to crack passwords belonging to employees of this specific organization.

*This step is checked by the lab.*

## 4. Combine and Sort Dictionaries

In this step, you will combine the pattern-based wordlist generated by Crunch and the targeted keyword list generated by Cewl into a single, unified dictionary.

Combining sources is where custom wordlists become operationally useful. One list captures structure, such as prefixes and formats. Another captures target-specific vocabulary. Together they produce a candidate set that is both realistic and compact enough to be used efficiently by cracking tools.

When combining multiple wordlists, it is common to end up with duplicate entries or an unorganized file. To make the dictionary efficient for password cracking tools, it should be sorted alphabetically and stripped of any duplicate words. Linux provides excellent built-in command-line tools for text manipulation, specifically `cat` and `sort`.

You will use the `cat` command to read both files, pipe (`|`) the combined output into the `sort` command, and use the `-u` (unique) flag to remove duplicates while sorting.

Run the following command to combine, sort, and save your final custom wordlist:

```bash
cat ~/project/crunch_words.txt ~/project/cewl_words.txt | sort -u > ~/project/custom_wordlist.txt
```

Let's understand how this command pipeline works:

`cat ~/project/crunch_words.txt ~/project/cewl_words.txt`: The `cat` command reads the contents of both files sequentially and outputs them to the standard output.
`|` (pipe): This symbol takes the output from the `cat` command and passes it as input to the next command.
`sort -u`: The `sort` command arranges the input lines alphabetically. The `-u` flag ensures that only unique lines are kept, effectively removing any duplicate words.
`> ~/project/custom_wordlist.txt`: The `>` symbol redirects the final, sorted, and unique output into a new file named `custom_wordlist.txt`.

You can check the total number of words in your final custom dictionary using the `wc` (word count) command with the `-l` (lines) flag:

```bash
wc -l ~/project/custom_wordlist.txt
```

The output will show the total number of unique words ready to be used in a security auditing tool:

```plaintext
696 /home/labex/project/custom_wordlist.txt
```

You have successfully created a highly targeted custom dictionary by combining pattern generation and website scraping!

*This step is checked by the lab.*

## 5. Summary

In this lab, you learned how to create highly targeted custom wordlists for security auditing. You started by using `Crunch` to generate an exhaustive list of passwords based on a specific length and character pattern. Next, you utilized `Cewl` to scrape a target corporate website, extracting unique, company-specific keywords that are often used in employee passwords. Finally, you combined these lists using Linux text manipulation tools (`cat` and `sort`) to create a clean, sorted, and unique dictionary. Understanding how to build context-aware wordlists is a crucial skill for effective penetration testing and password strength auditing.

