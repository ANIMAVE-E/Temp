# Override Drift

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Compose Services, Compose Lifecycle, Port Publishing, Environment Configuration, File Removal, Connectivity Testing, Attack Surface |
| Lab page | [https://labex.io/labs/override-drift-662568](https://labex.io/labs/override-drift-662568) |

> Detect and remove a Docker Compose override file that silently enables debug behavior in the effective application configuration.

## Steps

1. Introduction
2. Remove Dev Override Drift *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

A portal team believes it is running the production Docker Compose file, but a default override file is still being merged automatically. The running app exposes a debug response that should not be part of the current environment.

The risk is configuration drift between the file the team thinks it is running and the effective Compose configuration Docker actually uses. In this challenge, you will inspect that effective configuration, remove the dev-only override from the default run, and verify the application returns to production behavior.

## 2. Remove Dev Override Drift

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

