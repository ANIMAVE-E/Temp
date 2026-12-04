# Boot Logs Investigation

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | System Boot, Output Redirection, File Viewing, Command Pipelines |
| Lab page | [https://labex.io/labs/boot-logs-investigation-636499](https://labex.io/labs/boot-logs-investigation-636499) |

> In this lab, you will learn how to investigate Linux boot performance issues. You will use systemd-analyze to check boot time, identify slow-starting services, and analyze the critical chain of startup events.

## Steps

1. Introduction
2. Check Boot Time *(checked)* *(locked)*
3. Identify Slow Services *(checked)* *(locked)*
4. Analyze Critical Chain *(checked)* *(locked)*
5. Summary *(locked)*

---

## 1. Introduction

The server is slow to start. Your boss stares at the screen, tapping his foot. "Why does it take so long?" he asks.

It's time to put on your **Detective Hat**.

Linux has a built-in timing tool called `systemd-analyze`. It tells you:

1. **The Total Time**: How long the race took.
2. **The Slowest Runners**: Who was dragging their feet.
3. **The Relay Race**: Who was waiting for whom to pass the baton.

This matters because boot performance is not only about raw speed. It is about dependency order. A short task can still delay the system if many other services must wait for it.

In this lab, you will use this tool to investigate the boot process and find the services or dependencies that slow startup.

## 2. Check Boot Time

*Locked on the site. Needs LabEx Pro.*

## 3. Identify Slow Services

*Locked on the site. Needs LabEx Pro.*

## 4. Analyze Critical Chain

*Locked on the site. Needs LabEx Pro.*

## 5. Summary

*Locked on the site. Needs LabEx Pro.*

