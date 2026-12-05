# Firewall Security Hardening

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Package Lifecycle, Service Control, Host Firewall Rules, Network Interface Configuration, Elevated Privileges, Firewalls |
| Lab page | [https://labex.io/labs/firewall-security-hardening-641232](https://labex.io/labs/firewall-security-hardening-641232) |

> In this challenge, you will configure Firewalld to protect a multi-service office server while preserving required access.

## Steps

1. Introduction
2. Firewall Security Hardening *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

Welcome to **Project: Network Service Administration**.

#### Phase 4: Network Security

Your server is now a critical hub, providing DNS, DHCP, and file services to the entire office. However, active services mean open ports, and open ports are potential attack vectors.

Your task is to harden the server using **Firewalld**. You must implement a "default deny" policy, explicitly allowing only the necessary business services while keeping administrative access open.

**Goals:**

1. **Install** Firewalld while automatic startup is blocked.
2. **Configure** the `trusted` zone for internal VM management before unmasking and starting the service.
3. **Harden** the `public` zone by whitelisting only essential services (DNS, DHCP, NFS, Samba, SSH).

> [!WARNING]
> Configuring the firewall incorrectly may block essential LabEx VM services, making the environment inaccessible. If you lose connection or cannot complete the tasks due to firewall rules, please click the **Restart** button in the top right corner of the LabEx interface to reset the environment.

## 2. Firewall Security Hardening

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

