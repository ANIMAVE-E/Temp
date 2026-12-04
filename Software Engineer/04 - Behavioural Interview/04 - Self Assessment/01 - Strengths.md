# Strengths

*Behavioural Interview › Self Assessment*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/strengths

Siddharth had four years as a backend engineer at a logistics SaaS company in Hyderabad, running the services that tracked about 30,000 trucks a day. The phone screen with a fintech in Bengaluru was going well until the hiring manager asked a question Siddharth had heard a hundred times: *"What would you say is your biggest strength?"*

Siddharth answered in four seconds. *"I am a quick learner and very hard working."* The manager waited, then asked for an example. Siddharth talked about learning Kafka in two weeks, which was true, but could not say what that learning had changed for anyone. The manager moved on. The recruiter later shared one line of feedback: *"Strengths were generic, could not tie them to impact."*

The odd part was that Siddharth did have a real strength, and the whole team knew it. Over the previous year Siddharth had cut the team's on call pages from about 60 a week to 12 by hunting down noisy alerts and flaky jobs. That story never came up, because Siddharth had prepared a word, not a strength. This topic is about the difference.

![Map of this topic. At the top is the black Strengths header. Below it are six parts: what they ask, a strength with proof. The four part answer, claim, proof, impact and link. Picking one, where role need meets real evidence. Follow ups, how they test the claim. Generic vs specific, turning adjectives into skills. And Siddharth's answer, what changed.](../images/strengths/1796016990772-525578500.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Strengths Question Really Asks

> 💡 **In one line**
> 
> The strengths question asks you to name one thing you do better than most engineers at your level and prove it with a real story where that skill changed a result.

Interviewers do not need you to list virtues. They need a hypothesis they can test. When you say "I am good at debugging production issues", the interviewer can now ask about the worst incident you handled, how you found the cause and what happened after. A word like "hard working" gives them nothing to test, so it earns nothing.

There is a second check hidden in the question: **self awareness**. Engineers who know what they are genuinely good at also tend to know where they need help. A grounded answer tells the panel you see yourself clearly, which matters later when they ask about weaknesses and feedback.

---

## 2. The Many Forms of the Question

You will rarely hear only the textbook version. The same question comes in several shapes, and each one leans on a slightly different thing.

| How it is asked | What they want to hear |
|---|---|
| "What is your greatest strength?" | One lead strength with a story, not a list |
| "What would your manager say you are best at?" | A strength others have seen and would confirm |
| "Why should we hire you over other candidates?" | A strength tied directly to this role |
| "What do teammates come to you for?" | A strength that helps people around you |
| "Tell me about a time you were at your best." | A full story where the strength drove the result |

The manager version is the most revealing. Answering it with "they would say I am a perfectionist" sounds rehearsed. Answering it with "my manager put me on every payment incident last quarter because I find root causes fast" sounds like a real person in a real team.

---

## 3. Picking the Right Strength

A good strength sits where three things meet: the role needs it, you have proof of it, and people who worked with you would agree. If any one of the three is missing, the answer wobbles under follow ups.

![Decision flow for picking a strength. Start by listing six to eight strengths from real work. First check: does this role need it? If no, park it and keep it for another company. If yes, check: do you have a story with numbers? If no, dig for proof in dashboards, tickets and reviews. If yes, check: would a teammate agree? If not sure, pick a humbler wording that is closer to the truth. If yes, that is your lead strength, which you say first.](../images/strengths/1796016991806-187269523.png)

*Run every candidate strength through three checks. The one that survives all three goes first.*

Read the job description before you choose. A platform team that mentions on call and reliability will care about debugging and calm under pressure. A product team shipping customer features will care about turning vague requirements into working releases. A role leading two or three juniors will care about mentoring and clear reviews.

> **Note**
> 
> Keep two or three strengths ready, not one. The first answer uses your lead strength. If the interviewer asks "anything else?", you have a second story ready instead of reaching for an adjective.

---

## 4. Generic Words vs Specific Strengths

Most weak answers start with a generic adjective. The fix is to keep the spirit of the word but say what it looks like in engineering work.

| Generic word | Specific strength | Proof you could give |
|---|---|---|
| Hard working | Finishing long migrations without dropping them halfway | Moved 140 cron jobs to a scheduler over 3 months, all live |
| Quick learner | Becoming useful in an unfamiliar codebase within weeks | Fixed a billing bug in a Go service in week 2 after joining from Java |
| Team player | Unblocking others through clear reviews and docs | Cut average review wait on the team from 2 days to 6 hours |
| Problem solver | Finding root causes in messy production issues | Reduced on call pages from 60 a week to 12 |
| Good communicator | Explaining technical trade offs to product managers | Wrote the one page note that got a rewrite approved |
| Detail oriented | Catching risky changes before they ship | Added schema checks that blocked 9 bad migrations in a year |

Notice that every specific strength already hints at a story. That is the test. If you cannot imagine the next sentence being "for example, last year...", the strength is still too vague.

---

## 5. The Four Part Answer

A strong strengths answer runs about 90 seconds and has four parts. It is shorter than a full STAR story because the interviewer can always ask for more.

![The four part answer shown in two rows. First row: 1, claim, one specific skill, highlighted in yellow, leads to 2, proof, one real story. Second row: 3, impact, a number that moved, leads to 4, link, why it helps this team, shown in black as the final step.](../images/strengths/1796016992775-817119296.png)

*Claim it, prove it, show what changed, then connect it to the job in front of you.*

1. **Claim:** one sentence naming the strength in engineering terms.
2. **Proof:** the situation and what you personally did, in three or four sentences.
3. **Impact:** the result with a number, plus how others noticed it.
4. **Link:** one sentence on why this matters for the role you are interviewing for.

The link is the part candidates skip most often. Without it, the interviewer has to do the work of connecting your story to their team. With it, you have done that work for them, and it shows you read the role.

---

## 6. The Same Question, Two Answers

Here is the question Siddharth was asked, answered two ways: *"What would you say is your biggest strength?"*

#### The weak answer

> I would say I am a quick learner and very hard working. Whenever there is a new technology I pick it up fast, like I learned Kafka in two weeks. I also do not mind staying late to finish things. My team knows they can depend on me.

Every sentence is a claim and none is a proof. Learning Kafka quickly is fine, but the answer never says what got built or what improved.

#### The strong answer

> My strongest skill is finding the real cause of noisy production problems and fixing them for good. Last year our team of six was getting around 60 pages a week, and people were burning out on call. I volunteered to own it for a quarter. I exported eight weeks of alerts, grouped them, and found that three flaky batch jobs and one badly tuned disk alert caused about 70 percent of the noise. I fixed the jobs, rewrote the alert with my lead, and added a weekly 15 minute review of every page. By the end of the quarter we were at about 12 pages a week, and two teams copied the review format. Your team runs payment services with on call, so I think this is where I would add value fastest.

This answer names one skill, gives a time, a team size, two numbers and the candidate's own actions. It ends with a link to the new team.

> 💡 **Why the second answer wins**
> 
> A strength is only believable when it leaves a trace in the real world. The pages dropped from 60 to 12, two teams copied the review, and the candidate can explain every step. The interviewer can write "strong ownership of reliability, data driven" in the notes, which is exactly the signal a scoring guide looks for.

---

## 7. How Interviewers Test Your Strength

Expect the interviewer to probe the claim, not accept it. Each follow up is checking whether the strength is real and really yours.

| Follow up | What they are checking | How to handle it |
|---|---|---|
| "What was your part, not the team's?" | Ownership | Use "I" for your actions and name what others did |
| "How did you measure that?" | Whether the number is real | Name the source: dashboard, pager history, ticket count |
| "Can you give another example?" | Whether it is a pattern or a one off | Have a second, shorter story ready |
| "When did this strength cause a problem?" | Self awareness | Admit the overuse side honestly, then what you do about it |
| "Would your manager agree?" | Whether others see it | Mention review feedback or a role you were given because of it |

The "when did it cause a problem" follow up surprises people. Every strength has an overuse side. Someone strong at fixing root causes may spend too long on a fix when a quick patch was enough. Saying so calmly, with an example, makes the strength more believable, not less.

---

## 8. Matching the Strength to the Company

The same strength can be framed to fit what a company publicly says it values. Do not invent a new strength for each company, just choose which story to lead with.

| Company signal (public) | Strength that fits | Story angle |
|---|---|---|
| Amazon Leadership Principles such as Ownership and Dive Deep | Root cause debugging | You took a problem nobody owned and went into the data |
| Google's look for Googleyness and leadership | Helping others succeed | You raised the level of people around you without a title |
| Startups hiring for speed and range | Shipping end to end | You took a feature from vague idea to production alone |
| Platform and infra teams | Reliability and calm under pressure | You made on call or deployments safer with numbers |

> **Note**
> 
> Only use what a company says publicly, such as Amazon's 16 Leadership Principles. Do not claim inside knowledge of how a company scores, and do not quote people who work there.

---

## 9. Do vs Avoid

**✅ Pros**

- Do name one specific engineering skill and lead with it.
- Do back it with one real story that has a time and a number.
- Do end with a sentence linking it to this team's work.
- Do keep a second strength and story ready for "anything else?".
- Do admit the overuse side of your strength when asked.

**❌ Cons**

- Avoid listing four adjectives in a row with no proof.
- Avoid claims a teammate would laugh at if they heard them.
- Avoid fake modesty that turns the strength into nothing.
- Avoid strengths unrelated to the role, like event planning for a backend job.
- Avoid "I stay late" as proof, since it often reads as poor planning.

---

## 10. What Siddharth Changed

After the rejection, Siddharth spent one weekend rebuilding the answer from scratch.

1. **Wrote down seven strengths** and crossed out every one that had no story behind it. Quick learner and hard working both went.
2. **Pulled the numbers** from the pager history: 60 pages a week before, 12 after, and the 70 percent of noise traced to four sources.
3. **Asked two teammates** what they came to Siddharth for. Both said production issues, which confirmed the lead strength.
4. **Prepared a backup strength**, writing clear design notes, with a story about a one page note that got a queue migration approved.
5. **Practised the 90 second version** out loud until the link sentence came naturally for three different job descriptions.

Six weeks later Siddharth interviewed with a payments company in Bengaluru. The hiring manager asked the same question. Siddharth gave the on call story, and the next ten minutes were spent on follow ups about alert tuning. The offer came a week later, and the feedback mentioned "clear, measurable ownership of reliability". The same strength had been there all along. This time it came with proof.

---

## 11. Try This Today

- **List six strengths:** write them in engineering terms, not adjectives.
- **Cross out the unproven:** remove any strength without a real story from your own work.
- **Find one number:** for each survivor, check a dashboard, ticket count or review comment.
- **Write the four parts:** claim, proof, impact and link, for your top strength.
- **Test it:** ask yourself "what was your part?" and "when did this backfire?" and answer out loud.

If your answer fits in 90 seconds and survives both follow ups, it is ready for a real interview.

---

## 12. Key Takeaways

- The strengths question asks for a testable claim, so name a specific engineering skill, not an adjective.
- Pick a strength the role needs, you can prove and your teammates would confirm.
- Use the four part answer: claim, proof, impact with a number, and a link to the role.
- Expect follow ups on ownership, measurement and the overuse side of the strength.
- Keep a second strength with its own story ready for "anything else?".
- Next up is **Weaknesses**, which shows how to answer the harder half of this question honestly without hurting your chances.

