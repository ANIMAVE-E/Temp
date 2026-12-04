# Transferring Backups

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Hashing, Remote File Transfer, Output Redirection, File Viewing, SSH Remote Access, Directory Navigation |
| Lab page | [https://labex.io/labs/transferring-backups-636477](https://labex.io/labs/transferring-backups-636477) |

> In this lab, you will learn how to securely transfer backup files to a remote server using scp and verify data integrity using MD5 checksums to ensure your backups are not corrupted during transfer.

## Steps

1. Introduction
2. Create a Digital Fingerprint *(checked)*
3. Transfer the File *(checked)*
4. Verify Data Integrity *(checked)*
5. Summary

---

## 1. Introduction

Imagine you are mailing a valuable diamond. You don't just put it in a box and hope it arrives; you might weigh the box before and after shipping to make sure the diamond wasn't swapped for a rock.

In the digital world, backup transfer is not just about copying bytes from one place to another. It is also about trust and integrity: after the copy finishes, you need confidence that the destination file is exactly the same as the source.

In this lab, you will learn the Professional Backup Workflow:

1. **Fingerprint**: Create a unique digital ID for your file.
2. **Transfer**: Securely send the file to another computer.
3. **Verify**: Check the ID on the other side to ensure it's a perfect match.

You will also use a checksum to compare file contents before and after transfer. This is a standard administrative habit. A backup that cannot be trusted is almost as bad as no backup at all.

We will pretend your local computer is the source and use a folder on the same machine to simulate a remote server.

## 2. Create a Digital Fingerprint

Before we move our file, we need to create its "Digital Fingerprint." In Linux, we use a tool called `md5sum` to generate a unique string of characters based on the file's contents. If even one tiny bit of the file changes, this fingerprint will change completely.

More precisely, this fingerprint is a **checksum** or **hash**. Administrators use hashes to compare file content without manually reading the file itself. For modern security-sensitive validation, stronger hashes are often preferred, but `md5sum` is still very useful for teaching integrity checks.

First, let's look at the backup file we prepared for you:

```bash
ls -lh ~/project/backup.tar.gz
```

You should see the file listed. Now, let's generate its fingerprint. We will save this fingerprint into a separate file so we can send it along with the backup.

Run the following command:

```bash
md5sum backup.tar.gz > backup.md5
```

This command calculates the unique hash (fingerprint) for `backup.tar.gz` and writes it (`>`) into a new text file called `backup.md5`.

Let's look at what this fingerprint looks like:

```bash
cat backup.md5
```

You will see a long string of random-looking characters like `a1b2c3d4...` followed by the filename. This string is unique to your file. If the file were altered in any way, this string would look completely different.

*This step is checked by the lab.*

## 3. Transfer the File

Now we are ready to move our data. We will use the `scp` command, which stands for **S**ecure **C**o**P**y. It uses SSH (Secure Shell) to transfer files encrypted over the network.

This is an important contrast with older plain file-copy methods: `scp` protects the transfer with SSH, so the file contents and authentication data are not sent in clear text.

We will simulate sending these files to a remote server. In reality, you would be sending them to another computer's IP address, but for this lab, we will send them to the `/tmp` folder on your own machine (`localhost`) via the network loopback.

The general syntax is: `scp [files_to_send] [user]@[destination_host]:[destination_folder]`.

That destination format is worth understanding because it introduces the common SSH-style remote target syntax `user@host:path`, which appears in several Linux transfer and remote-management tools.

Run this command to send your backup file:

```bash
scp backup.tar.gz labex@localhost:/tmp/
```

If you see a warning about "authenticity of host" (since this might be your first time connecting to yourself via SSH), type `yes` and press **Enter** to continue.

```plaintext
The authenticity of host 'localhost (127.0.0.1)' can't be established.
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
```

You might see a progress bar indicating the transfer is complete.

Next, **don't forget to send the fingerprint file too!** We need it on the other side to verify the delivery.

```bash
scp backup.md5 labex@localhost:/tmp/
```

Now both your valuable data and its proof of identity are waiting in the `/tmp` directory.

This two-file pattern is common in operational workflows: send the data and send the checksum alongside it so the receiver can validate independently.

*This step is checked by the lab.*

## 4. Verify Data Integrity

This is the moment of truth. The file has arrived, but is it intact? Did a network glitch corrupt the data?

To find out, we will go to the "remote" directory (which is `/tmp` in our simulation) and compare the file against its fingerprint.

First, let's switch to the destination folder:

```bash
cd /tmp
```

Now, we use the `md5sum` command again, but this time with the `-c` (check) flag. This tells the tool: "Read the fingerprint from the `.md5` file, verify the actual file, and tell me if they match."

This is the difference between **generating** a checksum and **verifying** one. The first creates evidence; the second tests whether the received file still matches that evidence.

```bash
md5sum -c backup.md5
```

You should see an output like:

```plaintext
backup.tar.gz: OK
```

That **OK** is what every system administrator wants to see. It verifies that the file on the "remote" server is a bit-for-bit perfect copy of the original. If the file had been corrupted, you would see a loud "FAILED" message.

After this reassurance, you can head back to your home base:

```bash
cd ~/project
```

*This step is checked by the lab.*

## 5. Summary

Congratulations! You have completed a professional-grade file transfer.

Let's review the secure workflow you just mastered:

- **Fingerprinting**: You created an md5 checksum (`md5sum`) to lock in the identity of your file.
- **Transfer**: You used `scp` to securely move copies to a remote location.
- **Verification**: You validated the transferred file against its fingerprint to prove it was perfect.

This "Trust but Verify" approach is the gold standard for handling critical data. Well done!

