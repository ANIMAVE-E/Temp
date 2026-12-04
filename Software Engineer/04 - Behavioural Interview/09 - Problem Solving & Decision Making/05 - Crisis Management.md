# Crisis Management

*Behavioural Interview › Problem Solving & Decision Making*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/crisis-management

Radhika was a tech lead with seven years of experience at a health tech company in Pune that booked lab tests for about 4 lakh customers a month. At 11:05 on a Saturday morning, a security researcher emailed the support inbox: a storage bucket holding lab report PDFs was publicly listable. It held 1.4 lakh reports. The CTO was on a flight. Radhika was the senior most engineer who picked up the phone.

Over the next six hours Radhika closed the exposure, ran the response, worked with legal and kept a frightened junior engineer from being blamed. A year later, in a final round for an engineering manager role at a Bengaluru SaaS company, the interviewer asked: *"Tell me about the worst crisis you have been part of."* Radhika spent five minutes on bucket policies and access logs, said "we" in every sentence and mentioned that "a junior had made a config mistake". The feedback: "Strong technically. We could not tell what the candidate led, and the story seemed to put the blame on a junior colleague."

A crisis story is a leadership story. This topic shows how to tell it so the interviewer sees you leading people through uncertainty, not just fixing a setting.

![Map of this topic. A black header node reads Crisis Management and points to six parts. What a crisis is, bigger than one team. Three kinds, outage, security incident and project collapse. The crisis arc, from contain to rebuild trust. Leading people, with roles, updates and no blame. Project collapse, stop, tell and reset. And Radhika's Saturday, what changed.](../images/crisis-management/1796017249771-763663362.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Makes a Crisis Different

> 💡 **In one line**
> 
> A crisis is a situation where harm is spreading beyond one team, the facts are unclear and trust is at stake, and the interviewer wants to see how you took charge, organised people and made decisions before you had all the answers.

The previous topic was about pressure: a tight deadline or a hard incident. A crisis adds three things. The damage reaches customers, leaders, sometimes regulators. You do not yet know how bad it is. And someone has to lead, often before anyone has asked them to.

|  | High pressure situation | Crisis |
|---|---|---|
| Who is affected | Your team, a deadline, one service | Customers, leadership, sometimes legal or regulators |
| What you know | Mostly clear problem | Unclear scope, facts change by the hour |
| Main skill shown | Personal focus and triage | Leading people and making calls under uncertainty |
| How it ends | The fix ships | The fix ships and trust is rebuilt |

Common questions for this topic:

- "Tell me about the worst crisis you have been part of. What was your role?"
- "Describe a time a project was failing badly. What did you do?"
- "Tell me about a security or data incident you handled."
- "Walk me through a time you had to lead without formal authority during an emergency."

---

## 2. Three Kinds of Crisis

Engineering crises come in three main shapes. Each needs different details in your answer.

| Crisis | First hour priority | Who gets pulled in | What your story should show |
|---|---|---|---|
| Major outage | Restore service, even partially | On call, platform, support, leadership | Fast containment, clear roles, steady updates |
| Security or data incident | Contain the exposure and preserve evidence | Security, legal, leadership, sometimes regulators | Care with facts, no guessing in public, user first thinking |
| Project collapse | Stop pretending and get the true status | Sponsor, product, the whole team | Honesty, a reset plan, looking after the team |

> **Note**
> 
> In India, CERT-In's 2022 directions require many organisations to report certain cyber incidents within six hours of noticing them. You do not need to know the legal detail, but showing you looped in legal early in a security incident is a strong signal.

---

## 3. The Crisis Arc

Most good crisis stories follow the same arc. If your answer touches each stage, the interviewer can follow your leadership from the first minute to the last.

![The crisis arc in two rows. The first row runs left to right: contain, stop the damage growing, highlighted yellow. Take command, one lead with clear roles. Find the scope, who and what is hit. The second row continues: communicate out to leaders, users and legal, highlighted yellow. Recover, fix and verify. Learn and rebuild trust with a blameless review, shown in black.](../images/crisis-management/1796017250561-615592550.png)

*Six stages. Containment and communication, in yellow, are the two that decide how the crisis is remembered.*

1. **Contain.** Stop the damage growing first, even with a crude step like turning a feature off.
2. **Take command.** Say out loud who is leading and give each person one job.
3. **Find the scope.** Work out who is affected and how badly, using logs and data, not guesses.
4. **Communicate out.** Tell leaders, support, legal and users what is known and when the next update comes.
5. **Recover.** Fix the cause and check that the fix really worked.
6. **Learn and rebuild trust.** Run a blameless review and make one change that stops a repeat.

---

## 4. Leading the People, Not Just the Fix

Interviewers for senior roles care more about how you handled people than which command you ran. Three things matter most.

- **Clear roles:** one person leads, one investigates, one handles communication. Google's public SRE book describes this split with roles like incident commander and communications lead.
- **A steady rhythm:** updates on a fixed clock, every 30 or 60 minutes, even when the update is "no change yet".
- **No blame:** the person whose change caused the problem is protected during the crisis and in the review. The SRE book's chapter on postmortem culture makes the same point: focus on systems, not individuals.

Amazon's Leadership Principle Earn Trust asks leaders to be vocally self critical and to treat others respectfully. A crisis story is one of the best places to show both: owning what the system got wrong, and standing up for the person who made the mistake.

---

## 5. The Same Question, Two Answers

The question Radhika was asked: *"Tell me about the worst crisis you have been part of."*

#### Radhika's first answer

> We had a data exposure issue. A junior had made a config mistake and a bucket became public. We checked the bucket policy, turned on block public access, went through the access logs and found that some files were accessed. We informed the relevant people and later added some checks. It was a stressful weekend but we managed it.

The interviewer hears a technical fix, a team with no leader and a junior who gets the blame. There is no time, no scale, no decision and nothing about how users were protected.

#### Radhika's rewritten answer

> On a Saturday at 11:05 AM, a researcher reported that a bucket with 1.4 lakh lab reports was publicly listable. Our CTO was flying, so I took the lead. By 11:14 I had blocked public access, then opened a call and gave three people one job each: Imran pulled access logs, Aman, who had made the original change, traced how it happened, and I handled leadership and legal. I told Aman on that call that we would review the process, not the person. By 3 PM the logs showed 37 files opened by three IP addresses, one of them the researcher. Legal filed the CERT-In report inside six hours, and by Monday we had personally called the 23 affected customers. In the review we found our deploy pipeline had no check for public storage, so I added one that blocks any public bucket. It has caught two risky changes since and we have had no repeat in 14 months.

The second answer has a clock, a scale and a clear leader. Radhika contains first, assigns roles, protects the junior engineer by name, works from evidence, involves legal, contacts real users and closes with a fix to the system, not to a person.

> 💡 **Why the second answer wins**
> 
> It is a leadership story with technical details in support, not the other way round. The single line about Aman tells the interviewer how Radhika treats people at the worst possible moment, which is exactly what a manager role needs.

---

## 6. When the Crisis Is a Collapsing Project

Not every crisis is an outage. A project six months late with a team burning out is a crisis too, just a slower one. These stories work well for senior and lead roles.

![Project collapse flow. A black node reads warning signs, dates slip and scope grows. It leads to a yellow node: stop and tell the truth to the sponsor, with data. From there three options: rescope to a smaller first release; restaff or restructure to fix the team shape; or stop the project and free people for better work. All three lead to a grey diamond where the sponsor picks one path, which leads to a black node: a recovery plan with weekly checkpoints and honest status.](../images/crisis-management/1796017251284-685689204.png)

*In a collapse story the turning point is the moment someone tells the truth with data.*

A short strong version: "Our billing migration was five months late and two engineers had asked to leave the team. I stopped sprint planning for a week, rebuilt the plan from real velocity and showed our director that the original date was impossible. I offered three options. We cut the first release to new customers only, shipped it seven weeks later, and both engineers stayed."

The weak version blames the previous lead or the product team. Interviewers notice blame quickly, and it costs more in a crisis story than anywhere else.

---

## 7. Who Needs What During a Crisis

| Audience | What they need | How often |
|---|---|---|
| Responders | One job each, the latest facts, permission to say "I don't know" | Continuously on the call |
| Leadership | Impact, what is being done, the next decision needed from them | Every 30 to 60 minutes |
| Support team | What to tell customers, what not to promise | At every change in status |
| Legal or compliance | Facts only, timeline, what data was involved | Early, then as facts are confirmed |
| Affected users | What happened, what it means for them, what to do | Once facts are confirmed, then a follow up |

Mentioning even two of these audiences by name in your answer shows that you see the crisis from outside engineering.

---

## 8. Follow Ups You Should Expect

| Follow up | What they are checking |
|---|---|
| "Why did you take the lead and not someone else?" | Whether you step up, and whether you respected existing roles |
| "What did you decide before you had full information?" | Comfort with uncertainty |
| "How did you treat the person who caused it?" | Blameless culture and empathy |
| "What did you tell customers, and when?" | Honesty and user focus |
| "What changed afterwards?" | Whether the system got better, not just the incident closed |

---

## 9. Do and Avoid

**✅ Pros**

- Do state your role in the first 20 seconds, such as "I led the response".
- Do show containment before investigation.
- Do name the roles you gave people and how updates flowed.
- Do protect the person who made the mistake, in the story and in real life.
- Do end with a system level fix and how long it has held.

**❌ Cons**

- Avoid long technical detail that hides who led.
- Avoid saying "we" so much that your actions disappear.
- Avoid naming a colleague as the cause of the crisis.
- Avoid sharing confidential details, such as client names or internal figures you should not disclose.
- Avoid stories where you only watched while someone else led.

---

## 10. What Radhika Changed

After the rejection, Radhika read the feedback twice and saw the real problem: the story was told like an incident report, not a leadership story.

- Rewrote the Saturday story around six moments: the email, containment, roles, scope, legal and users, and the pipeline fix.
- Removed every sentence that pointed at Aman and replaced it with what Radhika said to Aman on the call.
- Prepared a second crisis story about the late billing migration, for questions about failing projects.
- Practised answering "What did *you* do?" after every sentence until "I" and "we" were used honestly.

Three months later Radhika interviewed for an engineering manager role at a health insurance platform in Bengaluru. The worst crisis question came again. This time the interviewer spent ten minutes on the conversation with Aman and the customer calls. Radhika got the offer, and the feedback said "calm leadership, takes ownership without blaming anyone".

---

## 11. Try This Today

Spend 25 minutes preparing one crisis story.

- **Choose the crisis:** an outage, a security or data issue, or a project that was falling apart.
- **Write your role:** one sentence: "I led...", "I coordinated..." or "I was the first responder and handed over to...".
- **Map the arc:** contain, command, scope, communicate, recover, learn. One line each.
- **Add the people:** who did what, and how you treated anyone who made a mistake.
- **Add the outside world:** what leaders, support, legal or users were told, and when.
- **Close with the system fix:** what changed and how long it has held.

Then check every sentence for blame. If any line points at a person, rewrite it to point at a process.

---

## 12. Key Takeaways

- A crisis is bigger than a pressure situation: harm spreads, facts are unclear and trust is at stake.
- Tell it as a leadership story, with your role clear in the first 20 seconds.
- Follow the arc: contain, take command, find the scope, communicate, recover, learn.
- Protect the person who made the mistake and fix the system instead.
- Show you thought about leaders, support, legal and users, not just the code.
- Next up is **Going Beyond Responsibilities**, which covers stories where you stepped outside your role on purpose, before anyone asked you to.

