# Secure SDLC

*Security (DevSecOps) › DevSecOps Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-secure-sdlc

Mira led the platform team at a payroll SaaS company in Mumbai with 85 engineers. A private bank wanted to use their product to pay salaries to about 40,000 of its staff, a contract worth ₹2.6 crore a year. Before signing, the bank's vendor risk team sent a 212 question assessment. Question 47 read: *Describe your secure software development life cycle and attach evidence for your last three production releases.*

Mira's team did have some security. A few repositories ran a dependency scanner. Some squads did code reviews, some did not. There had been one pen test, eighteen months earlier. But nothing was written down as a process, nobody had threat modelled anything, and the only evidence was scattered across Slack threads and CI logs that had already expired. Collecting proof took four engineers almost six weeks, and the bank still gave only a conditional approval, with 90 days to fix the gaps.

The bank was not asking for a new tool. It was asking whether security was part of how the company builds software, every time, and whether it could prove it. That is what a secure software development life cycle, or secure SDLC, is about.

![Map of this topic. A black header node reads Secure SDLC and points to six parts. Security in every phase, requirements to operate. Evidence from pipelines, reports, SBOM and reviews. Threat modelling, STRIDE on one feature. Mira's bank deal, 2.6 crore rupees on hold. Vulnerability response, triage, SLA and root cause. Interview questions, what they really ask.](../images/security-devsecops-secure-sdlc/1796026331846-749228921.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Secure SDLC Is

> 💡 **In one line**
> 
> A secure SDLC is a software development life cycle where every phase, from requirements and design to build, test, release and operations, has defined security activities, owners and evidence, so that security is built in by process rather than added at the end.

Every team already has an SDLC, even if nobody calls it that. A secure SDLC adds a small, defined security activity to each phase and keeps a record that it happened.

- **Defined:** the activities are written down, for example "every new external API gets a threat model".
- **Owned:** each activity has a role responsible for it, not "the security team will look at it someday".
- **Evidenced:** each activity leaves proof: a reviewed pull request, a scan report, a threat model document.
- **Improved:** lessons from incidents and vulnerabilities flow back into requirements and rules.

How does this relate to DevSecOps? A secure SDLC describes *what* security work should happen in each phase. DevSecOps is *how* fast moving teams do that work, mostly through automation in pipelines. They fit together; they do not compete.

---

## 2. Security in Every Phase

![The six phases of a secure SDLC in two rows. First row, left to right: Requirements, with ASVS and abuse cases. Design, with a threat model using STRIDE, highlighted in yellow. Build, with code review, SAST and secrets scanning. Second row, left to right: Verify, with SCA, DAST and pen tests. Release, with an SBOM and sign off. And a black final node, Operate, with monitoring, patching and incident response.](../images/security-devsecops-secure-sdlc/1796026336083-774071197.png)

*Each phase has its own security activity. Design is highlighted because it is the phase teams most often skip.*

| Phase | Security activity | Evidence it leaves |
|---|---|---|
| Requirements | Security requirements and abuse cases for the feature | Requirement IDs in the ticket |
| Design | Threat model for new data flows and integrations | A short threat model document or diagram |
| Build | Code review, SAST, secrets and dependency scans | Approved pull request and CI results |
| Verify | DAST on staging, periodic pen tests | Scan reports and pen test findings |
| Release | SBOM, final checks, approval for risky changes | SBOM file and release record |
| Operate | Monitoring, patching, vulnerability response | Alerts, patch records, tickets closed within SLA |

Build, verify and release work is mostly automated. Requirements and design need people, but only for risky changes like new data flows or new external integrations.

---

## 3. Requirements and Design: Threat Modelling

Security requirements turn vague worries into checkable statements. The OWASP Application Security Verification Standard (ASVS) gives a large catalogue of requirements in three levels, and teams usually pick the ones that fit each feature. Here is what Mira's team wrote for a new bulk salary upload feature.

```plaintext
SEC-01  Only users with the payroll_admin role can upload salary files.
SEC-02  Uploads accept CSV only, up to 5 MB, and rows are validated before saving.
SEC-03  Every upload is logged with user, time, file hash and row count.
SEC-04  Account numbers are encrypted at rest and masked in the UI.
SEC-05  A second approver must confirm any batch above 10 lakh rupees.
```

*Security requirements in the feature ticket. Each one becomes a test case.*

A threat model asks four simple questions: what are we building, what can go wrong, what are we going to do about it, and did we do a good job. **STRIDE** is a popular checklist for the second question. Mira's team spent 45 minutes on the salary upload flow.

| STRIDE threat | What it means | Example on salary upload | Control |
|---|---|---|---|
| Spoofing | Pretending to be someone else | Stolen session used to upload a file | MFA for admins, short sessions |
| Tampering | Changing data or code | Account number edited after approval | File hash stored and checked at payout |
| Repudiation | Denying an action | Admin says they never uploaded it | Audit log with user and file hash |
| Information disclosure | Data leaking out | Salary CSV left in a public bucket | Private bucket, encryption, short lived links |
| Denial of service | Making it unavailable | 500 MB file stalls the parser | Size limit and async processing |
| Elevation of privilege | Getting more rights than allowed | Viewer role calls the upload API | Role check on the server, not the UI |

Free tools like OWASP Threat Dragon help draw the data flow, but a whiteboard photo plus this table, linked from the ticket, is already good evidence. The key is doing it for risky changes, not for every button colour.

---

## 4. Build, Verify and Release: Evidence From the Pipeline

In the build phase, two things matter most: every change is reviewed by the right people, and nobody can merge around the checks. A `CODEOWNERS` file routes reviews automatically.

```plaintext
/infra/               @payroll-co/platform
/app/payouts/         @payroll-co/payments @payroll-co/appsec
/.github/workflows/   @payroll-co/platform @payroll-co/appsec
```

*.github/CODEOWNERS. Changes to payouts and pipelines always need an AppSec reviewer.*

Branch protection then makes the reviews and checks mandatory on `main`. Mira applied the same settings to every repository with the GitHub CLI. Repository rulesets can do the same job across many repositories at once.

```json
{
  "required_status_checks": { "strict": true, "contexts": ["sast", "dependencies"] },
  "enforce_admins": true,
  "required_pull_request_reviews": {
    "required_approving_review_count": 1,
    "require_code_owner_reviews": true,
    "dismiss_stale_reviews": true
  },
  "restrictions": null
}
```

*protection.json*

```bash
gh api --method PUT repos/payroll-co/payroll-api/branches/main/protection --input protection.json
```

*enforce_admins means even repository admins cannot skip the rules.*

For verify and release, the pipeline should not only pass or fail. It should keep the reports. This workflow runs on every merge to `main` and stores the evidence the bank asked for.

```yaml
name: evidence
on:
  push:
    branches: [main]
permissions:
  contents: read
jobs:
  evidence:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - name: SAST report
        run: >-
          docker run --rm -v "$PWD:/src" -w /src semgrep/semgrep:1.97.0
          semgrep scan --config p/default --sarif --output semgrep.sarif
      - name: Dependency report
        run: >-
          docker run --rm -v "$PWD:/src" aquasec/trivy:0.57.0
          fs --scanners vuln --format sarif --output /src/trivy.sarif /src
      - name: SBOM
        run: >-
          docker run --rm -v "$PWD:/src" anchore/syft:v1.18.1
          dir:/src -o cyclonedx-json=/src/sbom.cdx.json
      - uses: actions/upload-artifact@v4
        with:
          name: security-evidence-${{ github.sha }}
          path: |
            semgrep.sarif
            trivy.sarif
            sbom.cdx.json
          retention-days: 90
```

*.github/workflows/evidence.yml*

- **SARIF:** a standard JSON format for scan results that GitHub, IDEs and many dashboards can read.
- **SBOM:** a software bill of materials, the list of every component and version in the release, here in CycloneDX format.
- **Artifact name with the commit SHA:** ties each set of reports to exactly one version of the code.
- **retention-days:** keeps artifacts for 90 days. Audits often look back further, so copy evidence to long term storage too.

> **Note**
> 
> Evidence that expires is not evidence. Mira's team copies each release's reports to an S3 bucket with versioning and Object Lock, so a year later they can still show exactly what was checked.

---

## 5. Operate: Responding to Vulnerabilities

The life cycle does not end at release. New vulnerabilities are found in old code and in libraries every week. A secure SDLC defines how they are handled.

![Vulnerability response loop from top to bottom. A report arrives from a scanner, a CVE or a researcher. Triage, in yellow, sets severity, owner and due date. Fix in a pull request within the SLA. Release and verify, where a rescan shows it gone. Root cause, in black, leads to a new rule or requirement. An arrow labelled prevents repeats goes from root cause back to the first step.](../images/security-devsecops-secure-sdlc/1796026337593-800129021.png)

*Every vulnerability should end with a fix and a lesson that stops the same kind of bug coming back.*

| Severity | A common fix target | Who is told |
|---|---|---|
| Critical | Within 7 days, sooner if exploited in the wild | Squad lead, security lead, CTO |
| High | Within 30 days | Squad lead and security lead |
| Medium | Within 90 days | Squad backlog |
| Low | Next planned maintenance | Squad backlog |

These numbers are a starting point, not a law. PCI DSS v4.0, for example, expects critical security patches within one month of release. Whatever you choose, write it down and track it.

Outsiders also need a way to report problems. A `security.txt` file, defined in RFC 9116, tells researchers where to write, so reports reach the security team instead of a sales inbox.

```plaintext
Contact: mailto:security@payroll.example
Expires: 2027-11-30T00:00:00.000Z
Policy: https://payroll.example/security-policy
Preferred-Languages: en, hi
```

*Served at https://payroll.example/.well-known/security.txt. Contact and Expires are the required fields.*

---

## 6. Frameworks You Will Hear About

Recognise these names; you will hear them in interviews and audits.

| Framework | Who publishes it | What it gives you |
|---|---|---|
| NIST SSDF (SP 800-218) | US National Institute of Standards and Technology | Practices in four groups: prepare the organisation, protect the software, produce well secured software, respond to vulnerabilities |
| OWASP SAMM | OWASP | A maturity model across governance, design, implementation, verification and operations |
| OWASP ASVS | OWASP | Detailed, testable application security requirements in three levels |
| Microsoft SDL | Microsoft | The practices Microsoft uses, such as threat modelling and security testing |
| ISO/IEC 27001:2022 | ISO and IEC | An information security standard; Annex A control 8.25 covers a secure development life cycle |
| PCI DSS v4.0 | PCI Security Standards Council | Requirement 6 covers secure development for systems that handle card data |

A practical approach is to use SAMM or SSDF to see where you stand, ASVS for concrete requirements, and the pipeline to produce proof. That combination answers most bank and enterprise questionnaires.

---

## 7. Mira's Assessment, Replayed Properly

Within the 90 days, Mira's team put the following in place, one squad at a time.

1. **Write a two page policy:** the six phases, the activity in each, the owner and where the evidence lives.
2. **Add security requirements to the ticket template:** a short ASVS based checklist for features that touch money or personal data.
3. **Threat model risky changes:** a 45 minute STRIDE session, with the table linked from the ticket.
4. **Enforce the build phase:** CODEOWNERS, required reviews and required scan checks on every repository.
5. **Keep the evidence:** the evidence workflow on every merge, with copies in locked S3 storage.
6. **Run vulnerability response:** written SLAs, a weekly triage meeting and security.txt on the public site.

> 💡 **What changed**
> 
> A year later the bank sent its annual review with the same question 47. Mira answered it in two days with links: the policy, three threat models, the pull requests with code owner approvals, and the SBOM and scan reports for the last three releases, each tied to a commit. The bank renewed the contract and asked to use the evidence workflow as an example for its other vendors.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing a 60 page policy nobody reads | Teams ignore it and nothing changes | Keep it short and tie each rule to a pipeline step |
| Threat modelling every small change | People burn out and stop doing it | Threat model new data flows and integrations only |
| Keeping evidence only in CI logs | Logs expire before the audit | Store reports per release in long term storage |
| Branch protection without enforce_admins | Admins merge around the checks under pressure | Apply rules to everyone, with a recorded break glass path |
| No written fix targets for vulnerabilities | Critical issues sit for months | Set SLAs by severity and track them weekly |
| No way for outsiders to report issues | Researchers give up or go public | Publish security.txt and answer within days |

---

## 9. Common Myths

**✅ Pros**

- Reality: a secure SDLC can be light; small teams can run it with a short policy and a few automated checks.
- Reality: most activities are automated in pipelines, so delivery speed stays high.
- Reality: a pen test is one activity in the verify phase, not the whole life cycle.
- Reality: auditors want proof that activities happened, which pipelines can produce for free.

**❌ Cons**

- Myth: a secure SDLC is only for big banks and government projects.
- Myth: a secure SDLC means going back to slow, waterfall releases.
- Myth: one yearly pen test means the SDLC is secure.
- Myth: a well written policy document is enough for an audit.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a secure SDLC? | Security activities, owners and evidence in every phase, from requirements to operations |
| How does it relate to DevSecOps? | SDLC defines what to do in each phase; DevSecOps automates it at speed |
| What is threat modelling? | Four questions, STRIDE as a checklist, done for risky changes |
| How do you prove your SDLC to an auditor? | Policy, threat models, reviewed PRs, stored scan reports and SBOMs per release |
| How do you handle a new critical CVE? | Triage, owner, SLA, fix in a PR, verify with a rescan, root cause |

#### A weak answer and a strong one

> Secure SDLC means we do security testing before release and fix the bugs we find.

> A secure SDLC gives every phase a security activity with an owner and evidence: requirements from ASVS, a STRIDE threat model for risky changes, code owner reviews and scans enforced by branch protection, DAST and pen tests in verify, an SBOM at release, and SLAs for vulnerabilities in operations. We automate most of it in the pipeline and store the reports per release. That let my last team answer a bank's vendor assessment in two days instead of six weeks.

The strong answer covers every phase and shows how proof is produced.

---

## 11. Try This Today

This needs only a free GitHub account and about 30 minutes.

- **Step 1:** pick one feature in a personal project, such as a login or file upload, and write five security requirements for it, like SEC-01 to SEC-05 above.
- **Step 2:** run a STRIDE review on that feature and fill in the six row table with one threat and one control each.
- **Step 3:** add a CODEOWNERS file and turn on branch protection for main with one required review and one required check.
- **Step 4:** add the evidence workflow from section 4, merge a change and download the artifact. Open sbom.cdx.json and find one library and its version.

---

## 12. Key Takeaways

- A secure SDLC gives every phase of development a defined security activity, an owner and evidence.
- Requirements and threat modelling need people; build, verify and release checks are mostly automated.
- Branch protection with code owners and required checks makes the build phase enforceable.
- Store scan reports and SBOMs per release, because evidence that expires cannot be shown to an auditor.
- Vulnerability response needs written SLAs, triage and root cause, and a security.txt for outside reporters.
- Next up is **CIA Triad**, which explains confidentiality, integrity and availability, the three goals behind every security control in this course.
