# Introduction to Volatility

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Digital Forensics, Output Redirection, Process Inspection, File Viewing, Network Connection Inspection, Directory Listing |
| Lab page | [https://labex.io/labs/linux-introduction-to-volatility-656201](https://labex.io/labs/linux-introduction-to-volatility-656201) |

> In this lab, you will master the Volatility Framework, the undisputed industry standard for practical memory forensics. You will configure Volatility with the correct system profile, and execute plugins to list hidden running processes (`pslist`) and view active, historically terminated network connections (`netscan`) frozen in time within the memory image.

## Steps

1. Introduction
2. Identify Image Profile (imageinfo) *(checked)*
3. List Running Processes (pslist) *(checked)*
4. View Network Connections (netscan) *(checked)*
5. Dump Process Memory (procdump) *(checked)*
6. Summary

---

## 1. Introduction

Memory forensics is a critical skill in incident response and malware analysis. It involves analyzing the volatile memory (RAM) of a compromised computer to uncover hidden malware, active network connections, and recently executed commands that might not leave a trace on the hard drive.

The Volatility Framework is the world's most widely used memory forensics tool. It allows analysts to extract digital artifacts from memory dumps using a vast collection of plugins. In this lab, you will step into the shoes of a forensic investigator. You have been provided with a suspicious memory dump file named `cridex.vmem`. Your objective is to use Volatility to identify the operating system, list the running processes, uncover suspicious network activity, and extract the malicious executable directly from memory.

What Volatility adds over simple string searching is structure. Instead of scanning for visible text alone, it interprets memory according to how the operating system stores processes, sockets, handles, modules, and other internal objects. That is why choosing the correct profile matters so much.

## 2. Identify Image Profile (imageinfo)

In this step, you will learn how to identify the operating system profile of a memory dump.

You can think of the profile as a translation guide between raw bytes and operating-system meaning. Without it, Volatility sees memory data but does not know where to find the fields that define a process, a socket, or a kernel object for that specific OS version.

Before Volatility can parse the memory image and extract meaningful data, it needs to know exactly how the operating system structures its memory. Different versions of Windows, Linux, and macOS organize memory differently. Volatility uses a "profile" to understand these structures.

The `imageinfo` plugin analyzes the memory dump and suggests the most likely operating system profiles.

Ensure you are in your default working directory (`~/project`). You have a memory dump file named `cridex.vmem` ready for analysis. We will use the `vol.py` command-line tool to interact with Volatility.

Run the following command to identify the image profile and save the output to `imageinfo.txt`:

```bash
vol.py -f cridex.vmem imageinfo > imageinfo.txt
cat imageinfo.txt
```

Here is a breakdown of the command:

`vol.py`: The Volatility executable.
`-f cridex.vmem`: The `-f` flag specifies the path to the memory dump file you want to analyze.
`imageinfo`: The name of the plugin we want to execute.

You should see an output similar to this:

```plaintext
Volatility Foundation Volatility Framework 2.6
INFO    : volatility.debug    : Determining profile based on KDBG search...
          Suggested Profile(s) : WinXPSP2x86, WinXPSP3x86 (Instantiated with WinXPSP2x86)
                     AS Layer1 : IA32PagedMemoryPae (Kernel AS)
                     AS Layer2 : FileAddressSpace (/home/labex/project/cridex.vmem)
                      PAE type : PAE
                           DTB : 0x2fe000L
                          KDBG : 0x80545ce0L
          Number of Processors : 1
     Image Type (Service Pack) : 2
                KPCR for CPU 0 : 0xffdff000L
             KUSER_SHARED_DATA : 0xffdf0000L
           Image date and time : 2012-07-22 02:45:08 UTC+0000
     Image local date and time : 2012-07-21 22:45:08 -0400
```

Look closely at the `Suggested Profile(s)` line. Volatility suggests that this memory dump came from a Windows XP Service Pack 2 or Service Pack 3 machine (x86 architecture). We will use the first suggested profile, `WinXPSP2x86`, for all subsequent commands.

*This step is checked by the lab.*

## 3. List Running Processes (pslist)

In this step, you will extract the list of processes that were running on the system at the exact moment the memory dump was captured.

Processes are often the starting point for memory investigations because they connect many other artifacts together. Once you trust a PID and process name, you can pivot into parent-child relationships, command context, loaded modules, memory regions, and network activity.

Malware often hides as a running process or injects itself into legitimate system processes. The `pslist` plugin walks the doubly-linked list of processes in memory (specifically, the `EPROCESS` structures in Windows) to display what was executing.

Now that we know the profile is `WinXPSP2x86`, we must provide this information to Volatility using the `--profile` flag so it knows how to read the process list correctly.

Execute the following command to list the running processes and save the results to `pslist.txt`:

```bash
vol.py -f cridex.vmem --profile=WinXPSP2x86 pslist > pslist.txt
cat pslist.txt
```

You should see an output similar to this:

```plaintext
Volatility Foundation Volatility Framework 2.6
Offset(V)  Name                    PID   PPID   Thds     Hnds   Sess  Wow64 Start                          Exit
---------- -------------------- ------ ------ ------ -------- ------ ------ ------------------------------ ------------------------------
0x823c89c8 System                    4      0     53      240      0      0
0x822f1020 smss.exe                368      4      3       19      0      0 2012-07-22 02:42:31 UTC+0000
0x822a0598 csrss.exe               584    368      9      326      0      0 2012-07-22 02:42:32 UTC+0000
0x82298700 winlogon.exe            608    368     23      519      0      0 2012-07-22 02:42:32 UTC+0000
0x81e2ab28 services.exe            652    608     16      243      0      0 2012-07-22 02:42:32 UTC+0000
0x81e2a3b8 lsass.exe               664    608     24      330      0      0 2012-07-22 02:42:32 UTC+0000
0x82311360 svchost.exe             824    652     29      400      0      0 2012-07-22 02:42:33 UTC+0000
0x8212c3b8 explorer.exe           1484   1464     17      415      0      0 2012-07-22 02:42:36 UTC+0000
0x820e8da0 alg.exe                1648    652      7      104      0      0 2012-07-22 02:43:01 UTC+0000
```

Take a moment to analyze the columns:

**Name**: The name of the executable.
**PID**: The Process ID, a unique number identifying the running process.
**PPID**: The Parent Process ID, identifying the process that started this one.

Notice the process named `alg.exe` with a PID of `1648`. In a normal Windows environment, `alg.exe` (Application Layer Gateway Service) is a legitimate process, but malware often masquerades under legitimate names. We will investigate this specific process further in the next steps.

*This step is checked by the lab.*

## 4. View Network Connections (netscan)

In this step, you will analyze the network connections that were active or recently closed when the memory dump was taken.

Memory is especially useful for network analysis because it can preserve short-lived connections that may not be obvious from disk artifacts. This gives analysts a snapshot of communication state at capture time, including which process owned the connection.

Malware frequently communicates with Command and Control (C2) servers to receive instructions or exfiltrate stolen data. The `netscan` plugin scans the memory for network artifacts, revealing local and foreign IP addresses, ports, and the specific process responsible for the connection.

Run the following command to scan for network connections and save the results to `netscan.txt`:

```bash
vol.py -f cridex.vmem --profile=WinXPSP2x86 netscan > netscan.txt
cat netscan.txt
```

You should see an output similar to this:

```plaintext
Volatility Foundation Volatility Framework 2.6
Offset(P)          Proto    Local Address                  Foreign Address                State            Pid      Owner          Created
------------------ -------- ------------------------------ ------------------------------ ---------------- -------- -------------- ------------------------------
0x00000000020b19a8 TCPv4    127.0.0.1:1043                 127.0.0.1:1044                 ESTABLISHED      1648     alg.exe        2012-07-22 02:43:01 UTC+0000
0x00000000020b2100 TCPv4    172.16.112.128:1045            41.168.106.16:8080             ESTABLISHED      1648     alg.exe        2012-07-22 02:43:02 UTC+0000
0x00000000020b2b00 TCPv4    172.16.112.128:1046            41.168.106.16:8080             CLOSED           1648     alg.exe        2012-07-22 02:43:03 UTC+0000
```

Review the output carefully. The `Foreign Address` column shows external IP addresses the machine was communicating with. The `State` column shows whether the connection was active (`ESTABLISHED`) or historically terminated (`CLOSED`).

Most importantly, look at the `Pid` and `Owner` columns. You can see that the process `alg.exe` (PID `1648`) was making outbound connections to an external IP address (`41.168.106.16`) over port `8080`. This is highly suspicious behavior for the standard Windows Application Layer Gateway Service, strongly suggesting that `alg.exe` has been compromised or replaced by malware.

*This step is checked by the lab.*

## 5. Dump Process Memory (procdump)

In this step, you will extract the suspicious executable directly from the memory dump and save it to your local disk for further analysis.

This is a powerful escalation step in an investigation. You are no longer just observing suspicious behavior; you are preserving the actual binary that was executing. That enables downstream malware analysis, sandboxing, signature creation, and comparison with known samples.

Once you have identified a suspicious process (like `alg.exe` with PID `1648`), the next logical step in forensics is to extract the binary. The `procdump` plugin allows you to dump a process's executable file from memory. This is incredibly powerful because even if the malware deleted itself from the hard drive, it still exists in RAM while running.

To dump the process, you need to specify the Process ID using the `-p` flag and the destination directory using the `-D` flag. We will use `.` to represent our current directory (`~/project`).

Run the following command to dump the memory of PID `1648`:

```bash
vol.py -f cridex.vmem --profile=WinXPSP2x86 procdump -p 1648 -D .
```

You should see an output indicating success:

```plaintext
Volatility Foundation Volatility Framework 2.6
Process(V) Name                 Module Base Module Name          Result
---------- -------------------- ----------- -------------------- ------
0x820e8da0 alg.exe              0x01000000  alg.exe              OK: executable.1648.exe
```

To verify that the file was successfully extracted, list the contents of your current directory:

```bash
ls -l executable.1648.exe
```

You will see the newly created file `executable.1648.exe`. In a real-world scenario, you would now take this extracted executable and perform reverse engineering or submit it to a malware analysis sandbox (like VirusTotal) to understand its exact capabilities.

*This step is checked by the lab.*

## 6. Summary

Congratulations! You have successfully completed the Introduction to Volatility lab.

In this lab, you learned how to use the `imageinfo` plugin to determine the correct operating system profile of a memory dump. You also learned how to execute the `pslist` plugin to uncover running processes and identify their Process IDs (PIDs). Furthermore, you analyzed network artifacts using the `netscan` plugin to find suspicious external connections. Finally, you practiced extracting a potentially malicious executable directly from memory to your local disk using the `procdump` plugin.

These foundational skills are essential for any cybersecurity professional involved in incident response, threat hunting, or malware analysis.

