# Recover Data from an Encrypted Volume

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Block Device Inspection, Filesystem Inspection, Filesystem Mounting, Permission Modes, File Metadata, File Viewing |
| Lab page | [https://labex.io/labs/recover-data-from-an-encrypted-volume-664230](https://labex.io/labs/recover-data-from-an-encrypted-volume-664230) |

> Practice identifying a LUKS volume, opening it with a recovery key file, mounting it read-only, and closing it cleanly.

## Steps

1. Introduction
2. Identify the LUKS Container *(checked)* *(locked)*
3. Inspect the Recovery Key File *(checked)* *(locked)*
4. Open the Encrypted Volume *(checked)* *(locked)*
5. Mount the Decrypted File System Read-Only *(checked)* *(locked)*
6. Recover Data and Close the Mapping *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

Encrypted storage recovery has two separate parts: unlocking the encrypted container and then working with the file system inside it. You should identify the LUKS container first, use the intended key source, mount recovered data read-only when possible, and close the mapping when you are finished.

In this lab, `/var/tmp/rhce-secret.img` is a LUKS encrypted test volume. A recovery key file is available at `/etc/rhce-luks/recovery.key`. You will open the encrypted volume, mount the inner file system read-only, recover a staged data file, and close the mapper device.

## 2. Identify the LUKS Container

*Locked on the site. Needs LabEx Pro.*

## 3. Inspect the Recovery Key File

*Locked on the site. Needs LabEx Pro.*

## 4. Open the Encrypted Volume

*Locked on the site. Needs LabEx Pro.*

## 5. Mount the Decrypted File System Read-Only

*Locked on the site. Needs LabEx Pro.*

## 6. Recover Data and Close the Mapping

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

