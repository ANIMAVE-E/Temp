# High-Speed Cracking with Hashcat

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Password Security, Output Redirection, Text Pattern Searching, Command Execution, File Viewing |
| Lab page | [https://labex.io/labs/linux-high-speed-cracking-with-hashcat-656194](https://labex.io/labs/linux-high-speed-cracking-with-hashcat-656194) |

> In this lab, you will transition to Hashcat, the modern industry standard for high-speed, GPU-accelerated password cracking. You will master Hashcat's command-line syntax, learn how to specify exact hash module types (`-m`), perform straight dictionary attacks, and understand how cracked hashes are stored in potfiles.

## Steps

1. Introduction
2. Identify Hashcat Module Codes *(checked)*
3. Execute Straight Dictionary Attack *(checked)*
4. Understand Potfiles *(checked)*
5. Summary

---

## 1. Introduction

Welcome to the world of high-speed password cracking. While tools like John the Ripper are excellent for CPU-based cracking and format auto-detection, Hashcat is the modern industry standard designed to leverage the massive parallel processing power of GPUs (Graphics Processing Units).

This difference affects workflow. John is often appreciated for flexibility and format handling, while Hashcat is prized for speed and explicit control. In practice, analysts often move between them depending on the hash type, available hardware, and whether they are still identifying the problem or already executing a large-scale cracking campaign.

In this lab, you will learn the fundamentals of Hashcat. You will explore its command-line syntax, learn how to manually identify and specify hash types, execute a straight dictionary attack against a set of MD5 hashes, and understand how Hashcat manages successfully cracked passwords using potfiles. By the end of this lab, you will have a solid foundation in using one of the most powerful security auditing tools available.

## 2. Identify Hashcat Module Codes

In this step, you will learn how to navigate Hashcat's extensive help menu to find the correct module code for your target hashes.

Hashcat's module system can feel inconvenient at first, but it enforces precision. Instead of guessing what a hash might be at runtime, Hashcat asks you to commit to a specific format. That discipline matters because many visually similar hashes are processed very differently internally.

Unlike some other cracking tools that attempt to automatically detect the type of hash you are trying to crack, Hashcat requires you to explicitly define the hash type. This is done for performance reasons; by telling Hashcat exactly what mathematical algorithm to use, it can optimize the cracking process to run as fast as possible.

You specify the hash type using the `-m` (module) flag followed by a specific number. Because Hashcat supports hundreds of different hash algorithms, memorizing these numbers is impossible. Instead, you can search Hashcat's built-in help menu.

Your current working directory is `~/project`. The environment has been prepared with a file named `hashes.txt` which contains several MD5 hashes. To crack them, you first need to find the module code for standard MD5.

Use the `hashcat --help` command and pipe the output to `grep` to search for the term "md5". The `-i` flag makes the search case-insensitive. Save the search results so the lab can verify your lookup later.

```bash
hashcat --help | grep -i "md5" > module_lookup.txt
```

You can review the saved output with:

```bash
cat module_lookup.txt
```

You will see a large output of various MD5-related formats. Look for the simplest, standard "MD5" entry.

```plaintext
      0 | MD5                                              | Raw Hash
     70 | md5(utf16le($pass))                              | Raw Hash
   2600 | md5(md5($pass))                                  | Raw Hash
   3500 | md5(md5(md5($pass)))                             | Raw Hash
   4400 | md5(sha1($pass))                                 | Raw Hash
...
```

From the output, you can see that the module code for a standard, raw MD5 hash is `0`. You will use this number in the next step to configure your attack.

*This step is checked by the lab.*

## 3. Execute Straight Dictionary Attack

In this step, you will configure and launch a straight dictionary attack against the provided hashes.

The syntax here reflects Hashcat's general model: identify the hash type, choose the attack mode, provide the target data, then provide the candidate source. Once you understand that pattern, many later Hashcat commands become much easier to read and construct.

A straight dictionary attack takes a list of potential passwords (a wordlist), hashes each word using the specified algorithm, and compares the result to your target hashes. If they match, the password is cracked. In Hashcat, you specify the attack mode using the `-a` flag. The code for a straight dictionary attack is `0`.

The general syntax for a Hashcat dictionary attack is: `hashcat -m [hash_type] -a [attack_mode] [target_hashes_file] [wordlist_file]`

You have a file named `hashes.txt` containing the target MD5 hashes, and a file named `wordlist.txt` containing potential passwords. You already know the module code for MD5 is `0`, and the attack mode for a dictionary attack is `0`.

Execute the following command to start the cracking process:

```bash
hashcat -m 0 -a 0 hashes.txt wordlist.txt
```

Hashcat will initialize, read the hashes, and begin comparing them against the wordlist. Because the wordlist is small and MD5 is a fast algorithm, the process will finish almost instantly.

You will see output similar to this:

```plaintext
...
Dictionary cache hit:
* Filename..: wordlist.txt
* Passwords.: 6
* Bytes.....: 51
* Keyspace..: 6

482c811da5d5b4bc6d497ffa98491e38:password123
21232f297a57a5a743894a0e4a801fc3:admin
d8578edf8458ce06fbc5bb76a58c5ca4:qwerty

Session..........: hashcat
Status...........: Cracked
Hash.Mode........: 0 (MD5)
Hash.Target......: hashes.txt
...
```

The output clearly shows the original hash followed by a colon and the successfully cracked plaintext password. The status will also indicate that the session is "Cracked" or "Exhausted".

*This step is checked by the lab.*

## 4. Understand Potfiles

In this step, you will learn how Hashcat stores cracked passwords and how to retrieve them without re-running the cracking process.

This illustrates an important operational principle: cracking tools separate computation from reporting. The expensive work happens once, then the recovered results are cached. That makes it easy to revisit a dataset, export results, or continue with new attacks without losing previous progress.

When Hashcat successfully cracks a hash, it saves the result in a special hidden file called a "potfile". This is a highly efficient caching mechanism. If you ever try to crack the exact same hash again in the future, Hashcat will first check the potfile. If the hash is already there, Hashcat will immediately report it as cracked, saving you from wasting time and computational power.

Try running the exact same cracking command from the previous step again:

```bash
hashcat -m 0 -a 0 hashes.txt wordlist.txt
```

Notice that Hashcat does not perform any actual cracking. Instead, it outputs a message indicating that all hashes have already been recovered:

```plaintext
INFO: All hashes found in potfile! Use --show to display them.
```

As the informational message suggests, you can use the `--show` flag to display the cracked passwords directly from the potfile. When using `--show`, you only need to provide the hash type and the target hash file; you do not need to provide the attack mode or the wordlist.

Execute the following command to display your cracked hashes and save the result:

```bash
hashcat -m 0 hashes.txt --show > cracked_hashes.txt
```

Now read the saved output:

```bash
cat cracked_hashes.txt
```

The output will cleanly display the hashes and their corresponding plaintext passwords:

```plaintext
482c811da5d5b4bc6d497ffa98491e38:password123
21232f297a57a5a743894a0e4a801fc3:admin
d8578edf8458ce06fbc5bb76a58c5ca4:qwerty
```

Understanding how to leverage the `--show` flag and the potfile is essential for managing large-scale password auditing engagements where you may be cracking millions of hashes over several days.

*This step is checked by the lab.*

## 5. Summary

Congratulations! You have successfully completed the High-Speed Cracking with Hashcat lab.

You have learned how to transition to Hashcat, a powerful tool used by security professionals worldwide. You mastered the process of identifying specific hash module codes using the help menu, constructed the correct command-line syntax to execute a straight dictionary attack, and learned how Hashcat efficiently manages cracked passwords using potfiles. These foundational skills will allow you to tackle more complex password auditing scenarios and utilize advanced attack modes in the future.

