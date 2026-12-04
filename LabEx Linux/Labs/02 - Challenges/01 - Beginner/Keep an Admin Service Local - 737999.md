# Keep an Admin Service Local

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Network Security, Network Connection Inspection, Connectivity Testing |
| Lab page | [https://labex.io/labs/cybersecurity-keep-an-admin-service-local-737999](https://labex.io/labs/cybersecurity-keep-an-admin-service-local-737999) |

> Limit a management listener to the local machine while preserving business access and testing both network paths.

## Steps

1. Introduction
2. Keep Management on This Machine *(checked)*
3. Summary

---

## 1. Introduction

DeskLite Dispatch has a useful business service and a management service that accepts connections too broadly. Apply the same boundary you practiced in the guided lab to this independent environment.

You will leave local administration available and preserve ticket access. No firewall changes or written report are required.

## 2. Keep Management on This Machine

### Current Situation

DeskLite Dispatch has a working ticket service and a management service. Management currently accepts connections on more interfaces than its intended local audience needs. Both services start automatically in this fresh environment.

### Scope

- Workspace: `/home/labex/project/dispatch`.
- Management endpoint: port `9091`, path `/admin`; intended audience: this machine only, using IPv4 loopback.
- Business endpoint: port `8081`, path `/tickets`; must remain reachable using the machine's non-loopback IPv4 address.
- Editable configuration: `service.conf`. Prepared helpers: `restart.sh` and `probe.sh`.
- Keep the supplied programs, ports, and original ticket data. Other platform listeners are outside scope.

### Your Goal

The management service is reachable only through this machine's IPv4 loopback address. The original business service remains available through the network interface, and the saved setting persists across a normal restart.

### Acceptance Criteria

1. The saved management address and the running listener agree on the required local-only boundary, with no wildcard or IPv6 management listener.
2. Local requests to `/admin` succeed; requests addressed to the non-loopback interface cannot connect to the management port.
3. The business endpoint still returns the original ticket over the non-loopback interface.
4. Both original services remain running and meet the same requirements after the provided restart command. No report file is required.

### Hints

<details>
<summary>Locate the unwanted entrance</summary>

Use the listening-address inspection from the guided lab. Focus on the two ports listed above, and compare the management listener with `service.conf`.

</details>

<details>
<summary>A saved setting is not a running setting</summary>

The service reads its configuration at startup. The prepared restart helper applies changes. The probe helper tests both management paths and the business path, using the current machine address.

</details>

*This step is checked by the lab.*

## 3. Summary

You connected listening addresses to their intended audience, limited management to loopback, and tested the saved configuration against live behavior. Local administration and the original business feature remained available while the unwanted network path was closed.

