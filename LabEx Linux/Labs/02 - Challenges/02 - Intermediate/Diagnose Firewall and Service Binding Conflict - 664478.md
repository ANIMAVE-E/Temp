# Diagnose Firewall and Service Binding Conflict

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 40 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Service Control, Network Connection Inspection, Host Firewall Rules, Network Interface Inspection |
| Lab page | [https://labex.io/labs/rhel-diagnose-firewall-and-service-binding-conflict-664478](https://labex.io/labs/rhel-diagnose-firewall-and-service-binding-conflict-664478) |

> Repair an HTTP service that listens only on loopback while firewalld exposes the wrong external port.

## Steps

1. Introduction
2. Restore the External HTTP Path *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

Network services can fail from two independent directions: the service may bind only to a local address, and the firewall may expose the wrong path. Local `curl` tests can pass while remote clients still fail.

In this challenge, an `httpd` health endpoint exists on the host. It works from loopback, but a bounded client namespace cannot reach it because the service binding and firewalld configuration disagree with the intended external path. You must repair both layers and prove the client path works.

## 2. Restore the External HTTP Path

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

