# Discover Critical System Resources

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | Linux Commands Practice Online |
| Skills | Command Lookup, File Searching, Output Redirection |
| Lab page | [https://labex.io/labs/linux-discover-critical-system-resources-388032](https://labex.io/labs/linux-discover-critical-system-resources-388032) |

> Learn essential Linux commands for locating files and executables, including 'which', 'whereis', and 'find'. Learn to efficiently navigate the file system and discover critical system resources.

## Steps

1. Introduction
2. Master the Art of File Discovery *(checked)*
3. Summary

---

## 1. Introduction

In the world of Linux system administration, locating files and executables is a crucial skill. This challenge will test your ability to use three powerful commands: `which`, `whereis`, and `find`. Each of these tools serves a unique purpose in helping you navigate the Linux file system and locate important resources. Are you ready to embark on a file-finding adventure?

## 2. Master the Art of File Discovery

### Tasks

1. Use the `which` command to find the location of the `python3` executable.
2. Utilize the `whereis` command to find all locations related to the `gcc` compiler.
3. Apply the `find` command to search for all `.conf` files in the `/etc` directory and its subdirectories.

### Requirements

- All commands must be executed in the `~/project` directory.
- For the `find` command, you must redirect the output to a file named `config_files.txt` in the `~/project` directory.
- Use appropriate options with each command to ensure accurate results.
- The `find` command should only search for files (not directories) with the exact `.conf` extension.

### Example

Here's an example of what your terminal input and output might look like (note that actual results may vary depending on the system configuration):

```bash
$ ░░░░░ ░░░░░░░
/usr/bin/python3

$ ░░░░░░░ ░░░
gcc: /usr/bin/gcc /usr/lib/gcc /usr/share/gcc /usr/share/man/man1/gcc.1.gz

$ cat ~/project/config_files.txt
/etc/adduser.conf
/etc/ca-certificates.conf
/etc/debconf.conf
/etc/deluser.conf
/etc/host.conf
/etc/ldap.conf
/etc/ld.so.conf
/etc/resolv.conf
...
```

*This step is checked by the lab.*

## 3. Summary

In this challenge, you explored three essential Linux commands for locating files and executables: `which`, `whereis`, and `find`. Each command serves a unique purpose in the Linux ecosystem. The `which` command helps you find the location of executables in your PATH, `whereis` provides a more comprehensive search including man pages and source files, and `find` offers powerful and flexible file searching capabilities across directories. By mastering these commands, you've enhanced your ability to navigate and manage Linux systems efficiently, a crucial skill for any Linux user or system administrator.

