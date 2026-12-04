# Panic Mode

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Host Firewall Rules, Script Execution, Elevated Privileges, Terminal File Editing, Permission Modification, Output Redirection, Detached Command Execution, File Viewing, Connectivity Testing |
| Lab page | [https://labex.io/labs/panic-mode-636555](https://labex.io/labs/panic-mode-636555) |

> In this lab, you will learn how to use the Firewalld panic mode to immediately sever all network connections in an emergency and restore them afterwards.

## Steps

1. Introduction
2. Create a Safe Test Script *(checked)* *(locked)*
3. Run the Test Safely *(checked)* *(locked)*
4. Analyze Results *(checked)* *(locked)*
5. Verify Status *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

Sometimes, things go wrong. Very wrong. Maybe you see a hacker attacking your server, or a virus spreading rapidly. You need to disconnect the computer from the network **immediately**.

`firewalld` provides a feature called **panic mode**. When enabled, the firewall drops all incoming and outgoing connections immediately.

That is why panic mode belongs to incident response, not normal tuning. It is designed for rapid containment when preserving connectivity matters less than stopping communication immediately.

This is an emergency containment feature. It is not for normal administration, but it is useful to understand because it shows that firewall policy can also be used as a rapid isolation tool during incidents.

**The Problem with Remote Servers:**

If you are sitting in front of the physical server, this is fine. But in a remote environment (like this LabEx VM or a cloud server), turning on Panic Mode will **instantly cut your own connection**. You will be locked out, unable to turn it back off!

In this lab, you will learn how to simulate and test this feature **safely** by creating a "Dead Man's Switch" script. This script will turn Panic Mode on, run a test, and then automatically turn it back off, ensuring you regain access.

## 2. Create a Safe Test Script

*Locked on the site. Needs LabEx Pro.*

## 3. Run the Test Safely

*Locked on the site. Needs LabEx Pro.*

## 4. Analyze Results

*Locked on the site. Needs LabEx Pro.*

## 5. Verify Status

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

