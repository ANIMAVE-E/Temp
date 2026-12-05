# GitHub Actions Job Dependencies

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Terminal File Editing, Repository Cloning, File Creation, npm Dependencies, Package Scripts, Unit Testing, Directory Creation, Command Substitution, Directory Listing, Standard Streams, Staging Changes, Commit Creation, Pushing |
| Lab page | [https://labex.io/labs/git-github-actions-job-dependencies-634768](https://labex.io/labs/git-github-actions-job-dependencies-634768) |

> In this lab, you will learn how to orchestrate complex workflows by defining dependencies between jobs, ensuring that tasks like deployment only happen after a successful build.

## Steps

1. Introduction
2. Define a build job *(checked)* *(locked)*
3. Define a deploy job that needs build *(checked)* *(locked)*
4. Commit, push, and verify sequential execution *(checked)* *(locked)*
5. Summary *(locked)*

---

## 1. Introduction

In real-world CI/CD pipelines, workflows are rarely just a single list of steps. They are often composed of multiple distinct "jobs" that need to run in a specific order.

For example, you might have a **Build** job that compiles your code, and a **Deploy** job that pushes it to a server. You definitely don't want the **Deploy** job to run if the **Build** job fails, and you can't run them at the same time because the deployment needs the built artifacts.

In this lab, you will split your workflow into two separate jobs and use the `needs` keyword to enforce a dependency, ensuring the deploy job waits for the build job to complete successfully.

This lab builds on the repository you created in the previous labs. You will work with the `github-actions-demo` repository.

## 2. Define a build job

*Locked on the site. Needs LabEx Pro.*

## 3. Define a deploy job that needs build

*Locked on the site. Needs LabEx Pro.*

## 4. Commit, push, and verify sequential execution

*Locked on the site. Needs LabEx Pro.*

## 5. Summary

*Locked on the site. Needs LabEx Pro.*

