# Downloading Files from CLI

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Remote File Transfer, File Viewing, Connectivity Testing, File Metadata |
| Lab page | [https://labex.io/labs/downloading-files-from-cli-636127](https://labex.io/labs/downloading-files-from-cli-636127) |

> In this lab, you will learn how to download files and interact with web services using the command line. You will master two essential Linux tools: wget and curl.

## Steps

1. Introduction
2. Download File (wget) *(checked)*
3. Check Headers (curl -I) *(checked)*
4. Download and Rename (curl -o) *(checked)*
5. Summary

---

## 1. Introduction

In the terminal, you "Order Delivery" instead of browsing.

Tools:

1. **`wget`**: Delivery Truck (Simple, robust).
2. **`curl`**: Swiss Army Knife (Complex, powerful).

In this lab, you will download files from the command line.

This matters because Linux administration often happens without a desktop browser. Servers, containers, and automation scripts frequently need to fetch files or interact with web services directly from the terminal.

## 2. Download File (wget)

**`wget`** downloads and saves files automatically.

That default behavior makes `wget` convenient when the main goal is simply to retrieve a file and place it on disk.

Go to project folder:

```bash
cd ~/project
```

Download:

```bash
wget http://localhost:8080/hello.txt
```

Verify:

```bash
ls -l hello.txt
cat hello.txt
```

*This step is checked by the lab.*

## 3. Check Headers (curl -I)

**`curl`** ("Client URL") is versatile.

Check if a file exists (without downloading) using `-I` (Info/Headers).

```bash
curl -I http://localhost:8080/hello.txt
```

**Response Codes:**

- **`200 OK`**: File exists.
- **`404 Not Found`**: File missing.

HTTP status codes are part of web troubleshooting as much as file downloading. Even a simple header check can tell you whether the problem is connectivity, permissions, or a missing resource.

*This step is checked by the lab.*

## 4. Download and Rename (curl -o)

`curl` prints directly to screen by default.

Use `-o` (Output) to save to a file.

Download as `custom_name.txt`:

```bash
curl -o custom_name.txt http://localhost:8080/hello.txt
```

Verify:

```bash
ls -l custom_name.txt
```

**Rule of Thumb:**

- **`wget`**: Simple downloads.
- **`curl`**: Advanced operations / APIs.

`curl` is especially popular because it can do much more than simple downloads, making it a common tool for talking to web services and APIs from scripts.

*This step is checked by the lab.*

## 5. Summary

In this lab, you learned to order files from the internet CLI-style.

1. **`wget <URL>`**: The **Delivery Truck**. Good for simple downloads. It saves automatically.
2. **`curl -I <URL>`**: **Check the Menu**. Check if a file exists (200 OK) without downloading it.
3. **`curl -o <name> <URL>`**: **Special Delivery**. Download and rename the file.

Use `wget` when you just want the file. Use `curl` when you need to be precise or interact with APIs.

