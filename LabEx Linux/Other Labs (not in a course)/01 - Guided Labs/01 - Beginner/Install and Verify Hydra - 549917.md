# Install and Verify Hydra

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 35 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Command Structure, Command Lookup, Package Lifecycle, Module Options, Single Credential Tests, Username Inputs, Password Inputs |
| Lab page | [https://labex.io/labs/hydra-install-and-verify-hydra-549917](https://labex.io/labs/hydra-install-and-verify-hydra-549917) |

> In this lab, you will learn how to install Hydra on your system, verify its installation, locate the executable path, run help commands, and test it with a dummy command.

## Steps

1. Introduction
2. Install Hydra on Your System *(checked)*
3. Verify the Installed Hydra Version *(checked)*
4. Locate Hydra Executable Path *(checked)*
5. Run Hydra with Help Command *(checked)*
6. Test Hydra with a Dummy Command *(checked)*
7. Summary

---

## 1. Introduction

In this lab, you will learn to install and verify Hydra, a versatile password-cracking tool for brute-forcing network logins across various protocols. The exercises cover package installation, version verification, and basic command testing to ensure proper functionality.

You will practice essential Hydra operations including checking its version, locating the executable, and exploring command options. These hands-on steps will help you confirm a successful installation while familiarizing you with this important security tool.

## 2. Install Hydra on Your System

In this step, you will install Hydra, a powerful password-cracking tool used for testing network security. Hydra performs brute-force attacks against login systems and supports over 30 protocols including HTTP, FTP, SSH, and more. We'll install it on your LabEx VM which provides a safe environment for learning.

> Note: Free users can't connect to the internet, so Hydra is already pre-installed in the lab environment. You can jump to item 4 in the list (check if Hydra is installed). [Upgrade to a pro](https://labex.io/pricing?utm_source=labby) user to practice installing Hydra by yourself.

1. First, we need to update the package list. This ensures you'll install the latest available version of Hydra and its dependencies:

```bash
sudo apt update
```

The `sudo` command gives you administrator privileges, while `apt update` refreshes your system's list of available packages.

2. Now install Hydra using the apt package manager. The `-y` flag automatically confirms any prompts during installation:

```bash
sudo apt install -y hydra
```

3. The installation process will automatically handle all required dependencies. These are additional software components Hydra needs to function properly. Wait for the process to complete - you'll see a message when it's done.

4. After installation, let's verify Hydra is properly installed and accessible. The `which` command shows where the system finds the Hydra executable:

```bash
which hydra
```

![which hydra](../../../images/549917/20250328-12-03-43-n7AVFP2a.png)

Expected output:

```
/usr/bin/hydra
```

This output confirms Hydra is installed correctly. The `/usr/bin/` location means the tool is available system-wide, so you can run it from any directory in your terminal. In the next steps, we'll explore how to use Hydra's powerful features.

*This step is checked by the lab.*

## 3. Verify the Installed Hydra Version

In this step, you will confirm that Hydra starts correctly and identify its installed version. Hydra does not provide a dedicated version-only option. Its help output begins with a banner that includes the version number.

Run Hydra's help command and keep only the first line:

```bash
hydra -h 2>&1 | head -n 1
```

You should see output similar to:

```text
Hydra v9.2 (c) 2021 by van Hauser/THC & David Maciejak ...
```

The exact version and copyright year can differ. Seeing the `Hydra v...` banner confirms that your shell can find and start the installed executable.

Do not use `hydra -v` or `hydra -V` as version checks. In Hydra, `-v` enables verbose mode and `-V` shows each attempted login and password. Both options are used with an actual target; running either option alone prints the banner but then fails because no target was provided.

*This step is checked by the lab.*

## 4. Locate Hydra Executable Path

In this step, you will learn how to find where Hydra is installed on your system. When we install software like Hydra, the system places its executable file in specific directories. Knowing this path is essential because:

1. It helps you verify the installation was successful
2. You'll need this path when creating scripts or aliases
3. System administrators often need to check executable locations for security audits

Let's start with the basic command to locate Hydra:

1. Use the `which` command to locate Hydra's executable. This command searches through your system's PATH environment variable to find where Hydra is installed:

```bash
which hydra
```

2. The output will show you the full path where Hydra's main executable resides. A typical Linux system will show something like:

```
/usr/bin/hydra
```

3. Now let's get more details about this executable file. The following command combines `ls -l` (which shows file details) with `which hydra` (to get the path):

```bash
ls -l $(which hydra)
```

4. This gives you important information including:
   - File permissions (who can read/write/execute it)
   - File owner (usually root for system-installed programs)
   - File size and modification date
   - The actual path

Example output:

```
-rwxr-xr-x 1 root root 123456 Jan 1 00:00 /usr/bin/hydra
```

5. To go even deeper, we can check what kind of file Hydra's executable is. This is particularly useful when you need to verify it's a genuine binary and not a script or symlink:

```bash
file $(which hydra)
```

6. The output tells you it's a compiled binary (not a script) and shows technical details about its architecture and linking:

```
/usr/bin/hydra: ELF 64-bit LSB shared object, x86-64, version 1 (SYSV), dynamically linked, interpreter /lib64/ld-linux-x86-64.so.2, BuildID[sha1]=abcdef1234567890, for GNU/Linux 3.2.0, stripped
```

These commands give you a complete picture of where Hydra is installed and what kind of executable it is, which is fundamental knowledge for working with any command-line tool.

*This step is checked by the lab.*

## 5. Run Hydra with Help Command

In this step, you will learn how to access Hydra's built-in help documentation to understand its basic usage and command syntax. Hydra's help system is your first reference point when working with this tool, as it explains all available commands and options in detail.

1. To display the basic help menu that shows general command structure and common options, run this simple command in your terminal:

```bash
hydra -h
```

2. The output will display Hydra's version information followed by the basic command syntax. This includes:

- Required parameter formats
- Common option flags
- Basic usage examples
  Here's what you'll typically see:

```
Hydra v9.2 (c) 2022 by van Hauser/THC & David Maciejak
Syntax: hydra [[[-l LOGIN|-L FILE] [-p PASS|-P FILE]] | [-C FILE]] [-e nsr] [-o FILE] [-t TASKS] [-M FILE [-T TASKS]] [-w TIME] [-W TIME] [-f] [-s PORT] [-x MIN:MAX:CHARSET] [-SuvV46] [service://server[:PORT][/OPT]]

Options:
  -l LOGIN or -L FILE  login with LOGIN name, or load several logins from FILE
  -p PASS  or -P FILE  try password PASS, or load several passwords from FILE
  ...
```

3. For protocol-specific help that shows advanced options for particular services (like HTTP or FTP), use this command format:

```bash
hydra -U SERVICE
```

Replace `SERVICE` with the actual protocol name you're working with, such as `http`, `ftp`, or `ssh`. This will display specialized options for that particular service.

4. To discover all available service modules that Hydra can work with, execute this command (note that 'foo' and 'bar' are just placeholders here):

```bash
hydra -l foo -p bar -U
```

5. The comprehensive help output provides crucial information including:

- Mandatory vs optional parameters for each module
- Practical usage examples
- Complete list of supported protocols
- Performance-related settings for tuning your tests

Remember that Hydra's help system is context-sensitive - the information displayed changes based on which options you combine with the -h or -U flags.

*This step is checked by the lab.*

## 6. Test Hydra with a Dummy Command

In this step, you will run a safe test command with Hydra to verify its basic functionality without attacking any real systems. This is an important first step to understand how Hydra works before using it in real scenarios.

1. First, create a test password list. This file will contain sample passwords that Hydra will try during the test:

```bash
echo -e "password\n123456\nqwerty" > ~/project/test_passwords.txt
```

2. Create a test username list. Similarly, this file contains sample usernames that Hydra will attempt to use:

```bash
echo -e "admin\ntest\nroot" > ~/project/test_usernames.txt
```

3. Now we'll run Hydra in test mode against localhost (your own machine). This is completely safe because we're targeting ourselves and using test credentials that won't actually work:

```bash
hydra -L ~/project/test_usernames.txt -P ~/project/test_passwords.txt 127.0.0.1 ssh -t 1 -vV
```

4. You should see output showing the test attempt. This output demonstrates how Hydra works through the password combinations, though it won't actually succeed in logging in:

```
[DATA] attacking ssh://127.0.0.1:22/
[VERBOSE] Resolving addresses ... [VERBOSE] resolving done
[INFO] Testing if password authentication is supported by ssh://127.0.0.1:22
[22][ssh] host: 127.0.0.1   login: admin   password: password
[22][ssh] host: 127.0.0.1   login: admin   password: 123456
[22][ssh] host: 127.0.0.1   login: admin   password: qwerty
...
[STATUS] attack finished for 127.0.0.1 (waiting for children to complete tests)
```

5. The command uses these safe parameters that are important to understand:

- `-L`: Specifies the path to the username list file we created
- `-P`: Specifies the path to the password list file we created
- `-t 1`: Limits Hydra to 1 parallel connection (makes the test slower but safer)
- `-vV`: Enables verbose output so we can see what Hydra is doing
- `ssh`: Specifies we're testing against SSH protocol (though this test won't succeed)

This test demonstrates Hydra's basic operation without any risk, showing how it systematically tries different username/password combinations. The output shows the attempts being made, though none will succeed against your local machine.

*This step is checked by the lab.*

## 7. Summary

In this lab, you have learned how to install and verify the Hydra password-cracking tool on a LabEx VM system. The process involved updating packages, installing Hydra via `apt`, and confirming its installation path in `/usr/bin/hydra`. You also verified the installation by checking Hydra's version using both `hydra -v` and `hydra -V` commands.

Additionally, you explored Hydra's basic functionality by locating its executable path with `which hydra` and testing commands like `hydra -h`. These steps ensured Hydra was properly installed and ready for practical use in security testing scenarios.

