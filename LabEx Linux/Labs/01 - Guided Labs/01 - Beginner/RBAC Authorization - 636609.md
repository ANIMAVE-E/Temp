# RBAC Authorization

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | RBAC, Kubectl Operations, Resource Manifests, Terminal File Editing, Resource Inspection, Authorization, Access Control Models |
| Lab page | [https://labex.io/labs/rbac-authorization-636609](https://labex.io/labs/rbac-authorization-636609) |

> In this lab, you will learn how to secure a Kubernetes cluster using Role-Based Access Control (RBAC). You will create Roles and RoleBindings to define permissions and assign them to users.

## Steps

1. Introduction
2. Define the Role *(checked)* *(locked)*
3. Bind the Role *(checked)* *(locked)*
4. Verify Access *(checked)* *(locked)*
5. Verify Restrictions *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

Authorization in Kubernetes is commonly handled by **RBAC** (**Role-Based Access Control**).

- **User**: An employee (like "Jane").
- **Role**: A **Key Card** with specific access rights (e.g., "Can enter the server room", "Can read documents").
- **RoleBinding**: The act of **Giving the Key Card** to the employee.

RBAC matters because cluster access is not only about authentication. After identity is known, the system still needs to decide what actions that identity is allowed to perform.

In this lab, you will act as the Chief of Security:

- Create a "Visitor Pass" (Role) that allows *looking* at things but not touching them.
- Assign this pass to a user named `jane`.
- Verify that Jane can look around but gets rejected if she tries to change anything.

## 2. Define the Role

*Locked on the site. Needs LabEx Pro.*

## 3. Bind the Role

*Locked on the site. Needs LabEx Pro.*

## 4. Verify Access

*Locked on the site. Needs LabEx Pro.*

## 5. Verify Restrictions

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

