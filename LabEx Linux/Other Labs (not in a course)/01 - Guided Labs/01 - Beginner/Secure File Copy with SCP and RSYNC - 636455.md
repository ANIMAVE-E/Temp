# Secure File Copy with SCP and RSYNC

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Remote File Transfer, File Creation, Output Redirection, Filesystem Paths, File Viewing, Directory Creation |
| Lab page | [https://labex.io/labs/secure-file-copy-with-scp-and-rsync-636455](https://labex.io/labs/secure-file-copy-with-scp-and-rsync-636455) |

> In this lab, you will learn how to securely transfer files between servers using SCP and RSYNC commands in Linux. You will practice uploading, downloading, and synchronizing data.

## Steps

1. Introduction
2. Create Local File *(checked)*
3. Upload File (scp) *(checked)*
4. Download File (scp) *(checked)*
5. Sync Directory (rsync) *(checked)*
6. Summary

---

## 1. Introduction

We need to move files between computers (Local <-> Remote).

**Tools:**

1. **SCP (Secure Copy)**: Simple "Copy-Paste". Good for single files.
2. **RSYNC (Remote Sync)**: Smart Copy. Only copies changes. Good for folders.

In this lab, you will upload, download, and sync files using `scp` and `rsync`.

These tools solve related but different problems. One is mostly about straightforward copying, while the other is about efficient synchronization.

## 2. Create Local File

Create a file to ship.

```bash
cd ~/project
echo "This is a package delivered by SCP." > upload.txt
```

Verify:

```bash
ls -l upload.txt
```

*This step is checked by the lab.*

## 3. Upload File (scp)

Send `upload.txt` to the remote server.

Syntax: `scp [Source] [Destination]`

```bash
scp upload.txt labuser@localhost:/tmp/
```

**Breakdown:**

- `labuser@localhost`: The Remote User & Host.
- `:/tmp/`: The Remote Path. **(The colon `:` is key!)**

That colon is what tells `scp` you are talking about a remote location instead of an entirely local file path.

Check arrival:

```bash
ls -l /tmp/upload.txt
```

*This step is checked by the lab.*

## 4. Download File (scp)

Get a file *from* the server.

1. Create a "remote" file (Simulated):

```bash
echo "Secret Server Config" > /tmp/remote_config.txt
```

2. Download it:

```bash
scp labuser@localhost:/tmp/remote_config.txt .
```

(Source: Remote, Destination: `.` (Here)).

With `scp`, direction matters. Changing which side is local and which is remote changes whether you are uploading or downloading.

3. Verify:

```bash
cat remote_config.txt
```

*This step is checked by the lab.*

## 5. Sync Directory (rsync)

Sync a whole folder efficiently.

1. Create a "website":

```bash
mkdir my_website
touch my_website/{index.html,style.css}
```

2. Sync Up:

```bash
rsync -avz my_website/ labuser@localhost:/tmp/my_website_backup/
```

**Flags:**

- `-a`: Archive (Preserve everything).
- `-v`: Verbose.
- `-z`: Compress.

**Note**: `my_website/` (with slash) copies **contents**.

`rsync` is popular because it can transfer only what changed instead of blindly copying everything again. That makes it valuable for backups, deployments, and repeated synchronization jobs.

*This step is checked by the lab.*

## 6. Summary

In this lab, you became a master of moving files.

1. **SCP**: You used it to simply copy files Up (Upload) and Down (Download). Remember: `scp Source Destination`.
2. **Remote Addresses**: You practiced the format `User@Host:Path`.
3. **RSYNC**: You used the "Smart Copy" tool to sync folders efficiently.

**Pro Tip**: For a single file, use `scp`. For a whole folder or backups, always use `rsync`.

