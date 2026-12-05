# Dynamic Port Forwarding with Proxychains

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Network Security, SSH Remote Access, Network Connection Inspection, File Viewing, Terminal File Editing, Remote File Transfer, TCP Connect Scans, Host Discovery, Port Selection, Attack Surface |
| Lab page | [https://labex.io/labs/linux-dynamic-port-forwarding-with-proxychains-656177](https://labex.io/labs/linux-dynamic-port-forwarding-with-proxychains-656177) |

> In this lab, you will learn how to route entire toolsets through a compromised machine using SSH dynamic port forwarding and proxychains to attack internal network segments.

## Steps

1. Introduction
2. Set up SSH Dynamic Port Forwarding (-D) *(checked)* *(locked)*
3. Configure Proxychains (/etc/proxychains.conf) *(checked)* *(locked)*
4. Test the SOCKS Proxy *(checked)* *(locked)*
5. Run External Tools through Pivot *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

In penetration testing and red teaming, you often compromise a public-facing server and discover it has access to an internal network that you cannot reach directly from your attacking machine. To attack these internal systems, you need a way to route your traffic through the compromised server. This technique is known as "pivoting."

Pivoting is really about changing vantage point. You are no longer testing only from your original machine's network position; you are using a compromised host as a new observation and access point.

One of the most powerful and common pivoting techniques involves using SSH Dynamic Port Forwarding to create a SOCKS proxy, combined with a tool called `proxychains`. This combination allows you to route almost any external network tool (like Nmap, Nikto, or Metasploit) seamlessly through the compromised host.

In this lab, we will simulate a scenario where you have SSH access to a dedicated pivot host running in a Docker container. A second container on the same private Docker network hosts a hidden internal web service. The service is not exposed to the LabEx VM directly, so you must reach it through the SSH pivot host. You will learn how to set up an SSH dynamic port forward, configure `proxychains`, and use it to access that hidden service through the pivot host.

## 2. Set up SSH Dynamic Port Forwarding (-D)

*Locked on the site. Needs LabEx Pro.*

## 3. Configure Proxychains (/etc/proxychains.conf)

*Locked on the site. Needs LabEx Pro.*

## 4. Test the SOCKS Proxy

*Locked on the site. Needs LabEx Pro.*

## 5. Run External Tools through Pivot

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

