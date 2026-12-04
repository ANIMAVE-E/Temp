# Restore Encrypted iSCSI Storage Access

| | |
|---|---|
| Type | Challenge |
| Level | Advanced |
| Time | 40 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Service Control, Block Device Inspection, Filesystem Inspection, Filesystem Mounting, Permission Modes |
| Lab page | [https://labex.io/labs/rhel-restore-encrypted-iscsi-storage-access-664472](https://labex.io/labs/rhel-restore-encrypted-iscsi-storage-access-664472) |

> Repair iSCSI discovery and login, unlock a LUKS-protected LUN, and mount the recovered data read-only.

## Steps

1. Introduction
2. Restore Secure iSCSI Access *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

Encrypted remote storage has several layers: target availability, initiator discovery, session login, device identification, LUKS unlock, file system mount, and persistence settings. Repairing only one layer is not enough if the next layer is still broken.

In this challenge, a local iSCSI target exports a LUKS-protected LUN. The target exists, but the initiator side has no usable session. You must restore discovery and login, make the iSCSI node persistent, unlock the encrypted LUN with the provided key, and mount the recovered data safely.

## 2. Restore Secure iSCSI Access

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

