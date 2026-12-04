# Save and Restore iptables Rules

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Host Firewall Rules, Output Redirection, Input Redirection, Connectivity Testing, File Viewing, Elevated Privileges |
| Lab page | [https://labex.io/labs/linux-save-and-restore-iptables-rules-722405](https://labex.io/labs/linux-save-and-restore-iptables-rules-722405) |

> Back up the live IPv4 firewall, save a targeted iptables rule, validate and restore the saved ruleset, then roll back to the original baseline.

## Steps

1. Introduction
2. Back Up the Live IPv4 Firewall *(checked)* *(locked)*
3. Add and Save the Service Rule *(checked)* *(locked)*
4. Validate and Restore the Saved Ruleset *(checked)* *(locked)*
5. Roll Back to the Original Baseline *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

Rules added with the `iptables` command change the live kernel firewall, but a live change alone is not a durable configuration. Administrators commonly serialize IPv4 rules with `iptables-save` and reload that format with `iptables-restore`. On Debian and Ubuntu systems, `/etc/iptables/rules.v4` is a conventional persistence file when an appropriate boot-time loader is enabled.

Think of the workflow as three separate layers. The **live ruleset** is what the kernel enforces now. A **saved rules file** is only text on disk until a tool or service restores it. A **baseline backup** is a known starting point kept for rollback. Changing one layer does not silently update the other two, so administrators must deliberately save, restore, and verify each transition.

In this lab, you will preserve the original firewall as a rollback point, add and save a narrow service rule, validate the saved file before applying it, simulate a ruleset reload, and finally restore the original baseline. This workflow separates three important states: the live rules, the saved rules file, and the rollback copy.

## 2. Back Up the Live IPv4 Firewall

*Locked on the site. Needs LabEx Pro.*

## 3. Add and Save the Service Rule

*Locked on the site. Needs LabEx Pro.*

## 4. Validate and Restore the Saved Ruleset

*Locked on the site. Needs LabEx Pro.*

## 5. Roll Back to the Original Baseline

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

