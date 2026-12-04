# Terraform Resource Destruction

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 25 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Configuration Files, Command Execution, Directory Listing, File Metadata, File Removal, File Searching, Exit Status, File Viewing |
| Lab page | [https://labex.io/labs/linux-terraform-resource-destruction-632663](https://labex.io/labs/linux-terraform-resource-destruction-632663) |

> In this lab, you will learn how to safely preview and execute the destruction of resources managed by Terraform, ensuring a clean and controlled teardown of your infrastructure.

## Steps

1. Introduction
2. Confirm current project state *(checked)* *(locked)*
3. Run terraform plan -destroy to preview *(checked)* *(locked)*
4. Confirm destruction plan output *(checked)* *(locked)*
5. Run terraform destroy to remove resources *(checked)* *(locked)*
6. Verify file removed from filesystem *(checked)* *(locked)*
7. Check empty terraform.tfstate file *(checked)* *(locked)*
8. Summary *(locked)*

---

## 1. Introduction

Welcome to this lab on Terraform resource destruction. A key part of the infrastructure lifecycle is not just creating and updating resources, but also cleanly removing them when they are no longer needed. This process is known as destruction.

Terraform provides a straightforward and safe workflow for destroying infrastructure. The primary command for this is `terraform destroy`. To prevent accidental deletion, Terraform also offers a way to preview what will be destroyed before you commit to the action.

In this lab, you will learn how to:

- Use `terraform plan -destroy` to preview a destruction plan.
- Interpret the destruction plan output.
- Execute the `terraform destroy` command to remove resources.
- Verify that the resources have been successfully removed from both the system and the Terraform state file.

We will work with a simple `local_file` resource, which allows us to focus on the Terraform workflow without needing cloud provider credentials.

## 2. Confirm current project state

*Locked on the site. Needs LabEx Pro.*

## 3. Run terraform plan -destroy to preview

*Locked on the site. Needs LabEx Pro.*

## 4. Confirm destruction plan output

*Locked on the site. Needs LabEx Pro.*

## 5. Run terraform destroy to remove resources

*Locked on the site. Needs LabEx Pro.*

## 6. Verify file removed from filesystem

*Locked on the site. Needs LabEx Pro.*

## 7. Check empty terraform.tfstate file

*Locked on the site. Needs LabEx Pro.*

## 8. Summary

*Locked on the site. Needs LabEx Pro.*

