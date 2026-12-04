# Cloud-like Provisioning

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Command Execution, Directory Navigation, Directory Listing, Directory Creation, File Creation, Terminal File Editing |
| Lab page | [https://labex.io/labs/cloud-like-provisioning-636759](https://labex.io/labs/cloud-like-provisioning-636759) |

> In this challenge, you will act as a DevOps engineer to provision a simulated 3-tier architecture using Terraform and Docker.

## Steps

1. Introduction
2. Initialize the Project *(checked)*
3. Implement and Use a Module *(checked)*
4. Summary

---

## 1. Introduction

You are a Junior DevOps Engineer at a fast-paced software startup. Your team has decided to standardize infrastructure deployment using Terraform. To assist with the onboarding process, your lead engineer has created a starter repository containing basic configurations.

Your mission is to take ownership of this standardized environment. You need to initialize the Terraform project and then demonstrate your ability to modularize the code by creating a reusable component.

This challenge ensures you can effectively manage Terraform projects and implement the **DRY (Don't Repeat Yourself)** principle using modules, just as you learned in the previous labs.

## 2. Initialize the Project

Your first task is to initialize the local development environment. The starter code has already been prepared for you in the project directory.

### Tasks

Change into `/home/labex/project` and initialize the Terraform working directory so the required provider plugins and lock file are created.

### Requirements

- Run the command in `~/project` or `/home/labex/project`.
- Use `terraform init`.
- This step is complete only when Terraform creates the `.terraform` directory and `.terraform.lock.hcl`.

### Examples

After a successful initialization, you should see output similar to:

```plaintext
Terraform has been successfully initialized!

You may now begin working with Terraform.
```

### Hints

<details>
<summary>Initializing Terraform</summary>

Run the initialization command in the directory that already contains `main.tf`.

</details>

*This step is checked by the lab.*

## 3. Implement and Use a Module

Now that the environment is ready, your lead engineer wants you to create a reusable module. This module should be responsible for generating configuration files, a common task in your deployment pipeline.

### Tasks

Create a module named `local_file_creator`, define it so it writes `challenge_result.txt` with configurable content, call that module from the root configuration with the value `Terraform Challenge Completed`, and apply the configuration.

### Requirements

- Module directory must be `modules/local_file_creator`.
- Module must have `main.tf` and `variables.tf`.
- The generated file must be named `challenge_result.txt`.
- The file content must match exactly `"Terraform Challenge Completed"`.
- You must use `terraform apply` to generate the file.

### Examples

If structured correctly, your file tree should look like:

```plaintext
project/
├── main.tf
├── modules/
│   └── local_file_creator/
│       ├── main.tf
│       └── variables.tf
└── challenge_result.txt
```

### Hints

<details>
<summary>Module Resource Definition</summary>

Inside the module, define a `local_file` resource that takes its content from a variable and writes the file into the root module directory.

</details>

<details>
<summary>Calling the Module</summary>

Call the module from the root `main.tf` with `source = "./modules/local_file_creator"` and pass the required content string through the `file_content` input variable.

</details>

*This step is checked by the lab.*

## 4. Summary

Congratulations! You have successfully completed the Terraform challenge.

In this session, you:

1. **Initialized an Environment**: You simulated a real-world scenario by cloning an existing codebase and prepping the Terraform tools.
2. **Implemented Modular Design**: You refactored the infrastructure by creating a reusable `local_file_creator` module, demonstrating the power of reusable Infrastructure as Code components.

These skills are essential for maintaining clean, scalable, and manageable infrastructure in any DevOps role.

