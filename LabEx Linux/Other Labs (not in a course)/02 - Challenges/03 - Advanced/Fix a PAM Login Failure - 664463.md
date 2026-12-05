# Fix a PAM Login Failure

| | |
|---|---|
| Type | Challenge |
| Level | Advanced |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Authentication, Access Control Models, Log Viewing, Permission Modification |
| Lab page | [https://labex.io/labs/rhel-fix-a-pam-login-failure-664463](https://labex.io/labs/rhel-fix-a-pam-login-failure-664463) |

> Diagnose a PAM access-control rule that blocks a maintenance account and restore local su access safely.

## Steps

1. Introduction
2. Restore Local PAM Access *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

PAM failures can be caused by authentication, account policy, access-control rules, locked users, shells, or service-specific configuration. A safe repair starts by narrowing the affected service and account instead of weakening the whole authentication stack.

In this challenge, a maintenance account should be usable through local `su`, but the account phase of the PAM stack blocks it. You must collect evidence, identify the restrictive access rule, repair the policy for the intended account, and keep PAM access control enabled.

## 2. Restore Local PAM Access

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

