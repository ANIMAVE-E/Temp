# Safe Script PATH

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | Linux Security for DevSecOps |
| Skills | Script Execution, Path Handling, Environment Variables, Command Lookup, File Removal, File Metadata, Secure Coding |
| Lab page | [https://labex.io/labs/safe-script-path-662283](https://labex.io/labs/safe-script-path-662283) |

> Pin command resolution in a maintenance script so writable PATH entries cannot hijack it.

## Steps

1. Introduction
2. Pin Script Commands *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

You are reviewing a local maintenance script after a release rehearsal. The script works, but it searches a project-writable directory before trusted system paths when it runs common commands.

That makes the script's command lookup boundary unsafe: a file placed in the project `bin/` directory can run instead of the intended system command. Your mission is to remove the PATH hijack risk while keeping the maintenance report workflow working.

## 2. Pin Script Commands

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

