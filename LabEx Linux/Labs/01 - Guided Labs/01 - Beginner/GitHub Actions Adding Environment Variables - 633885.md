# GitHub Actions Adding Environment Variables

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 25 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Environment Variables, Terminal File Editing, Staging Changes, Commit Creation, Pushing, Repository Cloning, File Creation, Standard Streams, File Viewing |
| Lab page | [https://labex.io/labs/github-actions-adding-environment-variables-633885](https://labex.io/labs/github-actions-adding-environment-variables-633885) |

> In this lab, you will learn how to define and use environment variables in GitHub Actions workflows. You will create a workflow, set a global variable, and access it within a step to print a greeting message.

## Steps

1. Introduction
2. Add env section with a variable GREETING set to 'Hello' *(checked)* *(locked)*
3. Add a step to echo the variable with run echo "${{ env.GREETING }}, World!" *(checked)* *(locked)*
4. Commit and push the updated workflow with env *(checked)* *(locked)*
5. Trigger workflow by pushing a change *(checked)* *(locked)*
6. Verify environment variable output in run logs on GitHub *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

In GitHub Actions, environment variables are key-value pairs that are available to the steps in a workflow. You can define environment variables for an entire workflow, a specific job, or a specific step.

In this lab, you will learn how to:

1. Create a GitHub Actions workflow file.
2. Define an environment variable at the workflow level.
3. Access and use the environment variable in a step.
4. Update the variable and trigger the workflow again.

This lab builds on the repository you created in the previous labs. You will clone the `github-actions-demo` repository and create a workflow that uses environment variables.

## 2. Add env section with a variable GREETING set to 'Hello'

*Locked on the site. Needs LabEx Pro.*

## 3. Add a step to echo the variable with run echo "${{ env.GREETING }}, World!"

*Locked on the site. Needs LabEx Pro.*

## 4. Commit and push the updated workflow with env

*Locked on the site. Needs LabEx Pro.*

## 5. Trigger workflow by pushing a change

*Locked on the site. Needs LabEx Pro.*

## 6. Verify environment variable output in run logs on GitHub

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

