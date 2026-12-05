# Handling State

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Container Inspection, Elevated Privileges, Container Lifecycle, Command Execution, Directory Listing, File Viewing, JSON Data, Container Model |
| Lab page | [https://labex.io/labs/handling-state-636598](https://labex.io/labs/handling-state-636598) |

> In this lab, you will explore how Terraform maintains the state of your infrastructure. You will inspect the state file, simulate a disaster by manually deleting a resource, and observe how Terraform detects and repairs the drift.

## Steps

1. Introduction
2. Inspect the State *(checked)* *(locked)*
3. Create Drift *(checked)* *(locked)*
4. Detect Drift *(checked)* *(locked)*
5. Heal Infrastructure *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

In the previous labs, you acted as the Chef, writing menus (configurations) for the Robot (Terraform) to cool (build). But how does the robot remember what it has already cooked?

Imagine if you had a warehouse but lost the inventory list. You wouldn't know what you have, where it is, or if something was stolen.

In Terraform, this inventory list is called **state**. It is Terraform's memory. It records what resources it created and maps configuration objects to real-world infrastructure objects.

State is what makes declarative management practical. Without it, Terraform could read your files, but it would have no reliable memory of which real objects correspond to those declarations.

State is one of Terraform's most important ideas. Without it, Terraform would not know what already exists, what changed, or what must be updated or recreated.

In this lab, you will see how Terraform uses this state to keep your infrastructure healthy. You will play the role of "Chaos," manually breaking things, and watch as Terraform detects the damage and "heals" the system automatically.

## 2. Inspect the State

*Locked on the site. Needs LabEx Pro.*

## 3. Create Drift

*Locked on the site. Needs LabEx Pro.*

## 4. Detect Drift

*Locked on the site. Needs LabEx Pro.*

## 5. Heal Infrastructure

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

