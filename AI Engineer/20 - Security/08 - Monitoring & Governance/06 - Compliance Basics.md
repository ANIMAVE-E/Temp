# Compliance Basics

*AI Engineer › Security › Monitoring & Governance* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/security/compliance-basics

Multi-Tenant Security covered in the previous lesson was one technical control. This is the last lesson of the Security sub course and it covers Compliance Basics. Compliance means showing with evidence that your system meets the laws and standards that apply to it. Strong security helps but it is not the same thing. An auditor or regulator asks you to prove it.

![Every technical security practice covered throughout this entire course combined together compliance basics confirming that combination actually meets real legal and regulatory requirements genuine demonstrable proof that the system meets its real-world legal obligations](../images/compliance-basics/1785997567891-930096322.png)

*Compliance connects the technical controls you built to the laws and standards they must satisfy and keeps the evidence.*

---

## 1. Introduction

### 1.1 What is it?

Compliance is the work of finding which rules apply to your product and mapping each rule to concrete controls and collecting evidence that those controls work. Rules come from laws such as India's Digital Personal Data Protection Act 2023 and the EU GDPR. They also come from sector regulators such as RBI and CERT-In and from standards that customers ask for such as SOC 2 and ISO 27001.

### 1.2 Why does it exist?

Laws describe outcomes such as reasonable security safeguards or erase data when it is no longer needed. They do not say use AES-256 or delete chat logs after 30 days. Compliance exists to turn those outcomes into specific engineering decisions and to keep proof. Without it a team may be secure in practice yet fail an audit or lose an enterprise deal because it cannot show what it does.

### 1.3 Why should you learn it?

AI products handle a lot of personal data in prompts uploads and logs and they increasingly face AI specific rules such as the EU AI Act. Enterprise customers in India and abroad ask for SOC 2 or ISO 27001 reports before they sign. As an AI engineer you will be asked questions such as where is this data stored and how long do we keep prompts and can we delete a user's data from the vector store. This lesson gives you the vocabulary and habits to answer them.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a restaurant kitchen. It may be spotless but the FSSAI inspector still asks for the licence and the cleaning log and the pest control certificate and the temperature records of the fridge. If those papers are missing the kitchen fails even if it is clean.
> 
> Your encryption and access control are the clean kitchen. The policies logs and test records are the papers.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Picture a typical case. A Bengaluru SaaS startup selling an AI support bot to a large bank is asked for a SOC 2 Type II report and answers to a long security questionnaire. Its engineering is solid. It encrypts data and uses RBAC and isolates tenants. It still cannot answer basic questions such as how long are chat logs kept and who reviewed access last quarter and where is the breach response plan. The deal stalls until the team writes policies and sets up evidence collection and completes an audit period. This pattern is very common for young B2B companies.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Every earlier lesson built a control. Compliance is needed to show which rule each control satisfies and to prove that the control keeps working over time. It also finds gaps that pure security work misses such as retention limits and data subject rights and breach reporting deadlines.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Regulation | A legal rule such as DPDP Act 2023 or GDPR that can carry penalties |
| Standard or framework | A voluntary set of controls such as SOC 2 or ISO 27001 that customers often require |
| Control | A specific safeguard such as encryption at rest or quarterly access review |
| Evidence | Proof that a control operates such as config screenshots logs tickets or test results |
| Data Fiduciary | DPDP term for the organisation that decides why and how personal data is processed |
| Data Principal | DPDP term for the person the personal data belongs to |
| Retention period | How long a type of data may be kept before it must be deleted |
| SOC 2 Type I and Type II | Type I checks that controls are designed well at a point in time. Type II checks they worked over a period such as 6 to 12 months |

### 3.2 Fundamental principles

Four principles make compliance manageable. Know your data by keeping an inventory of what personal data you hold and why and where. Map each requirement to controls once and reuse those controls across frameworks because GDPR DPDP SOC 2 and ISO 27001 overlap heavily. Collect evidence automatically wherever possible. Review regularly because laws and systems both change.

![Multi-Tenant Security covered in the previous lesson being one specific technical isolation practice compared with Compliance Basics confirming every technical practice together actually satisfies legal requirements](../images/compliance-basics/1785997569880-699853626.png)

*This comparison shows exactly how compliance basics ties together every individual practice covered in this course into a formal legal confirmation.*

### 3.3 Important components

