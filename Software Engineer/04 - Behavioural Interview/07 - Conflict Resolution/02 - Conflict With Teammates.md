# Conflict With Teammates

*Behavioural Interview › Conflict Resolution*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/conflict-with-teammates

Gaurav was an Android engineer with five years of experience at a payments app in Pune with about 8 million users. The mobile team shipped a release every two weeks. Three times in one quarter, a backend engineer named Karthik changed a field in the payments API without telling anyone, and each time the Android build broke two days before release. The last one pushed a release back by four days and the product manager asked Gaurav, in front of the team, why mobile was always late.

That evening Gaurav posted in the team channel: *"Would be great if backend could tell us before breaking things. Again."* Karthik replied with a thumbs down and a single line: *"Maybe mobile could read the changelog."* After that, the two stopped talking in stand up. Questions went through the manager. Code reviews between them took days.

This topic is about that kind of situation: a conflict with a peer that has already turned personal. Interviewers ask about it all the time, and the way you tell it reveals a lot about how you behave when work gets uncomfortable.

![Map of this topic. At the top is the black header node, Conflict With Teammates. Below it, inside a dashed box, are six parts. What it is: friction that turned personal. The private talk: facts, impact and their side. Why they ask: self awareness and repair. Picking your story: which conflicts work in an interview. Where it comes from: contracts, credit, style and workload. And Gaurav and the API: what changed.](../images/conflict-with-teammates/1796017086555-863490407.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Teammate Conflict Is

> 💡 **In one line**
> 
> A teammate conflict is repeated friction with a peer that has started to hurt trust and the work itself, and resolving it means dealing with the person directly, owning your share of the problem and agreeing on a better way to work together.

The previous topic was about disagreeing on ideas. A conflict is different. Here, the problem is no longer which option is better. The problem is that two people have stopped trusting each other. Messages get sharp, help stops flowing and small issues turn into public complaints.

The key word is **peer**. With a manager, there is a clear decision maker. With a peer, neither of you can order the other around, so the only real tools are conversation, empathy and agreed rules.

---

## 2. Why Interviewers Ask This

Questions like "Tell me about a conflict with a coworker" look simple, but interviewers are listening for four specific signals.

| Signal | What it sounds like in a strong answer | What it sounds like in a weak one |
|---|---|---|
| Self awareness | "My message in the channel made it worse." | "I did nothing wrong, they were difficult." |
| Directness | "I asked Karthik for a coffee the next morning." | "I raised it with my manager." |
| Empathy | "I learned Karthik was on call alone that month." | "Some people just don't care." |
| Lasting fix | "We added contract tests and a notice rule." | "Things got better over time." |

Companies say this openly. Meta's public interview guidance lists conflict resolution as a behavioral focus area, and Amazon's Earn Trust principle talks about being vocally self critical and treating others with respect. A conflict story is one of the cleanest ways to show both.

---

## 3. Where Peer Conflict Usually Comes From

In engineering teams most conflicts start from a handful of predictable sources. Naming the source helps you tell the story clearly.

| Source | Typical example | Usual root cause |
|---|---|---|
| Broken contracts | API or schema changed without notice | No agreed process for breaking changes |
| Credit | Someone presents shared work as their own | Unclear ownership from the start |
| Code review tone | Harsh or nitpicking comments, slow approvals | Different quality bars, no team guideline |
| Uneven load | One person always picks the on call or the boring tickets | Work assigned by habit, not by plan |
| Working style | Late night commits, no updates, last minute merges | Different expectations never discussed |

Notice that every root cause is a missing agreement, not a bad person. That is the frame that makes a conflict story land well.

---

## 4. A Path That Actually Resolves It

![Six steps to resolve a peer conflict, in two rows. First row: spot the pattern, not one bad day. Check your part and ask what you added, highlighted in yellow. Talk in private, soon, calm and one to one. Second row: hear their pressures and what is behind the behaviour. Agree working rules that are written, small and shared, highlighted in yellow. Finally follow up, checking in after two weeks, shown as the black outcome node.](../images/conflict-with-teammates/1796017087246-73197050.png)

*Resolving a peer conflict means looking at yourself first, then talking directly, then fixing the system that caused it.*

1. **Spot the pattern.** One rude message is a bad day. Three broken builds is a pattern worth addressing.
2. **Check your own part.** Your sarcasm, your silence or your public complaint is part of the story too.
3. **Talk privately and soon.** Within a day or two, not after a month of resentment.
4. **Hear their pressures.** Deadlines, a difficult manager, being alone on call. Behaviour usually has a reason.
5. **Agree on small written rules.** A notice period, a review checklist, a shared channel. Rules outlive goodwill.
6. **Follow up.** Two weeks later, ask how it is going. This step is the one most people skip.

---

## 5. How to Open the Private Conversation

The first two minutes decide whether the talk repairs things or makes them worse. A simple structure is **situation, behaviour, impact**: describe when it happened, what was done and what effect it had, without guessing at motives. Then stop and ask for their side.

| Instead of saying | Try saying |
|---|---|
| "You always break our builds." | "In the last three releases, the payment response changed two days before our cut off." |
| "You don't care about mobile." | "Each time, we lost two to four days and the release slipped." |
| "Why are you so careless?" | "I want to understand what was going on on your side." |
| "Sorry, but..." | "My message in the channel was unfair, and I am sorry for it." |

> **Note**
> 
> Apologise for your own part first, and do it without a "but" after it. It lowers the other person's guard faster than anything else.

---

## 6. The Same Question, Two Answers

The question: *"Tell me about a time you had a conflict with a teammate."*

#### Gaurav's first practice answer

> There was a backend engineer who kept breaking our APIs and was not very cooperative. It was affecting our releases, so I escalated it to my manager. After that the manager spoke to them and things improved. I believe in raising issues instead of keeping quiet.

The interviewer learns almost nothing good here. The peer is "not cooperative", Gaurav never spoke to them directly, the manager did the real work and the fix is "things improved". It also leaves out Gaurav's own sarcastic post, which an honest follow up would expose.

#### The answer Gaurav gave in the real interview

> Last year a backend teammate changed the payment API response three times in one quarter without notice, and each time our Android release broke two days before cut off. The third time we slipped by four days. I reacted badly and posted a sarcastic message in the team channel, which made Karthik defensive and we stopped talking for about a week. Then I asked for a coffee, apologised for the post and asked what was going on. Karthik was on call alone that month and was being pushed to ship fixes the same day, so writing notes felt like extra work. Together we proposed two things to the team: the API contract would live in the repo as an OpenAPI file, and a contract test in CI would fail any backend change that broke the mobile client. We also agreed on 48 hours notice for breaking changes in a shared channel. The next two quarters had zero release slips from API changes, and Karthik and I later paired on the UPI retry work.

This version owns Gaurav's mistake, shows a direct conversation, explains the other side with empathy and ends with a fix that works even on bad days. The result includes both the work and the relationship.

> 💡 **Why the second answer wins**
> 
> Interviewers trust candidates who admit their own part in a conflict. It proves the story is real and shows the self awareness they need from someone who will sit in tense meetings on their team. The contract test also shows Gaurav fixed the cause, not just the feelings.

---

## 7. Choosing the Right Story

Not every conflict makes a good interview story. Run your candidates through this quick filter.

![Decision flow for choosing a conflict story, starting from a black node: a conflict story you might use. First grey diamond: did you act directly with the person? If no, for example only the manager acted, it is a weak choice and you should pick another story. If yes, the second grey diamond asks: is your own mistake named? If no, again a weak choice. If yes, the third grey diamond asks: did the work and the trust between you improve? If no, the story is usable with care, focusing on what you learned. If yes, it is a strong choice, shown in yellow: tell this one.](../images/conflict-with-teammates/1796017088011-620899238.png)

*The best conflict stories have direct action, an owned mistake and a better relationship at the end.*

Avoid stories about serious misconduct such as harassment or fraud. Those are real and important, but they belong to HR processes, and they do not show the skill this question is testing. Also avoid stories where the other person was fired or left in anger; they leave the interviewer wondering about your part.

---

## 8. Follow Ups and What They Check

| Follow up | What they are checking |
|---|---|
| "What was your part in it?" | Whether you can be self critical without being prompted twice |
| "Why didn't you go to your manager first?" | Whether you understand when direct is better |
| "What did they say when you met?" | Whether you actually listened |
| "How do you work with them now?" | Whether the repair was real |
| "What if they had refused to talk?" | Whether you know when and how to involve a manager |

For the last one, a good answer is: "I would have told Karthik that I planned to bring it to our manager, and asked the manager to help set a team rule rather than judge one of us." That keeps it about the process, not about blame.

---

## 9. Do vs Avoid

**✅ Pros**

- Do admit what you did wrong, early in the story.
- Do show that you went to the person before anyone else.
- Do describe their pressures with real empathy.
- Do end with a system fix such as a rule, test or checklist.
- Do say how the relationship is today.

**❌ Cons**

- Avoid stories where you were a pure victim.
- Avoid using the manager as your first and only move.
- Avoid labels like lazy, toxic or careless.
- Avoid endings like "things got better with time".
- Avoid gossip or details that sound like settling scores.

---

## 10. What Gaurav Changed

Gaurav's first practice answer was the version that felt safe: someone else was the problem and the manager solved it. A senior friend doing a mock interview asked one follow up, "What did you do personally?", and Gaurav went quiet. That was the turning point.

- **Told the real version:** including the sarcastic post, which turned out to be the strongest part of the story.
- **Added the numbers:** three breaking changes, a four day slip, 48 hours notice and zero slips over the next two quarters.
- **Practised the other side:** Gaurav rehearsed explaining Karthik's on call load in one fair sentence.

At a Bengaluru e-commerce company, the hiring manager asked about a conflict with a coworker and then asked, "What was your part in it?" Gaurav had already said it. The feedback described the answer as "honest, self aware and focused on fixing the system", and the offer followed a week later.

---

## 11. Try This Today

Take 15 minutes and build one conflict story.

- **Pick a peer conflict:** one that affected real work, such as releases, reviews or on call.
- **Write your part:** one honest sentence about what you did that made it worse.
- **Write their side:** one fair sentence about the pressure they were under.
- **Name the fix:** the rule, test or process that stopped it happening again, with a number.
- **Close the loop:** one line on how you work with that person now.

---

## 12. Key Takeaways

- A teammate conflict is personal friction that hurts the work, not just a difference of opinion.
- Interviewers listen for self awareness, directness, empathy and a lasting fix.
- Go to the person first, privately, and apologise for your part without a "but".
- Most peer conflicts come from missing agreements, so end with a written rule or an automated check.
- Pick stories where you acted directly and the relationship ended better.
- Next up is **Conflict With Managers**, which covers how to push back on someone who has authority over your work.

