# Inspect SSL Certificates

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 25 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | PKI and Certificates, TLS Security, File Viewing, File Metadata, Hashing, Output Redirection |
| Lab page | [https://labex.io/labs/inspect-ssl-certificates-663389](https://labex.io/labs/inspect-ssl-certificates-663389) |

> Learn how to inspect local TLS certificates with openssl x509, including identity, validity, SANs, fingerprints, and trust checks.

## Steps

1. Introduction
2. Recognize the Certificate File *(checked)* *(locked)*
3. Inspect Certificate Identity *(checked)* *(locked)*
4. Check Validity and Fingerprint *(checked)* *(locked)*
5. Verify the Certificate Against a Trust Source *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

TLS certificates are used by HTTPS services, reverse proxies, internal APIs, and many Linux administration tools. When a certificate problem occurs, the first task is usually inspection: What identity is on the certificate? Which DNS names does it cover? Is it currently valid? Does it match the trust source you are using?

In this lab, you will inspect a local certificate named `server.crt` inside `/home/labex/project`. You will use `openssl x509` to read certificate identity, validity dates, Subject Alternative Names, and a SHA256 fingerprint. You will also run a local trust check with `openssl verify`. The certificate is generated locally during setup, so this lab does not depend on public websites or external network access.

## 2. Recognize the Certificate File

*Locked on the site. Needs LabEx Pro.*

## 3. Inspect Certificate Identity

*Locked on the site. Needs LabEx Pro.*

## 4. Check Validity and Fingerprint

*Locked on the site. Needs LabEx Pro.*

## 5. Verify the Certificate Against a Trust Source

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

