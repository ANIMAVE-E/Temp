# Customer Focus

*Behavioural Interview › Ownership & Accountability*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/customer-focus

Ankit had four years as a backend engineer at a health insurance startup in Gurugram. One sprint, Ankit picked up a clean ticket: *"Bring the claim submission API under 300 ms at p95."* It was sitting at 1.1 seconds. Two days of query tuning and one cache later, it was at 260 ms. The ticket moved to Done and the dashboard turned green.

A year later, Ankit interviewed at a large e-commerce company in Bengaluru. In the behavioral round the interviewer asked, *"Tell me about a time you went beyond what was asked for a customer."* Ankit told the latency story with real pride. The interviewer asked one follow up: *"How did the faster API change things for the people filing claims?"* Ankit did not know. Nobody had ever checked. The feedback later said the candidate was "execution focused, but the customer was missing from the stories".

That gap is what this topic is about. Customer focus is not a soft value you mention at the end of an answer. It is a specific signal that interviewers test with specific questions, and engineers who only talk about tickets keep missing it.

![Map of this topic. At the top is customer focus. Below it are six parts: what it means, the user and not the ticket. Your customer, users, teams and partners. What they ask, questions and follow ups. Two answers, weak versus strong. Hard trade offs, when users want too much. And Ankit's turnaround, what changed.](../images/customer-focus/1796017005339-310073550.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Customer Focus Means in an Interview

> 💡 **In one line**
> 
> Customer focus means you judge your work by what changed for the people who use it, and you can show times when that view made you do something different from what the ticket said.

The key phrase is **do something different**. Every engineer says they care about users. The interviewer is looking for a moment where caring about users actually changed a decision: you questioned a requirement, you looked at support data nobody asked you to look at, you delayed a launch, or you pushed for a small fix that was not on the roadmap.

Amazon puts this first in its public Leadership Principles as **Customer Obsession**: leaders start with the customer and work backwards. Most Indian product companies test the same idea under other names, because their users leave the moment something is slow or confusing.

---

## 2. Ticket Thinking Versus Customer Thinking

Ankit's latency fix was good engineering. The problem was where the thinking stopped. Here is the difference interviewers listen for.

| Question | Ticket thinking | Customer thinking |
|---|---|---|
| When is the work done? | When the ticket is closed | When the user's problem is actually smaller |
| What do you measure? | Latency, coverage, story points | Drop off, complaints, time saved for the user |
| What do you read? | The ticket and the spec | The ticket, support tickets, reviews, call recordings |
| What if the spec looks wrong? | Build it anyway | Ask why, with data, before building |
| What do you say in the interview? | "I reduced p95 to 260 ms" | "Claims that used to fail now go through" |

When Ankit later went back to the same project, the real story turned out to be one step past the ticket.

![Two rows. Top row: the ticket, cut claim API latency, leads to ticket done at 300 ms, which leads to the highlighted step, look past it and read 50 support tickets. Bottom row: the real pain found, big PDF uploads fail silently, leads to fixing the real thing with compression and clear errors, which leads to the customer result, tickets down 80 percent.](../images/customer-focus/1796017005936-691650520.png)

*The ticket was one step. The customer story starts when you look past it.*

---

## 3. Who Counts as Your Customer

Many backend, platform and infra engineers think they have no customer stories because they never talk to end users. That is not true. Your customer is whoever depends on your work.

| Your role | Your customer | A customer focused story looks like |
|---|---|---|
| Product backend | App users | Fixing a confusing error that caused 3,000 support calls a month |
| Platform or infra | Other engineering teams | Cutting deploy time from 40 to 8 minutes after watching teams wait |
| Data engineering | Analysts and business teams | Making a daily report land at 9 AM instead of noon so sales can use it |
| Mobile | Users on cheap phones and slow networks | Shrinking the app by 18 MB after reviews from tier 3 cities |
| Fresher or intern | Your mentor, your users in a college project | Changing a feature after five classmates could not use it |

> **Note**
> 
> Internal customers are fully valid at every company. Interviewers only want to see that you identified who your work served and checked whether it actually helped them.

---

## 4. Questions You Will Hear

Customer focus questions come in a few common shapes. Recognise the shape and you will pick the right story faster.

- "Tell me about a time you went above and beyond for a customer."
- "Describe a time you used customer feedback to change something you built."
- "Tell me about a time a customer asked for something you did not agree with."
- "Give an example of a decision where the customer's interest and the team's interest did not match."
- "How do you know whether something you shipped helped users?"

The follow ups are where the signal really comes from.

| Follow up | What they are really checking |
|---|---|
| "How did you find out about the problem?" | Whether you looked for user signals yourself or waited to be told |
| "How many users did it affect?" | Whether you sized the problem with data |
| "What did you give up to do this?" | Whether you understand cost, not only kindness |
| "How did you know it worked?" | Whether you measured the user outcome, not only the system metric |
| "Did you ever tell the customer?" | Whether you closed the loop |

---

## 5. The Same Question, Two Answers

The question: *"Tell me about a time you went beyond what was asked for a customer."*

#### Ankit's first answer

> I always keep the customer in mind while building. In my last company I was asked to improve the claim API performance. I optimised the queries and added caching and brought p95 down from 1.1 seconds to 260 ms, which improved the customer experience a lot. I believe performance is a big part of customer satisfaction.

The numbers are real, but they are system numbers. The customer appears only in a claim that the experience "improved a lot", with no proof. And the work was exactly what the ticket asked, so it is not "beyond" anything.

#### Ankit's answer one year later

> In June, after finishing a latency ticket on our claims API, I read 50 recent support tickets about claims because I wanted to see if users noticed. Almost none mentioned speed. About 30 said the same thing: they uploaded a hospital bill, pressed submit and nothing happened. I checked the logs and found that PDFs above 5 MB were rejected by our gateway with no error shown, and that was hitting around 2,300 users a month, mostly people scanning bills on phones. It was not on any roadmap, so I wrote a one page note with those numbers for my manager and asked for four days. I added compression on the client, raised the limit to 15 MB and showed a clear message for anything larger. In the next two months, upload related tickets fell from about 2,300 to 400 a month and claim completion went from 61 to 78 percent.

Same engineer, same project. The second answer starts with a user signal Ankit went looking for, sizes it, shows a trade off (four days taken from the roadmap), names Ankit's own actions and ends with a result measured on the user side.

> 💡 **Why the second answer wins**
> 
> It proves that the customer changed what Ankit did. Without that change, any story is just a work story with the word customer added. Interviewers can follow up on the support tickets, the 5 MB limit or the four days, and every follow up has a real answer.

---

## 6. How a Strong Customer Story Moves

Good customer stories follow a recognisable path. Use this flow to check your own story before the interview.

![Flow of a customer focused decision. It starts at the top with a customer signal, such as a complaint, a drop off or an odd metric. Next you size it with data, asking how many users and how often. Then a decision: is it worth fixing now? If yes, you ship the smallest useful fix and measure it. If not now, you say no clearly, with a workaround and a date. Both paths end in closing the loop by telling support and users.](../images/customer-focus/1796017006631-568854264.png)

*A customer story is not only the fix. Sizing the problem and closing the loop are what make it convincing.*

Two steps are skipped most often. **Sizing**, because interviewers distrust stories where one loud complaint drove a big change. **Closing the loop**, because telling support or the users that the problem is fixed shows you care about the person, not just the bug.

---

## 7. When the Customer Is Not Always Right

Senior interviewers often push past the happy story. They ask about a time you said no to a customer, or a time the customer wanted something that would hurt them or other users. Customer focus does not mean doing whatever is asked. It means serving the real need behind the request.

| Situation | Weak response | Customer focused response |
|---|---|---|
| A big client wants a custom feature in 2 weeks | Build it and skip tests | Ask what problem it solves, ship a smaller version that covers 80 percent of it safely |
| Users ask to remove an OTP step | Remove it because they asked | Keep the security, but cut OTP time from 45 to 10 seconds with auto read |
| Sales promises a date your team cannot hit | Stay quiet and miss the date | Tell the customer early, with a realistic date and a workaround |
| One user complains loudly on Twitter | Drop everything | Check how many users share the issue before changing priorities |

Saying no clearly and early, with a better option, is often the most customer focused thing an engineer can do.

---

## 8. Do and Avoid

**✅ Pros**

- Do name the user and what was hard for them, in their words if you can.
- Do show where you found the signal: support tickets, reviews, logs, a sales call.
- Do give a user side result such as fewer complaints, higher completion or time saved.
- Do mention what you gave up, such as roadmap time, to help the customer.
- Do pick one story where you said no to a customer for their own good.

**❌ Cons**

- Avoid using the word customer without describing an actual person or group.
- Avoid stories where the ticket was simply done well and nothing more.
- Avoid only system metrics like latency or uptime with no user impact attached.
- Avoid stories where you said yes to everything and the team paid for it.
- Avoid blaming product or sales for ignoring users while you did nothing.

---

## 9. Where to Find Your Customer Stories

Most engineers have customer stories already. They just never framed them that way. Go through these places from your last two years of work.

1. **Support and on call history.** Search old Jira or Freshdesk tickets for issues you fixed that users reported. Note the count.
2. **Product dashboards.** Look for funnels you touched: sign up, checkout, KYC, claim submission. Any drop off you improved is a story.
3. **App store or Play Store reviews.** If you ever fixed something after reading reviews, that is a strong start.
4. **Internal teams you served.** A tool, an API or a pipeline that another team relied on, and what you changed after watching them use it.
5. **Times you pushed back.** A requirement you questioned because it would confuse or hurt users.

Aim for two stories: one where you went beyond the ticket, and one where you said no or reshaped a request.

---

## 10. What Ankit Changed

After the rejection, Ankit went back through a year of work with one question: where did a user's problem actually get smaller because of something I did? The latency ticket was not the answer. The upload fix that came after it was, and Ankit had nearly forgotten it because it never had its own ticket.

Ankit pulled the numbers from the support tool and the claims dashboard, wrote the story in under three minutes and practised four follow ups with a friend. Ankit also prepared a second story about refusing to let a partner hospital skip a document check that would have caused rejected claims for patients later.

At the next interview, a fintech company in Bengaluru, the hiring manager asked about a time Ankit used customer feedback. Ankit told the upload story. The follow ups were about the 50 tickets, the 5 MB limit and the four days. All three had real answers. The offer letter came a week later, and the recruiter shared one line of feedback: "Clear evidence of working backwards from users."

---

## 11. Try This Today

Spend 20 minutes on this before the next topic.

- **Pick one shipped piece of work:** something from the last year that real users or a real team depended on.
- **Find one user signal:** a support ticket, review, message or metric that shows how it affected them.
- **Write two lines:** what changed for the user, with one number, and what you personally did to cause it.
- **Test it:** ask yourself "How did you know it worked?" If the answer is a system metric only, keep digging.

---

## 12. Key Takeaways

- Customer focus is shown by a moment where the user changed what you did, not by saying you care.
- Ticket done is not the same as user helped. Measure the result on the user's side.
- Your customer can be app users, other teams, analysts or partners. Name them clearly.
- Size the problem with data and close the loop with the people affected.
- Keep one story where you said no or reshaped a request for the customer's real need.
- Next up is **Explaining Complex Ideas**, which shows how to make a technical concept clear to people who do not write code.

