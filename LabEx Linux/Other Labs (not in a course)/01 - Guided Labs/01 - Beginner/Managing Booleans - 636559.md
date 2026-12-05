# Managing Booleans

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Security Controls, Command Execution, Command Pipelines, Text Pattern Searching, Elevated Privileges |
| Lab page | [https://labex.io/labs/managing-booleans-636559](https://labex.io/labs/managing-booleans-636559) |

> In this lab, you will learn how to manage SELinux booleans to toggle specific security policies on or off, focusing on enabling network connections for the Apache HTTP server.

## Steps

1. Introduction
2. List All Booleans *(checked)* *(locked)*
3. Filter for Specific Services *(checked)* *(locked)*
4. Enable a Feature *(checked)* *(locked)*
5. Verify the Change *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

In this lab, you will learn how to manage SELinux booleans.

SELinux booleans are policy switches. Instead of rewriting a full policy module, administrators can toggle specific behaviors on or off using predefined options.

For example, a web server might be blocked from making outbound network connections by default. If policy already provides a boolean for that behavior, you can enable it without writing custom SELinux rules.

Key commands you will use include:

- `getsebool`: Used to see the status of these switches (on or off).
- `setsebool`: Used to flip the switches.

## 2. List All Booleans

*Locked on the site. Needs LabEx Pro.*

## 3. Filter for Specific Services

*Locked on the site. Needs LabEx Pro.*

## 4. Enable a Feature

*Locked on the site. Needs LabEx Pro.*

## 5. Verify the Change

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

