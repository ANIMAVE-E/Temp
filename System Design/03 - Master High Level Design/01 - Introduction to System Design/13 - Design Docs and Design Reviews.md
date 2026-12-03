# Design Docs and Design Reviews

*Master High Level Design › Introduction to System Design*

Source: https://algorithmxlr8.io/hld/design-docs-and-design-reviews

Aditi joined a hypothetical bus ticket startup in Lucknow called SafarSeat. Her first big task was a seat hold that locks a picked seat for ten minutes while the traveller pays. She started coding on day one.

Three weeks later she showed the finished feature in the team review. A senior engineer asked one quiet question. What happens to the held seats if the cache server restarts? Nobody had an answer. The locks lived only in memory so a restart would free every held seat and two people could pay for the same one. Two more weeks went into a rebuild.

On her next feature Aditi wrote a four page document before writing any code. A reviewer spotted a similar gap in a comment that took him five minutes to write. Fixing it took her twenty minutes of editing.

![A problem leads to a design doc that goes through review and a decision and is then built while the decision is saved as a record](../images/design-docs-and-design-reviews/overview.png)

*Think on paper first and build second*

**Design docs and design reviews** are how engineering teams think through a system before they build it. A design doc explains the problem and the proposed solution and the options that were rejected. A design review is where other engineers question that plan. This lesson covers what a good doc contains and how a review works.

---

## 1. Why Teams Write Design Docs Before Code

Writing a doc feels slower than coding. It saves time because the most expensive mistakes are design mistakes and paper is the cheapest place to catch them.

- **Change is cheap on paper:** moving a box in a diagram takes a minute. Moving data out of a running database can take weeks and carries real risk.
- **Shared understanding:** every team reads the same plan so nobody builds against a guess.
- **A record of why:** a year later a new engineer can read why one database was picked instead of repeating an old debate.

![The cost of changing a design grows from minutes on paper to hours in review to days in code to weeks in a running system](../images/design-docs-and-design-reviews/costofchange.png)

*The same change costs more at every later stage*

> 💡 **Think of a House Plan**
> 
> Before a house is built an architect draws a plan. If the family wants the kitchen next to the dining room the architect rubs out a wall and redraws it in ten minutes.
> 
> Once the concrete is poured the same change needs workers and a month of dust. A design doc is the house plan for software.

---

## 2. When a Doc Is Worth It and When It Is Overkill

Not every change needs a document. A good rule is to write one when the change is hard to undo or touches many people.

- **Write a doc:** a new service or database or a change to how data is stored.
- **Write a doc:** anything touching payments or login or personal data.
- **Write a doc:** work across two or more teams or longer than about two weeks.
- **Write a doc:** moving live data or traffic to a new system.
- **Skip it:** a bug fix or a small endpoint that follows an existing pattern or a throwaway experiment.

If you are unsure write a one page version. If it grows past one page the change probably deserved a doc anyway.

---

## 3. What a Good Design Doc Contains

Teams use different templates but most good docs answer the same questions in roughly this order.

| Section | What It Answers |
|---|---|
| Context and problem | What is broken or missing today and why it matters now |
| Goals and non goals | What this work will do and what it clearly will not do |
| Requirements | Functional needs and non functional targets such as latency and availability. See [Functional vs Non Functional Requirements](/hld/topic/functional-vs-non-functional-requirements) |
| Proposed design | The main components and how a request flows with one clear diagram. See [Reading and Drawing Architecture Diagrams](/hld/topic/reading-and-drawing-architecture-diagrams) |
| Data model and APIs | The main tables or records and the main endpoints at a high level |
| Alternatives considered | At least two real options and why each was rejected |
| Trade offs and risks | What we give up and what could go wrong |
| Scale and cost estimates | Requests per second and storage and monthly cost. See [Back of the Envelope Estimation](/hld/topic/back-of-the-envelope-estimation) |
| Security and privacy | Who can call what and which personal data is stored. See [Threat Modeling](/hld/topic/threat-modeling) |
| Rollout and migration | How the change reaches users safely in steps. See [Database Migrations](/hld/topic/database-migrations) |
| Monitoring and rollback | Which metrics prove it works and how to undo it fast. See [Alerting and Monitoring](/hld/topic/alerting-and-monitoring) |
| Open questions | What the author has not decided yet and wants reviewers to weigh in on |

### 3.1 Goals and Non Goals Do the Most Work

Non goals look boring but they stop most arguments before they start. A line such as "this version will not support login by email" saves a review from a thirty minute debate.

### 3.2 Keep It Short

Most good design docs are three to ten pages. Put long details such as full API schemas in an appendix. A doc people read beats a perfect doc nobody opens.

---

## 4. Writing the Alternatives Section Well

The alternatives section shows that you thought about the problem and did not just pick the first idea.

