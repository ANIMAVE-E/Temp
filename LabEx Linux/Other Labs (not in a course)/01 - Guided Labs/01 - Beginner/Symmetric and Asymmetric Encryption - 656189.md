# Symmetric and Asymmetric Encryption

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Security Controls, File Viewing, Command Execution, Authentication, File Creation |
| Lab page | [https://labex.io/labs/linux-symmetric-and-asymmetric-encryption-656189](https://labex.io/labs/linux-symmetric-and-asymmetric-encryption-656189) |

> In this lab, you will apply real-world encryption standards. You will use OpenSSL to encrypt and decrypt files using a shared secret key (Symmetric AES encryption), and use GPG to generate a public/private key pair to securely exchange messages without sharing a secret (Asymmetric RSA encryption).

## Steps

1. Introduction
2. Encrypt Files with AES (Symmetric) *(checked)*
3. Generate RSA Key Pair (Asymmetric) *(checked)*
4. Encrypt/Decrypt with Public Key *(checked)*
5. Summary

---

## 1. Introduction

Welcome to the Symmetric and Asymmetric Encryption lab!

In the digital world, protecting sensitive information is crucial. Encryption is the process of scrambling data so that only authorized parties can understand it. There are two primary types of encryption used today: symmetric and asymmetric encryption. Symmetric encryption uses a single, shared secret key to both encrypt (lock) and decrypt (unlock) the data. It is very fast and efficient for large files. Asymmetric encryption, on the other hand, uses a pair of mathematically linked keys. It utilizes a Public Key (shared with everyone) to encrypt data, and a Private Key (kept completely secret by the owner) to decrypt it. This solves the fundamental problem of how to securely share the secret key in the first place.

These two models are not competitors so much as partners. In real systems such as HTTPS, they are often combined: asymmetric cryptography helps two parties establish trust and exchange key material, then symmetric cryptography handles the bulk data because it is much faster. Understanding the tradeoff between speed and key distribution is the main conceptual goal of this lab.

In this lab, you will get hands-on experience with both methods. You will use `OpenSSL` to perform symmetric encryption using the AES standard, and `GPG` (GNU Privacy Guard) to perform asymmetric encryption using RSA key pairs.

## 2. Encrypt Files with AES (Symmetric)

In this step, we will explore symmetric encryption using `OpenSSL`. Symmetric encryption is like a traditional lock and key: you use the exact same key to lock the door and to unlock it.

Its strength is performance. If you need to protect a large file, a database backup, or a disk volume, symmetric encryption is usually the practical choice. Its weakness is key sharing: both sides need the same secret, so you must already have a secure way to exchange that secret.

We will use the Advanced Encryption Standard (AES), which is a widely adopted symmetric encryption algorithm used by governments and organizations worldwide.

First, let's look at the file we are going to encrypt. A file named `secret.txt` has already been created for you in your `~/project` directory. You can view its contents using the `cat` command:

```bash
cat secret.txt
```

You should see the plain text message. Now, let's encrypt this file. We will use the `openssl` command-line tool.

Run the following command to encrypt `secret.txt` into a new file called `secret.enc`. When you press Enter, the system will prompt you to type a password. **Please type a simple password like `labex` and press Enter, then type it again to verify.** (Note: As you type the password, nothing will show on the screen for security reasons).

```bash
openssl enc -aes-256-cbc -pbkdf2 -in secret.txt -out secret.enc
```

Let's break down this command. The `enc` parameter tells OpenSSL that we want to use encoding or encryption. The `-aes-256-cbc` flag specifies the exact encryption algorithm, which in this case is AES with a 256-bit key in Cipher Block Chaining mode. We use `-pbkdf2` to specify a modern, secure method for deriving the encryption key from the password you typed. The `-in secret.txt` argument indicates the input file we want to encrypt, while `-out secret.enc` specifies the output file where the encrypted data will be saved.

Now, try to read the encrypted file:

```bash
cat secret.enc
```

```plaintext
Salted__^... (gibberish output)
```

You will see a bunch of unreadable, scrambled characters. Your data is now secure! Anyone who gets this file cannot read it without the password.

To get our original message back, we need to decrypt the file using the exact same password. We use the same `openssl` command, but we add the `-d` flag for decryption:

```bash
openssl enc -d -aes-256-cbc -pbkdf2 -in secret.enc -out decrypted.txt
```

Enter the password (`labex`) when prompted. Once the command finishes, you can view the decrypted file:

```bash
cat decrypted.txt
```

You should see your original confidential message perfectly restored.

*This step is checked by the lab.*

## 3. Generate RSA Key Pair (Asymmetric)

In this step, we will move on to asymmetric encryption. Imagine you want to receive a secret message from a friend, but you haven't agreed on a password beforehand. How can they send it securely?

This changes the key-management problem. Instead of protecting one shared secret between both sides, each person protects only their own private key. That is why asymmetric cryptography is so important for email encryption, digital signatures, certificate systems, and other cases where people need secure communication without first meeting to share a password.

Asymmetric encryption solves this by giving you two keys. First, you have a Public Key, which you give to everyone so that anyone can use it to encrypt a message for you. Second, you have a Private Key, which you keep completely secret. Only this Private Key can decrypt the messages encrypted by your Public Key.

We will use `GPG` (GNU Privacy Guard) to generate our key pair. To make things simple for this lab, we will generate a key pair automatically without interactive prompts.

Run the following command to generate a new RSA key pair for a user named "Labex User":

```bash
gpg --batch --passphrase '' --quick-generate-key "Labex User <labex@example.com>" default default never
```

Let's understand what this command does. The `--batch` flag tells GPG to run automatically without asking interactive questions. The `--passphrase ''` option sets an empty password for the private key. In the real world, you should ALWAYS protect your private key with a strong passphrase, but we are skipping it here for lab convenience. Next, `--quick-generate-key` is the command used to create the keys, followed by `"Labex User <labex@example.com>"`, which specifies the identity attached to the key. Finally, the `default default never` argument instructs GPG to use default encryption algorithms and sets the key to never expire.

It might take a few seconds to generate the mathematical keys. Once it finishes, you can verify that your keys were created by listing the public keys stored on your system:

```bash
gpg --list-keys
```

```plaintext
/home/labex/.gnupg/pubring.kbx
------------------------------
pub   rsa3072 2026-10-25 [SC]
      ABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890
uid           [ultimate] Labex User <labex@example.com>
sub   rsa3072 2026-10-25 [E]
```

You will see an entry for `Labex User <labex@example.com>`. The `pub` line represents your public key, and the `sub` line represents a subkey used specifically for encryption. You are now ready to receive encrypted messages!

*This step is checked by the lab.*

## 4. Encrypt/Decrypt with Public Key

In this step, we will put our newly generated asymmetric keys to use. We will act as both the sender and the receiver to demonstrate the full process.

The most important boundary to remember is this: anyone can use a public key to encrypt a message for the owner, but only the matching private key can decrypt it. Public does not mean weak; it means safe to distribute. Private does not mean optional; it is the critical secret that controls access.

First, let's create a new message that we want to send securely. Run the following command to create a file named `message.txt`:

```bash
echo "This message is secured by RSA asymmetric encryption." > message.txt
```

Now, imagine you are the sender. You want to encrypt this file so that only "Labex User" can read it. You will use "Labex User's" public key to encrypt the file.

Run the following command to encrypt the message:

```bash
gpg --encrypt --recipient "labex@example.com" --trust-model always message.txt
```

Here is what the flags mean. The `--encrypt` flag tells GPG that we want to encrypt a file. The `--recipient "labex@example.com"` argument specifies whose public key to use, prompting GPG to look up the key matching this email address. We use `--trust-model always` to tell GPG to trust this key automatically, which is useful in lab environments to bypass warning prompts. Finally, `message.txt` is the name of the file we are encrypting.

GPG automatically creates a new encrypted file with a `.gpg` extension. Let's list the files in our directory to see it:

```bash
ls -l message.txt.gpg
```

If you try to read `message.txt.gpg` with `cat`, you will see binary gibberish, just like with OpenSSL.

Finally, imagine you are now the receiver ("Labex User"). You have received `message.txt.gpg` and want to read it. You will use your private key to decrypt it.

Run the following command to decrypt the file and save the output to `decrypted_message.txt`:

```bash
gpg --decrypt message.txt.gpg > decrypted_message.txt
```

Because we set an empty passphrase for our private key in the previous step, GPG will decrypt the file immediately without asking for a password. It uses your private key behind the scenes to unlock the data.

Let's read the decrypted file to ensure our message survived the journey:

```bash
cat decrypted_message.txt
```

You should see the original text: "This message is secured by RSA asymmetric encryption." You have successfully used both symmetric and asymmetric encryption!

*This step is checked by the lab.*

## 5. Summary

Congratulations! You have successfully completed the Symmetric and Asymmetric Encryption lab.

In this lab, you learned how to use `OpenSSL` to symmetrically encrypt and decrypt files using the AES algorithm and a shared password. You also learned how to generate an asymmetric RSA key pair (Public and Private keys) using `GPG`. Finally, you practiced securely encrypting a message using a recipient's Public Key, ensuring that only their Private Key can decrypt and read the contents.

These fundamental concepts form the backbone of modern digital security, securing everything from your web browsing (HTTPS) to secure email and file transfers.

