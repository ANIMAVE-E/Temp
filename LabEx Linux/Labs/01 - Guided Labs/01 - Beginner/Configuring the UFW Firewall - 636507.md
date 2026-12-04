# Configuring the UFW Firewall

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Host Firewall Rules, Elevated Privileges, Firewalls, Connectivity Testing, Network Security |
| Lab page | [https://labex.io/labs/configuring-the-ufw-firewall-636507](https://labex.io/labs/configuring-the-ufw-firewall-636507) |

> In this lab, you will learn how to secure your Linux network by configuring the Uncomplicated Firewall (UFW). You will check the status, allow specific ports like 8080, and enable the firewall safely.

## Steps

1. Introduction
2. Check Firewall Status *(checked)* *(locked)*
3. Configure Default Policy and Rules *(checked)* *(locked)*
4. Enable the Firewall *(checked)* *(locked)*
5. Verify Firewall Configuration *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

Imagine your computer as a house. By default, the doors and windows might be open, allowing anyone to enter. To secure it, you need a security guard who controls access based on a set of rules.

In Linux, **UFW** (**Uncomplicated Firewall**) acts as this security guard. It is designed to be an easier interface on top of lower-level firewall systems. UFW lets you define who can connect to your system and who cannot.

That distinction is important: UFW is a management layer, not the firewall engine itself. It gives beginners a simpler policy interface for controlling network access without writing lower-level packet-filter rules directly.

However, configuring a firewall in a cloud environment like LabEx requires caution. If you block all incoming connections by default (which is a common security practice), you might accidentally disconnect yourself from the lab environment.

In this lab, you will adopt a **safe approach**:

1. Set the default policy to **Allow Incoming** connections to prevent lockout.
2. Explicitly allow traffic on port **8080** for a web application.
3. Enable the firewall.

This process ensures you can learn how to manage UFW rules without losing access to your workspace.

## 2. Check Firewall Status

*Locked on the site. Needs LabEx Pro.*

## 3. Configure Default Policy and Rules

*Locked on the site. Needs LabEx Pro.*

## 4. Enable the Firewall

*Locked on the site. Needs LabEx Pro.*

## 5. Verify Firewall Configuration

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

