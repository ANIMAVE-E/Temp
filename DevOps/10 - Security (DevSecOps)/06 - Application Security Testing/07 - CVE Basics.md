# CVE Basics

*Security (DevSecOps) › Application Security Testing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-cve-basics

In July 2024 Aditya was a DevOps engineer at a payroll software company in Hyderabad. The company ran 64 Linux servers: 22 on Ubuntu 20.04, 30 on Ubuntu 22.04 and 12 on Red Hat Enterprise Linux 9. At 9 AM the engineering manager forwarded a news link with one line: *critical OpenSSH bug lets attackers take over Linux servers, are we affected?* The bug was CVE-2024-6387, nicknamed regreSSHion.

Aditya patched the Ubuntu 22.04 servers, then ran `ssh -V` and still saw OpenSSH 8.9. The news said 9.8 was the fixed version, so Aditya concluded the patch had failed and started planning to compile OpenSSH 9.8 from source on 30 production servers. Four hours later a senior engineer stopped it. The servers were already safe, and the 22 servers on Ubuntu 20.04 had never been affected at all. The real problem was not the bug. It was not knowing how to read a CVE.

![Map of this topic. A black header node reads CVE Basics and points to six parts. What a CVE is, one ID per known flaw. Reading CVSS, vector strings decoded. Who assigns IDs, CNAs like Red Hat. Are we affected, versions and backports. Inside a record, description, versions and CWE. Interview questions, what they really ask.](../images/security-devsecops-cve-basics/1796026575440-156466788.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a CVE Is

> 💡 **In one line**
> 
> A CVE (Common Vulnerabilities and Exposures) is a unique public ID, like CVE-2024-6387, given to one specific publicly disclosed security vulnerability, so that vendors, scanners, advisories and engineers everywhere can be sure they are talking about the same flaw.

Before CVE existed, each vendor and tool used its own name for the same bug, and nobody could tell whether two reports were the same issue. The CVE Program, started in 1999 and long operated by MITRE with US government funding, fixed that with one shared catalogue. Today every scanner you use, from Trivy to Amazon Inspector, reports findings by CVE ID.

A CVE is an **identifier with a short record**, not a severity rating, a patch or a scanner. Severity comes from CVSS, fixes come from vendors, and detection comes from tools. The CVE ID is the key that joins them all.

> The CVE ID is the name of the problem. Everything else, scores, patches, scanner findings, hangs off that name.

---

## 2. Reading the ID and Who Assigns It

The format is `CVE-YEAR-NUMBER`. In CVE-2024-6387, 2024 is usually the year the ID was reserved, which is not always the year it became public. The number has at least four digits and can be longer, such as CVE-2024-21626. A higher number does not mean a worse bug.

IDs are handed out by **CVE Numbering Authorities (CNAs)**. These are organisations authorised to assign IDs for their own products or their area: vendors like Microsoft, Red Hat, Google and Oracle, open source groups such as the Linux kernel project, GitHub for projects hosted there, and coordinators like CERT/CC. There are hundreds of them worldwide. CVE-2024-6387 was assigned by Red Hat, even though OpenSSH is not a Red Hat product.

![Life of a CVE in order. Top row: a flaw is found by a researcher or vendor, then reported to a CNA, a vendor or coordinator, then an ID is reserved with the state RESERVED, highlighted in yellow. Bottom row: the fix and record come out with the state PUBLISHED, also yellow, then the record is enriched and used by NVD, distributions and scanners, shown as the black outcome.](../images/security-devsecops-cve-basics/1796026576589-139863204.png)

*An ID often exists for weeks before the public sees it. The record goes live with the fix.*

- **RESERVED:** the ID exists but details are private, usually while the vendor prepares a fix.
- **PUBLISHED:** the record is public with a description, affected versions and references.
- **REJECTED:** the ID was a duplicate or not a real vulnerability and must not be used.

---

## 3. What Is Inside a CVE Record

Records are stored as JSON and served by the official CVE Services API. Anyone can read them without an account.

```bash
curl -s https://cveawg.mitre.org/api/cve/CVE-2024-6387 | jq '{id: .cveMetadata.cveId, state: .cveMetadata.state, cna: .cveMetadata.assignerShortName, cwe: .containers.cna.problemTypes[0].descriptions[0].cweId, affected: .containers.cna.affected[0].versions}'
```

*Fetch the official record and pick out the fields an engineer reads first.*

The output below is the real record trimmed by `jq`.

```plaintext
{
  "id": "CVE-2024-6387",
  "state": "PUBLISHED",
  "cna": "redhat",
  "cwe": "CWE-364",
  "affected": [
    {
      "status": "affected",
      "version": "8.5p1",
      "versionType": "custom",
      "lessThanOrEqual": "9.7p1"
    }
  ]
}
```

| Field | What it tells you | In CVE-2024-6387 |
|---|---|---|
| Description | What the flaw is and how it is triggered | Race condition in sshd signal handling, remote and unauthenticated |
| Affected | Products and version ranges | Upstream OpenSSH 8.5p1 to 9.7p1, plus distro package entries |
| Problem type (CWE) | The class of weakness | CWE-364, signal handler race condition |
| Metrics | CVSS score from the CNA or others | 8.1 High |
| References | Advisories, patches, write ups | OpenSSH release notes, vendor advisories, the Qualys report |

The **National Vulnerability Database (NVD)**, run by NIST, adds its own analysis on top: CVSS scores, CWE and CPE product names. NVD has had an analysis backlog since 2024, so many records rely on the CNA's data or on CISA's added scores instead. Always check more than one source.

---

## 4. Reading a CVSS Vector

CVSS (Common Vulnerability Scoring System), maintained by FIRST, turns a flaw's traits into a score from 0.0 to 10.0. Version 3.1 is still the most common in scanners; version 4.0, released in 2023, is appearing in more records. The score comes from a **vector string**, and the vector tells you far more than the number.

```plaintext
CVSS:3.1/AV:N/AC:H/PR:N/UI:N/S:U/C:H/I:H/A:H   Base score 8.1 (High)
```

| Metric | Values | CVE-2024-6387 means |
|---|---|---|
| AV Attack Vector | N network, A adjacent, L local, P physical | Reachable over the network |
| AC Attack Complexity | L low, H high | Hard: the race takes many attempts to win |
| PR Privileges Required | N none, L low, H high | No login needed |
| UI User Interaction | N none, R required | Nobody has to click anything |
| S Scope | U unchanged, C changed | Impact stays in sshd's own security scope |
| C, I, A | H high, L low, N none | Full loss of confidentiality, integrity and availability |

Severity bands are None 0.0, Low 0.1 to 3.9, Medium 4.0 to 6.9, High 7.0 to 8.9 and Critical 9.0 to 10.0. Notice that regreSSHion was *High*, not Critical, because AC:H. Many headlines still called it critical. The vector explains why both views exist: the impact is total, but exploitation is slow and difficult.

> 💡 **CVSS measures severity, not risk**
> 
> A CVSS score describes the flaw in general. It knows nothing about whether the service is exposed in your network, whether you even run the vulnerable feature, or whether attackers are using it today. Combine it with your own context, EPSS and the CISA KEV list before deciding how fast to move.

---

## 5. The Identifiers Around a CVE

| Name | What it is | Example |
|---|---|---|
| CWE | Category of weakness, not a single bug | CWE-79 cross site scripting, CWE-364 race |
| CPE | Standard name for a product and version | cpe:2.3:a:openbsd:openssh:9.7:p1:*:*:*:*:*:* |
| GHSA | GitHub Security Advisory ID for packages | GHSA-xxxx-xxxx-xxxx, often linked to a CVE |
| Distro advisory | Vendor fix notice with exact package versions | Ubuntu USN, Red Hat RHSA, Debian DSA |
| EPSS | Daily probability of exploitation | 0.0 to 1.0 from FIRST |
| CISA KEV | List of CVEs exploited in the wild | Has a due date for US federal agencies |

---

## 6. Are We Affected? Versions and Backports

This is where Aditya went wrong. Enterprise distributions such as Ubuntu LTS and RHEL do not jump to a new upstream version to fix a bug. They **backport** the fix into the version they already ship and bump only the package release number. So the upstream version string stays the same even after the fix.

![Decision flow for checking a CVE. Top row: a CVE in the news, read the real record, then do we run it, check inventory and images, then is our version in the affected range using upstream versions, highlighted in yellow. Bottom row: is the distribution fix installed, check the package version, also yellow, then the verdict: safe, patch or mitigate, shown in black.](../images/security-devsecops-cve-basics/1796026577882-197148945.png)

*The distro package version, not the upstream version, decides whether you are patched.*

On an Ubuntu 22.04 server after `apt upgrade`, the checks look like this:

```bash
ssh -V
dpkg-query -W -f='${Version}\n' openssh-server
```

*`ssh -V` shows the upstream version. `dpkg-query` shows the full Ubuntu package version, which is what the advisory lists.*

```plaintext
OpenSSH_8.9p1 Ubuntu-3ubuntu0.10, OpenSSL 3.0.2 15 Mar 2022
1:8.9p1-3ubuntu0.10
```

Ubuntu's CVE tracker lists the fix for 22.04 as `1:8.9p1-3ubuntu0.10` and for 24.04 as `1:9.6p1-3ubuntu13.3`, and marks 20.04 as not affected because it ships OpenSSH 8.2p1, older than the 8.5p1 where the bug was reintroduced. On RHEL 9 the fixed package is `openssh-8.7p1-38.el9_4.1`.

```bash
#!/bin/bash
fixed="1:8.9p1-3ubuntu0.10"
installed=$(dpkg-query -W -f='${Version}' openssh-server)
if dpkg --compare-versions "$installed" ge "$fixed"; then
  echo "patched: $installed"
else
  echo "vulnerable: $installed, need $fixed or later"
fi
```

*check-cve-2024-6387.sh for Ubuntu 22.04. `dpkg --compare-versions` understands Debian version rules, which a plain string compare gets wrong.*

```bash
rpm -q openssh-server
```

*On RHEL, Rocky or AlmaLinux, compare this with the version in the Red Hat advisory.*

When a fix is not available yet, read the advisory for mitigations. For regreSSHion the OpenSSH and Qualys advisories suggested setting `LoginGraceTime 0` in `sshd_config`, which blocks the exploit at the cost of making sshd easier to tie up with idle connections.

---

## 7. Aditya's Next CVE Morning

A few months later another CVE hit the news, this time in a widely used library. Aditya followed a written routine instead of reacting to the headline.

1. **Read the record** from the CVE API and note the affected range, CWE and CVSS vector.
2. **Check exposure** in the asset inventory and container image scans to see which services ship the library.
3. **Read the distro trackers** for Ubuntu and Red Hat to get exact fixed package versions per release.
4. **Compare installed versions** across all 64 servers with a script, not by eye.
5. **Check EPSS and KEV** to decide whether this is today's work or this week's.
6. **Reply to the manager** with counts: affected, already patched, not affected, and the plan.

The whole answer took 25 minutes. Only 9 servers needed a package update, which went out that afternoon in a normal rolling patch. Nobody compiled anything from source.

---

## 8. Common Myths and Mistakes

**✅ Pros**

- Reality: a CVE ID is just a name; severity comes from CVSS and your context.
- Reality: distros backport fixes, so the upstream version string may not change.
- Reality: many CVEs never see a real attack; KEV and EPSS show which ones do.
- Reality: plenty of real bugs never get a CVE, so a clean scan is not proof of safety.

**❌ Cons**

- Myth: having a CVE means the bug is critical.
- Myth: if ssh -V shows an old version, the server is vulnerable.
- Myth: every critical CVE is being exploited right now.
- Myth: if a library has no CVEs, it has no security bugs.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Trusting the headline | Wrong severity and wrong affected versions | Read the CVE record and vendor advisory |
| Comparing upstream version numbers | Patched servers look vulnerable | Compare the full distro package version |
| Compiling from source to get a fix | Unmanaged software that never gets updates | Use the distro package or a vendor mitigation |
| Looking only at the score | A remote no login bug waits behind local ones | Read the vector: AV, PR and UI first |
| Using NVD as the only source | Missing or late scores during backlogs | Also check the CNA, distro and vendor data |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a CVE? | A unique public ID for one disclosed vulnerability, run by the CVE Program |
| Who assigns CVE IDs? | CNAs, such as vendors, open source projects and coordinators |
| CVE vs CVSS vs CWE? | Identifier, severity score, weakness category |
| Decode AV:N/AC:L/PR:N/UI:N | Remote, easy, no login, no user action, so very urgent |
| Why can a patched server still show the old version? | Distro backports keep the upstream version and bump the package release |

#### A weak answer and a strong one

> A CVE is a critical vulnerability in software, and you fix it by upgrading to the latest version.

> A CVE is a unique ID for a publicly disclosed vulnerability, assigned by a CNA such as Red Hat or GitHub. It is not a severity; that comes from the CVSS vector, which I read for attack vector, privileges and user interaction. To check exposure I compare the installed distro package version with the vendor advisory, because Ubuntu and RHEL backport fixes. With regreSSHion that showed our 20.04 servers were never affected.

The strong answer separates the ID from the score, reads the vector and shows real knowledge of backports.

---

## 10. Try This Today

This takes about 20 minutes, needs only a terminal with curl and jq, and costs nothing.

- **Read a record:** run the CVE API command from section 3 for CVE-2024-6387, then for CVE-2021-44228 (Log4Shell).
- **Decode the vectors:** write down what each CVSS metric means for both, and explain why one is 10.0 and the other 8.1.
- **Check a distro:** open the Ubuntu CVE tracker page for CVE-2024-6387 and note the fixed version for each release.
- **Check your machine:** in WSL, a VM or a free tier Ubuntu instance, run `dpkg-query -W -f='${Version}\n' openssh-server` and decide whether it is patched.

---

## 11. Key Takeaways

- A CVE is a unique public ID for one disclosed vulnerability, assigned by a CNA and stored as a JSON record.
- The record gives the description, affected versions, CWE, CVSS and references; NVD and others enrich it.
- Read the CVSS vector, not just the number: AV, AC, PR and UI tell you how reachable the flaw is.
- Distros backport fixes, so compare full package versions with the vendor advisory, not upstream version strings.
- CVSS is severity, not risk; add your exposure, EPSS and CISA KEV before deciding how fast to act.
- Next up is **Infrastructure as Code Security**, which shows how to catch insecure Terraform, CloudFormation and Kubernetes configs before they reach the cloud.
