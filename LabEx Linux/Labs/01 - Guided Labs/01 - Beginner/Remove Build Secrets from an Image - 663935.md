# Remove Build Secrets from an Image

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Build Contexts, Dockerfile Instructions, Security Controls, Image Builds, Remediation Validation, File Searching, Container Lifecycle, Container Logs, Image Tagging, Container Security, Pods, Image Pull Behavior, Pod Security, Workload Logs |
| Lab page | [https://labex.io/labs/remove-build-secrets-from-an-image-663935](https://labex.io/labs/remove-build-secrets-from-an-image-663935) |

> Build a leaky container image, prove a build secret was copied into it, then fix the Dockerfile and deploy a clean image.

## Steps

1. Introduction
2. Inspect the Insecure Build Context *(checked)* *(locked)*
3. Build the Leaky Image and Prove the Secret Is Present *(checked)* *(locked)*
4. Build a Clean Image with a Narrow Copy Boundary *(checked)* *(locked)*
5. Deploy the Clean Image *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

Build secrets can leak into images when a Dockerfile copies too much of the build context. The common mistake is `COPY . /app/`: it is convenient, but it can bring tokens, credentials, local notes, and temporary files into the final image. Once a secret is inside an image layer, runtime controls cannot reliably erase the supply-chain mistake.

In this lab, you will build a deliberately leaky local image, prove that a staged build token is present inside it, then fix the build by narrowing the Dockerfile copy boundary and adding `.dockerignore`. Finally, you will deploy the clean image and verify that the runtime container no longer contains the build secret.

## 2. Inspect the Insecure Build Context

*Locked on the site. Needs LabEx Pro.*

## 3. Build the Leaky Image and Prove the Secret Is Present

*Locked on the site. Needs LabEx Pro.*

## 4. Build a Clean Image with a Narrow Copy Boundary

*Locked on the site. Needs LabEx Pro.*

## 5. Deploy the Clean Image

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

