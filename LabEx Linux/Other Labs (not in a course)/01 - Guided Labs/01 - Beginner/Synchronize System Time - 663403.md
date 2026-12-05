# Synchronize System Time

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Time Synchronization, Service Control, Command Execution, Text Pattern Searching, Elevated Privileges |
| Lab page | [https://labex.io/labs/synchronize-system-time-663403](https://labex.io/labs/synchronize-system-time-663403) |

> Learn how to inspect system time, read chrony NTP sources, enable network time synchronization, set a timezone, and verify synchronization state.

## Steps

1. Introduction
2. Inspect the Current Clock State *(checked)* *(locked)*
3. Inspect the NTP Service and Sources *(checked)* *(locked)*
4. Enable NTP and Set the Timezone *(checked)* *(locked)*
5. Verify Chrony Synchronization *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

Correct system time matters for logs, certificates, authentication, scheduled jobs, and distributed services. A Linux administrator should know how to inspect the local clock, identify whether network time synchronization is enabled, see which time service is in use, and verify that the system is using NTP sources.

In this lab, you will work with `timedatectl` and `chrony` on an Ubuntu instance. The setup starts from a safe training state where network time is disabled and the timezone is set to `Asia/Shanghai`. You will inspect that state, read configured NTP servers, enable network time synchronization, set the timezone to `UTC`, and verify the final state with `chronyc`.

## 2. Inspect the Current Clock State

*Locked on the site. Needs LabEx Pro.*

## 3. Inspect the NTP Service and Sources

*Locked on the site. Needs LabEx Pro.*

## 4. Enable NTP and Set the Timezone

*Locked on the site. Needs LabEx Pro.*

## 5. Verify Chrony Synchronization

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

