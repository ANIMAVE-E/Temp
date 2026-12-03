# Threat Modeling

*Master High Level Design › Advanced Security*

Source: https://algorithmxlr8.io/hld/threat-modeling

A school fee payment app in Mathura serves about 120 schools and 85,000 students. Schools upload fee dues and parents pay through a link sent by SMS. The team built a new pay by link feature in three weeks and launched it before the April admission rush.

Within a month two problems appeared. The links used plain numbers such as pay 100231. A curious parent changed the number and saw another child's name and class and dues. Someone wrote a script over a weekend and collected details of about 9,000 students. The second problem was worse. The amount to pay was part of the link and the server trusted it. A few parents paid one rupee and still received a paid receipt.

Neither bug needed clever hacking. Both would have been found in an hour if someone had asked a simple question during design. What can go wrong here? After the incident the team made **threat modeling** a step in every design review. Before the next feature launch they found 14 threats and fixed the 6 serious ones before a single user saw the feature.

![A parent opens a pay link and a school admin edits fees in the fee web app which sits inside a trust boundary for our cloud account together with the fees database it reads dues from and the web app sends payment requests to an external payment gateway which sends a payment callback back](../images/threat-modeling/dfd.png)

*The diagram shows where data moves and where trust changes*

This topic explains **threat modeling**. You will learn the four questions behind every threat model and how to sketch the system with its trust boundaries. You will also learn the STRIDE method and how to rate and respond to threats. Finally you will see how to fit threat modeling into normal design work and which tools help.

---

## 1. What Threat Modeling Is

Threat modeling is a structured way to find security problems in a design before they become bugs in production. Adam Shostack sums it up as four questions.

1. **What are we working on?** Draw the system and its data flows.
2. **What can go wrong?** List threats using a method such as STRIDE.
3. **What are we going to do about it?** Choose a response for each threat.
4. **Did we do a good job?** Check that fixes exist and the model is complete.

Fixing a design flaw on a whiteboard costs minutes. Fixing it after launch costs incident response and customer trust and sometimes legal trouble. Threat modeling moves security thinking to the cheapest point.

> 💡 **Think of Planning a Wedding Hall Entry**
> 
> Before a big wedding the family sits down with the hall manager and looks at a floor plan. Where do guests enter? Where are the gifts kept? Who can reach the kitchen? Where could a stranger slip in?
> 
> For each risk they decide something simple. A cousin stands at the gift table. The back door stays locked. Only the caterer has the kitchen key. Nobody waits for something to be stolen first.
> 
> **The floor plan is the data flow diagram and the walk through is threat modeling. The decisions are mitigations made before the event.**

---

## 2. Drawing the System

Most threat models start with a **data flow diagram**. It has five kinds of elements.

| Element | Meaning | Example |
|---|---|---|
| External entity | Someone or something outside your control | Parent and school admin and payment gateway |
| Process | Code that you run | Fee web app |
| Data store | Where data rests | Fees database and file storage |
| Data flow | Data moving between elements | Pay link request and gateway callback |
| Trust boundary | A line where the level of trust changes | Edge of your cloud account or the browser |

**Trust boundaries** matter most. Every data flow that crosses one is a place where an attacker can send something unexpected. In the fee app the pay link request and the gateway callback both cross the boundary so both need careful checks.

### 2.1 Keep It Simple

The diagram does not need to be perfect. A whiteboard photo with boxes and arrows is enough. What matters is that everyone in the room agrees on where data goes and which parts are trusted.

---

## 3. STRIDE

STRIDE was created at Microsoft. It gives six categories of threat so a team can walk through every element and ask what could go wrong.

| Threat | Violates | Example in the Fee App | Typical Fix |
|---|---|---|---|
| Spoofing | Authentication | A fake site that looks like the pay page | Strong sign in and verified domains |
| Tampering | Integrity | Changing the amount in the link | Server decides the amount from the database |
| Repudiation | Non repudiation | Admin denies changing a fee | Audit logs that cannot be edited |
| Information disclosure | Confidentiality | Guessing link numbers to read other dues | Random tokens and access checks |
| Denial of service | Availability | Bulk link requests flood the SMS gateway | Rate limits and quotas |
| Elevation of privilege | Authorization | Staff of one school editing another school's fees | Tenant and role checks on every request |

