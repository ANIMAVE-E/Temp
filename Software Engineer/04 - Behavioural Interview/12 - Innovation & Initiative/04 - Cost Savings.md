# Cost Savings

*Behavioural Interview › Innovation & Initiative*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/cost-savings

Rhea had six years as a backend engineer at an edtech company in Noida with about 2 lakh monthly active learners. Over one year the AWS bill climbed from ₹18 lakh to ₹31 lakh a month while active users grew only about 20 percent. The CTO posted the bill in the engineering channel with one line: *"Can someone explain this?"* Nobody replied for two days. Rhea opened the billing console that weekend and started grouping the costs by service.

Over the next two months Rhea cut about ₹8.5 lakh a month from the bill without a single outage. Around the same time, the platform lead bought a one year Savings Plan, which took off another ₹2.5 lakh. A year later, in a behavioral round at a SaaS company in Gurugram, Rhea said, *"I reduced our AWS bill by 35 percent."* The interviewer asked, *"How much of that came from pricing commitments and how much from usage changes?"* Rhea paused, then admitted part of it was the Savings Plan, but could not say how much.

The feedback said the story was *"impressive but hard to attribute"*. Rhea had saved real money and still lost credibility in one follow up. This topic shows how to tell a cost savings story with before and after numbers that survive questioning, and how to claim exactly what you did.

