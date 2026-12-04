# Exposing Apps with Services

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Services, Service Types, Labels and Selectors, Terminal File Editing, Resource Inspection, Resource Manifests, Kubectl Operations, Connectivity Testing |
| Lab page | [https://labex.io/labs/exposing-apps-with-services-636604](https://labex.io/labs/exposing-apps-with-services-636604) |

> In this lab, you will learn how to expose a Kubernetes application to external traffic using a NodePort Service. You will define a service manifest, match selectors to pod labels, and access the app via a browser.

## Steps

1. Introduction
2. Create Service YAML *(checked)* *(locked)*
3. Fix the Selector *(checked)* *(locked)*
4. Apply and Verify *(checked)* *(locked)*
5. Access the App *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

In previous labs, you learned that Pods come and go. If a Pod dies and a new one replaces it, the new Pod gets a completely different IP address. Imagine trying to call a friend, but their phone number changes every time they hang up!

To solve this, Kubernetes uses a **Service**.

A service gives a workload a stable network identity even though the backing pods may change. This separation between pod lifecycle and service endpoint is a fundamental Kubernetes networking idea.

This is one of the most important mental models in Kubernetes networking: Pods are meant to be replaceable, but clients still need a dependable address. A Service solves that mismatch by sitting in front of changing Pods and presenting a stable name and virtual IP.

In this lab, you will:

- Create a Service to give your application a stable address.
- Learn how the Service knows which Pods to call (using **Selectors**).
- Access your application from outside the cluster using a specific type of Service called **NodePort**.

## 2. Create Service YAML

*Locked on the site. Needs LabEx Pro.*

## 3. Fix the Selector

*Locked on the site. Needs LabEx Pro.*

## 4. Apply and Verify

*Locked on the site. Needs LabEx Pro.*

## 5. Access the App

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