### 3.1 STRIDE per Element

Not every threat applies to every element. Microsoft published a chart that narrows the search.

![A grid shows that external entities face spoofing and repudiation while processes face all six threats and data stores face tampering and disclosure and denial plus repudiation if they hold logs and data flows face tampering and disclosure and denial](../images/threat-modeling/stride.png)

*Which STRIDE threats apply to each element type*

Walk through the diagram one element at a time. For each one ask only the questions marked in the chart. This keeps a session focused and makes it less likely that someone forgets a whole category.

---

## 4. Other Methods

STRIDE is the most common starting point but there are others.

| Method | Focus | Good For |
|---|---|---|
| Attack trees | Break an attacker goal into sub steps | Deep analysis of one high value target |
| PASTA | Risk centred process in seven stages | Large organisations linking threats to business impact |
| LINDDUN | Privacy threats such as linkability and identifiability | Systems holding personal data |
| Kill chain | Stages of a real attack | Detection and response planning |
| Elevation of Privilege card game | STRIDE as playing cards | Teaching teams in a fun way |

Teams new to threat modeling should start with STRIDE on a simple diagram. Add LINDDUN when personal data is involved. The **Data Masking and PII Protection** topic covers privacy controls.

---

## 5. Rating Threats

A session usually finds more threats than a team can fix at once. Rating them decides the order.

| Approach | How It Works | Notes |
|---|---|---|
| Likelihood times impact | Score each from 1 to 3 and multiply | Simple and works for most teams |
| High medium low | Agree on a label in the room | Fast but can be subjective |
| CVSS | Standard scoring for vulnerabilities | Better for known bugs than design threats |
| DREAD | Damage and reproducibility and exploitability and affected users and discoverability | Microsoft stopped using it because scores varied a lot |

Keep rating simple. The goal is to agree which threats to fix first and not to produce a perfect number.

---

## 6. Responding to Threats

Every threat needs a decision. There are four common responses.

| Response | Meaning | Example |
|---|---|---|
| Mitigate | Add a control that reduces the risk | Random link tokens that expire after 7 days |
| Eliminate | Remove the feature or data that causes it | Stop showing the student name on the pay page |
| Transfer | Let someone better placed carry it | Card details handled only by the payment gateway |
| Accept | Record the risk and live with it | Low impact threat on an internal tool |

Every mitigation also needs proof that it works. For the fee app that meant an automated test that edits a link token and expects a refusal and another that sends a changed amount and expects the server to ignore it. Such tests keep the fix in place when the code changes later.

Write each threat and its response as a ticket in the normal backlog. A threat model that lives only in a slide deck gets forgotten. Accepted risks should name an owner and a date to review them.

---

## 7. Fitting It Into Design Work

Threat modeling works best as a small regular habit.

![A design or change leads to drawing the data flow diagram and finding threats with STRIDE then rating each threat and choosing a response and verifying with tests and revisiting when the design changes](../images/threat-modeling/process.png)

*A short loop that runs with every meaningful design change*

- **When:** new features and new data types and new external integrations and big architecture changes.
- **Who:** a developer who knows the design and someone who thinks like an attacker and a product owner who knows the data.
- **How long:** 30 to 90 minutes for a feature and longer for a whole platform.
- **Output:** the diagram and a list of threats with ratings and tickets.
- **Verification:** tests that try the attack such as changing a link token.

### 7.1 A Light Version for Small Changes

Not every change needs a meeting. Many teams add three questions to the pull request template. Does this change accept new input from outside? Does it touch personal or payment data? Does it change who is allowed to do what? If any answer is yes then the team books a short session.

A threat model is never finished. Update it when the design changes. A new integration or a new trust boundary is a signal to run another short session. The **Zero Trust Architecture** topic explains why every boundary deserves a check.

---

## 8. Tools That Help

A whiteboard is enough to start. Tools help when models grow.

