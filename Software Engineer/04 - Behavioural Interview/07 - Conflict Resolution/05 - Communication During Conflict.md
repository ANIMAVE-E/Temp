# Communication During Conflict

*Behavioural Interview › Conflict Resolution*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/communication-during-conflict

Anjali had four years of frontend experience at a travel booking company in Hyderabad. One Saturday morning in peak holiday season, hotel checkout started failing. Within 40 minutes about 18,000 bookings had failed, worth roughly 1.2 crore rupees. In the incident channel, with more than 60 people watching, Anjali typed: *"This is clearly a backend bug. We flagged this exact API last sprint and nobody listened."*

The message got a dozen reactions. Rohit, the backend lead, replied with a screenshot of an old ticket and a line about the frontend retrying too aggressively. For the next hour the channel argued about whose fault it was. The fix itself took ten minutes once both sides looked at the same logs, but the outage lasted three hours. On Monday, Anjali's manager said quietly: *"You were partly right. It did not matter, because of how you said it."*

Eight months later, in a behavioral round at a SaaS company in Bengaluru, Anjali was asked about a conflict with a coworker and told this story, still describing Rohit as defensive. The rejection note said the answer showed *"limited self awareness about own role in the conflict"*. This topic is about the skill that note was pointing at.

![Map of this topic. At the top is the black header node, communication during conflict. Below it a dashed box holds six parts in two rows of three. What it means: how you speak when things are tense. Why they ask: trust under pressure. Words that inflame and what to say instead. The calm sequence: six moves in order. Choosing the channel: thread, call or document. And Anjali's second attempt, shown in grey: what changed.](../images/communication-during-conflict/1796017118488-886109919.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What This Skill Actually Is

> 💡 **In one line**
> 
> Communication during conflict is the set of choices you make about what to say, where to say it and in what order, so that a disagreement moves towards a decision instead of turning into a fight about who is right.

It is not about being soft or avoiding disagreement. Strong engineers disagree all the time. The difference is that their disagreements end with a decision and both people still willing to work together on the next project.

In an interview, this topic appears inside almost every conflict question. The interviewer is less interested in who was right and more interested in how you talked while it was happening.

---

## 2. Why Interviewers Listen for It

Every team has conflict. What a company cannot afford is someone who turns ordinary disagreements into long feuds, or who goes silent and resentful. Your words in a story reveal which one you are.

| What they listen for | Strong signal | Red flag |
|---|---|---|
| How you describe the other person | Neutral, names their reasoning | Labels like defensive, lazy or political |
| Where the conversation happened | Moved to private or a call when tense | Argued in a public thread or a big meeting |
| Who spoke first | You asked before you asserted | You opened with your conclusion |
| How it ended | A clear agreement, written down | It just stopped being discussed |

Amazon's **Earn Trust** principle says leaders listen attentively, speak candidly and treat others respectfully, which is close to a definition of this skill. Netflix's public culture document puts heavy weight on candid feedback given with care. Neither company wants silence. Both want directness without damage.

---

## 3. Words That Inflame and What to Say Instead

Small wording choices decide whether the other person listens or defends. These are the patterns interviewers notice in your story, and that colleagues notice in real life.

| Inflames | Why it backfires | Calms instead |
|---|---|---|
| "This is clearly your bug." | Starts with blame, so they defend | "Checkout is failing. Can we look at the logs together?" |
| "You always ignore our tickets." | Always and never invite counter examples | "Ticket 4512 from last sprint looks related." |
| "That makes no sense." | Attacks their thinking | "Help me understand what led to this design." |
| "As I said before..." | Signals you are not listening | "Let me check I have your point right." |
| "Fine, do it your way." | Fake agreement, resentment later | "I still disagree, but I will commit. Can we review in two weeks?" |

> **Note**
> 
> The last row matters. Agreeing while still disagreeing is healthy when you say so openly. Amazon calls this disagree and commit. Silent agreement followed by complaining is what hurts teams.

---

## 4. Two Paths From the Same Moment

The same tense moment can go two ways, and the first message usually decides which.

![Two paths from one tense moment, shown under a black box that says checkout is failing. The left path in white and grey: blame in public, this is clearly backend. Then they defend with logs and old tickets. Then positions harden and the fix takes three hours. The right path in yellow: ask in private, what are you seeing? Then restate and agree on one shared goal. It ends in a black box: the problem gets solved and trust stays intact.](../images/communication-during-conflict/1796017119480-685892465.png)

*Anjali's Saturday took the left path. The right path would have reached the same fix much sooner.*

Notice that the right path does not require Anjali to be wrong or to hide the old ticket. It only changes the order. Questions first, shared goal second, evidence third. The old ticket is still useful, just later and in private.

---

## 5. The Calm Sequence

When a conversation turns tense, these six moves, in this order, work in incidents, design reviews and code reviews alike.

![Six step sequence in two rows. Top row: one, pause and do not reply hot. Two, switch the channel from a thread to a call. Three, ask and restate their view first, highlighted in yellow. Bottom row: four, facts and impact using I statements, highlighted in yellow. Five, offer options or a small test. Six, write it down as a shared summary, shown in black as the outcome.](../images/communication-during-conflict/1796017120198-771216217.png)

*The order matters most. Asking and restating before stating your facts is what lowers the temperature.*

1. **Pause.** If you feel the urge to type fast, wait two minutes. Almost nothing in a conflict is worse for a short delay.
2. **Switch the channel.** Text loses tone. A five minute call fixes what forty messages cannot.
3. **Ask and restate.** "What are you seeing on your side?" Then repeat it back until they say "yes, exactly".
4. **State facts and impact.** "I see 18,000 failed bookings and retries spiking at 10:05" rather than "your service is broken".
5. **Offer options or a small test.** "Can we roll back the retry change for 15 minutes and see if errors drop?" Tests settle arguments faster than opinions.
6. **Write it down.** A three line summary of what was agreed, sent to both sides, so nobody remembers it differently next week.

---

## 6. Choosing the Right Channel

| Channel | Good for | Bad for |
|---|---|---|
| Public thread or channel | Facts, status, decisions already made | Disagreement, blame, anything personal |
| Direct message | A quick private check | Long back and forth arguments |
| Voice or video call | Tense moments, misunderstandings | Recording a decision |
| Design document with comments | Technical disagreements that need data | Urgent incidents |
| Manager or skip level | When two people are truly stuck | As the first step |

A good rule: praise and facts in public, disagreement in private, decisions in writing. Mentioning the channel you chose in your interview story is one of the easiest ways to show maturity.

---

## 7. The Same Question, Two Answers

The question: *"Tell me about a time you had a conflict with a coworker. How did you handle it?"*

#### Anjali's first answer

> During a big outage, the backend team was not taking ownership of an API bug we had already reported. I pointed out in the incident channel that we had flagged it earlier. The backend lead got defensive and it became a long discussion. Eventually we fixed it, and I learned that some people do not take feedback well.

The interviewer hears blame, a public argument and a lesson about someone else. There is nothing Anjali would do differently, which is the clearest red flag in a conflict answer.

#### The answer Anjali gave a year later

> Last October Rohit, our backend lead, and I disagreed about a new search API. I wanted paginated results because our mobile pages were loading 2 MB responses. Rohit worried pagination would double the number of calls to an already loaded service. The comment thread on the design doc reached 30 replies and was getting sharp, so I asked for a 20 minute call. I started by asking Rohit to walk me through the load numbers, and I repeated the concern back until we both agreed on it. Then I shared our page load data: 4.1 seconds on low end Android phones. We agreed to test both on 5 percent of traffic for a week. Pagination cut load time to 1.6 seconds and raised backend calls by only 12 percent, which Rohit's service handled. I wrote a short summary in the doc and Rohit approved it the same day. A year earlier I had blamed Rohit in a public channel during an outage. This time I deliberately did the opposite.

> 💡 **Why the second answer wins**
> 
> It shows Anjali naming Rohit's concern fairly, choosing a call over a heated thread, asking before asserting, using a small test instead of an argument and writing the outcome down. The closing line admits a past mistake and shows real change. That is self awareness the interviewer can actually hear.

---

## 8. Follow Ups You Should Expect

| Follow up | What it checks | A good direction |
|---|---|---|
| "What did Rohit say exactly?" | Whether you truly listened | Quote their concern fairly, in their terms |
| "What if the test had gone the other way?" | Whether you can lose gracefully | Say you would have backed their option and why |
| "How is your relationship now?" | Lasting damage or not | A concrete sign, such as working together since |
| "Did you involve your manager?" | Escalation judgement | When you would have, and why it was not needed |
| "What was your part in the tension?" | Self awareness | Name one thing you did that made it worse |

---

## 9. Do vs Avoid

**✅ Pros**

- Do: describe the other person's view in a way they would agree with.
- Do: mention where the conversation happened and why you moved it.
- Do: show that you asked a question before you argued.
- Do: use a test, data or a deadline to settle the disagreement.
- Do: name your own part in the tension.

**❌ Cons**

- Avoid: labels like defensive, difficult or not a team player.
- Avoid: stories that end with "I was proven right".
- Avoid: a public argument presented as being transparent.
- Avoid: going to the manager before talking to the person.
- Avoid: lessons that are only about other people.

---

## 10. What Anjali Changed

After the Bengaluru rejection, Anjali reread the incident channel from that Saturday and counted: 47 messages about fault, 6 about the fix. That number changed how Anjali worked, and then how Anjali interviewed.

- **Made a personal rule:** no disagreement in public channels, only facts and status.
- **Practised the calm sequence:** in code reviews first, where the stakes were low, then in design reviews.
- **Rebuilt the interview story:** around the search API disagreement, with the outage as the honest before picture.
- **Rehearsed the hardest follow up:** "What was your part in it?" until the answer came out plainly, without excuses.

At the next interview, a fintech company in Pune, the interviewer asked about a disagreement with a senior engineer. Anjali told the search API story in under three minutes. The interviewer's last follow up was "Would Rohit tell this story the same way?" Anjali said yes, and mentioned that Rohit had since asked Anjali to review the next two API designs. The offer arrived four days later.

---

## 11. Try This Today

Take 15 minutes and look at a real disagreement from your last six months.

- **Find the first message:** the one that started the tense part. Would it pass the Calms instead column in section 3?
- **Write the other side's view:** in two sentences they would sign off on.
- **Name the channel:** where it happened, and where it should have happened.
- **Name your part:** one thing you said or did that made it harder.
- **Write the ending:** what was agreed, and how you know it held.

If step two is hard, you probably never fully heard the other person. That is worth fixing before the interview, not during it.

---

## 12. Key Takeaways

- Conflict answers are scored on how you talked, not only on who was right.
- Ask and restate before you state your own facts.
- Disagree in private or on a call, decide in writing, and keep public channels for facts.
- Settle arguments with a small test or data instead of more opinions.
- Describe the other person fairly and name your own part.
- Next up is **Biggest Failure**, which shows how to pick and frame your biggest failure story so it lands as self aware, not damaging.

