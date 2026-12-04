# Repair Failed Package Transactions

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Package Repositories, Package Lifecycle, Package Inspection, Text Stream Editing |
| Lab page | [https://labex.io/labs/rhel-repair-failed-package-transactions-664483](https://labex.io/labs/rhel-repair-failed-package-transactions-664483) |

> Clear DNF blockers, remove a package exclusion, refresh metadata, and reinstall a drifted package from trusted repositories.

## Steps

1. Introduction
2. Restore the rsync Transaction Path *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

Failed package transactions often have more than one blocker. A repository can break metadata refresh, a local DNF exclusion can filter the package that needs repair, and RPM verification can reveal that an installed payload has drifted from the package database.

In this challenge, a package transaction for `rsync` cannot be completed cleanly. You must restore DNF repository health, remove the package-specific transaction blocker, refresh package metadata, and reinstall the changed package from trusted repositories.

## 2. Restore the rsync Transaction Path

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

