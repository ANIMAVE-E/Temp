# Resolve Package Database and Dependency Failures

| | |
|---|---|
| Type | Challenge |
| Level | Advanced |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Package Repositories, Package Inspection, Package Lifecycle |
| Lab page | [https://labex.io/labs/rhel-resolve-package-database-and-dependency-failures-664468](https://labex.io/labs/rhel-resolve-package-database-and-dependency-failures-664468) |

> Repair a broken DNF repository state, rebuild RPM query state, reinstall a changed package, and verify the package is clean.

## Steps

1. Introduction
2. Restore Package Management Health *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

Package repair often requires separating repository failures from package integrity failures. A reinstall cannot restore changed package files if DNF is blocked by an enabled bad repository, and RPM verification is the quickest way to confirm whether the installed payload is clean.

In this challenge, a utility package has a changed file and DNF has a broken enabled repository. You must restore a working package-management path and return the package to a clean verified state.

## 2. Restore Package Management Health

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

