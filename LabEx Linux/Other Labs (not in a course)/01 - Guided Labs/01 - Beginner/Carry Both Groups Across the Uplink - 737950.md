# Carry Both Groups Across the Uplink

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Network Interface Configuration, Connectivity Testing, Network Interface Inspection |
| Lab page | [https://labex.io/labs/linux-carry-both-groups-across-the-uplink-737950](https://labex.io/labs/linux-carry-both-groups-across-the-uplink-737950) |

> Carry visitor and staff VLANs across two tagged uplink ends, reassign one access port, and preserve both services.

## Steps

1. Introduction
2. Complete the Tagged Uplink *(checked)* *(locked)*
3. Put the Reassigned Device in Its Intended Group *(checked)* *(locked)*
4. Summary *(locked)*

---

## 1. Introduction

Maple Hall now uses two software switches joined by one shared cable. Local visitor and staff groups are already correct. Your task is to carry both groups across that uplink, then move a reassigned device into its intended staff group without breaking existing devices.

Complete the first guided lab or know its access-port workflow: read the port plan, remove an exact membership, add the intended PVID and untagged egress, and use actual service/ARP observations. Basic MAC/IP and subnet knowledge is required. This independent scene does not depend on the previous VM.

**Switch A** and **Switch B** are separate persistent consoles for separate network namespaces in one instance, sharing its kernel. **Client Checks** observes endpoints; **LAN Groups** displays live state and real requests. Only VLAN membership/PVID/tag properties of the two `uplink` ports and Switch B's `ticket` port are editable. Keep every endpoint address, other port, service, bridge and firewall unchanged. The 45-minute duration is an author estimate; no beginner pilot is claimed.

## 2. Complete the Tagged Uplink

*Locked on the site. Needs LabEx Pro.*

## 3. Put the Reassigned Device in Its Intended Group

*Locked on the site. Needs LabEx Pro.*

## 4. Summary

*Locked on the site. Needs LabEx Pro.*

