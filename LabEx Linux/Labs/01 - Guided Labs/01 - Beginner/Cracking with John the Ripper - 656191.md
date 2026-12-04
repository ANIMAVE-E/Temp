# Cracking with John the Ripper

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Password Security, Output Redirection, File Viewing, Command Execution |
| Lab page | [https://labex.io/labs/linux-cracking-with-john-the-ripper-656191](https://labex.io/labs/linux-cracking-with-john-the-ripper-656191) |

> In this lab, you will use the classic CPU-based cracking tool, John the Ripper, to perform offline dictionary attacks. You will learn how to unshadow standard Linux password files, execute dictionary attacks, and explore single crack mode.

## Steps

1. Introduction
2. Unshadow Password Files (unshadow) *(checked)*
3. Execute Single Crack Mode *(checked)*
4. Execute Dictionary Attack *(checked)*
5. View Cracked Passwords *(checked)*
6. Summary

---

## 1. Introduction

Welcome to the "Cracking with John the Ripper" lab. John the Ripper (often simply called "John") is one of the most popular and versatile password cracking tools available. It is primarily designed to detect weak Unix passwords, but it supports a wide variety of hash types across different operating systems and applications.

In this lab, you will step into the shoes of a security auditor. You will learn how to extract password hashes from a Linux system, prepare them for cracking, and use John the Ripper to identify weak passwords using both heuristic (single crack) and dictionary-based attack methods.

The phrase "offline cracking" is important. The guessing happens against copied hashes, not against a live login form. That changes both the attack surface and the defenses involved. Lockout policies, rate limits, and MFA do not help once an attacker already has the hash data, which is why secure password storage matters so much.

*Disclaimer: Password cracking tools should only be used on systems and accounts you own or have explicit permission to test. Unauthorized use is illegal and unethical.*

## 2. Unshadow Password Files (unshadow)

In this step, you will learn how to prepare Linux password hashes for cracking.

This preparation step reflects a common forensic and auditing reality: security tools expect specific formats. You often need to merge, normalize, or reshape source data before analysis can begin. `unshadow` is an example of a tool that turns system-specific storage into a format John can process.

In modern Linux systems, user account information is split between two files for security reasons. The `/etc/passwd` file contains user account details (like usernames and user IDs) and is readable by all users. The `/etc/shadow` file contains the actual encrypted password hashes and is only readable by the root user.

To crack these passwords, John the Ripper needs the information from both files combined into a single file. This process is called "unshadowing". John provides a built-in utility named `unshadow` specifically for this purpose.

For this lab, you will practice on safe mock files stored in your project directory: `passwd.mock` and `shadow.mock`. They use the same general structure as the real system files, but they avoid compatibility problems with the host system's live password database.

First, ensure you are in your project directory. You can use the `pwd` command to verify your current location.

```bash
cd ~/project
pwd
```

Now, use the `unshadow` command to combine the two mock files. We will redirect the output (using the `>` symbol) into a new file named `hashes.txt` in your current directory.

```bash
unshadow passwd.mock shadow.mock > hashes.txt
```

You can verify that the file was created and contains data by viewing its contents. We will use the `tail` command to look at the last few lines of the file, which should include the dummy users created for this lab.

```bash
tail -n 5 hashes.txt
```

You should see output similar to this, showing the username followed by the long, encrypted hash:

```plaintext
johndoe:$6$examplehash...:5001:5001::/home/johndoe:/bin/bash
janedoe:$6$examplehash...:5002:5002::/home/janedoe:/bin/bash
adminuser:$6$examplehash...:5003:5003::/home/adminuser:/bin/bash
```

Your `hashes.txt` file is now ready to be processed by John the Ripper.

*This step is checked by the lab.*

## 3. Execute Single Crack Mode

In this step, you will use John the Ripper's "Single Crack" mode.

Single crack mode is really a contextual guessing mode. It uses information already present in the account data, such as usernames and naming patterns, to produce likely passwords. That makes it a smart first move because it tests high-probability guesses before you spend time on larger wordlists.

Single crack mode is usually the first method you should try when cracking passwords. It is incredibly fast because it uses heuristic guessing based on the user's information found in the `hashes.txt` file. For example, if the username is "johndoe", John will try passwords like "johndoe", "johndoe123", "DoeJohn", and other simple variations.

To start a single crack attack, you use the `--single` flag followed by the file containing your hashes.

Execute the following command in your terminal:

```bash
john --single hashes.txt
```

John will immediately start analyzing the hashes and attempting to crack them using user-based rules. Because one of our dummy users (`johndoe`) has a password identical to their username, John should crack it very quickly. Depending on the John build and default rules in the environment, it may also recover other very simple passwords during this step.

You will see output similar to the following:

```plaintext
Loaded 3 password hashes with 3 different salts (crypt, generic crypt(3) [?/64])
Will run 2 OpenMP threads
Press 'q' or Ctrl-C to abort, almost any other key for status
admin            (adminuser)
johndoe          (johndoe)
2g 0:00:00:04 100% 0.4237g/s 223.3p/s 223.9c/s 223.9C/s janedoe1900
Use the "--show" option to display all of the cracked passwords reliably
Session completed.
```

Notice that John successfully identified the password `johndoe` for the user `johndoe`. In this environment, it may also recover the very weak `admin` password for `adminuser` during single crack mode. The tool automatically saves cracked passwords in a hidden database file (`~/.john/john.pot`), so it won't try to crack them again in future attempts.

*This step is checked by the lab.*

## 4. Execute Dictionary Attack

In this step, you will perform a Dictionary Attack using John the Ripper.

A dictionary attack is not the same as brute force. Brute force tries every possible combination in a search space. A dictionary attack tests a curated set of guesses that humans are likely to choose. In practice, this is often much more efficient because human password choices are highly predictable.

A dictionary attack involves using a pre-compiled list of common passwords (called a wordlist or dictionary). John will take each word from this list, hash it using the system's encryption algorithm, and compare it to the target hashes. If they match, the password is cracked.

For this lab, a small custom wordlist has already been created for you at `~/project/custom_wordlist.txt`. In real-world scenarios, security professionals use massive wordlists like the famous "rockyou.txt" which contains millions of compromised passwords.

To execute a dictionary attack, you use the `--wordlist=` flag to specify the path to your dictionary file.

Run the following command to start the dictionary attack against the remaining uncracked hashes:

```bash
john --wordlist=custom_wordlist.txt hashes.txt
```

John will load the wordlist and begin comparing hashes. At this point, any remaining uncracked hashes that match entries in `custom_wordlist.txt` will be recovered quickly.

The output will look similar to this:

```plaintext
Loaded 3 password hashes with 3 different salts (crypt, generic crypt(3) [?/64])
Remaining 1 password hash
Will run 2 OpenMP threads
Press 'q' or Ctrl-C to abort, almost any other key for status
password123      (janedoe)
1g 0:00:00:00 100% 100.0g/s 700.0p/s 700.0c/s 700.0C/s password..letmein
Use the "--show" option to display all of the cracked passwords reliably
Session completed.
```

As you can see, John successfully cracked the remaining weak password for `janedoe` (password: `password123`). If `adminuser` was already recovered during single crack mode, it will not be attacked again here.

*This step is checked by the lab.*

## 5. View Cracked Passwords

In this final step, you will learn how to view the results of your cracking sessions.

The `.pot` file is more than a convenience feature. It is part of long-running workflow management. Cracking jobs are often iterative, with multiple passes, rule sets, and wordlists. Persisting cracked results lets the operator build on previous work instead of repeating it.

As John the Ripper cracks passwords, it does not just print them to the screen; it saves them in a hidden file located at `~/.john/john.pot`. This is highly useful because cracking sessions can take days or weeks, and you don't want to lose your progress if the terminal closes.

To view the passwords that have been successfully cracked for a specific hash file, you use the `--show` flag. This command tells John to compare the hashes in your `hashes.txt` file against the cracked passwords stored in its `.pot` database.

Execute the following command to view your cracked passwords and save the result:

```bash
john --show hashes.txt > cracked_passwords.txt
```

Now read the saved result:

```bash
cat cracked_passwords.txt
```

You will see a clean, formatted output displaying the usernames and their corresponding cracked passwords:

```plaintext
johndoe:johndoe:5001:5001::/home/johndoe:/bin/bash
janedoe:password123:5002:5002::/home/janedoe:/bin/bash
adminuser:admin:5003:5003::/home/adminuser:/bin/bash

3 password hashes cracked, 0 left
```

The output shows the three dummy accounts we successfully cracked. The "1 left" refers to the default `labex` user account, which has a strong, randomly generated password that was not in our small wordlist and could not be guessed by the single crack mode.

*This step is checked by the lab.*

## 6. Summary

Congratulations! You have successfully completed the "Cracking with John the Ripper" lab.

In this lab, you learned how to use the `unshadow` utility to combine Linux-style password files into a single format readable by cracking tools. You also learned how to execute John the Ripper's heuristic "Single Crack" mode to quickly identify passwords based on user account information. Furthermore, you performed a Dictionary Attack using a custom wordlist to discover common or weak passwords, and you learned how to retrieve and view successfully cracked passwords using the `--show` flag.

These skills are fundamental for security auditing and understanding how attackers exploit weak password policies. Always remember to apply these techniques ethically and only on systems you are authorized to test.

