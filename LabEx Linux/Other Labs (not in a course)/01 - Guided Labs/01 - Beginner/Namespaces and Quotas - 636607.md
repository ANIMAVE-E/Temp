# Namespaces and Quotas

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Namespaces, Resource Inspection, Kubectl Operations, Resource Manifests, Resource Requests and Limits, Terminal File Editing, Pods |
| Lab page | [https://labex.io/labs/namespaces-and-quotas-636607](https://labex.io/labs/namespaces-and-quotas-636607) |

> In this lab, you will learn how to organize a Kubernetes cluster using Namespaces and manage resources using ResourceQuotas to partition the cluster for multiple teams.

## Steps

1. Introduction
2. Create a Namespace *(checked)* *(locked)*
3. Apply Resource Limits *(checked)* *(locked)*
4. Deploy a Pod *(checked)* *(locked)*
5. Verify Isolation *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

A Kubernetes cluster is like a **Large Apartment Building**.

If everyone lived in the lobby, it would be chaotic. You wouldn't know whose furniture is whose, and one loud neighbor could disturb everyone.

**Namespaces** partition a cluster logically so different teams, environments, or applications can organize resources separately.

**ResourceQuotas** restrict how much of certain resources a namespace may consume. This helps prevent one team or workload from exhausting shared cluster capacity.

In this lab, you will:

- Build a new "apartment" (Namespace) called `dev`.
- Set a strict "electricity limit" (ResourceQuota) for that apartment.
- Try to move furniture (Pods) into the apartment and see if it fits.

## 2. Create a Namespace

*Locked on the site. Needs LabEx Pro.*

## 3. Apply Resource Limits

*Locked on the site. Needs LabEx Pro.*

## 4. Deploy a Pod

*Locked on the site. Needs LabEx Pro.*

## 5. Verify Isolation

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

