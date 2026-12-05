# Admin Profile Cleanup

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Compose Services, Compose Lifecycle, Container Inspection, Container Lifecycle, Terminal File Editing, Connectivity Testing, Attack Surface |
| Lab page | [https://labex.io/labs/admin-profile-cleanup-662562](https://labex.io/labs/admin-profile-cleanup-662562) |

> Move a temporary Compose admin UI behind an explicit profile so it no longer starts by default while the app remains available.

## Steps

1. Introduction
2. Move Admin UI Behind a Profile *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

An admin UI was added to a Docker Compose project during database troubleshooting. The tool is useful when an operator explicitly needs it, but it increases the default runtime surface if it starts every time the application starts.

The boundary is the default Compose service set: routine application startup should include the app, not the optional admin tool. In this challenge, you will move the admin UI behind an explicit Compose profile, recreate the default stack, and verify the application still works without the admin service running by default.

## 2. Move Admin UI Behind a Profile

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

