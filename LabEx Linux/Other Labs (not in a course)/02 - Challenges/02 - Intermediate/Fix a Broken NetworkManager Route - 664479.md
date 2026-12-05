# Fix a Broken NetworkManager Route

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Network Interface Configuration, Network Connection Inspection, Service Control, Text Stream Editing |
| Lab page | [https://labex.io/labs/rhel-fix-a-broken-networkmanager-route-664479](https://labex.io/labs/rhel-fix-a-broken-networkmanager-route-664479) |

> Repair a NetworkManager static route and stale host resolution so a bounded target service becomes reachable.

## Steps

1. Introduction
2. Restore the Target Service Route *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

Network reachability can fail even when an interface is up. A NetworkManager connection profile may contain a stale static route, and name resolution may point a service name at the wrong address.

In this challenge, a bounded local network namespace hosts a small HTTP service. The host-side interface is managed by NetworkManager, but its static route uses the wrong gateway and `/etc/hosts` contains a stale service address. You must repair the persistent network configuration and prove the service is reachable.

## 2. Restore the Target Service Route

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

