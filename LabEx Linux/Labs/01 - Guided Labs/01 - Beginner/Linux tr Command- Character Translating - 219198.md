# Linux tr Command: Character Translating

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | Linux Commands Practice Online |
| Skills | Text Stream Editing, Command Pipelines, File Creation |
| Lab page | [https://labex.io/labs/linux-linux-tr-command-character-translating-219198](https://labex.io/labs/linux-linux-tr-command-character-translating-219198) |

> Learn the Linux tr command for character-level transformations in text streams. Learn to translate characters, delete specific characters, work with character classes, and squeeze repeated characters. This hands-on tutorial covers essential tr command operations for text processing in Linux.

## Steps

1. Introduction
2. Understanding the Basics of tr *(checked)*
3. Deleting Characters with tr *(checked)*
4. Translating Multiple Characters *(checked)*
5. Using Character Classes with tr *(checked)*
6. Squeezing Repeats with tr *(checked)*
7. Summary

---

## 1. Introduction

In this lab, we will explore the `tr` command in Linux, a versatile utility for transforming text at the character level. The `tr` command, short for "translate," is widely used for tasks such as converting case, removing specific characters, and basic data cleaning. By the end of this lab, you will be proficient in using `tr` for various text manipulation scenarios. This lab is designed for beginners, so don't worry if you're new to Linux commands - we'll guide you through each step carefully.

## 2. Understanding the Basics of tr

Let's start by understanding the basic syntax of the `tr` command:

```
tr [OPTION]... SET1 [SET2]
```

The `tr` command reads text from standard input (stdin), transforms it according to the specified options and character sets, and writes the result to standard output (stdout).

Let's begin with a simple example. We'll create a file named `greeting.txt` with a basic greeting message and then use `tr` to convert all lowercase letters to uppercase.

First, create the file:

```bash
echo "hello, world" > ~/project/greeting.txt
```

> Tips: You can copy and paste the file creation commands into the terminal to create the files correctly.

This command creates a new file named `greeting.txt` in your project directory (`~/project/`) with the content "hello, world".

Now, let's use `tr` to convert all lowercase letters to uppercase:

```bash
cat ~/project/greeting.txt | tr 'a-z' 'A-Z'
```

You should see the following output:

```
HELLO, WORLD
```

Let's break down this command:

1. `cat ~/project/greeting.txt`: This reads the contents of the file.
2. `|`: This is a pipe symbol. It takes the output of the command on its left and feeds it as input to the command on its right.
3. `tr 'a-z' 'A-Z'`: This is our `tr` command. It translates each character in the first set ('a-z', which represents all lowercase letters) to the corresponding character in the second set ('A-Z', which represents all uppercase letters).

Note that this command doesn't modify the original file. If you want to save the transformed text, you would need to redirect the output to a new file.

*This step is checked by the lab.*

## 3. Deleting Characters with tr

The `tr` command can also delete specific characters from the input. This is particularly useful when you need to clean up text by removing unwanted characters. Let's create a file with some punctuation and then remove it.

First, create a file with punctuation:

```bash
echo "Hello, World! How are you?" > ~/project/punctuated.txt
```

> Tips: You can copy and paste the file creation commands into the terminal to create the files correctly.

Now, let's use `tr` to remove all punctuation:

```bash
cat ~/project/punctuated.txt | tr -d '[:punct:]'
```

You should see:

```
Hello World How are you
```

Let's break down this command:

1. `cat ~/project/punctuated.txt`: This reads the contents of the file.
2. `|`: This pipes the output to the `tr` command.
3. `tr -d '[:punct:]'`:
   - The `-d` option tells `tr` to delete the specified characters.
   - `[:punct:]` is a character class that represents all punctuation characters. Character classes are predefined sets of characters that make it easier to specify groups of characters.

This command removes all punctuation characters from the text, leaving only letters, numbers, and spaces.

*This step is checked by the lab.*

## 4. Translating Multiple Characters

Now let's explore a more complex translation. We'll create a file with some encoded text and use `tr` to decode it. This example demonstrates how `tr` can be used for simple encryption and decryption.

First, create a file with encoded text:

```bash
echo "Uijt jt b tfdsfu nfttbhf." > ~/project/encoded.txt
```

> Tips: You can copy and paste the file creation commands into the terminal to create the files correctly.

Now, let's decode it:

```bash
cat ~/project/encoded.txt | tr 'b-zaB-ZA' 'a-zA-Z'
```

You should see:

```
This is a secret message.
```

Let's break down this command:

1. `cat ~/project/encoded.txt`: This reads the contents of the encoded file.
2. `|`: This pipes the output to the `tr` command.
3. `tr 'b-zaB-ZA' 'a-zA-Z'`:
   - The first set `b-zaB-ZA` combines two shifted alphabets:
     - `b-za`: lowercase letters b through z, followed by a
     - `B-ZA`: uppercase letters B through Z, followed by A
   - Together, they cover each letter that should be shifted back by one position.
   - The second set `a-zA-Z` is: lowercase a through z, followed by uppercase A through Z.
   - This creates a mapping where each letter in the first set is replaced by the corresponding letter in the second set:
     - b (1st in first set) → a (1st in second set)
     - c (2nd in first set) → b (2nd in second set)
     - ...
     - a (26th in first set) → z (26th in second set)
     - B (27th in first set) → A (27th in second set)
     - ...
     - A (52nd in first set) → Z (52nd in second set)
   - This effectively shifts each letter in the input back by one position in the alphabet for both lowercase and uppercase characters, which correctly decodes the message.

This type of substitution is a very simple form of encryption called a Caesar cipher. While it's not secure for real-world use, it's a great example of how `tr` can be used for character-by-character substitution.

*This step is checked by the lab.*

## 5. Using Character Classes with tr

The `tr` command supports various character classes, which are predefined sets of characters. These can be very useful for more complex text transformations. Let's use some of these in a practical scenario.

First, create a file with mixed content:

```bash
echo "User123 logged in at 09:45 AM on 2023-08-15" > ~/project/log_entry.txt
```

> Tips: You can copy and paste the file creation commands into the terminal to create the files correctly.

Now, let's extract only the digits from this log entry:

```bash
cat ~/project/log_entry.txt | tr -cd '[:digit:]'
```

You should see:

```
12309452023815
```

Let's break down this command:

1. `cat ~/project/log_entry.txt`: This reads the contents of the log file.
2. `|`: This pipes the output to the `tr` command.
3. `tr -cd '[:digit:]'`:
   - The `-c` option complements the set (meaning "not in this set").
   - The `-d` option deletes the specified characters.
   - `[:digit:]` is a character class that represents all digits (0-9).
   - Together, `-cd '[:digit:]'` means "delete all characters that are not digits".

This command is useful for extracting numerical data from mixed text, which can be helpful in log analysis or data cleaning tasks.

*This step is checked by the lab.*

## 6. Squeezing Repeats with tr

The `tr` command can also "squeeze" repeated characters into a single occurrence. This is useful for cleaning up data with unnecessary repetition. Let's create a file with some repeated characters and then clean it up.

First, create a file with repeated spaces:

```bash
echo "This    is    a    test    with    extra    spaces." > ~/project/spaced.txt
```

> Tips: You can copy and paste the file creation commands into the terminal to create the files correctly.

Now, let's use `tr` to squeeze the repeated spaces:

```bash
cat ~/project/spaced.txt | tr -s ' '
```

You should see:

```
This is a test with extra spaces.
```

Let's break down this command:

1. `cat ~/project/spaced.txt`: This reads the contents of the file with extra spaces.
2. `|`: This pipes the output to the `tr` command.
3. `tr -s ' '`:
   - The `-s` option squeezes repeats of the specified character into a single occurrence.
   - `' '` specifies that we want to squeeze space characters.

This command is particularly useful when dealing with poorly formatted data or when you need to normalize whitespace in a text file.

*This step is checked by the lab.*

## 7. Summary

In this lab, we explored the versatile `tr` command in Linux. We learned how to:

1. Convert text case
2. Delete specific characters
3. Translate multiple characters
4. Use character classes
5. Squeeze repeated characters

The `tr` command is a powerful tool for text manipulation. Here are some additional options we didn't cover in detail:

- `-c`: Complement the set of characters in string1, that is, operate on all characters not in string1
- `-t`: Truncate string1 to the length of string2

For more advanced text processing tasks, you might want to explore other commands like `sed` and `awk` in future labs.

