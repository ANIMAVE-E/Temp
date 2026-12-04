# Restore Verified Access to the Help Site

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | TLS Security, PKI and Certificates, Terminal File Editing, Remediation Validation |
| Lab page | [https://labex.io/labs/cybersecurity-restore-verified-access-to-the-help-site-737587](https://labex.io/labs/cybersecurity-restore-verified-access-to-the-help-site-737587) |

> Diagnose a hostname mismatch, assemble a certificate chain, and repair real Nginx HTTPS sites without disabling client verification.

## Steps

1. Introduction
2. Retrieve a Trusted Reference *(checked)* *(locked)*
3. Inspect and Assemble the Certificate Chain *(checked)* *(locked)*
4. Apply the Help Site Identity *(checked)* *(locked)*
5. Repair a Missing Intermediate *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

A support team has deployed a help site, but its clients refuse the HTTPS connection. HTTPS uses TLS to encrypt traffic and to prove which server answered. Encryption alone does not establish identity: a client must also recognize the requested name and trust the certificate's issuer.

You will repair synthetic training certificates on a real Nginx server. Basic terminal familiarity is enough; certificate inspection and service configuration are introduced here. The Client and Server tabs are separate sessions and directories on one VM, not separate computers. Nginx runs in a prepared container. The optional HTTPS Monitor shows live inner TLS probes; the browser's own lock icon describes a separate outer connection.

## 2. Retrieve a Trusted Reference

*Locked on the site. Needs LabEx Pro.*

## 3. Inspect and Assemble the Certificate Chain

*Locked on the site. Needs LabEx Pro.*

## 4. Apply the Help Site Identity

*Locked on the site. Needs LabEx Pro.*

## 5. Repair a Missing Intermediate

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

