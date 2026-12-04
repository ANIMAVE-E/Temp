# Port Mapping

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Port Publishing, Container Lifecycle, Image References, Container Inspection, Container Connectivity, Connectivity Testing |
| Lab page | [https://labex.io/labs/port-mapping-636518](https://labex.io/labs/port-mapping-636518) |

> In this lab, you will learn how to map container ports to the host system using Docker. You will run an Nginx container, expose its service on a specific host port, and verify the accessibility.

## Steps

1. Introduction
2. Expose the Container Port *(checked)* *(locked)*
3. Check Port Configuration *(checked)* *(locked)*
4. Test the Service *(checked)* *(locked)*
5. Clean Up Resources *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

In containers, isolation is a key feature. By default, a container's network is separate from the host system. This means a web server running inside the container may be healthy, but still unreachable from outside unless you deliberately publish a port.

Port mapping bridges that gap. It forwards traffic from a chosen port on the host to a chosen port inside the container. This is one of the most important container networking basics because it explains how isolated services become reachable.

Without that publishing step, a service may be perfectly healthy inside the container but effectively private to the container's own network namespace.

In this lab, you will practice:

- Running an Nginx web server container.
- Mapping the host's port 8080 to the container's port 80.
- Verifying the mapping and accessing the service.
- Cleaning up the resources.

## 2. Expose the Container Port

*Locked on the site. Needs LabEx Pro.*

## 3. Check Port Configuration

*Locked on the site. Needs LabEx Pro.*

## 4. Test the Service

*Locked on the site. Needs LabEx Pro.*

## 5. Clean Up Resources

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

