# Web Service Provisioning

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Package Lifecycle, Terminal File Editing, File Creation, Service Control, Network Connection Inspection, Elevated Privileges |
| Lab page | [https://labex.io/labs/web-service-provisioning-641153](https://labex.io/labs/web-service-provisioning-641153) |

> In this challenge, you will deploy a web server, customize its configuration to run on a non-standard port, and ensure the service is managed correctly by the system.

## Steps

1. Introduction
2. Install and Configure Nginx *(checked)*
3. Summary

---

## 1. Introduction

Welcome to **Project: Web Server Deployment and Disaster Recovery**.

In this project, you will act as a DevOps Engineer tasked with deploying a new internal documentation site for your company. This site must be secure, accessible, and backed up against potential failures.

Your mission is divided into four critical phases:

1. **Web Service Provisioning**: Install and configure the core web server.
2. **Remote Access Hardening**: Secure the server's management interface.
3. **Log Analysis Forensics**: Investigate traffic patterns and identify threats.
4. **Disaster Recovery Simulation**: Implement and test a backup strategy.

#### Phase 1: Web Service Provisioning

You are starting with a clean Ubuntu server. Your first task is to get the web server running on a custom port to comply with company security policies.

**Goals:**

1. **Install** the Nginx web server.
2. **Configure** it to listen on port `8080` instead of the default `80`.
3. **Deploy** a custom landing page.
4. **Manage** the service to ensure it is running.

## 2. Install and Configure Nginx

You will begin by establishing the web infrastructure. This involves installing the Nginx package, adjusting its global listener to a custom port, and deploying the initial documentation content.

### Tasks

Install Nginx, change the default site configuration so it listens on port `8080`, replace `/var/www/html/index.html` with the required landing page text, and restart the service.

### Requirements

- Nginx must be running and listening on port `8080`.
- `/var/www/html/index.html` must contain "Welcome to LabEx Internal Docs".
- The service must be active.

### Examples

After this step, requesting the page on port `8080` should return the text `Welcome to LabEx Internal Docs`.

### Hints

<details>
<summary>Hint: Nginx Configuration</summary>

Update the existing `listen` directives in the default Nginx site so they use `8080` instead of `80`, then restart the service after editing the file and web content.

</details>

*This step is checked by the lab.*

## 3. Summary

Phase 1 complete! You have:

1. Provisioned a web server using `apt`.
2. Customized the service configuration to meet security requirements.
3. Verified service lifecycle management with `service`.