- **At least two real options:** each one a sensible engineer might pick.
- **The same criteria for every option:** compare them in one table on latency and cost and durability and effort and operational burden.
- **Include doing nothing:** sometimes the honest answer is that the current system is fine for another year.
- **Say why each loser lost:** one or two sentences each.
- **Name what you give up:** the winning option has costs too. [Tradeoff Justification](/hld/topic/tradeoff-justification) shows how to state them clearly and [Cost vs Performance Tradeoffs](/hld/topic/cost-vs-performance-tradeoffs) covers the most common one.

A straw man is an option written only to look bad. Reviewers spot it quickly and then trust the rest of the doc less.

---

## 5. The Design Review Process

A review is not an exam. It is a cheap way to borrow the experience of other engineers before the expensive work begins.

![A draft gets async comments and then a review meeting that either approves it into a decision and a record or sends it back to the draft for big changes](../images/design-docs-and-design-reviews/review.png)

*A typical design review loop*

### 5.1 The Steps

- **Draft:** the author writes the doc and shares it with a teammate and a tech lead first.
- **Async comments:** reviewers comment in the doc over two to five days. Small questions get settled here.
- **Review meeting:** a thirty to sixty minute meeting covers only the open disagreements.
- **Decision:** approve or approve with changes or send back for a rework. One named person makes the final call.
- **Record:** the final doc is saved with its status and key decisions are written down.

### 5.2 What Reviewers Look For

- **Single points of failure:** one box whose crash takes the whole feature down. See [Single Point of Failure](/hld/topic/single-point-of-failure).
- **Data loss risk:** what happens to data when a server or disk dies.
- **The scale assumptions:** where the numbers came from and what breaks at ten times the load.
- **Operational burden:** who gets paged at night and whether there is a dashboard and a runbook. See [Dashboards and Runbooks](/hld/topic/dashboards-and-runbooks).
- **Cost:** the monthly bill at today’s load and at the expected load next year.

---

## 6. Architecture Decision Records

An **Architecture Decision Record** or ADR is a short note about one decision. A design doc describes a whole feature. An ADR answers a single question such as which database to use or whether to call a vendor directly. Many teams keep ADRs as numbered files in the code repository.

- **Title:** a number and the decision in a few words.
- **Status:** proposed or accepted or replaced by a later ADR.
- **Context:** the situation and the forces that made a decision necessary.
- **Decision:** what was chosen in one or two plain sentences.
- **Consequences:** what gets easier and what gets harder because of it.

| Question | Design Doc | ADR |
|---|---|---|
| Size | Three to ten pages | Half a page to one page |
| Covers | A whole feature or system | One decision |
| Written when | Before building starts | When the decision is made |
| Who reviews | Several engineers and often other teams | The team or a tech lead |
| After it is done | Kept as history of the plan | Never edited and replaced by a new ADR if the decision changes |

---

## 7. Worked Example: OTP Login for a Grocery App

Take a hypothetical grocery app called MandiMart with 10 lakh daily active users. Users forget passwords and abandon carts so the team wants login with a one time password sent by SMS. Here is a short design doc outline with assumed numbers.

- **Goals:** login with phone number and a six digit OTP that expires in five minutes.
- **Non goals:** no email OTP and no authenticator app in this version.
- **Requirements:** OTP arrives within ten seconds and the login API stays under 300 ms.
- **Design:** a login API calls an OTP service that stores a hash of the code with an expiry and asks an SMS provider to send it.
- **Security:** store only a hash of the OTP and allow at most five wrong tries and three resends per number per hour.
- **Rollout:** start with 5 percent of users behind a flag and grow to 100 percent over two weeks while password login stays. Replacing an old flow piece by piece is the idea behind the [Strangler Fig Pattern](/hld/topic/strangler-fig-pattern).
- **Monitoring and rollback:** watch send and verify success and SMS cost per hour. Turning the flag off restores password login.

![The app calls a login API which uses an OTP service backed by a rate limiter and a Redis store and an SMS provider that sends the code to the user phone](../images/design-docs-and-design-reviews/otp.png)

*The proposed OTP login design*

> 💡 **Dry Run**
> 
> - **Daily OTP logins:** assume 15 percent of 10 lakh users log in fresh each day. That is 1.5 lakh logins.
> - **SMS per day:** add 20 percent for resends so about 1.8 lakh SMS a day.
> - **Average rate:** 1,80,000 divided by 86,400 seconds is about 2 a second.
> - **Peak rate:** a morning sale can bring 10 times the average so plan for about 20 a second. That is tiny for any server.
> - **Storage:** 20 new codes a second that live 300 seconds means about 6,000 live codes. At about 100 bytes each that is under 1 MB.
> - **Cost:** at a hypothetical 25 paise per SMS 1.8 lakh SMS cost about 45,000 rupees a day or about 13.5 lakh rupees a month.
> - **Conclusion:** the load is small but the SMS bill is large. So rate limits and abuse protection matter more than raw scaling.

Without these estimates the review might spend an hour on server scaling and miss the real risk.

