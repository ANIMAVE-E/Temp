# Remove Over-Permissive Sudo Rule

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | Linux Security for DevSecOps |
| Skills | Elevated Privileges, Terminal File Editing, Command Execution, User Accounts, Privileged Access, Authorization, Access Control Models |
| Lab page | [https://labex.io/labs/linux-remove-over-permissive-sudo-rule-662315](https://labex.io/labs/linux-remove-over-permissive-sudo-rule-662315) |

> Clean up a temporary Linux sudo exception by narrowing a broad rule to the single maintenance command that is still required.

## Steps

1. Introduction
2. Restrict the Sudo Rule *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

You are reviewing a Linux host after an operational exception was granted during an earlier incident. The dedicated operations user still needs one approved maintenance command, but the temporary sudo rule was left much broader than necessary and now amounts to unrestricted root execution.

Before the exception is closed out, you need to inspect the current policy, narrow it to the single intended command, and prove that the safe maintenance action still works while unrelated privileged commands are blocked. This is a classic least-privilege cleanup task.

The boundary is delegated root access: one maintenance command is allowed, arbitrary root execution is not.

## 2. Restrict the Sudo Rule

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

