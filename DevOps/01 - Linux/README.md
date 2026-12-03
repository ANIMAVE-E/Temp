# Linux

File system, permissions, users & processes, systemd, package management, shell scripting, text processing and networking basics every DevOps & cloud role runs on.

Group: Foundations

## 01. Linux Fundamentals

- [What is Linux?](01%20-%20Linux%20Fundamentals/01%20-%20What%20is%20Linux-.md)
- [Linux Distributions](01%20-%20Linux%20Fundamentals/02%20-%20Linux%20Distributions.md)
- [Linux Kernel](01%20-%20Linux%20Fundamentals/03%20-%20Linux%20Kernel.md)
- [Linux vs Unix](01%20-%20Linux%20Fundamentals/04%20-%20Linux%20vs%20Unix.md)
- [Open Source Philosophy](01%20-%20Linux%20Fundamentals/05%20-%20Open%20Source%20Philosophy.md)
- [Linux Architecture](01%20-%20Linux%20Fundamentals/06%20-%20Linux%20Architecture.md)
- [Linux Use Cases](01%20-%20Linux%20Fundamentals/07%20-%20Linux%20Use%20Cases.md)

## 02. File System

- [Filesystem Hierarchy Standard (FHS)](02%20-%20File%20System/01%20-%20Filesystem%20Hierarchy%20Standard%20(FHS).md)
- [Root Directory](02%20-%20File%20System/02%20-%20Root%20Directory.md)
- [/etc, /bin, /usr, /var, /home](02%20-%20File%20System/03%20-%20-etc,%20-bin,%20-usr,%20-var,%20-home.md)
- [Absolute vs Relative Paths](02%20-%20File%20System/04%20-%20Absolute%20vs%20Relative%20Paths.md)
- [File Types](02%20-%20File%20System/05%20-%20File%20Types.md)
- [Inodes](02%20-%20File%20System/06%20-%20Inodes.md)
- [Symbolic Links](02%20-%20File%20System/07%20-%20Symbolic%20Links.md)
- [Hard Links](02%20-%20File%20System/08%20-%20Hard%20Links.md)

## 03. File & Directory Operations

- [ls](03%20-%20File%20&%20Directory%20Operations/01%20-%20ls.md)
- [cd](03%20-%20File%20&%20Directory%20Operations/02%20-%20cd.md)
- [pwd](03%20-%20File%20&%20Directory%20Operations/03%20-%20pwd.md)
- [mkdir](03%20-%20File%20&%20Directory%20Operations/04%20-%20mkdir.md)
- [rmdir](03%20-%20File%20&%20Directory%20Operations/05%20-%20rmdir.md)
- [cp](03%20-%20File%20&%20Directory%20Operations/06%20-%20cp.md)
- [mv](03%20-%20File%20&%20Directory%20Operations/07%20-%20mv.md)
- [rm](03%20-%20File%20&%20Directory%20Operations/08%20-%20rm.md)
- [touch](03%20-%20File%20&%20Directory%20Operations/09%20-%20touch.md)
- [find](03%20-%20File%20&%20Directory%20Operations/10%20-%20find.md)
- [locate](03%20-%20File%20&%20Directory%20Operations/11%20-%20locate.md)
- [Wildcards & Globbing](03%20-%20File%20&%20Directory%20Operations/12%20-%20Wildcards%20&%20Globbing.md)

## 04. File Permissions

- [Permission Bits (rwx)](04%20-%20File%20Permissions/01%20-%20Permission%20Bits%20(rwx).md)
- [chmod](04%20-%20File%20Permissions/02%20-%20chmod.md)
- [chown](04%20-%20File%20Permissions/03%20-%20chown.md)
- [chgrp](04%20-%20File%20Permissions/04%20-%20chgrp.md)
- [umask](04%20-%20File%20Permissions/05%20-%20umask.md)
- [SUID](04%20-%20File%20Permissions/06%20-%20SUID.md)
- [SGID](04%20-%20File%20Permissions/07%20-%20SGID.md)
- [Sticky Bit](04%20-%20File%20Permissions/08%20-%20Sticky%20Bit.md)
- [Access Control Lists (ACLs)](04%20-%20File%20Permissions/09%20-%20Access%20Control%20Lists%20(ACLs).md)

## 05. Users & Groups

- [User Accounts](05%20-%20Users%20&%20Groups/01%20-%20User%20Accounts.md)
- [Group Accounts](05%20-%20Users%20&%20Groups/02%20-%20Group%20Accounts.md)
- [/etc/passwd](05%20-%20Users%20&%20Groups/03%20-%20-etc-passwd.md)
- [/etc/shadow](05%20-%20Users%20&%20Groups/04%20-%20-etc-shadow.md)
- [/etc/group](05%20-%20Users%20&%20Groups/05%20-%20-etc-group.md)
- [useradd](05%20-%20Users%20&%20Groups/06%20-%20useradd.md)
- [usermod](05%20-%20Users%20&%20Groups/07%20-%20usermod.md)
- [userdel](05%20-%20Users%20&%20Groups/08%20-%20userdel.md)
- [groups](05%20-%20Users%20&%20Groups/09%20-%20groups.md)
- [sudo & Sudoers](05%20-%20Users%20&%20Groups/10%20-%20sudo%20&%20Sudoers.md)
- [Root User](05%20-%20Users%20&%20Groups/11%20-%20Root%20User.md)

