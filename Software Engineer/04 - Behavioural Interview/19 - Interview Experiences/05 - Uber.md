# Uber

*Behavioural Interview › Interview Experiences*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/uber-interview-experience

Ayesha had four years at a logistics startup in Hyderabad, building the service that assigned delivery partners to about 40,000 orders a day. When an Uber recruiter reached out for an SDE 2 role on a team working on dispatch, Ayesha felt this was the one interview that matched the work almost exactly. The coding rounds went well. Then came the round that the recruiter had described as **"a conversation with the hiring manager about your past work"**.

Ayesha walked into that round with a list of eight stories, each written with a month, a number and an outcome. It still nearly went wrong. In the first ten minutes the manager asked Ayesha to pick one project and explain it, and Ayesha spent six minutes on the architecture diagram of the partner assignment service without once saying "I". The manager stopped and asked, kindly but firmly, *"Which part of this did you personally decide?"*

This lesson walks through Ayesha's Uber loop, a fictional but typical one, the exact questions that came up, where the answers worked and where they slipped, and what Ayesha did in the last thirty minutes to turn the round around.

![Map of this topic. At the top is the Uber behavioral round. Below it are six parts: the loop, where behavioral fits. The deep dive, one project explored in many layers. Cultural norms, what Uber says it values. Real time thinking, scale, cities and outages. The questions, what Ayesha was asked. And the result, what made it work.](../images/uber-interview-experience/1796017488272-499905001.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Uber Behavioral Round Is

> 💡 **In one line**
> 
> At Uber the behavioral signal mostly comes from a hiring manager round that mixes a deep dive into one project you led with classic "tell me about a time" questions on ownership, conflict and handling pressure.

Unlike Amazon, where every interviewer asks Leadership Principle questions, Uber usually concentrates the behavioral part into one round. Candidates often see it named as a hiring manager round, a collaboration round or a past projects round. The name changes by team and level. The content stays very similar.

Two things make it feel different from a pure behavioral round. First, it is technical. The manager will ask about your design choices and expect real engineering answers. Second, it is deep rather than wide. You might only cover two or three stories in 45 to 60 minutes, because each one gets pulled apart layer by layer.

---

## 2. Where It Sits in the Loop

Ayesha's loop looked like this. Loops vary by level and team, so treat it as a typical shape, not a fixed rule.

![Ayesha's Uber loop in two rows. First row from left to right: an online assessment with a timed coding test, a phone screen with one coding problem, then the coding rounds testing data structures in depth. Second row: a design round covering system design or machine coding, then the hiring manager round on projects and behavior highlighted in yellow, and finally the debrief where the panel decides.](../images/uber-interview-experience/1796017488871-528159839.png)

*The hiring manager round usually comes after the coding and design rounds and feeds straight into the debrief.*

| Stage | Length | What Ayesha faced |
|---|---|---|
| Online assessment | About 60 to 90 minutes | Three coding problems on an online judge |
| Phone screen | About 60 minutes | One graph problem with follow ups on complexity |
| Coding rounds | Two rounds, about 60 minutes each | Arrays and heaps, then an interval problem |
| Design round | About 60 minutes | Design a ride matching service for one city |
| Hiring manager round | About 60 minutes | Project deep dive and four behavioral questions |

Because the manager round comes last, the manager often has the other interviewers' notes in mind. A candidate who was strong in design but vague about ownership can be pulled down here.

---

## 3. What Uber Says It Values

In 2017, after a difficult period, Uber's new CEO Dara Khosrowshahi asked employees to help rewrite the company's values, and Uber published a new set of cultural norms. One of them became widely quoted: **"We do the right thing. Period."** Others in that set included acting like owners, persevering, valuing ideas over hierarchy and making big bold bets.

> **Note**
> 
> Company value lists get updated over time. Read the current version on Uber's careers site before your interview and pick the two or three that your stories show best. Do not recite them back to the interviewer.

For a behavioral round these norms turn into very practical listening points:

| Norm | What the manager listens for | Story that fits |
|---|---|---|
| Do the right thing | You raised a risk even when it was uncomfortable | Stopping a launch that could hurt riders or partners |
| Act like owners | You fixed things outside your ticket | Owning an outage at 2 AM and the follow up work |
| Persevere | You kept going when the first plan failed | A migration that took three attempts |
| Ideas over hierarchy | You argued with data, not titles | Disagreeing with a senior engineer and being right or wrong |

---

## 4. The Project Deep Dive

This is the part that caught Ayesha. The manager said, *"Pick a project you are proud of and walk me through it."* It sounds like an easy opener. It is actually the main test of the round.

![The project deep dive as four layers. You pick your project, so you must own it. Layer one is the problem: who was hurt and how much. Layer two is your design: why this option and not another. Layer three, highlighted, is the hard moment: an outage, pushback or a scale problem. Layer four is the result: numbers after launch. Then the check: did you drive every layer? If yes, it is a strong hire signal, the owner of the work. If no, it is a mixed signal, the team did it and you watched.](../images/uber-interview-experience/1796017489573-126299124.png)

*The manager keeps going one layer deeper until they find the edge of what you personally did.*

Uber's products run at huge scale across many cities, so managers like stories with real traffic, real failure and real trade offs. Ayesha's first telling had none of that.

#### Ayesha's first telling

> So our assignment service had three main components. There was a location ingestion layer on Kafka, a matching layer in Go and a Redis cache for partner state. We used a geohash based index and the matching ran every two seconds. The team also built a fallback for when Redis was slow.

Accurate, technical and almost useless for this round. Every sentence is about the system or "the team". The manager cannot tell whether Ayesha designed the geohash index or read about it in a wiki.

#### Ayesha's second telling, after the manager's nudge

> The part I personally owned was the matching layer. In August 2024 our average time to assign a partner during dinner peak was 94 seconds, and about 7 percent of orders were cancelled before pickup. I proposed batching orders every two seconds instead of matching one by one, wrote the design note, and argued for it against a simpler fix my lead preferred. I built it over five weeks and ran it in one zone of Hyderabad first. Assignment time dropped to 38 seconds and cancellations fell to just under 4 percent, so we rolled it to all 14 zones.

> 💡 **Why the second telling wins**
> 
> It draws a clear line around Ayesha's own work, gives a before and after number, names a real disagreement and shows a careful rollout. Each of those is a thread the manager can pull, and each one has a real answer behind it.

---

## 5. The Four Questions Ayesha Was Asked

After the deep dive, the manager moved to classic behavioral questions. These four are typical of what candidates report from Uber manager rounds.

| Question | What it is really testing | Story Ayesha used |
|---|---|---|
| "Tell me about a time you disagreed with a senior engineer." | Ideas over hierarchy, using data | Batching versus the lead's simpler fix |
| "Describe a production issue you owned end to end." | Ownership under pressure | A Redis failover that froze assignments for 11 minutes |
| "Tell me about a time you had to cut scope to ship." | Judgement and trade offs | Dropping a partner rating feature to hit a festival launch |
| "When did you push back on a product request?" | Doing the right thing | Refusing to hide surge style delivery fees in checkout |

Each question came with two or three follow ups. On the production issue the manager asked, *"How did you know it was Redis and not the network?"* and then, *"What did you change so it cannot happen again?"* Ayesha had both answers because the incident note was written by Ayesha.

---

## 6. The Slip and the Recovery

Not everything went smoothly. On the scope cut question, Ayesha said the team dropped the partner rating feature "because there wasn't enough time". The manager asked, *"Who decided that, and how?"* Ayesha realised the honest answer was that the product manager decided it, and Ayesha had only agreed.

Instead of stretching the story, Ayesha said so directly, then added the part that was genuinely Ayesha's: estimating that the rating feature would add nine days of work and three new failure points, and writing the one page note that the product manager used to make the call. The manager nodded and wrote something down.

> To be fair, the final call was our product manager's. My part was the estimate. I broke the rating feature into tasks, found it would add about nine days and three new failure points just before Diwali traffic, and wrote that up in a one page note. That note is what the decision was based on.

Owning the limit of your role is not a weakness at Uber or anywhere else. Overclaiming and then getting caught on the third follow up is.

---

## 7. Uber Specific Signals Versus Generic Ones

A lot of Uber behavioral prep online is generic. These are the signals that came up again and again in Ayesha's round.

| Signal | Generic version | Uber flavoured version |
|---|---|---|
| Scale | "It handled a lot of traffic" | "Dinner peak went from 6,000 to 9,500 orders an hour" |
| Local context | "It worked well for users" | "Old city zones had poor GPS, so we added a fallback" |
| Real time pressure | "We fixed the bug quickly" | "Assignments froze for 11 minutes and I led the rollback" |
| Two sided marketplace | "Customers were happy" | "Wait time dropped and partners earned more per hour" |

You do not need to have worked at a ride sharing company. Any story with live traffic, a marketplace, maps or a city level difference maps neatly onto how Uber thinks about its own products.

---

## 8. Do and Avoid in the Uber Manager Round

**✅ Pros**

- Do: pick a deep dive project where you made the key decisions yourself.
- Do: draw a clear line between your work and the team's work.
- Do: bring before and after numbers for latency, cancellations or cost.
- Do: admit where someone else made the final call, then state your part.

**❌ Cons**

- Avoid: choosing the biggest project you were only loosely part of.
- Avoid: saying "we" for six minutes straight while describing architecture.
- Avoid: vague results like "performance improved a lot" with no figure.
- Avoid: stretching a story so it sounds like you owned every decision.

---

## 9. How Ayesha Prepared, and What Ayesha Would Change

Ayesha had two weeks between the design round and the manager round. Here is what that preparation looked like.

1. **Chose one deep dive project** and wrote it out in four layers: the problem, the design, the hard moment and the result, each with one number.
2. **Mapped six stories to Uber's norms**, so every likely question had a ready story and no story was used twice.
3. **Ran two mock rounds** with a friend at another product company who kept asking "which part did you decide?" until the answers got crisp.
4. **Rechecked every number** against old dashboards, so nothing in the round was a guess.

The one thing Ayesha would change is the opener. The mock rounds practised the behavioral questions but not the first two minutes of the deep dive. Starting with "the part I personally owned was..." would have saved the first six minutes.

---

## 10. Try This Today

Take 20 minutes and prepare your own Uber style deep dive.

- **Pick one project:** where you made at least two real decisions yourself.
- **Write the opening line:** "The part I personally owned was..." and finish it in one sentence.
- **Fill four layers:** the problem with a number, your design choice and its rival, the hard moment, and the result with a number.
- **Ask yourself three follow ups:** Who decided that? Why not the other option? How did you measure it?

If any follow up makes you say "the team" without naming your part, rewrite that layer until it is clearly yours.

---

## 11. How It Ended for Ayesha

The manager spent the last ten minutes answering Ayesha's questions about on call load and how the dispatch team ran experiments across cities. Six days later the recruiter called with an offer for SDE 2 in Hyderabad. The feedback shared on the call mentioned "clear ownership of the matching work" and "honest about where decisions were made by others".

The interesting part is the second comment. The recovery on the scope cut question, the moment Ayesha said "the final call was our product manager's", ended up counting in Ayesha's favour.

---

## 12. Key Takeaways

- Uber usually concentrates the behavioral signal in one hiring manager round near the end of the loop.
- The project deep dive is the main test, so start with what you personally owned.
- Each layer of the deep dive needs a number and a decision you made yourself.
- Map your stories to Uber's cultural norms, but never recite the norms back.
- Admitting where someone else made the call, then stating your own part, builds trust.
- Next up is **Startups**, which shows how behavioral rounds change when the interviewer is a founder and the team is twenty people.

