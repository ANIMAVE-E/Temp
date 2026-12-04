# Accessing Containers with Exec

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Container Execution, Container Lifecycle, Container Model, Image References, Container Inspection, Container Processes, File Viewing |
| Lab page | [https://labex.io/labs/accessing-containers-with-exec-636515](https://labex.io/labs/accessing-containers-with-exec-636515) |

> In this lab, you will learn how to access a running Docker container using the docker exec command. You will start an Nginx container, open an interactive shell inside it, inspect the operating system details, and then exit the session.

## Steps

1. Introduction
2. Start a Background Container *(checked)* *(locked)*
3. Enter the Container *(checked)* *(locked)*
4. Inspect the Container Environment *(checked)* *(locked)*
5. Exit and Return to Host *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

In this lab, you will learn how to enter a running Docker container. This is a crucial debugging skill because even though containers are designed to be disposable, you often still need to inspect a live environment to understand what is happening.

To inspect files, check running processes, or troubleshoot issues inside a container, you often need a command shell inside that container's environment. The `docker exec` command lets you start an additional command inside an already running container without rebuilding or restarting it.

That word "additional" is important. `docker exec` does not replace the main container process. It starts another process inside the same container namespaces while the original service keeps running.

You will walk through the following steps:

- Start a background Nginx container.
- Use `docker exec` to start an interactive Bash shell inside the container.
- Run commands inside the container to identify its operating system.
- Exit the container and return to your host terminal.

## 2. Start a Background Container

*Locked on the site. Needs LabEx Pro.*

## 3. Enter the Container

*Locked on the site. Needs LabEx Pro.*

## 4. Inspect the Container Environment

*Locked on the site. Needs LabEx Pro.*

## 5. Exit and Return to Host

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