## 06. Process Management

- [Processes](06%20-%20Process%20Management/01%20-%20Processes.md)
- [PID & PPID](06%20-%20Process%20Management/02%20-%20PID%20&%20PPID.md)
- [ps](06%20-%20Process%20Management/03%20-%20ps.md)
- [top](06%20-%20Process%20Management/04%20-%20top.md)
- [htop](06%20-%20Process%20Management/05%20-%20htop.md)
- [Foreground vs Background Jobs](06%20-%20Process%20Management/06%20-%20Foreground%20vs%20Background%20Jobs.md)
- [kill](06%20-%20Process%20Management/07%20-%20kill.md)
- [killall](06%20-%20Process%20Management/08%20-%20killall.md)
- [nice & renice](06%20-%20Process%20Management/09%20-%20nice%20&%20renice.md)
- [Zombie & Orphan Processes](06%20-%20Process%20Management/10%20-%20Zombie%20&%20Orphan%20Processes.md)

## 07. systemd & Services

- [init vs systemd](07%20-%20systemd%20&%20Services/01%20-%20init%20vs%20systemd.md)
- [systemctl](07%20-%20systemd%20&%20Services/02%20-%20systemctl.md)
- [Unit Files](07%20-%20systemd%20&%20Services/03%20-%20Unit%20Files.md)
- [Enabling & Disabling Services](07%20-%20systemd%20&%20Services/04%20-%20Enabling%20&%20Disabling%20Services.md)
- [journalctl](07%20-%20systemd%20&%20Services/05%20-%20journalctl.md)
- [Service States](07%20-%20systemd%20&%20Services/06%20-%20Service%20States.md)
- [Targets (Runlevels)](07%20-%20systemd%20&%20Services/07%20-%20Targets%20(Runlevels).md)

## 08. Package Management

- [apt (Debian/Ubuntu)](08%20-%20Package%20Management/01%20-%20apt%20(Debian-Ubuntu).md)
- [yum/dnf (RHEL/CentOS)](08%20-%20Package%20Management/02%20-%20yum-dnf%20(RHEL-CentOS).md)
- [Package Repositories](08%20-%20Package%20Management/03%20-%20Package%20Repositories.md)
- [Installing Packages](08%20-%20Package%20Management/04%20-%20Installing%20Packages.md)
- [Removing Packages](08%20-%20Package%20Management/05%20-%20Removing%20Packages.md)
- [Updating Packages](08%20-%20Package%20Management/06%20-%20Updating%20Packages.md)
- [Dependency Management](08%20-%20Package%20Management/07%20-%20Dependency%20Management.md)

## 09. Shell & Bash Scripting Basics

