# File Carving and Recovery

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Digital Forensics, Package Lifecycle, File Metadata, Command Execution, Directory Creation, File Viewing, Directory Listing |
| Lab page | [https://labex.io/labs/linux-file-carving-and-recovery-656197](https://labex.io/labs/linux-file-carving-and-recovery-656197) |

> In this lab, you will learn how to recover evidence that attackers attempt to destroy. You will use the Foremost file carving tool to scan raw disk images and recover deleted files directly from unallocated space.

## Steps

1. Introduction
2. Analyze the Disk Image *(checked)*
3. Execute File Carving *(checked)*
4. Inspect Recovered Evidence *(checked)*
5. Summary

---

## 1. Introduction

In the world of digital forensics and incident response, attackers often attempt to cover their tracks by deleting files, clearing logs, or destroying evidence. However, simply deleting a file from a filesystem usually only removes the reference to the file, leaving the actual data intact on the disk until it is overwritten.

File carving is a powerful forensic technique used to extract data from a disk drive or raw image without relying on the filesystem metadata. Instead, file carving tools scan the raw bytes of the disk looking for specific file headers (the beginning of a file) and footers (the end of a file), known as "magic numbers" or file signatures.

That makes file carving especially valuable when directory entries are missing, damaged, or deliberately destroyed. It does not ask the filesystem where a file is supposed to be. It asks the raw bytes whether they still contain recognizable file structures.

In this lab, you will step into the shoes of a forensic investigator. You will learn how to use `Foremost` to analyze a raw disk image and recover hidden or deleted evidence.

## 2. Analyze the Disk Image

In this step, you will prepare your forensic environment by installing the necessary tools and performing an initial analysis of the provided disk image.

This initial inspection is about understanding what kind of evidence container you have before extracting data from it. In forensics, you do not jump straight to recovery. You first establish what the artifact is, how large it is, and what assumptions are safe to make about it.

A disk image is a sector-by-sector copy of a storage device, often saved with a `.dd` or `.img` extension. Forensic investigators work on these copies rather than the original hardware to preserve the integrity of the evidence. In your working directory, a simulated disk image named `evidence.dd` has been prepared for you.

First, you need to install the file carving tool we will be using: `foremost`. Ensure you are in your default working directory `~/project`.

Update the package list and install the tools using the `apt-get` package manager.

```bash
sudo apt-get update
sudo apt-get install foremost -y
```

Once the installation is complete, let us inspect the disk image. You can use the `ls` command to view the size and permissions of the file.

```bash
ls -lh evidence.dd
```

You should see an output similar to this, indicating the file is 10 Megabytes in size:

```plaintext
-rw-r--r-- 1 labex labex 10M Oct 24 10:00 evidence.dd
```

Next, use the `file` command to determine the type of data contained within the file. The `file` command analyzes the file's contents rather than relying on its extension.

```bash
file evidence.dd
```

The output will likely show that it is "data", which is typical for a raw disk image that does not have a recognizable filesystem mounted on it.

```plaintext
evidence.dd: data
```

Even though the filesystem is not recognizable or might be corrupted, the raw data (including our hidden evidence) is still present inside this file. In the next step, we will extract it.

*This step is checked by the lab.*

## 3. Execute File Carving

In this step, you will use `Foremost` to carve files out of the raw disk image.

Carving is powerful, but it also has limits. Because it works from signatures rather than full filesystem context, recovered files may be incomplete, renamed generically, or missing original paths and timestamps. It is best understood as recovery of content, not full recovery of user context.

Foremost is a console program that recovers files based on their headers, footers, and internal data structures. It was originally developed by the United States Air Force Office of Special Investigations.

To run Foremost, you need to specify the input file using the `-i` flag and the output directory using the `-o` flag. Execute the following command to carve files from `evidence.dd` and save them into a new directory called `recovered_foremost`.

```bash
foremost -i evidence.dd -o recovered_foremost
```

You will see an output indicating the process has started and finished. Foremost automatically searches for a wide variety of common file types by default.

The output will display the progress and summarize the number of files extracted. In this lab, Foremost is the carving tool you will use for all required tasks.

*This step is checked by the lab.*

## 4. Inspect Recovered Evidence

In this final step, you will review the results of your file carving operations to see exactly what evidence was recovered from the disk image.

Reviewing the audit log is part of making the recovery defensible. It tells you what the tool found, where it found it, and how it organized the output. In a real case, those details help you explain and document how the recovered artifact was obtained.

Foremost generates an audit log file in its output directory. This log contains detailed information about the carving process, including the offsets where files were found and the length of the recovered files.

First, let us inspect the audit file generated by Foremost. Use the `cat` command to print the contents of the file to your terminal.

```bash
cat recovered_foremost/audit.txt
```

You will see a summary table showing the files that were successfully carved. In this environment, the most reliable recovered artifact is the embedded PDF file.

```plaintext
Foremost version 1.5.7 by Jesse Kornblum, Kris Kendall, and Nick Mikus
Audit File

Foremost started at ...
Invocation: foremost -i evidence.dd -o recovered_foremost
Output directory: /home/labex/project/recovered_foremost
Configuration file: /etc/foremost.conf

File: evidence.dd
Start: ...
Length: 10 MB (10485760 bytes)

Num      Name (bs=512)         Size      File Offset     Comment

0:      00010240.pdf           64 B         5242880
Finish: ...

1 FILES EXTRACTED
```

You can also list the contents of the `recovered_foremost` directory to see how Foremost organizes the recovered files into subdirectories based on their file extensions.

```bash
ls -R recovered_foremost
```

By successfully recovering the deleted PDF file, you have demonstrated how forensic investigators can bypass the filesystem entirely to retrieve destroyed or hidden data, proving that simply deleting a file does not mean it is gone forever.

*This step is checked by the lab.*

## 5. Summary

In this lab, you explored the critical forensic technique of file carving. You learned that deleting a file does not immediately erase its data from a storage device. By using `Foremost`, you successfully scanned a raw disk image, identified file signatures, and extracted hidden evidence directly from the raw bytes. You also learned how to interpret carving audit logs to document your findings.

