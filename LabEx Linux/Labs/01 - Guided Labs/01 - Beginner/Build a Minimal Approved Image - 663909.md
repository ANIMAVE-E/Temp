# Build a Minimal Approved Image

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Container Security, Image Pull Behavior, Pods, Pod Security, Build Contexts, Dockerfile Instructions, File Creation, Permission Modification, Image Builds, Image Tagging, Image References, Docker System State, Resource Manifests, Workload Logs, Container Exec, Security Controls |
| Lab page | [https://labex.io/labs/build-a-minimal-approved-image-663909](https://labex.io/labs/build-a-minimal-approved-image-663909) |

> Build a small approved container image in the labex-v134 minikube profile, deploy it locally, and verify its runtime contents.

## Steps

1. Introduction
2. Create a Small Image Build Context *(checked)* *(locked)*
3. Build the Image Inside the Minikube Profile *(checked)* *(locked)*
4. Run the Approved Image in Kubernetes *(checked)* *(locked)*
5. Verify the Runtime Contents *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

Supply chain security starts before a workload runs in the cluster. If an image contains unnecessary tools, unclear provenance, or an unapproved tag, the runtime controls you learned earlier have more risk to contain. A minimal approved image should have a small build context, a clear base image, an explicit application entrypoint, useful metadata labels, and evidence that it can run in the target cluster.

In this lab, you will create a small local image build context, build the image inside the `labex-v134` minikube profile, inspect the resulting image metadata, deploy it with `imagePullPolicy: Never`, and verify the runtime contents from Kubernetes. This lab keeps the scope practical: you are not scanning images yet, and you are not enforcing registry policy yet. You are learning the first supply-chain habit: build a small, named, inspectable image and prove what is inside it.

## 2. Create a Small Image Build Context

*Locked on the site. Needs LabEx Pro.*

## 3. Build the Image Inside the Minikube Profile

*Locked on the site. Needs LabEx Pro.*

## 4. Run the Approved Image in Kubernetes

*Locked on the site. Needs LabEx Pro.*

## 5. Verify the Runtime Contents

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