- [Shell Types](09%20-%20Shell%20&%20Bash%20Scripting%20Basics/01%20-%20Shell%20Types.md)
- [Bash Prompt](09%20-%20Shell%20&%20Bash%20Scripting%20Basics/02%20-%20Bash%20Prompt.md)
- [Shell Variables](09%20-%20Shell%20&%20Bash%20Scripting%20Basics/03%20-%20Shell%20Variables.md)
- [Environment Variables](09%20-%20Shell%20&%20Bash%20Scripting%20Basics/04%20-%20Environment%20Variables.md)
- [Shebang (#!/bin/bash)](09%20-%20Shell%20&%20Bash%20Scripting%20Basics/05%20-%20Shebang%20(#!-bin-bash).md)
- [Writing & Running Scripts](09%20-%20Shell%20&%20Bash%20Scripting%20Basics/06%20-%20Writing%20&%20Running%20Scripts.md)
- [Exit Codes](09%20-%20Shell%20&%20Bash%20Scripting%20Basics/07%20-%20Exit%20Codes.md)

## 10. Text Processing

- [cat](10%20-%20Text%20Processing/01%20-%20cat.md)
- [less](10%20-%20Text%20Processing/02%20-%20less.md)
- [more](10%20-%20Text%20Processing/03%20-%20more.md)
- [head](10%20-%20Text%20Processing/04%20-%20head.md)
- [tail](10%20-%20Text%20Processing/05%20-%20tail.md)
- [grep](10%20-%20Text%20Processing/06%20-%20grep.md)
- [sed](10%20-%20Text%20Processing/07%20-%20sed.md)
- [awk](10%20-%20Text%20Processing/08%20-%20awk.md)
- [cut](10%20-%20Text%20Processing/09%20-%20cut.md)
- [sort](10%20-%20Text%20Processing/10%20-%20sort.md)
- [uniq](10%20-%20Text%20Processing/11%20-%20uniq.md)
- [wc](10%20-%20Text%20Processing/12%20-%20wc.md)
- [tr](10%20-%20Text%20Processing/13%20-%20tr.md)

## 11. I/O Redirection & Piping

- [stdin, stdout, stderr](11%20-%20I-O%20Redirection%20&%20Piping/01%20-%20stdin,%20stdout,%20stderr.md)
- [Redirection Operators (>, >>, <)](11%20-%20I-O%20Redirection%20&%20Piping/02%20-%20Redirection%20Operators%20(-,%20--,%20-).md)
- [Pipes (|)](11%20-%20I-O%20Redirection%20&%20Piping/03%20-%20Pipes%20(-).md)
- [tee](11%20-%20I-O%20Redirection%20&%20Piping/04%20-%20tee.md)
- [xargs](11%20-%20I-O%20Redirection%20&%20Piping/05%20-%20xargs.md)

## 12. Networking Basics on Linux

- [ifconfig / ip](12%20-%20Networking%20Basics%20on%20Linux/01%20-%20ifconfig%20-%20ip.md)
- [ping](12%20-%20Networking%20Basics%20on%20Linux/02%20-%20ping.md)
- [netstat / ss](12%20-%20Networking%20Basics%20on%20Linux/03%20-%20netstat%20-%20ss.md)
- [curl](12%20-%20Networking%20Basics%20on%20Linux/04%20-%20curl.md)
- [wget](12%20-%20Networking%20Basics%20on%20Linux/05%20-%20wget.md)
- [/etc/hosts](12%20-%20Networking%20Basics%20on%20Linux/06%20-%20-etc-hosts.md)
- [DNS Resolution](12%20-%20Networking%20Basics%20on%20Linux/07%20-%20DNS%20Resolution.md)
- [SSH Basics](12%20-%20Networking%20Basics%20on%20Linux/08%20-%20SSH%20Basics.md)

## 13. Cron & Scheduling

- [crontab](13%20-%20Cron%20&%20Scheduling/01%20-%20crontab.md)
- [Cron Syntax](13%20-%20Cron%20&%20Scheduling/02%20-%20Cron%20Syntax.md)
- [at command](13%20-%20Cron%20&%20Scheduling/03%20-%20at%20command.md)
- [Scheduled Jobs](13%20-%20Cron%20&%20Scheduling/04%20-%20Scheduled%20Jobs.md)
- [Log Rotation (logrotate)](13%20-%20Cron%20&%20Scheduling/05%20-%20Log%20Rotation%20(logrotate).md)

## 14. Disk & Storage Management

- [df](14%20-%20Disk%20&%20Storage%20Management/01%20-%20df.md)
- [du](14%20-%20Disk%20&%20Storage%20Management/02%20-%20du.md)
- [mount / umount](14%20-%20Disk%20&%20Storage%20Management/03%20-%20mount%20-%20umount.md)
- [Partitions](14%20-%20Disk%20&%20Storage%20Management/04%20-%20Partitions.md)
- [fdisk / parted](14%20-%20Disk%20&%20Storage%20Management/05%20-%20fdisk%20-%20parted.md)
- [File Systems (ext4, xfs)](14%20-%20Disk%20&%20Storage%20Management/06%20-%20File%20Systems%20(ext4,%20xfs).md)
- [Swap Space](14%20-%20Disk%20&%20Storage%20Management/07%20-%20Swap%20Space.md)

## 15. Logging & Monitoring

- [/var/log](15%20-%20Logging%20&%20Monitoring/01%20-%20-var-log.md)
- [syslog](15%20-%20Logging%20&%20Monitoring/02%20-%20syslog.md)
- [journalctl](15%20-%20Logging%20&%20Monitoring/03%20-%20journalctl.md)
- [dmesg](15%20-%20Logging%20&%20Monitoring/04%20-%20dmesg.md)
- [System Monitoring Tools (top, vmstat, iostat)](15%20-%20Logging%20&%20Monitoring/05%20-%20System%20Monitoring%20Tools%20(top,%20vmstat,%20iostat).md)

## 16. Security Basics

- [Firewall Basics (iptables/ufw)](16%20-%20Security%20Basics/01%20-%20Firewall%20Basics%20(iptables-ufw).md)
- [SSH Key-Based Auth](16%20-%20Security%20Basics/02%20-%20SSH%20Key-Based%20Auth.md)
- [SELinux/AppArmor (Concept)](16%20-%20Security%20Basics/03%20-%20SELinux-AppArmor%20(Concept).md)
- [File Integrity](16%20-%20Security%20Basics/04%20-%20File%20Integrity.md)
- [Least Privilege Principle](16%20-%20Security%20Basics/05%20-%20Least%20Privilege%20Principle.md)

## 17. Troubleshooting

- [Disk Full](17%20-%20Troubleshooting/01%20-%20Disk%20Full.md)
- [High CPU Usage](17%20-%20Troubleshooting/02%20-%20High%20CPU%20Usage.md)
- [High Memory Usage](17%20-%20Troubleshooting/03%20-%20High%20Memory%20Usage.md)
- [Permission Denied Errors](17%20-%20Troubleshooting/04%20-%20Permission%20Denied%20Errors.md)
- [Service Won't Start](17%20-%20Troubleshooting/05%20-%20Service%20Won't%20Start.md)
- [Log Analysis for Debugging](17%20-%20Troubleshooting/06%20-%20Log%20Analysis%20for%20Debugging.md)

## Top Interview Questions

- [What is Linux and how is it different from Unix](00%20-%20Top%20Questions/001%20-%20What%20is%20Linux%20and%20how%20is%20it%20different%20from%20Unix.md) · Easy
- [What are the main components of the Linux operating system](00%20-%20Top%20Questions/002%20-%20What%20are%20the%20main%20components%20of%20the%20Linux%20operating%20system.md) · Easy
- [What is a Linux distribution](00%20-%20Top%20Questions/003%20-%20What%20is%20a%20Linux%20distribution.md) · Easy
- [What is the Linux kernel and what does it do](00%20-%20Top%20Questions/004%20-%20What%20is%20the%20Linux%20kernel%20and%20what%20does%20it%20do.md) · Easy
- [What is the difference between a shell and a terminal](00%20-%20Top%20Questions/005%20-%20What%20is%20the%20difference%20between%20a%20shell%20and%20a%20terminal.md) · Easy
- [What is the Filesystem Hierarchy Standard](00%20-%20Top%20Questions/006%20-%20What%20is%20the%20Filesystem%20Hierarchy%20Standard.md) · Easy
- [What is stored in the etc directory](00%20-%20Top%20Questions/007%20-%20What%20is%20stored%20in%20the%20etc%20directory.md) · Easy
- [What is stored in the var directory](00%20-%20Top%20Questions/008%20-%20What%20is%20stored%20in%20the%20var%20directory.md) · Easy
- [What is the difference between bin and usr bin](00%20-%20Top%20Questions/009%20-%20What%20is%20the%20difference%20between%20bin%20and%20usr%20bin.md) · Easy
- [What is an inode in Linux](00%20-%20Top%20Questions/010%20-%20What%20is%20an%20inode%20in%20Linux.md) · Easy
- [What is the difference between a hard link and a symbolic link](00%20-%20Top%20Questions/011%20-%20What%20is%20the%20difference%20between%20a%20hard%20link%20and%20a%20symbolic%20link.md) · Easy
- [How do you list hidden files in a directory](00%20-%20Top%20Questions/012%20-%20How%20do%20you%20list%20hidden%20files%20in%20a%20directory.md) · Easy
- [What does the chmod command do](00%20-%20Top%20Questions/013%20-%20What%20does%20the%20chmod%20command%20do.md) · Easy
- [How do numeric file permissions like 755 work](00%20-%20Top%20Questions/014%20-%20How%20do%20numeric%20file%20permissions%20like%20755%20work.md) · Easy
- [What is the umask and how does it affect new files](00%20-%20Top%20Questions/015%20-%20What%20is%20the%20umask%20and%20how%20does%20it%20affect%20new%20files.md) · Easy
- [What is the difference between chown and chmod](00%20-%20Top%20Questions/016%20-%20What%20is%20the%20difference%20between%20chown%20and%20chmod.md) · Easy
- [What is the purpose of the etc passwd file](00%20-%20Top%20Questions/017%20-%20What%20is%20the%20purpose%20of%20the%20etc%20passwd%20file.md) · Easy
- [What is the difference between etc passwd and etc shadow](00%20-%20Top%20Questions/018%20-%20What%20is%20the%20difference%20between%20etc%20passwd%20and%20etc%20shadow.md) · Easy
- [How do you create a new user in Linux](00%20-%20Top%20Questions/019%20-%20How%20do%20you%20create%20a%20new%20user%20in%20Linux.md) · Easy
- [What is the difference between su and sudo](00%20-%20Top%20Questions/020%20-%20What%20is%20the%20difference%20between%20su%20and%20sudo.md) · Easy
- [What is the root user and why is it dangerous to use directly](00%20-%20Top%20Questions/021%20-%20What%20is%20the%20root%20user%20and%20why%20is%20it%20dangerous%20to%20use%20directly.md) · Easy
- [What is a process in Linux](00%20-%20Top%20Questions/022%20-%20What%20is%20a%20process%20in%20Linux.md) · Easy
- [What is the difference between a process and a thread](00%20-%20Top%20Questions/023%20-%20What%20is%20the%20difference%20between%20a%20process%20and%20a%20thread.md) · Easy
- [What does the ps command show](00%20-%20Top%20Questions/024%20-%20What%20does%20the%20ps%20command%20show.md) · Easy
- [What is the difference between ps and top](00%20-%20Top%20Questions/025%20-%20What%20is%20the%20difference%20between%20ps%20and%20top.md) · Easy
- [What is a zombie process](00%20-%20Top%20Questions/026%20-%20What%20is%20a%20zombie%20process.md) · Easy
- [What is an orphan process](00%20-%20Top%20Questions/027%20-%20What%20is%20an%20orphan%20process.md) · Easy
- [How do you kill a process in Linux](00%20-%20Top%20Questions/028%20-%20How%20do%20you%20kill%20a%20process%20in%20Linux.md) · Easy
- [What is the difference between SIGTERM and SIGKILL](00%20-%20Top%20Questions/029%20-%20What%20is%20the%20difference%20between%20SIGTERM%20and%20SIGKILL.md) · Easy
- [What is a daemon process](00%20-%20Top%20Questions/030%20-%20What%20is%20a%20daemon%20process.md) · Easy
- [What is systemd and why did it replace init](00%20-%20Top%20Questions/031%20-%20What%20is%20systemd%20and%20why%20did%20it%20replace%20init.md) · Easy
- [What does systemctl status show you](00%20-%20Top%20Questions/032%20-%20What%20does%20systemctl%20status%20show%20you.md) · Easy
- [How do you enable a service to start on boot](00%20-%20Top%20Questions/033%20-%20How%20do%20you%20enable%20a%20service%20to%20start%20on%20boot.md) · Easy
- [What is the difference between a service and a target in systemd](00%20-%20Top%20Questions/034%20-%20What%20is%20the%20difference%20between%20a%20service%20and%20a%20target%20in%20systemd.md) · Easy
- [What is a package manager and why is it useful](00%20-%20Top%20Questions/035%20-%20What%20is%20a%20package%20manager%20and%20why%20is%20it%20useful.md) · Easy
- [What is the difference between apt and yum](00%20-%20Top%20Questions/036%20-%20What%20is%20the%20difference%20between%20apt%20and%20yum.md) · Easy
- [How do you check disk usage in Linux](00%20-%20Top%20Questions/037%20-%20How%20do%20you%20check%20disk%20usage%20in%20Linux.md) · Easy
- [What is the difference between df and du](00%20-%20Top%20Questions/038%20-%20What%20is%20the%20difference%20between%20df%20and%20du.md) · Easy
- [What does the mount command do](00%20-%20Top%20Questions/039%20-%20What%20does%20the%20mount%20command%20do.md) · Easy
- [What is swap space and why is it needed](00%20-%20Top%20Questions/040%20-%20What%20is%20swap%20space%20and%20why%20is%20it%20needed.md) · Easy
- [How do you search for text inside files](00%20-%20Top%20Questions/041%20-%20How%20do%20you%20search%20for%20text%20inside%20files.md) · Easy
- [What does grep do and how is it different from find](00%20-%20Top%20Questions/042%20-%20What%20does%20grep%20do%20and%20how%20is%20it%20different%20from%20find.md) · Easy
- [What is piping in Linux and how does it work](00%20-%20Top%20Questions/043%20-%20What%20is%20piping%20in%20Linux%20and%20how%20does%20it%20work.md) · Easy
- [What is the difference between stdout and stderr](00%20-%20Top%20Questions/044%20-%20What%20is%20the%20difference%20between%20stdout%20and%20stderr.md) · Easy
- [What is redirection in the shell](00%20-%20Top%20Questions/045%20-%20What%20is%20redirection%20in%20the%20shell.md) · Easy
- [How does the Linux boot process work step by step](00%20-%20Top%20Questions/046%20-%20How%20does%20the%20Linux%20boot%20process%20work%20step%20by%20step.md) · Medium
- [What is the difference between runlevels and systemd targets](00%20-%20Top%20Questions/047%20-%20What%20is%20the%20difference%20between%20runlevels%20and%20systemd%20targets.md) · Medium
- [How do you troubleshoot a service that fails to start](00%20-%20Top%20Questions/048%20-%20How%20do%20you%20troubleshoot%20a%20service%20that%20fails%20to%20start.md) · Medium
- [What is a cron job and how do you schedule one](00%20-%20Top%20Questions/049%20-%20What%20is%20a%20cron%20job%20and%20how%20do%20you%20schedule%20one.md) · Medium
- [What is the difference between cron and at](00%20-%20Top%20Questions/050%20-%20What%20is%20the%20difference%20between%20cron%20and%20at.md) · Medium
- [How do you set up log rotation with logrotate](00%20-%20Top%20Questions/051%20-%20How%20do%20you%20set%20up%20log%20rotation%20with%20logrotate.md) · Medium
- [What is the difference between hard and soft ulimits](00%20-%20Top%20Questions/052%20-%20What%20is%20the%20difference%20between%20hard%20and%20soft%20ulimits.md) · Medium
- [What is the OOM killer and when does it trigger](00%20-%20Top%20Questions/053%20-%20What%20is%20the%20OOM%20killer%20and%20when%20does%20it%20trigger.md) · Medium
- [How do you find which process is using the most memory](00%20-%20Top%20Questions/054%20-%20How%20do%20you%20find%20which%20process%20is%20using%20the%20most%20memory.md) · Medium
- [What is the difference between resident memory and virtual memory](00%20-%20Top%20Questions/055%20-%20What%20is%20the%20difference%20between%20resident%20memory%20and%20virtual%20memory.md) · Medium
- [How does Linux use swap versus page cache](00%20-%20Top%20Questions/056%20-%20How%20does%20Linux%20use%20swap%20versus%20page%20cache.md) · Medium
- [What is the difference between buffers and cache in free output](00%20-%20Top%20Questions/057%20-%20What%20is%20the%20difference%20between%20buffers%20and%20cache%20in%20free%20output.md) · Medium
- [How do you check open file descriptors for a process](00%20-%20Top%20Questions/058%20-%20How%20do%20you%20check%20open%20file%20descriptors%20for%20a%20process.md) · Medium
- [What is a file descriptor limit and how do you raise it](00%20-%20Top%20Questions/059%20-%20What%20is%20a%20file%20descriptor%20limit%20and%20how%20do%20you%20raise%20it.md) · Medium
- [What is the difference between TCP and UDP at the OS level](00%20-%20Top%20Questions/060%20-%20What%20is%20the%20difference%20between%20TCP%20and%20UDP%20at%20the%20OS%20level.md) · Medium
- [How do you check which process is listening on a port](00%20-%20Top%20Questions/061%20-%20How%20do%20you%20check%20which%20process%20is%20listening%20on%20a%20port.md) · Medium
- [What is the difference between netstat and ss](00%20-%20Top%20Questions/062%20-%20What%20is%20the%20difference%20between%20netstat%20and%20ss.md) · Medium
- [How do you troubleshoot a too many open files error](00%20-%20Top%20Questions/063%20-%20How%20do%20you%20troubleshoot%20a%20too%20many%20open%20files%20error.md) · Medium
- [What is SELinux and how does it differ from AppArmor](00%20-%20Top%20Questions/064%20-%20What%20is%20SELinux%20and%20how%20does%20it%20differ%20from%20AppArmor.md) · Medium
- [What is the difference between an iptables rule and a ufw rule](00%20-%20Top%20Questions/065%20-%20What%20is%20the%20difference%20between%20an%20iptables%20rule%20and%20a%20ufw%20rule.md) · Medium
- [How does SSH key based authentication work](00%20-%20Top%20Questions/066%20-%20How%20does%20SSH%20key%20based%20authentication%20work.md) · Medium
- [What is the difference between an SSH key pair and password login](00%20-%20Top%20Questions/067%20-%20What%20is%20the%20difference%20between%20an%20SSH%20key%20pair%20and%20password%20login.md) · Medium
- [How do you set up passwordless SSH between two servers](00%20-%20Top%20Questions/068%20-%20How%20do%20you%20set%20up%20passwordless%20SSH%20between%20two%20servers.md) · Medium
- [What is an SSH tunnel and when would you use one](00%20-%20Top%20Questions/069%20-%20What%20is%20an%20SSH%20tunnel%20and%20when%20would%20you%20use%20one.md) · Medium
- [What is the difference between an interactive and a login shell](00%20-%20Top%20Questions/070%20-%20What%20is%20the%20difference%20between%20an%20interactive%20and%20a%20login%20shell.md) · Medium
- [What is the purpose of bashrc versus bash profile](00%20-%20Top%20Questions/071%20-%20What%20is%20the%20purpose%20of%20bashrc%20versus%20bash%20profile.md) · Medium
- [How do environment variables get inherited by child processes](00%20-%20Top%20Questions/072%20-%20How%20do%20environment%20variables%20get%20inherited%20by%20child%20processes.md) · Medium
- [What is the difference between export and a plain shell variable](00%20-%20Top%20Questions/073%20-%20What%20is%20the%20difference%20between%20export%20and%20a%20plain%20shell%20variable.md) · Medium
- [What does the PATH variable control](00%20-%20Top%20Questions/074%20-%20What%20does%20the%20PATH%20variable%20control.md) · Medium
- [How do you debug a script that is not finding a command](00%20-%20Top%20Questions/075%20-%20How%20do%20you%20debug%20a%20script%20that%20is%20not%20finding%20a%20command.md) · Medium
- [What is the difference between a foreground and background job](00%20-%20Top%20Questions/076%20-%20What%20is%20the%20difference%20between%20a%20foreground%20and%20background%20job.md) · Medium
- [What do nohup and disown do](00%20-%20Top%20Questions/077%20-%20What%20do%20nohup%20and%20disown%20do.md) · Medium
- [What is the difference between kill -9 and a graceful shutdown](00%20-%20Top%20Questions/078%20-%20What%20is%20the%20difference%20between%20kill%20-9%20and%20a%20graceful%20shutdown.md) · Medium
- [How do you find large files eating up disk space](00%20-%20Top%20Questions/079%20-%20How%20do%20you%20find%20large%20files%20eating%20up%20disk%20space.md) · Medium
- [What is LVM and why would you use it over raw partitions](00%20-%20Top%20Questions/080%20-%20What%20is%20LVM%20and%20why%20would%20you%20use%20it%20over%20raw%20partitions.md) · Medium
- [How do you extend a filesystem after resizing a disk](00%20-%20Top%20Questions/081%20-%20How%20do%20you%20extend%20a%20filesystem%20after%20resizing%20a%20disk.md) · Medium
- [What is the difference between ext4 and xfs](00%20-%20Top%20Questions/082%20-%20What%20is%20the%20difference%20between%20ext4%20and%20xfs.md) · Medium
- [What is journaling in a filesystem and why does it matter](00%20-%20Top%20Questions/083%20-%20What%20is%20journaling%20in%20a%20filesystem%20and%20why%20does%20it%20matter.md) · Medium
- [How do you recover from a full root partition](00%20-%20Top%20Questions/084%20-%20How%20do%20you%20recover%20from%20a%20full%20root%20partition.md) · Medium
- [What causes a fork bomb and how do you prevent one](00%20-%20Top%20Questions/085%20-%20What%20causes%20a%20fork%20bomb%20and%20how%20do%20you%20prevent%20one.md) · Medium
- [How do you check system load average and interpret the numbers](00%20-%20Top%20Questions/086%20-%20How%20do%20you%20check%20system%20load%20average%20and%20interpret%20the%20numbers.md) · Medium
- [What is the difference between CPU bound and I O bound load](00%20-%20Top%20Questions/087%20-%20What%20is%20the%20difference%20between%20CPU%20bound%20and%20I%20O%20bound%20load.md) · Medium
- [How do you profile which process is causing high CPU usage](00%20-%20Top%20Questions/088%20-%20How%20do%20you%20profile%20which%20process%20is%20causing%20high%20CPU%20usage.md) · Medium
- [What is strace and when would you use it](00%20-%20Top%20Questions/089%20-%20What%20is%20strace%20and%20when%20would%20you%20use%20it.md) · Medium
- [What is lsof used for](00%20-%20Top%20Questions/090%20-%20What%20is%20lsof%20used%20for.md) · Medium
- [How do you check network connectivity between two servers](00%20-%20Top%20Questions/091%20-%20How%20do%20you%20check%20network%20connectivity%20between%20two%20servers.md) · Medium
- [What is the difference between ping and traceroute](00%20-%20Top%20Questions/092%20-%20What%20is%20the%20difference%20between%20ping%20and%20traceroute.md) · Medium
- [How does DNS resolution work on a Linux host](00%20-%20Top%20Questions/093%20-%20How%20does%20DNS%20resolution%20work%20on%20a%20Linux%20host.md) · Medium
- [What is etc resolv conf used for](00%20-%20Top%20Questions/094%20-%20What%20is%20etc%20resolv%20conf%20used%20for.md) · Medium
- [What is the difference between a static and DHCP assigned IP](00%20-%20Top%20Questions/095%20-%20What%20is%20the%20difference%20between%20a%20static%20and%20DHCP%20assigned%20IP.md) · Medium
- [How do you configure a static IP on a modern Linux distro](00%20-%20Top%20Questions/096%20-%20How%20do%20you%20configure%20a%20static%20IP%20on%20a%20modern%20Linux%20distro.md) · Medium
- [What is iptables and how does packet filtering work](00%20-%20Top%20Questions/097%20-%20What%20is%20iptables%20and%20how%20does%20packet%20filtering%20work.md) · Medium
- [What is the difference between INPUT OUTPUT and FORWARD chains](00%20-%20Top%20Questions/098%20-%20What%20is%20the%20difference%20between%20INPUT%20OUTPUT%20and%20FORWARD%20chains.md) · Medium
- [How do you persist iptables rules across reboots](00%20-%20Top%20Questions/099%20-%20How%20do%20you%20persist%20iptables%20rules%20across%20reboots.md) · Medium
- [How do you check which kernel version is running](00%20-%20Top%20Questions/100%20-%20How%20do%20you%20check%20which%20kernel%20version%20is%20running.md) · Medium
- [What is a kernel module and how do you load one](00%20-%20Top%20Questions/101%20-%20What%20is%20a%20kernel%20module%20and%20how%20do%20you%20load%20one.md) · Medium
- [How would you debug a server that suddenly became unresponsive under load](00%20-%20Top%20Questions/102%20-%20How%20would%20you%20debug%20a%20server%20that%20suddenly%20became%20unresponsive%20under%20load.md) · Hard
- [How does the Linux scheduler decide which process runs next](00%20-%20Top%20Questions/103%20-%20How%20does%20the%20Linux%20scheduler%20decide%20which%20process%20runs%20next.md) · Hard
- [What is the difference between CFS and real time scheduling](00%20-%20Top%20Questions/104%20-%20What%20is%20the%20difference%20between%20CFS%20and%20real%20time%20scheduling.md) · Hard
- [What are cgroups and how do containers rely on them](00%20-%20Top%20Questions/105%20-%20What%20are%20cgroups%20and%20how%20do%20containers%20rely%20on%20them.md) · Hard
- [What are Linux namespaces and how do they isolate processes](00%20-%20Top%20Questions/106%20-%20What%20are%20Linux%20namespaces%20and%20how%20do%20they%20isolate%20processes.md) · Hard
- [How do cgroups and namespaces together make a container possible](00%20-%20Top%20Questions/107%20-%20How%20do%20cgroups%20and%20namespaces%20together%20make%20a%20container%20possible.md) · Hard
- [What is the difference between a bind mount and an overlay filesystem](00%20-%20Top%20Questions/108%20-%20What%20is%20the%20difference%20between%20a%20bind%20mount%20and%20an%20overlay%20filesystem.md) · Hard
- [How would you diagnose a memory leak in a long running process](00%20-%20Top%20Questions/109%20-%20How%20would%20you%20diagnose%20a%20memory%20leak%20in%20a%20long%20running%20process.md) · Hard
- [What is copy on write and where does Linux use it](00%20-%20Top%20Questions/110%20-%20What%20is%20copy%20on%20write%20and%20where%20does%20Linux%20use%20it.md) · Hard
- [How does the page cache affect application performance](00%20-%20Top%20Questions/111%20-%20How%20does%20the%20page%20cache%20affect%20application%20performance.md) · Hard
- [What is a kernel panic and how do you investigate one from logs](00%20-%20Top%20Questions/112%20-%20What%20is%20a%20kernel%20panic%20and%20how%20do%20you%20investigate%20one%20from%20logs.md) · Hard
- [How would you audit which users have sudo access on a server](00%20-%20Top%20Questions/113%20-%20How%20would%20you%20audit%20which%20users%20have%20sudo%20access%20on%20a%20server.md) · Hard
- [What is the principle of least privilege and how do you enforce it](00%20-%20Top%20Questions/114%20-%20What%20is%20the%20principle%20of%20least%20privilege%20and%20how%20do%20you%20enforce%20it.md) · Hard
- [How does file permission inheritance work with setgid on directories](00%20-%20Top%20Questions/115%20-%20How%20does%20file%20permission%20inheritance%20work%20with%20setgid%20on%20directories.md) · Hard
- [What are Linux capabilities and how do they relate to root privileges](00%20-%20Top%20Questions/116%20-%20What%20are%20Linux%20capabilities%20and%20how%20do%20they%20relate%20to%20root%20privileges.md) · Hard
- [How would you harden an SSH server against brute force attacks](00%20-%20Top%20Questions/117%20-%20How%20would%20you%20harden%20an%20SSH%20server%20against%20brute%20force%20attacks.md) · Hard
- [What is fail2ban and how does it work](00%20-%20Top%20Questions/118%20-%20What%20is%20fail2ban%20and%20how%20does%20it%20work.md) · Hard
- [How do you set up disk encryption on a Linux server](00%20-%20Top%20Questions/119%20-%20How%20do%20you%20set%20up%20disk%20encryption%20on%20a%20Linux%20server.md) · Hard
- [What is the difference between encryption at rest and in transit on disk](00%20-%20Top%20Questions/120%20-%20What%20is%20the%20difference%20between%20encryption%20at%20rest%20and%20in%20transit%20on%20disk.md) · Hard
- [How would you set up high availability for a stateful Linux service](00%20-%20Top%20Questions/121%20-%20How%20would%20you%20set%20up%20high%20availability%20for%20a%20stateful%20Linux%20service.md) · Hard
- [What is a watchdog process and why is it used in production](00%20-%20Top%20Questions/122%20-%20What%20is%20a%20watchdog%20process%20and%20why%20is%20it%20used%20in%20production.md) · Hard
- [How do you diagnose intermittent network packet loss on a Linux host](00%20-%20Top%20Questions/123%20-%20How%20do%20you%20diagnose%20intermittent%20network%20packet%20loss%20on%20a%20Linux%20host.md) · Hard
- [What is TCP keepalive and why does it matter for long lived connections](00%20-%20Top%20Questions/124%20-%20What%20is%20TCP%20keepalive%20and%20why%20does%20it%20matter%20for%20long%20lived%20connections.md) · Hard
- [How would you design a backup strategy for a production Linux fleet](00%20-%20Top%20Questions/125%20-%20How%20would%20you%20design%20a%20backup%20strategy%20for%20a%20production%20Linux%20fleet.md) · Hard
- [What is the difference between full incremental and differential backups](00%20-%20Top%20Questions/126%20-%20What%20is%20the%20difference%20between%20full%20incremental%20and%20differential%20backups.md) · Hard
- [How do you audit file integrity on a critical production server](00%20-%20Top%20Questions/127%20-%20How%20do%20you%20audit%20file%20integrity%20on%20a%20critical%20production%20server.md) · Hard
- [How would you set resource limits per user using cgroups](00%20-%20Top%20Questions/128%20-%20How%20would%20you%20set%20resource%20limits%20per%20user%20using%20cgroups.md) · Hard
- [How would you troubleshoot a system running out of inodes with free disk space](00%20-%20Top%20Questions/129%20-%20How%20would%20you%20troubleshoot%20a%20system%20running%20out%20of%20inodes%20with%20free%20disk%20space.md) · Hard
