# Repair a Containerized Application Service

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 50 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Container Lifecycle, Service Control, Image References, File Viewing, System Journal, Docker System State, Text Stream Editing, Container Inspection |
| Lab page | [https://labex.io/labs/repair-a-containerized-application-service-664233](https://labex.io/labs/repair-a-containerized-application-service-664233) |

> Practice diagnosing and repairing a systemd-managed Podman service with a bad image tag.

## Steps

1. Introduction
2. Confirm the Container Service Failure *(checked)* *(locked)*
3. Inspect Images and the Environment File *(checked)* *(locked)*
4. Repair the Image Tag *(checked)* *(locked)*
5. Restart the Container Service *(checked)* *(locked)*
6. Verify the Running Container *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

A containerized application service has several layers: the systemd unit, the wrapper command, the image reference, the container runtime, and the application output. A bad image tag can make the service fail before the application starts.

In this lab, `rhce-container-app.service` uses Podman to run a UBI 10 minimal container. The correct image is already pulled, but the service environment file points to a bad tag. You will diagnose the failure, repair the image tag, restart the service, and verify the running container.

## 2. Confirm the Container Service Failure

*Locked on the site. Needs LabEx Pro.*

## 3. Inspect Images and the Environment File

*Locked on the site. Needs LabEx Pro.*

## 4. Repair the Image Tag

*Locked on the site. Needs LabEx Pro.*

## 5. Restart the Container Service

*Locked on the site. Needs LabEx Pro.*

## 6. Verify the Running Container

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

