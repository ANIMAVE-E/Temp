# Deployments for Scaling

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Deployments, Resource Inspection, Kubectl Operations, Resource Manifests, Labels and Selectors, Workload Containers, Terminal File Editing, ReplicaSets, Horizontal Scaling |
| Lab page | [https://labex.io/labs/deployments-for-scaling-636603](https://labex.io/labs/deployments-for-scaling-636603) |

> In this lab, you will learn how to create a Kubernetes Deployment, manage replicas, and observe self-healing capabilities.

## Steps

1. Introduction
2. Create Deployment YAML *(checked)* *(locked)*
3. Apply and Watch *(checked)* *(locked)*
4. Test Self-Healing *(checked)* *(locked)*
5. Scale Up *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

In previous labs, you created a single Pod. While Pods are the basic building blocks, manual management of them is tedious. If a Pod dies, you have to restart it manually. If you want more copies, you have to create more Pods manually.

Enter the **Deployment**.

A deployment is a higher-level controller that manages replica sets and pods for you. You declare how many replicas should exist and what pod template they should use, and Kubernetes works to keep reality aligned with that declaration.

The key shift here is from managing an individual Pod to managing a repeatable workload. A single Pod is fragile because it is just one instance. A Deployment describes a pattern for creating Pods and a target count for how many should exist. That pattern is what makes scaling and self-healing possible.

In this lab, you will learn to:

- Create a strict Manager (Deployment) with a specific goal (3 replicas).
- Watch the Manager hire workers (Pods).
- "Kill" a worker to test the Manager's reaction (Self-Healing).
- Ask the Manager to hire more workers (Scaling).

## 2. Create Deployment YAML

*Locked on the site. Needs LabEx Pro.*

## 3. Apply and Watch

*Locked on the site. Needs LabEx Pro.*

## 4. Test Self-Healing

*Locked on the site. Needs LabEx Pro.*

## 5. Scale Up

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

