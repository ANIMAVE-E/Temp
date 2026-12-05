# Redirect a Local TCP Port

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 8 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Host Firewall Rules, Network Connection Inspection, Connectivity Testing, Output Redirection |
| Lab page | [https://labex.io/labs/redirect-a-local-tcp-port-662879](https://labex.io/labs/redirect-a-local-tcp-port-662879) |

> Add and persist an iptables NAT rule that redirects a local frontend port to an internal service port.

## Steps

1. Introduction
2. Redirect the Frontend Port *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

An internal service is already listening on a local backend port, but operations needs a compatibility frontend port on the same host. Instead of changing the service process, the host should redirect traffic from the frontend port to the backend listener.

Your task is to add an active local TCP redirect rule and persist the NAT rule for future reloads. The final state should preserve the backend service while making the frontend port return the same health response.

## 2. Redirect the Frontend Port

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

