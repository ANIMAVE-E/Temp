# GitHub Actions Setting Up Secrets

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 25 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Security Controls, Terminal File Editing, Repository Cloning, Authentication, File Creation, Environment Variables, Standard Streams, Staging Changes, Commit Creation, Pushing, Security Logging, File Viewing |
| Lab page | [https://labex.io/labs/github-actions-setting-up-secrets-633889](https://labex.io/labs/github-actions-setting-up-secrets-633889) |

> In this lab, you will learn how to securely manage sensitive information in GitHub Actions by setting up repository secrets and referencing them in your workflows.

## Steps

1. Introduction
2. Create a repository secret named MY_SECRET on GitHub settings *(checked)* *(locked)*
3. Reference the secret in workflow with ${{ secrets.MY_SECRET }} *(checked)* *(locked)*
4. Add a step to echo the secret value safely *(checked)* *(locked)*
5. Commit and push the workflow with secret reference *(checked)* *(locked)*
6. Check logs to ensure secret is used without exposure *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

In this lab, you will learn how to use **GitHub Actions Secrets**. Secrets are encrypted environment variables that you create in an organization, repository, or repository environment. The secrets that you create are available to use in your GitHub Actions workflows.

This is essential for keeping sensitive information like API keys, access tokens, and passwords secure. GitHub Actions automatically redacts secrets from logs, ensuring they are not exposed.

This lab builds on the repository you created in the previous labs. You will add a secret to your `github-actions-demo` repository and create a workflow that uses it.

You will go through the following steps:

1. Add a repository secret to your existing GitHub repository.
2. Clone the repository and create a workflow file that references the secret.
3. Add steps to use the secret.
4. Push the workflow to GitHub.
5. Verify that the secret is masked in the execution logs.

## 2. Create a repository secret named MY_SECRET on GitHub settings

*Locked on the site. Needs LabEx Pro.*

## 3. Reference the secret in workflow with ${{ secrets.MY_SECRET }}

*Locked on the site. Needs LabEx Pro.*

## 4. Add a step to echo the secret value safely

*Locked on the site. Needs LabEx Pro.*

## 5. Commit and push the workflow with secret reference

*Locked on the site. Needs LabEx Pro.*

## 6. Check logs to ensure secret is used without exposure

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