| Tool | What It Does |
|---|---|
| Microsoft Threat Modeling Tool | Draw diagrams and get STRIDE threats suggested automatically |
| OWASP Threat Dragon | Open source diagramming and threat recording |
| AWS Threat Composer | Structured threat statements and mitigations in the browser |
| pytm and Threagile | Threat models written as code and kept in Git |
| IriusRisk | Commercial platform with libraries of threats and controls |

---

## 9. A Worked Example

Here is the Mathura fee app session for the next feature which let schools send fee reminders on WhatsApp.

> 💡 **Dry Run**
> 
> - **Diagram:** parent and school admin and WhatsApp provider as external entities. Reminder service as a process. Fees database and message log as data stores.
> - **Trust boundaries:** the cloud account edge and the WhatsApp provider edge.
> - **Spoofing:** fake reminders from lookalike numbers. Response is a verified business account and a note in every message to pay only through the app.
> - **Tampering:** amount in the reminder link. Response is amount read from the database on the server.
> - **Repudiation:** a school denies sending a reminder. Response is an append only message log.
> - **Disclosure:** guessable links. Response is random 128 bit tokens that expire in 7 days.
> - **Denial of service:** a bug sends reminders in a loop. Response is a limit of 2 reminders per student per day.
> - **Elevation:** staff of one school triggering reminders for another. Response is a tenant check on every request.
> - **Total:** 14 threats found in 75 minutes. 6 rated high and fixed before launch. 5 medium added to the next sprint. 3 low accepted with an owner.
> - **Result:** no security incident in the first six months of the feature.

| Measure | Pay by Link Launch | Reminder Launch |
|---|---|---|
| Threat modeling done | No | Yes in 75 minutes |
| Serious flaws found before launch | None | 6 |
| Records exposed | About 9,000 students | None |
| Payments with tampered amounts | Several | None |

---

## 10. Real World Examples

Threat modeling is part of many security programmes.

| Example | Use |
|---|---|
| Microsoft Security Development Lifecycle | Threat modeling is a required design step |
| OWASP | Publishes a threat modeling cheat sheet and the Threat Dragon tool |
| AWS | Recommends threat modeling in its Well Architected security pillar |
| Banks and payment companies | Model new payment flows before regulators review them |
| Threat Modeling Manifesto | A shared set of values written by practitioners in 2020 |

---

## 11. Common Mistakes

These mistakes make threat modeling slow or useless.

- **Waiting for the end:** modeling after the code is written makes fixes expensive.
- **One giant model:** start with one feature rather than the whole company.
- **Security team alone:** developers know the real data flows.
- **No output:** threats that never become tickets are never fixed.
- **Perfect scoring:** long debates over numbers waste the session.
- **Never updating:** the system changes and the model goes stale.
- **Ignoring trust boundaries:** crossing points are where most attacks start.

---

## 12. Questions Interviewers Ask

Security focused design rounds often include threat modeling.

- **What is threat modeling?** A structured way to find and fix security problems in a design.
- **What are the four questions?** What are we building and what could break and what will we do and did we do well.
- **What does STRIDE stand for?** Spoofing and tampering and repudiation and information disclosure and denial of service and elevation of privilege.
- **What is a trust boundary?** A line where trust changes such as between the internet and your servers.
- **How do you prioritise threats?** Likelihood times impact or a simple high medium low rating.
- **What responses are possible?** Mitigate or eliminate or transfer or accept.
- **When should a team do it?** During design and again whenever the design changes.
- **Which tools exist?** Microsoft Threat Modeling Tool and OWASP Threat Dragon and AWS Threat Composer.

> **Golden Rule**
> 
> Draw the system and mark every trust boundary. Walk each element through STRIDE and turn every serious threat into a ticket before the feature ships.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Goal | Find design flaws before production |
| Four questions | Build and wrong and do and check |
| Data flow diagram | Entities and processes and stores and flows |
| Trust boundary | Where trust changes and attacks start |
| STRIDE | Six threat categories from Microsoft |
| Per element | Only ask questions that apply |
| Privacy | LINDDUN for personal data |
| Rating | Likelihood times impact |
| Responses | Mitigate or eliminate or transfer or accept |
| Output | Tickets with owners |
| When | Every meaningful design change |
| Tools | Threat Dragon and Threat Composer |
