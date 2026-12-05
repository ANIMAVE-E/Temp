# System Updates and Upgrades

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Elevated Privileges, Package Updates, Package Inspection, Package Lifecycle |
| Lab page | [https://labex.io/labs/system-updates-and-upgrades-636462](https://labex.io/labs/system-updates-and-upgrades-636462) |

> In this lab, you will learn how to keep your Linux system secure and up-to-date. You will practice checking for updates, upgrading packages, and cleaning up unused dependencies using the APT package manager.

## Steps

1. Introduction
2. Check for Updates (apt update) *(checked)*
3. Install Updates (apt upgrade) *(checked)*
4. Clean Up (apt autoremove) *(checked)*
5. Summary

---

## 1. Introduction

Regular updates are vital for security and stability. On a Linux system, updates are not only about getting new features. They often include security patches, bug fixes, compatibility updates, and improved package metadata.

This is especially important in server environments. A machine may run quietly for months, but if it falls behind on updates, it can become vulnerable or harder to maintain. Good administrators therefore treat updates as routine maintenance, not as a rare emergency action.

In this lab, you will maintain your system using:

1. **Update**: Refresh the list of available software.
2. **Upgrade**: Install the new versions.
3. **Autoremove**: Delete unused "orphaned" packages.

## 2. Check for Updates (apt update)

First, refresh your package metadata so the system knows what new versions exist in the configured repositories.

```bash
sudo apt update
```

Then, list the specific packages that have updates:

```bash
apt list --upgradable
```

This previews what will change. Separating preview from installation is useful because it gives you a chance to inspect the scope of pending updates.

*This step is checked by the lab.*

## 3. Install Updates (apt upgrade)

Now, actually install the new versions of installed packages.

```bash
sudo apt upgrade -y
```

- `-y`: Automatically answer "Yes" to prompts.
- This downloads and installs the new software versions.

In real production environments, administrators are often more cautious than this lab and may review the package list before confirming. The important beginner concept is the distinction between checking and changing.

*This step is checked by the lab.*

## 4. Clean Up (apt autoremove)

Remove packages that were installed only as dependencies and are no longer needed.

```bash
sudo apt autoremove -y
```

**Scenario:**

1. You install `App-A`, which installs `Lib-B`.
2. You remove `App-A`.
3. `Lib-B` is now no longer required. `autoremove` deletes it.

This cleanup step matters because package managers try to keep the system consistent over time. Otherwise, old dependency packages can accumulate and make the system larger and harder to understand.

*This step is checked by the lab.*

## 5. Summary

In this lab, you have successfully performed essential system maintenance tasks on an Ubuntu Linux system. You have learned how to:

1. **Update the package index** using `sudo apt update` to ensure your system knows about the latest available software.
2. **Upgrade installed packages** using `sudo apt upgrade` to apply security patches and improvements.
3. **Clean up unused dependencies** using `sudo apt autoremove` to free up disk space and maintain a tidy system.

Performing these steps regularly is a best practice for any Linux user or administrator to ensure system security and stability. You are not just running commands here; you are practicing the maintenance loop used on real systems: refresh metadata, inspect updates, apply changes, and remove leftovers.

