# Linux

*skill roadmap* · about 120 hours · DevOps, Absolute Beginners

> Step by step guide to learning Linux in 2026

Source: https://roadmap.algorithmxlr8.io/linux

Linux runs most of the internet: web servers, cloud machines, containers, phones and supercomputers. Knowing your way around a Linux terminal is one of the most useful skills for developers, DevOps engineers and security people.
This roadmap goes from the command line and the file system to users, processes, networking, shell scripting and server administration. Install a distribution in a virtual machine or on WSL and type every command yourself.

## 1. Linux Basics

### Overview *(rec)*

Understand what Linux is and how the pieces fit before using it.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/what-is-linux

- *article*: [Linux](https://en.wikipedia.org/wiki/Linux)
- *official*: [The Linux Kernel documentation](https://docs.kernel.org/)

### Kernel and userland

The kernel manages hardware and processes. Everything else, the shell, tools and apps, runs on top of it.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/kernel-vs-shell

### Distributions

A distro bundles the kernel with tools and a package manager. Debian, Ubuntu, Fedora, Arch and Alpine are common.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/linux-distributions

### Open source and GNU

Linux grew from the GNU tools plus the kernel and a community of contributors.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/open-source-and-the-gnu-project

- *article*: [GNU](https://en.wikipedia.org/wiki/GNU)

### Unix philosophy

Small programs that do one thing and work well together through text streams.

## 2. Getting Started

### Overview *(rec)*

Set up a place where you can practise safely.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/installing-linux

### Virtual machine *(alt)*

Use VirtualBox or similar to run a full Linux system you can break and reset.

### WSL

Windows Subsystem for Linux gives Windows users a real Linux shell.

- *official*: [WSL documentation](https://learn.microsoft.com/en-us/windows/wsl/)

### Cloud server

A small cloud VM is great for practising SSH and server tasks.

### Live USB

Boot a distro without installing it to try hardware support.

## 3. The Shell

### Overview *(rec)*

The terminal is where Linux work happens.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/bash/what-is-bash

- *official*: [GNU Bash manual](https://www.gnu.org/software/bash/manual/)

### Bash and Zsh *(rec)*

The most common shells. Learn the prompt, tab completion and history.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/bash/bash-vs-shell

### Navigating

pwd, ls, cd and relative versus absolute paths.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/cd

### Getting help

man pages, the help flag and info let you learn commands on the spot.

### Environment variables

PATH, HOME and others shape how commands behave. Learn export and shell profiles.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/env

### Aliases and shortcuts

Save typing with aliases and keyboard shortcuts.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/alias

## 4. Files and Directories

### Overview *(rec)*

Everything in Linux is a file, so master file handling.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/directory-structure

- *article*: [Filesystem Hierarchy Standard](https://en.wikipedia.org/wiki/Filesystem_Hierarchy_Standard)

### Directory layout

What lives in bin, etc, var, usr, home and tmp.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/the-root-directory

### Create, copy and move

touch, mkdir, cp, mv and rm. Be careful with recursive deletes.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/cp

### Viewing files

cat, less, head and tail, including tail with follow for logs.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/cat

### Finding files

find and locate search by name, size and time.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/find

### Links

Hard links and symbolic links and how they differ.

### Archives and compression

tar, gzip and zip for bundling and shrinking files.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/tar

### More

#### checkpoint

Checkpoint: Command line comfort. You can now move around, manage files and find help without a mouse.

## 5. Text Processing

### Overview *(rec)*

Linux shines at working with text streams.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/grep-text-processing

### grep

Search for patterns in files and output. Learn regular expressions.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/grep

### sed and awk

Edit streams and process columns of text from the command line.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/sed

### Pipes and redirection *(rec)*

Chain commands with pipes and send output to files with redirects.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/pipes

### sort, uniq, cut, wc

Small tools that become powerful when combined.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/sort

### Text editors

Learn at least basic vim or nano so you can edit on any server.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/normal-mode

### jq *(opt)*

Query and reshape JSON on the command line.

## 6. Users and Permissions

### Overview *(rec)*

Linux is multi user. Permissions protect files and the system.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/read-write-and-execute

- *article*: [File system permissions](https://en.wikipedia.org/wiki/File-system_permissions)

### Users and groups

Create and manage accounts and group memberships.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/useradd

### chmod and chown *(rec)*

Read, write and execute bits for owner, group and others. Learn numeric and symbolic modes.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/chmod

### sudo and root

Run commands with privilege only when needed and understand sudoers.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/user-permissions

### Special bits

setuid, setgid and the sticky bit and why they matter for security.

### ACLs *(opt)*

Finer grained permissions than the standard three sets.

## 7. Processes

### Overview *(rec)*

Know what is running and how to control it.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/ps

- *article*: [Process (computing)](https://en.wikipedia.org/wiki/Process_(computing))

### ps, top and htop *(rec)*

Inspect running processes and resource use.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/top

### Signals and kill

Stop, pause or terminate processes politely or forcefully.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/kill

### Foreground and background

Use ampersand, jobs, fg and bg, and tools like tmux to keep sessions alive.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/jobs

### nice and priorities

Influence scheduling of CPU heavy tasks.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/nice

### /proc

A virtual folder that exposes process and kernel information as files.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/proc

### Memory usage

Read free, buffers and cache to see where memory goes.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/free

## 8. Package Management

### Overview *(rec)*

Install and update software the right way.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/apt-install

### apt and dpkg *(rec)*

The Debian and Ubuntu tools.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/apt-update

### dnf and rpm *(alt)*

The Fedora and RHEL family tools.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/dnf

### pacman and apk

Arch and Alpine package managers.

### Repositories and keys

Where packages come from and how signatures protect you.

### Building from source

Configure, make and install when a package is not available.

### Snap and Flatpak *(opt)*

Sandboxed universal packages.

## 9. Shell Scripting

### Overview *(rec)*

Automate repeated work with scripts.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/bash/running-bash-scripts

- *official*: [Bash reference](https://www.gnu.org/software/bash/manual/bash.html)

### Script basics

Shebang lines, variables, arguments and exit codes.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/bash/the-shebang-line

### Conditions and loops

if, case, for and while to control flow.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/bash/if

### Functions

Reuse logic inside scripts.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/bash/defining-functions

### Error handling *(rec)*

set -euo pipefail, traps and checking exit codes make scripts safer.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/bash/error-handling

### Cron and timers

Run scripts on a schedule with cron or systemd timers.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/crontab-e

### ShellCheck

A linter that finds common script mistakes.

- *tool*: [ShellCheck](https://www.shellcheck.net/)

### Arrays

Store lists of values and loop over them.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/bash/indexed-arrays

### Command substitution

Capture the output of a command inside a script.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/bash/dollar-parentheses-syntax

### More

#### checkpoint

Checkpoint: Automator. You can now write a safe script that processes text and runs on a schedule.

## 10. Networking

### Overview *(rec)*

Servers live on networks. Learn to inspect and fix them.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/netstat

- *article*: [Internet protocol suite](https://en.wikipedia.org/wiki/Internet_protocol_suite)

### ip and ss

Show addresses, routes and open sockets.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/ip

### ping, curl and dig

Test reachability, HTTP requests and DNS lookups.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/ping

### SSH *(rec)*

Log in to remote machines securely with keys and copy files with scp and rsync.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/ssh

- *official*: [OpenSSH](https://www.openssh.com/)

### Firewalls

ufw, firewalld and nftables control incoming and outgoing traffic.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/ufw

### DNS and hosts files

How name resolution works on a machine.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/dns

### tcpdump *(opt)*

Capture packets to debug hard network issues.

### File transfer

Copy files between machines with rsync.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/rsync

### scp and sftp

Secure copy and interactive transfer over SSH.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/scp-file-transfer

## 11. Storage and Filesystems

### Overview *(rec)*

Manage disks, partitions and mounts.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/lsblk

### Disks and partitions

lsblk, fdisk and how block devices appear under dev.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/fdisk

### Mounting

mount and fstab attach filesystems to the tree.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/mount

### ext4, XFS and others

Common filesystems and their trade offs.

### df and du

Find out where disk space went.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/df

### LVM and RAID

Flexible volumes and redundancy for servers.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/pvcreate

### Swap memory

Disk space the kernel uses when RAM runs low.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/swapon

## 12. Services with systemd

### Overview *(rec)*

Modern Linux starts and supervises services with systemd.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/init-and-systemd

- *official*: [systemd documentation](https://systemd.io/)

### systemctl

Start, stop, enable and check services.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/systemctl-status

### Unit files

Write your own service that restarts when it fails.

### journalctl

Read logs collected by the journal.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/journalctl

### Boot process

BIOS or UEFI, bootloader, kernel and init in order.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/bios-and-uefi

### Targets and timers *(opt)*

Groups of units and scheduled tasks.

## 13. Security

### Overview *(rec)*

Harden systems and spot problems.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/password-policies

### SSH hardening

Disable passwords, use keys and limit root login.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/ssh-security

### Updates and patching

Keep packages current and automate security updates.

### Fail2ban

Block hosts that fail login too often.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/fail2ban

### SELinux and AppArmor

Mandatory access control that confines processes.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/selinux

### Auditing and logs

Use auth logs and auditd to see who did what.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/var-log-auth-log

## 14. Performance and Troubleshooting

### Overview *(opt)*

Diagnose slow or failing systems.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/vmstat-performance-monitoring

### CPU, memory and I/O

vmstat, free, iostat and sar show where the bottleneck is.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/iostat

### Logs

Know var log, dmesg and journal for clues.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/var-log-syslog

### strace and lsof

See system calls and open files of a misbehaving process.

### Containers and namespaces

Linux features behind Docker such as cgroups and namespaces.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-namespaces

### Learning kernel basics

Modules, sysctl and how to read kernel messages.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/kernel

### More

#### checkpoint

Checkpoint: Linux admin. You can now run, secure and troubleshoot a Linux server on your own.

## FAQ

**Which Linux distribution should I start with?**

Ubuntu or Debian are friendly and widely used on servers. Fedora is great for newer software. For learning, the distribution matters less than using the terminal every day.

**Do I need to install Linux on my computer?**

No. A virtual machine, WSL on Windows, a cloud server or a Docker container all work. macOS is Unix based, so most commands carry over as well.

**How long does it take to get comfortable?**

Basic navigation and file work come in a week or two of daily use. Shell scripting, permissions and troubleshooting take a few months to feel natural.

**Do I have to memorise all the commands?**

No. Learn the common ones and get used to reading man pages and help output. Understanding how files, processes and permissions work matters more than memorising flags.

## Related roadmaps

- [devops](devops.md)
- [docker](docker.md)
- [cyber-security](cyber-security.md)

