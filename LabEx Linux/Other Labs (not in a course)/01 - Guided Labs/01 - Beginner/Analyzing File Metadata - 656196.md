# Analyzing File Metadata

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Digital Forensics, Output Redirection, Package Lifecycle, Text Pattern Searching, Security Reporting, File Viewing |
| Lab page | [https://labex.io/labs/linux-analyzing-file-metadata-656196](https://labex.io/labs/linux-analyzing-file-metadata-656196) |

> In this lab, you will discover that files contain vast amounts of hidden data. You will use the ExifTool utility to extract hidden metadata from recovered images and documents, uncovering crucial forensic clues to build an incident timeline.

## Steps

1. Introduction
2. Extract Image EXIF Data *(checked)*
3. Extract Document Metadata *(checked)*
4. Identify Device and Document Source *(checked)*
5. Summary

---

## 1. Introduction

Welcome to the Analyzing File Metadata lab.

In the world of digital forensics and system administration, files are rarely just what they appear to be on the surface. Most files contain vast amounts of hidden data known as "metadata" (data about data). This hidden information can reveal crucial forensic clues, such as the exact GPS coordinates where a photo was taken, the software versions used to create a file, unusual document structure warnings, and precise creation timestamps.

In this lab, you will step into the shoes of an investigator. You will use the powerful `ExifTool` utility in a Linux environment to extract and analyze hidden metadata from recovered images and documents, ultimately building a profile of the device involved in an incident and identifying who created a suspicious document.

Metadata is valuable because it connects content to context. Two files may look harmless when opened normally, but their embedded metadata can reveal authorship, software history, device origin, timestamps, or location clues that help reconstruct what really happened.

## 2. Extract Image EXIF Data

In this step, you will learn how to extract hidden EXIF (Exchangeable Image File Format) data from an image file. EXIF data is automatically embedded into photos by smartphones and digital cameras, often containing sensitive information like the exact GPS location where the photo was taken, the camera model, and the time it was captured.

This is why media files are often treated as evidence containers, not just pictures. A photo can tell you not only what was visible in the scene, but also what device produced it, when it was recorded, and sometimes where it was recorded. That combination can be extremely powerful in an investigation.

First, you need to ensure the `exiftool` utility is installed. This is a powerful command-line application used by digital forensics professionals to read, write, and manipulate metadata across a wide variety of file types.

Run the following commands in your terminal to update your package list and install the tool:

```bash
sudo apt-get update
sudo apt-get install -y libimage-exiftool-perl
```

Now, let's examine the files in your current working directory (`~/project`). You should see a recovered image file named `evidence_photo.jpg`.

```bash
ls
```

To extract all available metadata from this image, pass the filename as an argument to the `exiftool` command and save the output so you can review it carefully:

```bash
exiftool evidence_photo.jpg > image_metadata.txt
cat image_metadata.txt
```

You will see a long list of metadata tags. Look closely at the output to find the `Make`, `Model`, and `GPS Position`.

```plaintext
ExifTool Version Number         : 12.40
File Name                       : evidence_photo.jpg
...
Make                            : Apple
Model                           : iPhone 13
Software                        : iOS 15.0
...
GPS Position                    : 37 deg 46' 29.64" N, 122 deg 25' 9.84" W
```

If you only want to extract a specific piece of information, such as the GPS coordinates, you can use a specific tag flag like `-GPSPosition`:

```bash
exiftool -GPSPosition evidence_photo.jpg
```

*This step is checked by the lab.*

## 3. Extract Document Metadata

In this step, you will discover that metadata is not limited to images. Electronic documents, such as PDFs and Word files, also contain hidden metadata. This can include the file type, document title, author, and the application that created the file.

Document metadata often reflects workflow history rather than camera or sensor history. That means it can reveal who authored a file, which software generated it, and whether a "final" document may actually have been created or edited somewhere unexpected.

In your `~/project` directory, there is a recovered document named `confidential_report.pdf`. Let's extract its metadata using the same `exiftool` command and save the results.

```bash
exiftool confidential_report.pdf > document_metadata.txt
cat document_metadata.txt
```

The output will display the internal properties of the PDF file:

```plaintext
ExifTool Version Number         : 12.40
File Name                       : confidential_report.pdf
...
File Type                       : PDF
PDF Version                     : 1.4
Title                           : Secret Plan
Author                          : John Doe
Creator                         : Microsoft Word
```

When dealing with files that have many metadata tags, it can be difficult to find exactly what you are looking for. You can pipe the output of `exiftool` into the `grep` command to filter for specific keywords, such as `Author`.

```bash
exiftool confidential_report.pdf | grep Author
```

This command takes the full output of `exiftool` and only displays the lines containing the word `Author`, making it much easier to quickly identify who created the document.

*This step is checked by the lab.*

## 4. Identify Device and Document Source

In this step, you will combine the forensic clues you have gathered into a short findings file. You will extract the specific device model from the image and the document author from the PDF, then save this information into a new text file.

This step matters because investigations are not just about collecting artifacts. They are about turning many low-level observations into concise, reportable findings. Extracting just the key values is an early example of moving from raw evidence to analyst-ready conclusions.

`exiftool` provides a useful flag `-s3` (short for "short format 3"), which tells the program to print only the value of the metadata tag, without the tag name itself. This is perfect for extracting clean data.

First, extract the camera model from the image and redirect the output to a file named `findings.txt` using the `>` operator:

```bash
exiftool -Model -s3 evidence_photo.jpg > findings.txt
```

Next, extract the author from the PDF document. Use the `>>` operator to append this new information to the existing `findings.txt` file, ensuring you do not overwrite the previous data:

```bash
exiftool -Author -s3 confidential_report.pdf >> findings.txt
```

Finally, use the `cat` command to view the contents of your forensic findings file:

```bash
cat findings.txt
```

You should see the extracted values cleanly listed:

```plaintext
iPhone 13
John Doe
```

By extracting and compiling this hidden metadata, you have successfully identified the device used to take the photo and the person listed as the document author, providing useful forensic clues for your investigation.

*This step is checked by the lab.*

## 5. Summary

Congratulations! You have successfully completed the Analyzing File Metadata lab.

In this lab, you learned how to install and use the `ExifTool` utility in a Linux environment. You explored how to extract hidden EXIF data from image files, uncovering sensitive information like GPS coordinates and device models. Additionally, you analyzed electronic documents to reveal hidden properties such as document title, author, and creator application. Finally, you practiced filtering metadata output using `grep`, extracting clean data values with the `-s3` flag, and redirecting or appending the extracted forensic evidence into a consolidated text file for reporting.

These skills are fundamental in digital forensics, cybersecurity, and system administration, allowing you to uncover the hidden stories behind the files on a system.

