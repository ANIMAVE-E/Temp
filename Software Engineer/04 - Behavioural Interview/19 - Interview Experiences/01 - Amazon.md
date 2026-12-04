# Amazon

*Behavioural Interview › Interview Experiences*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/amazon-interview-experience

Kritika had four years at a logistics startup in Gurugram, working on the shipment tracking service that handled about 3 lakh parcels a day. In August a recruiter from Amazon reached out about an SDE 2 role in Hyderabad. Kritika cleared the online assessment in a week, cleared the phone screen a week later and then saw the invite for the final loop: five rounds of about an hour each, all on one day, over video.

The recruiter's email had one line that Kritika read three times: *"Every interviewer will ask questions based on our Leadership Principles. Please prepare examples using the STAR format."* Kritika had prepared for coding for two months and had exactly zero written stories. With eleven days left, Kritika opened a blank sheet and wrote the sixteen principle names down the left side.

This topic walks through that loop as Kritika lived it: what each round felt like, where one answer nearly fell apart and what the recruiter said a week later. Kritika is fictional, but the format, the principles and the bar raiser role are all public.

![Map of this topic. At the top is the Amazon behavioral round. Below it are six parts: how Amazon thinks, with the principles in every round. The follow ups, how interviewers dig for data. The loop, the online assessment, the screen and four to five rounds. The bar raiser, one interviewer with the long view. The story bank, stories mapped to principles. And Kritika's offer, what made it work.](../images/amazon-interview-experience/1796017442964-186009256.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. How Amazon Thinks About the Behavioral Round

> 💡 **In one line**
> 
> At Amazon there is usually no single behavioral round: every interviewer in the loop is assigned a few Leadership Principles and spends part of the hour asking for real stories that show them.

This changes how you prepare. At Amazon a vague story in a coding round can pull that whole round down, because the interviewer writes feedback on both the code and the principles.

Amazon publishes its **16 Leadership Principles** on its jobs site and openly tells candidates to prepare stories for them. There is no secret list. The difficulty is not knowing the principles. It is having enough real, specific stories that each one survives ten minutes of questions.

> I knew every principle by name. What I did not have was a story for Earn Trust that was not also my story for Ownership.

That was Kritika's note after the first mock interview with a friend, and it shaped the whole preparation.

---

## 2. The Loop, Round by Round

For SDE roles in India the shape is usually the same, though the number of rounds changes with level and team.

![The Amazon hiring path in two rows. First row: an online assessment with coding problems and a work style survey, then a phone screen with one coding round, then the loop of four to five rounds highlighted in yellow. Second row: the bar raiser, who is one of the rounds inside the loop, highlighted in yellow, then the debrief where all interviewers meet, and finally the hire or no hire decision.](../images/amazon-interview-experience/1796017443882-372310805.png)

*The behavioral part is spread across the whole loop, and the debrief puts every interviewer's notes side by side.*

| Round in Kritika's loop | Main focus | Principle questions asked |
|---|---|---|
| Round 1, coding | Arrays and a graph problem | Customer Obsession, about 15 minutes |
| Round 2, coding | Design a rate limiter class | Have Backbone; Disagree and Commit, about 20 minutes |
| Round 3, system design | Package tracking at scale | Dive Deep and Think Big, woven into the design |
| Round 4, hiring manager | Mostly behavioral | Ownership, Deliver Results, Earn Trust |
| Round 5, bar raiser | Mostly behavioral plus one small problem | Learn and Be Curious, Bias for Action, a failure story |

> **Note**
> 
> Many candidates never find out which round was the bar raiser. Treat every round as the one that decides.

---

## 3. The 16 Principles and the Ones You Will Hear Most

You need a story for every principle, but some come up far more often in SDE loops. These are the ones Kritika was asked about, with the real question wording that is common across candidate reports.

| Principle | Typical question | What a strong story shows |
|---|---|---|
| Customer Obsession | Tell me about a time you went out of your way for a customer. | You started from the customer's problem, not your task list |
| Ownership | Tell me about something you fixed that was not your job. | You acted for the long term beyond your own scope |
| Dive Deep | Tell me about a problem you solved by digging into data. | You knew the details and checked the root cause yourself |
| Have Backbone; Disagree and Commit | Tell me about a time you disagreed with your manager. | You challenged with data, then committed fully to the decision |
| Deliver Results | Tell me about a deadline you nearly missed. | You cut scope smartly and still shipped what mattered |
| Bias for Action | Tell me about a decision you made without all the data. | You took a reversible step quickly and measured it |
| Earn Trust | Tell me about a time you admitted a mistake. | You owned it openly and fixed the trust, not only the bug |

The other nine are Leaders Are Right A Lot, Invent and Simplify, Learn and Be Curious, Hire and Develop the Best, Insist on the Highest Standards, Think Big, Frugality, Strive to be Earth's Best Employer, and Success and Scale Bring Broad Responsibility. The last two were added in 2021 and come up less often for SDE 2.

---

## 4. Building the Story Bank in Eleven Days

Kritika's first list had six stories and four were about the same tracking service migration. That is a classic problem: one big project gets stretched over every principle.

| Story | Main principle | Backup principle |
|---|---|---|
| Webhook retries flooding a partner API at 2 AM | Ownership | Bias for Action |
| Pushing back on dropping idempotency keys | Have Backbone | Insist on the Highest Standards |
| Finding why 4 percent of scans were duplicated | Dive Deep | Customer Obsession |
| Cutting a dashboard to ship the API by Diwali sale | Deliver Results | Frugality |
| Wrong cache TTL that showed stale delivery dates | Earn Trust | Learn and Be Curious |
| Onboarding two interns onto the scan pipeline | Hire and Develop the Best | Earn Trust |

The rule Kritika followed: every principle gets one main story and one backup, and no story is the main one for more than one principle. With nine real stories that covered all sixteen, nothing had to be stretched.

---

## 5. Round 2: The Disagree and Commit Question

Twenty minutes into the second coding round, the interviewer closed the code editor and asked: *"Tell me about a time you strongly disagreed with your manager."*

#### The answer Kritika gave in the first mock

> I usually disagree in a respectful way. Once my manager wanted to skip some checks to save time and I explained why that was risky. In the end we found a middle path and everyone was happy with it.

This answer shows nothing an interviewer can write down. There is no decision, no data, no risk and no clear point where Kritika either won the argument or committed to a decision that went the other way.

#### The answer Kritika gave in the real loop

> In March our manager wanted to drop idempotency keys from the new scan API to hit a launch date two weeks out. I disagreed because our partner couriers retried requests, and in the old system about 4 percent of scans were duplicates. I pulled three weeks of logs, showed that duplicates would create around 12,000 wrong status updates a day, and proposed keeping keys only on the two write endpoints, which was two days of work instead of five. My manager agreed to that version. We launched on time and duplicate updates dropped to almost zero in the first month.

Every Amazon follow up has something to hold on to here: the logs, the 4 percent, the cut down proposal, the result. It also shows both halves of the principle. Kritika spoke up with data and offered a smaller version instead of fighting for all or nothing.

> 💡 **Why the second answer wins**
> 
> Amazon interviewers write down specific evidence, which candidates often hear called data points. The strong answer gives four of them in under a minute: a real number from logs, a cost estimate, a trade off and a measured result. The weak answer gives none, so the feedback can only say "not enough evidence".

---

## 6. How the Follow Ups Dug In

The first answer took under three minutes. The follow ups took the next twelve, and this is where Kritika's preparation paid off.

![Flow of one Amazon principle question. The interviewer asks about a time you disagreed with your manager. You give a three minute first answer in STAR format. Then come three follow ups in a chain: what data did you have, what did your manager say, and what if they had still said no. The final check is whether you spoke up and then committed. If yes, it is a strong data point showing Have Backbone. If no, it is a weak data point because you went along quietly or dug in.](../images/amazon-interview-experience/1796017444609-375978000.png)

*One question becomes a chain of follow ups, each one checking a different part of the principle.*

| Follow up Kritika heard | What it was checking |
|---|---|
| "How did you get the 4 percent number?" | Dive Deep: did you look at the data yourself? |
| "What did your manager say first?" | Whether the disagreement was real or softened in hindsight |
| "What if your manager had still said no?" | The commit half: would you back the final call? |
| "What would you do differently?" | Learn and Be Curious, and honesty about gaps |

The third follow up is the one most candidates miss. Kritika's answer: *"I would have shipped without the keys, written down the risk in the launch note and added an alert on duplicate scans so we would know in the first hour."* That single line shows the commit part of the principle.

---

## 7. The Bar Raiser Round

Amazon describes the bar raiser publicly as a trained interviewer, usually from outside the hiring team, whose job is to make sure every hire raises the overall bar. The bar raiser has a strong voice in the final decision, so the hiring team cannot simply outvote a clear concern.

Kritika's round five felt different. The interviewer spent almost 45 minutes on two stories and asked *"Why?"* more times than all other rounds together.

- "Tell me about your biggest failure in the last two years."
- "You said you decided quickly. What was the risk if you were wrong?"
- "What did you learn that you still use today?"

This is where Kritika nearly slipped. In the cache TTL story Kritika said *"we found the issue"*, and the bar raiser asked straight away: *"Who found it?"* The honest answer was a support engineer who saw complaints first. Kritika said so, then explained the part that was truly Kritika's: tracing 9,000 stale delivery dates to a 24 hour TTL and writing the fix and the customer message in one evening. Being honest about who found it made the rest of the story more believable, not less.

---

## 8. What Ends Up in the Debrief

After the loop, interviewers write feedback and meet in a debrief. You never see the notes, but the evidence that helps or hurts is well known.

| Signal in your answer | How it tends to read in feedback |
|---|---|
| "I" with clear actions and decisions | Owned the work, clear evidence for the principle |
| Numbers from your own systems | Dives deep, knows the details |
| A real mistake you admit and fix | Earns trust, self critical |
| "We" all the way through | Unclear what the candidate did personally |
| Same story used in two rounds | Thin experience, limited range |
| Blaming a manager or another team | Low ownership, risk for team trust |

---

## 9. Do vs Avoid in an Amazon Loop

**✅ Pros**

- Do prepare a main and a backup story for every one of the 16 principles.
- Do say "I" for your actions and name others for their parts.
- Do bring numbers you can explain: where they came from and how you measured them.
- Do include one honest failure with what changed afterwards.

**❌ Cons**

- Avoid stretching one big project across every principle.
- Avoid hiding behind "we" until the interviewer cannot find you in the story.
- Avoid round numbers you cannot defend when someone asks how you know.
- Avoid failure stories where the failure was really someone else's.

---

## 10. What Worked for Kritika

A week after the loop the recruiter called with an offer for SDE 2 in Hyderabad. The feedback shared on the call was short: strong ownership, very clear examples with data, and good self awareness in the failure story. Looking back, Kritika put the result down to five habits.

1. **Wrote nine stories, not six,** so no story had to cover more than one main principle.
2. **Checked every number** against old dashboards and Slack threads, so each one could be explained in one line.
3. **Practised the third follow up** for each story: what if the decision had gone the other way?
4. **Kept a one line list** next to the camera with the story used in each round, to avoid repeats.
5. **Told the truth about small details** like who found the cache bug, which made the big claims easier to believe.

---

## 11. Try This Today

Spend about 20 minutes on this before the next topic.

- **Write the 16 principles:** down the left side of a page, exactly as Kritika did.
- **Fill in one story per row:** from your real work, even if some rows stay empty for now.
- **Circle any repeats:** and find a different story for every principle that shares a main story.
- **Pick Have Backbone:** and answer out loud, then answer "What if your manager had still said no?"

---

## 12. Key Takeaways

- At Amazon almost every round, including coding, includes Leadership Principle questions.
- Prepare a main and a backup story for each of the 16 principles, with no story doing double duty as a main one.
- Interviewers collect specific evidence, so numbers, decisions and results matter more than polish.
- The bar raiser digs deepest with repeated "Why?" and "Who did that?" questions, so honesty about details is essential.
- The debrief compares every round, so range across stories matters as much as one great answer.
- Next up is **Google**, which walks through how a Googleyness and Leadership round feels very different from an Amazon loop.

