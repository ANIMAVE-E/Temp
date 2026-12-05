# Runlevels and Targets

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | System Boot, Service Control, Elevated Privileges |
| Lab page | [https://labex.io/labs/runlevels-and-targets-636502](https://labex.io/labs/runlevels-and-targets-636502) |

> In this lab, you will learn how to manage systemd targets in Linux. You will check the default target, switch to multi-user mode, and switch back to graphical mode, understanding the concept of runlevels.

## Steps

1. Introduction
2. Check Default Target *(checked)* *(locked)*
3. Switch to Multi-User Mode *(checked)* *(locked)*
4. Switch to Graphical Mode *(checked)* *(locked)*
5. Summary *(locked)*

---

## 1. Introduction

Imagine the Linux operating system is a theater play.

The **Init System** (systemd) is the **Stage Manager**. It decides which set is currently on stage and which actors (services) are present.

These "sets" are called **Targets**:

- **Multi-user Target**: A basic set with just lights and a microphone (Text-only Command Line).
- **Graphical Target**: The full Broadway set with props, scenery, and costumes (Windows, Wallpaper, Icons).

In legacy Linux systems, these were called **runlevels**. In modern `systemd`-based systems, the rough equivalent is called a **target**.

A target is essentially a named operating state made up of other units and dependencies. Instead of thinking only in terms of "runlevel number 3 or 5," systemd lets you talk in more descriptive names such as `multi-user.target` or `graphical.target`.

This is a useful historical detail because older Linux guides, certifications, and troubleshooting notes still mention runlevels. Beginners often need to know that the modern systemd vocabulary changed, even though the high-level idea of "different operating modes" remained.

In this lab, you will act as the Stage Manager. You will:

1. **Check the Script**: See which scene is scheduled to play by default.
2. **Change the Scene**: Command the stage crew to switch from the complex Graphical set to the simple Multi-user set.

## 2. Check Default Target

*Locked on the site. Needs LabEx Pro.*

## 3. Switch to Multi-User Mode

*Locked on the site. Needs LabEx Pro.*

## 4. Switch to Graphical Mode

*Locked on the site. Needs LabEx Pro.*

## 5. Summary

*Locked on the site. Needs LabEx Pro.*

