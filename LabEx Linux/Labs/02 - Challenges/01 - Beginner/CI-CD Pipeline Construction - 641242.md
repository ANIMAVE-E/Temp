# CI/CD Pipeline Construction

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Directory Creation, File Creation, Terminal File Editing, npm Dependencies, Package Scripts |
| Lab page | [https://labex.io/labs/ci-cd-pipeline-construction-641242](https://labex.io/labs/ci-cd-pipeline-construction-641242) |

> In this challenge, you will define a GitHub Actions workflow to automate the Continuous Integration process for a Node.js application.

## Steps

1. Introduction
2. CI/CD Pipeline Construction *(checked)*
3. Summary

---

## 1. Introduction

Welcome to **Project: Cloud Native Deployment**.

You are the Lead Cloud Architect at **GlobalTech**. The development team is growing, but their deployment process is slow, manual, and fragile. You need to build a robust "Path to Production" that automates everything from code commit to cloud deployment.

Your mission is to construct this pipeline across four phases:

1. **CI/CD Pipeline Construction**: Automate testing with GitHub Actions.
2. **Infrastructure as Code**: Provision resources with Terraform.
3. **Kubernetes App Deployment**: Orchestrate containers at scale.
4. **Python Ops Automation**: Build custom operational tooling.

#### Phase 1: Continuous Integration

Manual testing is the first bottleneck. GlobalTech needs an automated pipeline that validates code quality every time a developer commits changes.

**Goals:**

1. **Create** a GitHub Actions workflow directory.
2. **Define** a CI pipeline that triggers on push.
3. **Automate** dependency installation and unit testing.

## 2. CI/CD Pipeline Construction

You need to automate the CI process. This involves creating the `.github/workflows` directory and writing a YAML workflow file that triggers on every push to the main branch.

### Tasks

Create `/home/labex/project/.github/workflows/ci.yml` so it defines a GitHub Actions workflow named `Node.js CI` that runs on pushes to `main` and executes checkout, Node.js setup, `npm install`, and `npm test` in a `build` job on `ubuntu-latest`.

### Requirements

- **File**: `/home/labex/project/.github/workflows/ci.yml` exists.
- **Trigger**: Configured for `push` to `main`.
- **Steps**: Includes checkout, setup-node, install, and test.
- You don't need to push the workflow to GitHub, just edit it in the LabEx environment.

### Examples

Workflow snippet:

```yaml
on:
  push:
    branches: ["main"]
```

### Hints

<details>
<summary>Hint: Workflow structure</summary>

Build the file from top to bottom: workflow name, trigger block, jobs block, then the `build` job with its runner and steps.

</details>

*This step is checked by the lab.*

## 3. Summary

Mission accomplished. You have successfully:

1. Defined a GitHub Actions workflow for CI.
2. Automated the build and test process.
3. Established a quality gate for all code changes.

The code is now tested automatically. But where does it run? In the next phase, you will use **Terraform** to provision the infrastructure it needs.