### 7.1 The Alternatives Table

Where should the OTP codes live? The doc compares three real options on the same rows.

| Criteria | A: Redis with expiry | B: Table in main database | C: Hosted verification service |
|---|---|---|---|
| Expiry handling | Built in per key | Needs a cleanup job | Handled by the vendor |
| Latency per check | About 1 ms | About 5 to 10 ms | One extra network call |
| Survives a restart | Codes may be lost | Yes | Yes |
| Extra cost | Small cache node | None | Fee on every verification |
| Operational burden | One more system to run | Extra load on the main database | Lowest for our team |
| Vendor lock in | None | None | High |
| Verdict | Chosen | Rejected because of cleanup and load | Rejected for cost and lock in |

Option B is fair for a small app but the main database is already busy during sales. Losing codes on a Redis restart is accepted because the user just taps resend.

> 💡 **ADR 007: Store OTP Codes in Redis With a Five Minute Expiry**
> 
> **Status:** Accepted.
> 
> **Context:** OTP login needs short lived codes checked fast at up to about 20 a second. The main database is already busy during sales.
> 
> **Decision:** store a hash of each code in Redis with a 300 second expiry and keep counters for tries and resends in the same place.
> 
> **Consequences:** expiry is automatic and checks are fast. Codes in flight are lost if Redis restarts so users may need to resend. The team now runs one more managed service.

> **Golden Rule**
> 
> Write the doc while the design is still cheap to change. State goals and non goals first. Compare at least two real options on the same criteria. Always include the numbers and the rollout and the rollback. Then record each key decision so the next engineer knows why.

---

## 8. How This Connects to the HLD Interview

An HLD interview is a design doc that you speak out loud in about 45 minutes. The order is almost the same. [How to approach HLD interviews](/hld/topic/how-to-approach-hld-interviews) walks through it step by step.

- **Context and goals:** you clarify the problem and agree on what is in and out of scope.
- **Requirements and estimates:** you list the needs and size the traffic.
- **Proposed design:** you draw the boxes and walk one request through them.
- **Alternatives and trade offs:** you say why you picked one store or one approach over another.
- **Risks:** you point out failure cases.

Interviewers reward the same habits that reviewers reward. [How System Design is evaluated in interviews](/hld/topic/system-design-interview-evaluation) explains what they score.

---

## 9. Common Mistakes

These turn a useful doc into a wasted one.

- **Doc written after the code:** nothing can be changed cheaply anymore.
- **No non goals:** the review drifts into features nobody planned to build.
- **Straw man alternatives:** options that were never serious make the whole doc less trusted.
- **No rollout or rollback plan:** the design may be right and still fail on launch day.
- **A 40 page doc nobody reads:** the key risk hides on page 31.
- **Decisions only in the meeting:** unwritten outcomes return as the same debate later.

---

## 10. Questions Interviewers Ask

These come up in design and behavioural rounds.

- **Why write a design doc before coding?** Design mistakes are cheapest to fix on paper and the doc is a shared plan and a record of why.
- **What sections must a good design doc have?** Problem and goals and non goals and requirements and the design and alternatives and estimates and security and rollout and rollback.
- **What do you look for when reviewing a design?** Single points of failure and data loss risk and the scale numbers and who runs it and what it costs.
- **What is an ADR?** A short record of one decision with its context and the choice and its consequences.
- **How do you handle a reviewer who disagrees?** Put both options in the alternatives table on the same criteria and let the named decision maker choose.

---

## 11. Quick Revision

Revise the key ideas in two minutes.

| Point | Remember This |
|---|---|
| Why a doc | Cheap to change and shared plan and record of why |
| When to write one | Hard to undo or many people or more than two weeks |
| Non goals | State what you will not do to keep the review focused |
| Alternatives | Two or more real options on the same criteria |
| Straw man | An option written to lose and it costs trust |
| Review steps | Draft then comments then meeting then decision then record |
| Reviewer checklist | Failure points and data loss and scale and operations and cost |
| ADR | One page record of one decision and never edited later |
| Must have in every doc | Numbers and rollout and rollback |
| Interview link | An HLD interview is a spoken design doc |

---

## 12. Where to Go Next

Each part of a good design doc has its own topic.

- [Functional vs Non Functional Requirements](/hld/topic/functional-vs-non-functional-requirements): how to write the requirements section.
- [Back of the Envelope Estimation](/hld/topic/back-of-the-envelope-estimation): how to produce the numbers reviewers ask for.
- [Tradeoff Justification](/hld/topic/tradeoff-justification): how to defend the option you picked.
- [Threat Modeling](/hld/topic/threat-modeling): how to fill the security section properly.
- [Alerting and Monitoring](/hld/topic/alerting-and-monitoring): how to prove the system works after launch.
- [How to approach HLD interviews](/hld/topic/how-to-approach-hld-interviews): the spoken version of a design doc.
