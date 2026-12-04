# Perform Privilege Escalation on Linux Machine with Nmap

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Privileged Access, Host Discovery, Target Specification, Vulnerability Management, User Identity, System Identification, OS Detection |
| Lab page | [https://labex.io/labs/nmap-perform-privilege-escalation-on-linux-machine-with-nmap-416129](https://labex.io/labs/nmap-perform-privilege-escalation-on-linux-machine-with-nmap-416129) |

> In this lab, you will use Metasploit to exploit the distcc service on a vulnerable Linux machine, confirm the remote execution context, and enumerate system information for later privilege-escalation analysis.

## Steps

1. Introduction
2. Prepare the Environment *(checked)* *(locked)*
3. Gain Initial Access to the Target Machine *(checked)* *(locked)*
4. Verify Current User Privileges *(checked)* *(locked)*
5. Enumerate System Information *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

In this lab, you will use Metasploit to exploit the `distcc` service on a vulnerable Linux target, confirm the remote execution context you obtain, and collect basic system information from that target. The workflow uses one remote command at a time from the Metasploit module prompt instead of an interactive shell session.

The `distcc` module on this target is reliable for remote command execution through `cmd/unix/generic`, but it does not open a persistent shell in this environment. The main learning goal is to recognize that behavior, verify which remote account executed each command, and continue enumerating the target with deliberate follow-up commands.

## 2. Prepare the Environment

*Locked on the site. Needs LabEx Pro.*

## 3. Gain Initial Access to the Target Machine

*Locked on the site. Needs LabEx Pro.*

## 4. Verify Current User Privileges

*Locked on the site. Needs LabEx Pro.*

## 5. Enumerate System Information

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