- **Data inventory.** Every personal data field with its purpose retention period and storage region.
- **Control catalogue.** The list of controls such as encryption access reviews logging and incident response.
- **Requirement mapping.** Which control satisfies which clause of which law or framework.
- **Evidence store.** Automated checks and logs and tickets that prove each control works.
- **Policies and owners.** Written policies with a named owner and a review date.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - List the laws and frameworks that apply based on where users are and what data you hold and what customers demand.
> - Build a data inventory with purpose retention and region for each personal data field.
> - Map each requirement to one or more technical or process controls.
> - Automate checks that collect evidence for each control and flag failures.
> - Fix gaps and review the whole map at least yearly or when a law or the system changes.

### 4.2 Internal processing

Most requirements share a few themes. Protect data through encryption and access control. Collect only what you need and keep it only as long as needed. Let people access correct and erase their data. Detect and report breaches on time. Keep records that prove all of this. A good control catalogue covers each theme once so one encryption control can satisfy DPDP GDPR SOC 2 and ISO 27001 together.

![A real legal or regulatory requirement applies to how a system handles real data compliance review checking whether existing technical practices actually satisfy that requirement checking if encryption access control and every other practice covered actually meet the real requirement the system genuinely demonstrably meeting its real legal obligation if yes a compliance gap getting identified needing real technical or process changes if no](../images/compliance-basics/1785997572082-806390712.png)

*This flow is exactly the practical process behind formally confirming that technical practices genuinely satisfy real legal obligations.*

### 4.3 Data flow

Information flows from systems to evidence. Cloud configs and database settings and logs and tickets feed automated checks. Results land in an evidence store mapped to controls. Auditors and customer security teams read reports built from that store. Gaps flow back to engineering as tickets with owners and deadlines.

