# Package Managers APT and DNF

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Package Inspection, Package Updates, Command Lookup, Elevated Privileges |
| Lab page | [https://labex.io/labs/package-managers-apt-and-dnf-636460](https://labex.io/labs/package-managers-apt-and-dnf-636460) |

> In this lab, you will learn how to check the status of the APT package manager on Ubuntu. You will verify its installation, update package repositories, and list upgradable packages.

## Steps

1. Introduction
2. Check APT Version *(checked)*
3. Update Package Index (sudo apt update) *(checked)*
4. List Upgradable Packages *(checked)*
5. Summary

---

## 1. Introduction

A **package manager** is the system Linux uses to distribute software in a controlled way. Instead of downloading random installers from many different websites, Linux distributions keep software in curated collections called **repositories**. The package manager knows where those repositories are, how to verify packages, and how to install files into the correct places on the system.

This matters because Linux was designed for multi-user and server environments long before modern app stores existed. Administrators needed a reliable way to install software, keep it updated, and make sure dependencies were handled consistently across many machines.

It automates installing, updating, and removing software, but it also does something more important: it keeps a record of what is installed and what other packages each program depends on.

- **APT**: Used by Ubuntu/Debian.
- **DNF**: Used by Fedora/RHEL.

In this lab, you will work on Ubuntu, so you will use `apt`. You will verify that the tool exists, refresh its package index, and check which installed packages have newer versions available.

## 2. Check APT Version

Verify `apt` is installed. In Linux, it is common to first confirm that an administrative tool exists before relying on it in documentation or automation.

```bash
apt --version
```

**Output:**

`apt 2.4.12 (amd64)`

Check where it is located:

```bash
which apt
```

*This step is checked by the lab.*

## 3. Update Package Index (sudo apt update)

Refresh the local package index. This is one of the most misunderstood package-management actions for beginners: `apt update` does not install anything by itself. It downloads fresh metadata about what packages and versions are available from configured repositories.

This tells your system what new software versions are available online. You can think of it as updating the catalog before deciding what to buy from the store.

```bash
sudo apt update
```

**Note:**

- `Hit`: Index unchanged.
- `Get`: Downloading new index.
- Does **NOT** upgrade software, just the list.
- This separation is intentional. Linux tools often separate "check what is available" from "actually make changes" so administrators can inspect first and act second.

*This step is checked by the lab.*

## 4. List Upgradable Packages

See what updates are available for software that is already installed on the system.

```bash
apt list --upgradable
```

**Output:**

`python3.10 ... [upgradable from: ...]`

This lists packages that have newer versions in the repositories than the versions currently installed on your machine. In real operations work, this step helps you estimate how much change will happen before running a full upgrade.

*This step is checked by the lab.*

## 5. Summary

In this lab, you have learned the foundational steps for using the **APT** package manager on Ubuntu Linux. You have successfully:

1. **Verified APT installation**: Checked the version to ensure the tool is available.
2. **Updated the package index**: Used `sudo apt update` to refresh the local database of available software.
3. **Listed upgradable packages**: Used `apt list --upgradable` to identify which installed software has new versions available.

These skills are essential for maintaining a healthy and secure Linux system. More importantly, you now have the right mental model: the package manager is not just an installer, but a trusted inventory and update system for the whole operating environment. In future practice, you would typically follow these steps with `sudo apt upgrade` to actually install the new versions of the software.

