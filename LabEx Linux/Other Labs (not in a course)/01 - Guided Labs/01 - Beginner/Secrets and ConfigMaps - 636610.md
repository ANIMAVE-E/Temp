# Secrets and ConfigMaps

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | ConfigMaps, Secrets, Secret Handling, Container Exec, Terminal File Editing, Kubectl Operations, Output Redirection, Password Security, Resource Inspection, Configuration Volumes, Resource Manifests, Workload Configuration |
| Lab page | [https://labex.io/labs/secrets-and-configmaps-636610](https://labex.io/labs/secrets-and-configmaps-636610) |

> In this lab, you will learn how to manage configuration and sensitive data in Kubernetes using ConfigMaps and Secrets. You will decouple configuration from code and securely inject secrets into Pods.

## Steps

1. Introduction
2. Create a ConfigMap *(checked)* *(locked)*
3. Create a Secret *(checked)* *(locked)*
4. Mount ConfigMap as File *(checked)* *(locked)*
5. Inject Secret as Env Var *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

In software, hard-coding settings such as database URLs or passwords into application code is a bad practice. It makes changes harder and increases security risk.

Kubernetes addresses this with two objects:

1. **ConfigMap**: Think of this as a **Public Notice Board**. You pin information here (like "The background color is blue" or "The database address is 10.0.0.1"). Anyone in the office (Pods) can read it.
2. **Secret**: Used for sensitive values such as passwords or tokens.

This separation between application code and runtime configuration is a major platform design principle, not just a Kubernetes feature.

In this lab, you will:

- Write a note on the Notice Board (ConfigMap).
- Put a password in the Safe (Secret).
- Teach a Pod how to read both.

## 2. Create a ConfigMap

*Locked on the site. Needs LabEx Pro.*

## 3. Create a Secret

*Locked on the site. Needs LabEx Pro.*

## 4. Mount ConfigMap as File

*Locked on the site. Needs LabEx Pro.*

## 5. Inject Secret as Env Var

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

