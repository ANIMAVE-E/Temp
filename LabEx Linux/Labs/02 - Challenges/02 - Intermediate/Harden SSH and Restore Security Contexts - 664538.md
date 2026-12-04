# Harden SSH and Restore Security Contexts

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | SSH Remote Access, File Ownership, Permission Modification, Access Control Models, Service Definitions, Service Control |
| Lab page | [https://labex.io/labs/rhel-harden-ssh-and-restore-security-contexts-664538](https://labex.io/labs/rhel-harden-ssh-and-restore-security-contexts-664538) |

> Repair key-based SSH access for one user and apply user-scoped SSH hardening safely.

## Steps

1. Introduction
2. Harden SSH for the Dedicated Account *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

SSH hardening should be scoped and validated carefully. A small mistake in global SSH settings can break remote administration, while incorrect key file permissions or SELinux contexts can prevent key-based login even when the key is correct.

In this challenge, a dedicated user has a staged public key, but the account's SSH key path is unsafe and mislabeled. You will repair key-based access and add user-scoped SSH hardening without changing the LabEx connection user.

## 2. Harden SSH for the Dedicated Account

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

