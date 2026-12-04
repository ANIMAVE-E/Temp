# Writing Your First Playbook

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 25 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Playbook Execution, Tasks, Directory Navigation, File Creation, Plays, Host Patterns, Privilege Escalation, Package State Automation, Idempotency, Service State Automation, Inventory Structure, Service Control |
| Lab page | [https://labex.io/labs/writing-your-first-playbook-636566](https://labex.io/labs/writing-your-first-playbook-636566) |

> In this lab, you will learn how to create your first Ansible playbook to configure a web server. You will define states using YAML syntax to install and start Nginx.

## Steps

1. Introduction
2. Create the Playbook File *(checked)* *(locked)*
3. Define the Play *(checked)* *(locked)*
4. Add an Installation Task *(checked)* *(locked)*
5. Add a Service Task *(checked)* *(locked)*
6. Run the Playbook *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

In the previous lab, you ran a single command (`ansible ... -m ping`). While useful for quick checks, the real power of Ansible lies in **Playbooks**.

A **playbook** is a text file containing automation instructions. Unlike a normal shell script, a playbook usually focuses on the desired end state rather than every low-level command step.

That desired-state model is one of the most important Ansible ideas. Instead of saying "run these commands exactly," you usually describe the condition that should be true when automation finishes.

Playbooks are written in **YAML**, a human-readable data format. This helps make automation easier to review, share, and maintain.

In this lab, you will write a playbook that turns a server into a web server by:

1. Installing **Nginx** (a popular web server).
2. Ensuring the Nginx service is **running**.

You will then run this playbook to configure your local machine.

## 2. Create the Playbook File

*Locked on the site. Needs LabEx Pro.*

## 3. Define the Play

*Locked on the site. Needs LabEx Pro.*

## 4. Add an Installation Task

*Locked on the site. Needs LabEx Pro.*

## 5. Add a Service Task

*Locked on the site. Needs LabEx Pro.*

## 6. Run the Playbook

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

