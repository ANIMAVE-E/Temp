# Handling Disagreements

*Behavioural Interview › Conflict Resolution*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/handling-disagreements

Ritika had four years of backend experience at a grocery delivery startup in Bengaluru with about 2 million monthly users. Order search on the support dashboard had become painfully slow, with a p95 of 2.4 seconds, and support agents were raising around 40 tickets a week about it. The tech lead, Arjun, proposed moving search to Elasticsearch in the three weeks before the Diwali sale. Ritika was sure a composite index and a read replica on the existing Postgres database would fix it in days.

In the planning meeting Ritika said, in front of six people, *"Honestly, Elasticsearch is overkill for this."* Arjun went quiet, the meeting ended early and for the next two weeks Ritika's pull requests sat in review for days. Ritika was probably right about the database. Ritika was clearly wrong about how to say it.

A year later, in a behavioral round at a product company, the interviewer asked, *"Tell me about a time you disagreed with a technical decision."* This topic is about that question: how to disagree well at work, and how to tell that story so the interviewer hears judgement and maturity instead of "I was right and they were wrong".

![Map of this topic. At the top is the black header node, Handling Disagreements. Below it, inside a dashed box, are six parts. What it means: disagree on the idea, not the person. Disagree and commit: what to do when the call goes against you. Why they ask: judgement plus trust. Follow ups and signals: how answers are scored. A good disagreement: six steps from doubt to decision. And Ritika's search fight: what changed.](../images/handling-disagreements/1796016991574-354360271.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Handling Disagreements Means

> 💡 **In one line**
> 
> Handling a disagreement well means raising a different view early and with evidence, staying curious about the other side, reaching a clear decision and then backing that decision fully, while the working relationship comes out the same or stronger.

A disagreement is not the same as a conflict. A disagreement is about an idea: which database, which design, which feature ships first. A conflict is when the disagreement turns personal and starts hurting how people work together. Good engineers have many disagreements and very few conflicts.

Interviewers know that every healthy team argues. A candidate who says "I have never really disagreed with anyone" sounds either passive or not very involved. What they want is proof that you can push back without leaving damage behind.

---

## 2. Why Interviewers Ask About Disagreement

This question tests two things at once. First, your judgement: did you spot a real problem and argue with facts? Second, your trust: would a team still want to work with you after you lost or won an argument? Many top companies say this out loud in their public values.

| Company | Public value or focus | What they listen for |
|---|---|---|
| Amazon | Leadership Principle: Have Backbone; Disagree and Commit | You challenged a decision with data, then committed fully once it was made |
| Google | Googleyness and collaboration signals | You respected other views, stayed humble and worked toward the best answer, not your answer |
| Meta | Behavioral round areas such as resolving conflict | You moved things forward quickly without leaving the relationship broken |
| Netflix | Culture memo on candor and seeking dissent | You said the hard thing directly, early and kindly |

> **Note**
> 
> Amazon interviewers often ask for two stories here: one where you disagreed and changed the outcome, and one where you disagreed, lost and still committed. Prepare both.

---

## 3. The Questions You Will Hear

The wording changes, but the core is the same. Each version leans on a slightly different signal.

| Question | What it really tests |
|---|---|
| "Tell me about a time you disagreed with a technical decision." | Whether your pushback was based on evidence |
| "Describe a time you had a different opinion from your team on a product choice." | Whether you understand users and business, not only code |
| "Tell me about a time you were outvoted." | Whether you can commit without sulking |
| "Describe a time you convinced someone senior to change their mind." | Influence without authority |
| "Tell me about a code review where you strongly disagreed." | Everyday collaboration and tone |

Note that the outvoted question is not a trap. Losing an argument well is a strong signal. Many candidates only prepare stories where they won, and then freeze when asked about the other kind.

---

## 4. The Shape of a Good Disagreement

Strong disagreement stories follow a recognisable path. The interviewer is mentally checking each step as you speak.

![Six steps of a healthy disagreement in two rows. First row: notice the doubt and say it early in private, understand their view by asking what problem they are solving, then bring data, numbers not opinions, highlighted in yellow. Second row: propose a test and agree what proves it, highlighted in yellow, decide together with the owner making the call, and finally commit fully with the relationship intact, shown as the black outcome node.](../images/handling-disagreements/1796016992532-247846295.png)

*A good disagreement moves from doubt to evidence to a shared test, and ends with everyone committed.*

1. **Raise it early and privately.** A quiet message before the meeting beats a public objection in the meeting.
2. **Understand their view first.** Ask what problem they are solving. Often the other person knows something you do not.
3. **Bring data.** Query plans, latency numbers, cost estimates, user tickets. Opinions invite opinions; data invites discussion.
4. **Propose a test.** Agree in advance what result would settle it. This turns a fight into an experiment.
5. **Let the owner decide.** Someone owns the call. Respect that, even if it is not you.
6. **Commit fully.** Once decided, help it succeed. Never say "I told you so" later.

---

## 5. The Same Question, Two Answers

The question: *"Tell me about a time you disagreed with a technical decision."*

#### Ritika's first practice answer

> My tech lead wanted to use Elasticsearch for a simple search problem, which was clearly overengineering. I told the team it was a bad idea because Postgres could handle it. Eventually I proved it with an index and they agreed I was right. I always speak up when I see a wrong decision.

This answer has a point, but it sounds like a scorecard. The lead is "wrong", the idea is "bad", and the ending is "I was right". There is no curiosity about why Arjun wanted Elasticsearch and no hint of what the disagreement cost the team. An interviewer hears risk: this person may win arguments and lose teammates.

#### The answer Ritika gave in the real interview

> Two years ago our support dashboard search had a p95 of 2.4 seconds and agents were filing about 40 tickets a week. My lead proposed moving it to Elasticsearch before our Diwali sale. I thought an index would be enough, and I said so too bluntly in a planning meeting, which made things tense. A few days later I asked for a one to one, apologised for the way I had raised it and asked what was driving the proposal. I learned the real worry was future full text search on product names, which I had not considered. So I suggested a two day spike: I would add a composite index and a read replica, and if p95 dropped under 400 milliseconds we would keep Postgres for the sale and plan Elasticsearch for full text search in the next quarter. It came down to 310 milliseconds, tickets fell to about 5 a week and we shipped Elasticsearch for product search four months later, which I helped build. The lesson I took is to raise doubts in private first and to turn a debate into a test both sides agree on.

The facts are almost the same. The difference is everything around them: Ritika owns the bad moment, learns the other side's reason, proposes a fair test with a number agreed in advance and then helps with the lead's idea later. The relationship is part of the result.

> 💡 **Why the second answer wins**
> 
> It shows both halves of the signal. Judgement shows in the data and the 400 millisecond bar. Trust shows in the apology, the curiosity and the fact that Ritika later helped build the very system Ritika argued against. Interviewers are hiring for both.

---

## 6. Disagree and Commit: When the Call Goes Against You

Not every disagreement ends in your favour, and not every one should be fought to the end. The skill is knowing when to push further and when to let go.

![Decision flow after a decision goes against you, shown in a black start node. A grey diamond asks: is there a risk to users, money or law? If yes, escalate openly, telling the person first and bringing data, shown in yellow. If no, a second grey diamond asks: is it easy to reverse later? If yes, commit fully and set a review date, shown in yellow. If no, have one more round with new data, then commit.](../images/handling-disagreements/1796016993207-788932165.png)

*Most decisions should end in commitment. Only real risk to users, money or law deserves escalation.*

Most engineering choices are reversible: a library, a schema that can be migrated, a feature flag. For those, arguing for weeks costs more than picking the slightly worse option. Commit, and suggest a date to look at the results again.

A few choices are different. If a decision would leak user data, break a legal rule or lose customer money, escalating is the right thing to do. Even then, tell the person first that you plan to raise it with their manager. Going around someone without telling them is what turns a disagreement into a conflict.

---

## 7. Follow Ups and Scoring Signals

The first answer gets you started. The follow ups decide the score.

| Follow up | Strong signal | Weak signal |
|---|---|---|
| "Why do you think they wanted that option?" | You can state their reasoning fairly | "They just wanted to try new tech" |
| "How did you raise it?" | Privately first, with data, at the right time | Publicly, in the moment, with opinion |
| "What if the test had gone the other way?" | "I would have backed Elasticsearch fully" | Hesitation or "it wouldn't have" |
| "How was your relationship afterwards?" | Concrete proof it was fine or better | "We were professional" with no detail |
| "What would you do differently?" | A real change in your own behaviour | "Nothing, I was right" |

A useful check: if your story still makes sense when told from the other person's point of view, it is a good story. If it only works with them as the villain, rework it.

---

## 8. Do vs Avoid

**✅ Pros**

- Do describe the other person's reasoning fairly and with respect.
- Do raise concerns early, in private, with evidence.
- Do agree on a test or a deciding number before arguing further.
- Do include a story where you lost and still committed.
- Do show what happened to the relationship afterwards.

**❌ Cons**

- Avoid painting the other person as foolish or lazy.
- Avoid objecting first in a big meeting or a public channel.
- Avoid arguing taste against taste with no data.
- Avoid only telling stories where you won.
- Avoid ending at "and they agreed I was right".

---

## 9. What Ritika Changed

The real fix at work came before the interview fix. After the tense meeting, Ritika changed how disagreements were handled on the team.

- **Pre meeting notes:** any strong objection went to the owner as a private message a day before the meeting.
- **A one page comparison:** options, numbers, risks and a suggested test, shared before any debate.
- **A deciding bar agreed up front:** like the 400 millisecond target, so nobody had to win the argument.
- **A review date:** every committed decision got a date to check the result, which made losing easier.

When interview season came, Ritika told the story the way it really happened, including the blunt comment. The interviewer asked four follow ups and the last one was, "How is your relationship with Arjun now?" Ritika answered that Arjun had written one of the references for the new job. The feedback mentioned "pushes back with data and stays a strong collaborator", and Ritika got the offer.

---

## 10. Try This Today

Spend 20 minutes on this exercise.

- **Pick two disagreements:** one where your view won and one where it lost.
- **Write their side first:** in two sentences, the strongest version of the other person's reasoning.
- **Find the evidence:** the number, test or user impact that moved the decision.
- **Add the ending:** what was decided, what you did after and how the relationship looks today.
- **Read it as them:** if the other person heard this story, would they feel treated fairly?

---

## 11. Key Takeaways

- A disagreement is about ideas; it becomes a conflict only when it turns personal.
- Interviewers score two things: the quality of your judgement and whether people still trust you afterwards.
- Raise doubts early and privately, bring data and propose a test both sides accept.
- Prepare one story where you won and one where you lost and committed fully.
- Describe the other side's reasoning fairly; never make them the villain.
- Next up is **Conflict With Teammates**, which covers what to do when a disagreement with a peer has already turned personal.