![Why compliance basics matter as this entire course's final closing topic including strong technical security alone not automatically satisfying a real legal requirement tying every technical practice covered throughout this course to genuine real-world obligations and completing this entire security category from authentication through legal compliance](../images/compliance-basics/1785997573961-553858035.png)

*Compliance pays off when controls are mapped once to many rules and evidence is collected continuously.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In practice a compliance platform or a simple internal repository holds the control catalogue. Integrations pull evidence from cloud accounts and identity providers and code repositories and ticketing tools. Each control shows pass or fail with the latest evidence. Before an audit the team exports reports for the auditor instead of collecting screenshots by hand.

![Every technical security practice covered throughout this course getting reviewed together compliance requirements getting mapped against those existing technical practices genuine alignment getting documented as demonstrable real compliance evidence any real gap triggering concrete technical or process improvement before it becomes a real problem](../images/compliance-basics/1785997575653-554139949.png)

*This end-to-end view is exactly how compliance basics formally confirms and documents that every earlier practice genuinely satisfies real legal obligations.*

### 5.2 Component interaction

- Multi-Tenant Security in the previous lesson is a key control for customer contracts and SOC 2.
- Encryption at Rest and Encryption in Transit in Module 4 satisfy the security safeguard clauses of most laws.
- Security Monitoring and Audit Trails provide the logs and alerts that breach reporting rules depend on.
- PII Protection in AI Safety & Evaluation covers handling personal data inside prompts and model outputs.

### 5.3 Scalability considerations

Because frameworks overlap a well designed control catalogue scales across new requirements. Adding ISO 27001 after SOC 2 may need only a few new controls. Automated evidence keeps the work steady as the company grows instead of a stressful rush before each audit.

### 5.4 Where it fits in production

Compliance is continuous. Checks run daily against live systems. Access reviews happen quarterly. Policies get reviewed yearly. External audits such as a SOC 2 Type II cover a period of months so controls must work the whole time and not only during audit week.

---

## 6. Examples

### 6.1 Beginner example

Start with a data inventory. The script below lists personal data fields with purpose retention and storage region and flags gaps. The allowed regions here come from your own policy and customer contracts. DPDP itself allows transfers abroad except to countries the government restricts while sector rules such as RBI's payment data storage rule are stricter.

```python
DATA_INVENTORY = [
    {"field": "email", "purpose": "login and receipts", "retention_days": 1095, "region": "ap-south-1"},
    {"field": "phone", "purpose": "OTP login", "retention_days": 1095, "region": "ap-south-1"},
    {"field": "chat_prompts", "purpose": "answer user questions", "retention_days": 30, "region": "ap-south-1"},
    {"field": "date_of_birth", "purpose": None, "retention_days": None, "region": "us-east-1"},
]

ALLOWED_REGIONS = {"ap-south-1", "ap-south-2"}


def review(inventory):
    for item in inventory:
        problems = []
        if not item["purpose"]:
            problems.append("no stated purpose")
        if item["retention_days"] is None:
            problems.append("no retention period")
        if item["region"] not in ALLOWED_REGIONS:
            problems.append(f"stored in {item['region']} outside allowed regions")
        status = "OK" if not problems else "GAP: " + "; ".join(problems)
        print(f"{item['field']:<14} {status}")


review(DATA_INVENTORY)
```

Running it prints this output.

```text
email          OK
phone          OK
chat_prompts   OK
date_of_birth  GAP: no stated purpose; no retention period; stored in us-east-1 outside allowed regions
```

### 6.2 Intermediate example

Retention must be enforced in code and not only written in a policy. This job deletes chat logs older than the 30 day retention period and records an evidence row each time it runs. An auditor can then see that deletion actually happens.

```python
import sqlite3
from datetime import date, timedelta

RETENTION_DAYS = 30
TODAY = date(2026, 11, 30)

conn = sqlite3.connect(":memory:")
conn.execute("CREATE TABLE chat_logs (id INTEGER, user_id TEXT, created DATE)")
conn.executemany(
    "INSERT INTO chat_logs VALUES (?, ?, ?)",
    [(1, "u1", "2026-09-15"), (2, "u2", "2026-10-25"), (3, "u1", "2026-11-20")],
)
conn.execute("CREATE TABLE retention_evidence (run_date DATE, table_name TEXT, cutoff DATE, rows_deleted INTEGER)")

cutoff = TODAY - timedelta(days=RETENTION_DAYS)
deleted = conn.execute("DELETE FROM chat_logs WHERE created < ?", (cutoff.isoformat(),)).rowcount
conn.execute(
    "INSERT INTO retention_evidence VALUES (?, ?, ?, ?)",
    (TODAY.isoformat(), "chat_logs", cutoff.isoformat(), deleted),
)

print("Remaining chat log ids:", [r[0] for r in conn.execute("SELECT id FROM chat_logs")])
print("Evidence row:", conn.execute("SELECT * FROM retention_evidence").fetchone())
```

Running it prints this output. Rows 1 and 2 are older than the cutoff so they are deleted.

```text
Remaining chat log ids: [3]
Evidence row: ('2026-11-30', 'chat_logs', '2026-10-31', 2)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In 2023 Meta was fined 1.2 billion euros by the Irish Data Protection Commission under GDPR for transferring EU users' Facebook data to the United States without adequate safeguards. Meta had heavy security investment. The issue was a legal requirement about where data goes and under what terms. It is a reminder that compliance covers data location and legal basis and not only hacking risk.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below is a small compliance as code checker. Each control has a check against the system state and a list of requirements it satisfies across DPDP GDPR SOC 2 and the CERT-In directions. It prints a summary per framework with the gaps.

```python
CONTROLS = {
    "encrypt_at_rest": {
        "maps_to": [("DPDP", "s8(5)"), ("GDPR", "Art 32"), ("SOC 2", "CC6.1")],
        "check": lambda s: s["db_encrypted"] and s["backups_encrypted"],
    },
    "encrypt_in_transit": {
        "maps_to": [("DPDP", "s8(5)"), ("GDPR", "Art 32"), ("SOC 2", "CC6.7")],
        "check": lambda s: s["min_tls"] >= 1.2,
    },
    "security_log_retention": {
        "maps_to": [("CERT-In", "2022 directions"), ("SOC 2", "CC7.2")],
        "check": lambda s: s["log_retention_days"] >= 180,
    },
    "breach_runbook": {
        "maps_to": [("DPDP", "s8(6)"), ("GDPR", "Art 33"), ("CERT-In", "2022 directions")],
        "check": lambda s: s["breach_runbook_tested"],
    },
    "erasure_on_request": {
        "maps_to": [("DPDP", "s12"), ("GDPR", "Art 17")],
        "check": lambda s: s["erasure_api"] and s["erasure_covers_vector_store"],
    },
}

SYSTEM_STATE = {
    "db_encrypted": True,
    "backups_encrypted": True,
    "min_tls": 1.2,
    "log_retention_days": 90,
    "breach_runbook_tested": True,
    "erasure_api": True,
    "erasure_covers_vector_store": False,
}


def assess(controls, state):
    report = {}
    for name, control in controls.items():
        passed = control["check"](state)
        for framework, ref in control["maps_to"]:
            report.setdefault(framework, []).append((name, ref, passed))
    return report


if __name__ == "__main__":
    for framework, rows in assess(CONTROLS, SYSTEM_STATE).items():
        gaps = [f"{name} ({ref})" for name, ref, ok in rows if not ok]
        line = f"{framework:<8} {len(rows) - len(gaps)}/{len(rows)} controls passing"
        if gaps:
            line += " | gaps: " + ", ".join(gaps)
        print(line)
```

Running the file prints this output.

```text
DPDP     3/4 controls passing | gaps: erasure_on_request (s12)
GDPR     3/4 controls passing | gaps: erasure_on_request (Art 17)
SOC 2    2/3 controls passing | gaps: security_log_retention (CC7.2)
CERT-In  1/2 controls passing | gaps: security_log_retention (2022 directions)
```

### 7.2 Code explanation

- CONTROLS maps each control to framework clauses. One encryption control covers DPDP section 8(5) and GDPR Article 32 and a SOC 2 criterion together.
- SYSTEM_STATE stands in for facts that real tools pull from cloud configs databases and runbooks.
- Log retention fails because 90 days is below the 180 days in the CERT-In 2022 directions. The same control is mapped to SOC 2 CC7.2 because auditors check that your stated log retention is met.
- Erasure fails because deleting a user from the main database is not enough. Their chunks and embeddings in the vector store must go too. This is an AI specific gap that many teams miss.
- The clause references are short labels for illustration. A real mapping should be reviewed with a legal or compliance expert.

### 7.3 Best coding practices

- Keep the control catalogue and mapping in version control so changes are reviewed.
- Prefer automated evidence over screenshots.
- Give every control an owner and every policy a review date.
- Include vector stores model logs and fine-tuning datasets in your data inventory.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- **Vanta** **Drata** and **Sprinto** automate evidence collection for SOC 2 and ISO 27001. Sprinto is an Indian company.
- **AWS Config** **Azure Policy** and **Google Cloud Security Command Center** check cloud settings against rules.
- **Prowler** is an open source tool that checks AWS and other clouds against CIS and compliance benchmarks.
- **Open Policy Agent** can enforce policies as code in CI and Kubernetes.

### 8.2 Frameworks

Key frameworks are SOC 2 based on the AICPA Trust Services Criteria and ISO/IEC 27001 for information security management. ISO/IEC 42001 published in 2023 is a management system standard for AI. The NIST AI Risk Management Framework is a voluntary US guide for AI risks. PCI DSS applies when you handle card data.

### 8.3 Tools

Key laws for Indian AI engineers are the DPDP Act 2023 with its rules notified in 2025 and phased in over time. The CERT-In directions of April 2022 require reporting listed cyber incidents within 6 hours and keeping ICT logs for 180 days in India. RBI rules require payment system data to be stored in India. For EU users GDPR applies and the EU AI Act adds duties for certain AI systems in phases from 2025 onward.

### 8.4 When to use each

Use the laws to decide what you must do. Use SOC 2 or ISO 27001 when customers ask for an independent report. Use ISO 42001 or the NIST AI RMF to structure AI specific governance. Use automation platforms once the number of controls makes spreadsheets painful.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Unlocks enterprise sales that require audit reports.
- Reduces legal risk and the chance of large penalties.
- Finds gaps such as retention and erasure that security work alone misses.
- One control catalogue serves many frameworks.

### 9.2 Drawbacks

- Takes ongoing time for policies reviews and audits.
- Laws differ by country and change often so expert help is needed.
- Passing an audit does not mean you cannot be breached.
- Paperwork can become the goal if teams do not keep controls tied to real systems.

### 9.3 Trade-offs

The trade-off is effort now against risk and lost deals later. Startups often begin with the laws that apply and a small control set. They add SOC 2 or ISO 27001 when customers ask. Automating evidence early keeps the effort from growing with every audit.

### 9.4 Common mistakes

- Treating compliance as a one time project before an audit.
- Writing policies that the system does not actually follow such as a 30 day retention policy with no deletion job.
- Forgetting AI data stores such as vector indexes prompt logs and training sets.
- Copying another company's policies without adapting them.
- Assuming encryption alone makes you compliant.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is a single control catalogue mapped to every applicable framework plus automated evidence plus a yearly risk assessment. Teams also keep a record of processing activities and a tested incident response plan with the reporting deadlines of each law. For example 6 hours for CERT-In and 72 hours for GDPR notice to the supervisory authority.

### 10.2 Optimization techniques

Reuse controls across frameworks instead of building separate programs. Automate the checks that change often such as encryption settings and MFA coverage. Keep humans for judgement work such as risk assessment and legal interpretation.

### 10.3 Performance recommendations

Run automated compliance checks on a schedule rather than on every request. Store evidence efficiently and keep it for the period your auditors and laws require.

---

## 11. Real Company Usage

### 11.1 India DPDP Act 2023

The Digital Personal Data Protection Act 2023 sets duties for Data Fiduciaries such as reasonable security safeguards breach intimation and erasure when the purpose is served. Penalties for failing to take reasonable security safeguards can reach 250 crore rupees.

### 11.2 CERT-In directions 2022

CERT-In's April 2022 directions require organisations to report listed cyber incidents within 6 hours of noticing them and to keep ICT system logs for a rolling 180 days within India.

### 11.3 GDPR and the Meta fine

GDPR allows fines up to 4 percent of global annual turnover. In 2023 Meta received a record 1.2 billion euro fine over EU to US data transfers.

### 11.4 SOC 2

SOC 2 reports are issued by independent auditors against the AICPA Trust Services Criteria. Most enterprise buyers of SaaS and AI tools ask vendors for a recent SOC 2 Type II report.

### 11.5 ISO/IEC 27001 and 42001

ISO/IEC 27001 certifies an information security management system. ISO/IEC 42001 published in December 2023 adds an AI management system standard and several AI providers have already announced certification against it.

### 11.6 EU AI Act

The EU AI Act entered into force in August 2024. Bans on certain practices applied from February 2025 and duties for general purpose AI models from August 2025 with other obligations following later. Indian companies serving EU users may fall under it.

### 11.7 Production architecture

A typical production setup keeps a data inventory and control catalogue in version control. Automated checks pull evidence from cloud accounts identity providers and databases. Retention and erasure jobs run on schedules and record evidence. An incident runbook encodes each reporting deadline. A compliance owner reviews the map yearly with legal input.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small compliance map for an AI chat product used by Indian and EU customers.

### 12.2 Step-by-step implementation

1. Write a data inventory for the product including prompts embeddings and logs using the script from section 6.1.
2. List which of DPDP CERT-In GDPR and SOC 2 apply and why.
3. Extend the checker from section 7 with two new controls such as MFA for admins and quarterly access review.
4. Add the retention job from section 6.2 for chat logs and an erasure function that also deletes the user's vectors.
5. Write a one page breach runbook with the 6 hour and 72 hour deadlines.

### 12.3 Production-ready approach

A production-ready approach keeps the inventory and control mapping current and collects evidence automatically. It enforces retention and erasure in code across every data store including AI stores. It tests the incident runbook and gets legal review of the mapping.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a deletion that removes the user row but leaves their data in backups logs caches vector indexes or analytics exports. Track every copy in the data inventory and delete or expire each one.

### 13.2 Debugging techniques

When an audit finds a gap trace it to the control and then to the system. Ask whether the control was missing or existed without evidence or existed and failed. Each needs a different fix.

### 13.3 Monitoring

Monitor control status continuously. Alert when a check fails such as an unencrypted new bucket or a log retention setting below policy.

### 13.4 Logging

Keep evidence with timestamps and owners. Keep audit logs of who accessed personal data. Many requests from customers and regulators come down to showing these records.

### 13.5 Security

Compliance and security support each other. Every earlier lesson in this sub course from JWT and RBAC to Supply Chain Security and Multi-Tenant Security is a control you can map to requirements.

### 13.6 Cost optimization

Automating evidence early is cheaper than preparing manually for each audit. Reusing one control set across frameworks avoids paying for the same work many times.

---

## 14. Summary

### 14.1 Key takeaways

- Compliance means proving with evidence that you meet applicable laws and standards.
- Map each requirement to controls once and reuse controls across frameworks.
- Indian AI products must know DPDP CERT-In and sector rules and often GDPR and SOC 2 too.
- AI data stores such as prompts embeddings and logs must be included.

### 14.2 Important points to remember

- Keep a data inventory with purpose retention and region.
- Enforce retention and erasure in code and record evidence.
- Know your reporting deadlines: 6 hours for CERT-In and 72 hours for GDPR.
- This completes Module 8 Monitoring & Governance and the Security sub course.

### 14.3 Quick revision

Compliance Basics turns laws and standards into mapped controls with continuous evidence so a team can prove its system protects personal data as required. This completes Module 8 and the Security sub course.