![Map of this topic. In the centre is cost savings. Around it are six parts: what counts, real rupees that recur. Why they ask, frugality and judgement. Where savings hide, in cloud bills, licences and vendors. Before and after, numbers that hold up. Savings without damage, quality stays the same. And Rhea's cloud bill, 8.5 lakh a month saved.](../images/cost-savings/1796017395743-579903091.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Cost Savings Story Is

> 💡 **In one line**
> 
> A cost savings story shows how you found money the company was wasting, removed the waste without hurting customers or reliability, and proved the saving with a clear baseline, a clear after number and an honest account of what you personally did.

For engineers, the money is usually in infrastructure, but not always. Unused SaaS licences, an expensive vendor API called far more than needed, an SMS provider sending duplicate OTPs and a third party tool that could be replaced are all fair game.

Two things separate a strong story from a weak one. The saving is **recurring**, such as ₹8.5 lakh every month, not a one time credit. And it is **attributed**: you can say which part came from your work and which part came from someone else.

---

## 2. Why Interviewers Ask About It

Cost stories test ownership in its purest form. Nobody assigns you a cloud bill. Caring about money that is not yours, and doing something about it, says a lot about how you will behave on their team.

| Company | Public signal this maps to | What they listen for |
|---|---|---|
| Amazon | Leadership Principles Frugality and Ownership | You did more with less and treated company money as your own |
| Google | Leadership and role related knowledge | You understood the system well enough to find real waste |
| Meta | Driving results | A measurable outcome with a clear before and after |
| Indian SaaS and startups | Runway and unit economics | You lowered cost per user, not just the total bill |

Typical ways the question is asked:

- "Tell me about a time you saved your company money."
- "Describe a time you did more with less."
- "Tell me about a time you reduced cost without reducing quality."
- "Have you ever pushed back on spending? What happened?"

---

## 3. Where Engineers Usually Find Savings

Strong candidates show they knew where to look. Most engineering waste falls into a few familiar buckets.

| Area | Typical waste | Typical fix |
|---|---|---|
| Logs and monitoring | Debug logs in production, kept forever | Retention limits, log levels, archive to cheaper storage |
| Storage | Old files in the most expensive tier | Lifecycle rules to cheaper tiers, delete unused copies |
| Non production | Dev and staging running all night and weekend | Scheduled shutdown outside working hours |
| Compute and databases | Instances sized for a peak that never came | Rightsize using a few weeks of usage data |
| Vendors and licences | Seats nobody uses, duplicate API calls | Audit seats, cache responses, renegotiate |

> **Note**
> 
> Pricing commitments like reserved capacity or savings plans also cut bills, but they are usually a finance or platform decision. If someone else made that call, say so. Claiming it as your own is the fastest way to lose the interviewer's trust.

---

## 4. Before and After Numbers That Hold Up

A cost number is only as good as its baseline. Interviewers will check that you compared the same thing, over the same period, and that something else did not cause the drop.

![Six steps of a cost savings project in two rows. First row: baseline, the monthly cost by item. Find the drivers, top items first, highlighted. Fix safely, one change at a time. Second row: measure again, the same items over the same period. Normalise, cost per user or per order, highlighted. Keep it down, with alerts and owners.](../images/cost-savings/1796017396491-525170078.png)

*Baseline and normalising are the two steps most candidates skip, and the two interviewers probe most.*

Here is Rhea's breakdown, rebuilt from the billing console after that tough interview.

| Item | Before per month | After per month | What Rhea changed |
|---|---|---|---|
| Logs | ₹3.8 lakh | ₹0.9 lakh | 30 day retention, debug logs off in production |
| Video storage | ₹4.2 lakh | ₹1.6 lakh | Lifecycle rules for old lectures, removed unused 4K copies |
| Dev and staging | ₹3.1 lakh | ₹1.2 lakh | Shut down nights and weekends on a schedule |
| Read replicas | ₹2.6 lakh | ₹1.5 lakh | Rightsized after four weeks of CPU data |
| Total | ₹13.7 lakh | ₹5.2 lakh | About ₹8.5 lakh a month, roughly ₹1 crore a year |

> 💡 **Normalise the number**
> 
> Traffic changes during any project. If users drop, the bill drops on its own. Quote a per unit cost as well, such as cost per monthly active learner. From Rhea's changes alone it fell from about ₹15.5 to about ₹11.3 while traffic stayed flat, which proves the saving was real.

---

## 5. Is the Saving Really Yours?

Before you quote any number, run it through this check. It is exactly what a sharp interviewer will do in their head.

![Check for whether a saving is really yours. Start: the bill went down. First question: did traffic also drop? If yes, compare per unit, such as cost per user or order. Then ask: was it a pricing deal or a usage change? If a pricing deal, credit the buyer and say who did it. If a usage change, it is your saving, quote it with the period.](../images/cost-savings/1796017397197-204579490.png)

*Separate traffic, pricing and usage before you claim a number.*

In Rhea's case the total bill dropped by about ₹11 lakh. Only ₹8.5 lakh of that came from usage changes Rhea led. The other ₹2.5 lakh was the Savings Plan the platform lead bought. Saying this split clearly makes the ₹8.5 lakh more believable, not less.

---

## 6. The Same Question, Two Answers

The question: *"Tell me about a time you saved your company money."*

#### Rhea's first answer

> Our AWS bill was very high, so I took the initiative to optimise it. I looked at all the services and made a lot of improvements, and we reduced the bill by around 35 percent. Management was very happy with the result.

"Around 35 percent" sounds big, but it hides two problems. It mixes Rhea's work with someone else's, and it never says what was changed. The interviewer has to drag every detail out, and the first follow up exposes the gap.

#### Rhea's answer five months later

> Last year our AWS bill went from ₹18 lakh to ₹31 lakh a month while users grew only 20 percent. I grouped the bill by service and found four items worth about ₹13.7 lakh a month: logs kept forever, old lecture videos in the most expensive storage tier, dev environments running all night and oversized read replicas. I fixed them one at a time over eight weeks, starting with logs because it had zero customer risk. For the replicas I collected four weeks of CPU data before resizing, and I checked p95 latency for a week after. Those four items dropped to ₹5.2 lakh, so about ₹8.5 lakh a month, close to ₹1 crore a year. Our platform lead separately bought a Savings Plan that saved another ₹2.5 lakh, which was not my work. From my changes alone, cost per active learner went from about ₹15.5 to ₹11.3.

This answer has a baseline, a clear cause, a priority order based on risk, proof that quality held and an honest split of credit. The line about the Savings Plan is what makes everything else believable.

---

## 7. Follow Ups You Should Expect

| Follow up | What they are really checking |
|---|---|
| "How did you know traffic did not just drop?" | Whether you normalised the number |
| "What did you change first, and why?" | Whether you prioritised by size and risk |
| "Did anything get slower or break?" | Whether you protected quality while cutting |
| "Is the saving still holding today?" | Whether you built alerts and owners to keep it |
| "Did anyone push back?" | How you convinced teams to give up resources |
| "How much of this was your work?" | Whether you claim credit honestly |

---

## 8. Saving Money Without Damaging Quality

A cost cut that causes an outage is not a saving. Interviewers listen carefully for how you protected customers, because careless cost cutting is a real risk in any team.

- **Start with zero risk items:** logs, unused storage and idle dev environments before anything customers touch.
- **Use data before resizing:** a few weeks of real usage, not a guess.
- **Watch a quality metric:** latency, error rate or job completion for a week after each change.
- **Keep a rollback:** one command or one setting to undo the change.
- **Make it stick:** budget alerts, cost tags per team and a named owner, so the waste does not creep back.

Rhea also faced pushback. The data team did not want staging shut down on weekends because of occasional Saturday jobs. Rhea added a simple Slack command to start staging on demand, and the objection disappeared. Small details like this show you worked with people, not around them.

---

## 9. Myth vs Reality

**✅ Pros**

- Reality: a smaller saving you can fully explain beats a huge one you cannot.
- Reality: crediting a pricing deal to the person who made it raises your credibility.
- Reality: recurring monthly savings matter far more than a one time credit.
- Reality: cost per user or per order is often a stronger number than the total.

**❌ Cons**

- Myth: the bigger the percentage, the better the story.
- Myth: every rupee the bill dropped during your project counts as yours.
- Myth: any saving is good, even a one time refund from a vendor.
- Myth: the total bill is the only number that matters.

---

## 10. What Rhea Changed

1. **Rebuilt the baseline.** Rhea exported twelve months of billing data and grouped it by service, so every number had a source.
2. **Split the credit.** Usage changes Rhea led went in one column, the Savings Plan in another.
3. **Added a per unit number.** Cost per active learner turned a scary total into a clear trend.
4. **Practised the follow ups** with a friend who asked only one thing again and again: *"How do you know?"*

Five months later, at a fintech in Bengaluru, the interviewer asked the same kind of question. When the follow up about pricing commitments came, Rhea answered before it was finished. The feedback mentioned *"strong ownership, precise numbers and honest attribution"*, and Rhea got the offer.

---

## 11. Try This Today

Take 20 minutes and build one cost story from your own work.

- **Find the money:** a cloud service, a licence, a vendor or an API bill you reduced or could reduce.
- **Write the baseline:** the monthly cost before, from a real source.
- **Write the after:** the same item, the same period length, after your change.
- **Normalise it:** cost per user, per order or per request.
- **Split the credit:** what you did and what anyone else did.

If you have never cut cost, look at your team's bill this week. There is almost always a log group or an idle environment waiting.

---

## 12. Key Takeaways

- A cost savings story needs a baseline, an after number and the period, in rupees.
- Recurring savings matter far more than one time credits.
- Normalise with cost per user or per order so traffic changes cannot explain the drop.
- Split credit honestly between your usage changes and anyone else's pricing deals.
- Show how you protected quality and how the saving stays in place.
- Next up is **Technical Innovations**, which covers stories about introducing a new technical idea that changed how your team builds.

