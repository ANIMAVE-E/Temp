# Serve the Same Guide to IPv4 and IPv6 Clients

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 70 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Connectivity Testing, Service Control, Here Documents, Host Name Resolution, IP Addressing, Network Connection Inspection, File Comparison |
| Lab page | [https://labex.io/labs/linux-serve-the-same-guide-to-ipv4-and-ipv6-clients-737987](https://labex.io/labs/linux-serve-the-same-guide-to-ipv4-and-ipv6-clients-737987) |

> Extend a working event guide with native IPv6 listening and correct AAAA, then use every page and download through both address families.

## Steps

1. Introduction
2. Compare the Address Families *(checked)* *(locked)*
3. Let the Web Service Listen on IPv6 *(checked)* *(locked)*
4. Point the Name at the Working IPv6 Service *(checked)* *(locked)*
5. Read and Download the Complete Guide Both Ways *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

Riverlight Gathering already has a working IPv4 event guide. Visitors need the same complete guide over IPv6, including its arrival information and downloadable programme. The network addresses are prepared, but the web service does not yet listen for IPv6 and the guide's AAAA record points to the wrong address.

You will separate those two problems: make direct IPv6 application access work first, then repair the name. You will preserve IPv4, the welcome desk, other DNS records and all original page/download bytes. Basic terminal, path and tab use and recognizing addresses, names and ports are prerequisites; Nginx and IPv6 administration are not. The 70-minute duration is an author estimate.

**Guide Server** and **Guide Client** are isolated network nodes sharing this training instance's kernel. They are not separate VMs. Change only `guide.conf` listener statements and the target AAAA/SOA serial in `guide.zone`; save downloads in the client workspace. Do not change routes, addresses, IPv6 switches, other sites, source pages or platform settings. This is a prepared local network, without public IPv6, RA, DHCPv6, tunnels or NAT64.

## 2. Compare the Address Families

*Locked on the site. Needs LabEx Pro.*

## 3. Let the Web Service Listen on IPv6

*Locked on the site. Needs LabEx Pro.*

## 4. Point the Name at the Working IPv6 Service

*Locked on the site. Needs LabEx Pro.*

## 5. Read and Download the Complete Guide Both Ways

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

