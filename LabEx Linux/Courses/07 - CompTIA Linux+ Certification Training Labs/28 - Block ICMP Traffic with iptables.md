# Block ICMP Traffic with iptables

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | CompTIA Linux+ Certification Training Labs |
| Skills | Elevated Privileges, Connectivity Testing, Host Firewall Rules, Package Lifecycle, Network Connection Inspection |
| Lab page | [https://labex.io/labs/comptia-block-icmp-traffic-in-linux-using-iptables-590852](https://labex.io/labs/comptia-block-icmp-traffic-in-linux-using-iptables-590852) |

> In this lab, you will learn how to use the iptables command-line utility to block incoming ICMP traffic on a Linux system. You will create a firewall rule to drop ICMP packets, commonly used by the ping command, and verify that the block is successfully in place to secure your network.

## Steps

1. Introduction
2. Scan for Open TCP and UDP Ports with nmap *(checked)* *(locked)*
3. Verify Initial Network Connectivity with ping *(checked)* *(locked)*
4. Create an iptables Rule to Drop ICMP Packets *(checked)* *(locked)*
5. Verify the Firewall Rule and Test the Block *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

In this lab, you will learn how to use `iptables`, a powerful command-line firewall utility in Linux, to block incoming ICMP traffic. You will configure a firewall rule to drop packets from the ICMP protocol, which is commonly used by the `ping` command to test network connectivity. This is a fundamental skill for securing a Linux system by controlling network access at the protocol level.

You will begin by performing a preliminary network scan with `nmap` to assess the system's open ports. Then, you will establish a baseline by using `ping` to verify that ICMP traffic is initially allowed. The core of the lab involves creating and applying a specific `iptables` rule to drop all incoming ICMP packets. Finally, you will verify that the rule is active and test its effectiveness by attempting to ping your machine again, confirming that the requests are now successfully blocked.

## 2. Scan for Open TCP and UDP Ports with nmap

*Locked on the site. Needs LabEx Pro.*

## 3. Verify Initial Network Connectivity with ping

*Locked on the site. Needs LabEx Pro.*

## 4. Create an iptables Rule to Drop ICMP Packets

*Locked on the site. Needs LabEx Pro.*

## 5. Verify the Firewall Rule and Test the Block

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

