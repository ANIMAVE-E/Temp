# Taking Initiative

*Behavioural Interview › Leadership Questions*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/taking-initiative

Shreya had two and a half years at an edtech company in Bengaluru, working on the backend that served about 3 lakh students preparing for entrance exams. Shreya was preparing to switch to a larger SaaS company and felt confident about one question in particular: *"Tell me about a time you took initiative."* Shreya had a ready answer about leading the move from REST polling to websockets for live classes.

In the interview, the follow up came almost immediately: *"Who decided that the team should move to websockets?"* Shreya answered truthfully. "My manager. They asked me to lead it." The interviewer wrote something down and asked, "So what did you do that nobody asked you to do?" Shreya had no answer ready. The feedback a week later said the candidate was "a solid executor, but we did not see examples of proactive ownership".

The irony was that Shreya had a genuine initiative story sitting in plain sight. Six months earlier, without anyone asking, Shreya had fixed the flaky test suite that was wasting the whole team about 40 minutes a day. Shreya had never thought of it as a big deal. This topic shows what counts as initiative, how to tell it, and where the line sits between initiative and going rogue.

![Map of this topic. At the top is taking initiative. Below it are six parts: what it means, acting before being asked. Not just doing your job, since assigned work does not count. Story shape, notice, act, prove. Initiative or going rogue, where the line is. Where stories hide, in everyday engineering pain. And Shreya's second try, what changed.](../images/taking-initiative/1796017261573-95875932.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Taking Initiative Means

> 💡 **In one line**
> 
> Taking initiative means you noticed a problem or opportunity that nobody had assigned to you, decided it was worth solving, and acted on it before anyone asked.

The key phrase is **before anyone asked**. Doing assigned work very well is valuable, but it shows execution, not initiative. The interviewer is looking for the moment when you saw something, felt it was your problem even though it was not on your plate, and moved.

Companies care because engineers who wait for tickets need constant direction. Amazon's Ownership principle says leaders act on behalf of the entire company and never say "that's not my job". Its Bias for Action principle says many decisions are reversible and calculated risk taking is valued. Most product companies look for the same signal, even if they do not write it down that way.

---

## 2. Initiative Versus Doing Your Job Well

This is where most candidates slip, as Shreya did. The test is simple: would this work have happened if you had not chosen to do it?

| Story | Initiative? | Why |
|---|---|---|
| Manager asked you to lead a migration, you did it well | No | Assigned, it shows execution |
| You noticed flaky tests costing 40 minutes a day and fixed them | Yes | Nobody asked, you saw and acted |
| You worked late to finish your own sprint tickets | No | Effort on your own work, not initiative |
| You wrote an onboarding guide after watching three new joiners struggle | Yes | Spotted a gap outside your tickets |
| You were told to add alerts after an outage | No | A follow up action item |
| You added a cost dashboard after seeing the cloud bill jump 30% | Yes | Self started, with a clear trigger |

An assigned project can still contain initiative. If you were asked to build a feature and on your own added a rollback switch that later saved a release, that part is initiative. Just be clear about which part was yours to choose.

---

## 3. The Questions You Will Hear

| How it is asked | What it leans towards |
|---|---|
| "Tell me about a time you took initiative." | The plain version |
| "Describe something you did that was outside your role." | Scope beyond your tickets |
| "Tell me about a problem you fixed that nobody asked you to." | Noticing and acting |
| "When did you go above and beyond?" | Effort plus impact, not just long hours |
| "Tell me about a time you improved a process." | Initiative on how the team works |
| "Describe a calculated risk you took." | Bias for action with judgement |

> **Note**
> 
> "Going above and beyond" is not about working late. Long hours on your own tickets are effort, not initiative. Interviewers want to hear what you changed, not how tired you were.

---

## 4. The Shape of a Strong Initiative Story

![Six steps of a strong initiative story in two rows. First row: you noticed a problem that nobody owned, highlighted in yellow, then checked it mattered with a number, then acted without being asked with a small first step, also yellow. Second row: brought people in where buy in was needed, then finished it rather than just starting it, and finally the measured result, before and after, in black.](../images/taking-initiative/1796017262282-129133684.png)

*The two yellow steps are the core of initiative: you noticed, and you moved without being asked.*

Each step answers a question the interviewer will ask anyway, so it is better to cover them up front.

| Step | Question it answers | Shreya's version |
|---|---|---|
| Noticed | What did you see that others missed? | 1 in 5 CI runs failing for no code reason |
| Checked it mattered | Why was it worth your time? | About 40 minutes a day lost across 9 engineers |
| Acted unasked | What did you do first? | Spent two evenings tagging every failure for a week |
| Brought people in | Who did you need? | Tech lead approved quarantining 6 tests |
| Finished it | Did you see it through? | Fixed 5, deleted 1 obsolete test, added a flaky test label |
| Measured result | What changed? | Failure rate from 20% to under 2% in a month |

---

## 5. The Same Question, Two Answers

The question: *"Tell me about a time you did something nobody asked you to do."*

#### The weak answer

> I am a very proactive person. In my current company I always try to go beyond my tasks. For example, I led our websocket migration for live classes and made sure it was delivered on time. I also help my teammates whenever they are stuck.

#### The strong answer

> Last year our CI pipeline was failing about one in five runs, and most failures had nothing to do with the code. Everyone just clicked re run. I counted for a week and found the team of nine was losing about 40 minutes a day waiting. It was not on anyone's board, so I spent two evenings tagging each failure and found six tests causing almost all of it. I wrote a one page note and asked our tech lead if I could quarantine those six while I fixed them. They agreed. Over the next three weeks I fixed five, deleted one that tested a feature we had removed, and added a label so new flaky tests get flagged automatically. The failure rate went from about 20% to under 2%, and our release days stopped running late.

The weak answer claims initiative with an adjective and then gives an assigned project as proof. The strong answer shows a problem nobody owned, a number that justified acting, a small first step, the right permission for the risky part and a measured result.

> 💡 **Why the strong answer wins**
> 
> It survives the follow up that sank Shreya the first time: "Who asked you to do this?" The honest answer is nobody, and every step after that is something Shreya personally chose and finished.

---

## 6. Initiative or Going Rogue

Interviewers also check judgement. Initiative that ignores owners, skips reviews or surprises people is a red flag, not a strength. The line depends on how reversible the action is and whose area it touches.

![Decision flow when you spot something to fix. First question: is it easy to undo and inside your area? If yes, just do it, then tell the team, highlighted in yellow. If no, propose first with a short doc or message. Then: does the owner agree? If yes, lead it with their support, highlighted in yellow. If no, respect the call, share your data and move on.](../images/taking-initiative/1796017262949-926107147.png)

*Small and reversible inside your area: act. Bigger or in someone else's area: propose first.*

| Initiative | Going rogue |
|---|---|
| Fixing a flaky test in your own service | Disabling another team's tests without telling them |
| Writing a proposal to change the deploy process | Changing the deploy pipeline on a Friday alone |
| Adding a dashboard for a cost spike you noticed | Resizing production databases to cut cost without review |
| Prototyping a fix and asking for a review | Merging a large refactor nobody agreed to |

A story where you proposed something, the owner said no, and you accepted it gracefully can also score well. It shows initiative and judgement together.

---

## 7. Where Initiative Stories Hide

Many engineers think they have no initiative stories because they never launched a big side project. Usually the stories are in small, annoying problems that you fixed and forgot.

- **Slow or flaky builds:** minutes lost per day, failure rate before and after.
- **Painful on call:** alerts that fired at 3 AM for nothing, and how many you removed.
- **Onboarding gaps:** days for a new joiner to ship their first change, before and after your guide.
- **Repeated support tickets:** the same customer issue every week that you traced and fixed.
- **Cloud cost spikes:** a bill that jumped and the rupees saved after your change.
- **Missing monitoring:** an outage nobody noticed for an hour, and the alert you added.

Freshers can use college and internship work: fixing the shared lab setup script, writing a guide for juniors, or automating a manual step in an internship project.

---

## 8. Follow Ups to Expect

1. **"Who asked you to do this?"** The honest answer should be nobody, or nobody for the part you are claiming.
2. **"How did you find the time?"** Show you balanced it with your real work, not that you dropped your tickets.
3. **"Did anyone push back?"** Describe how you got buy in, or how you handled a no.
4. **"How did you know it was worth it?"** Point to the number you checked before acting.
5. **"What happened after you left it?"** Show the fix lasted, like a label or process others still use.

---

## 9. Do This, Avoid That

**✅ Pros**

- Do choose a story where nobody assigned the work to you.
- Do give the number that convinced you it was worth acting.
- Do show the permission you took for anything risky.
- Do finish the story with a measured before and after.
- Do mention how the fix outlasted your own involvement.

**❌ Cons**

- Avoid calling yourself proactive without any proof.
- Avoid assigned projects dressed up as initiative.
- Avoid stories of late nights on your own tickets.
- Avoid heroics that skipped reviews or surprised owners.
- Avoid ideas you started and abandoned halfway.

---

## 10. What Shreya Changed

After that feedback, Shreya went back through two and a half years of work with one filter: what did I do that nobody asked for?

1. **Listed every self started fix,** big or small. The flaky tests, a script that cut exam result processing from 50 minutes to 8, and a runbook for the live class outage.
2. **Dug up numbers** from old CI dashboards and Slack threads, including the 20% failure rate and the 40 minutes a day.
3. **Separated assigned from chosen.** The websocket migration stayed in the bank, but as an execution story, not an initiative one.
4. **Practised the "who asked you?" follow up** until the answer came out calmly.

Two months later Shreya interviewed at a SaaS company in Pune. The hiring manager asked about a problem Shreya had fixed without being asked. Shreya told the flaky test story, and when the manager asked who approved quarantining the tests, Shreya explained the one page note and the tech lead's yes. The manager said their own team had the same problem. The offer came through, and the written feedback said "strong ownership with good judgement on when to ask first".

---

## 11. Try This Today

Spend 20 minutes on this.

- **Write down five annoyances:** from your last year at work that you personally fixed or improved.
- **Apply the test:** would this have happened if you had not chosen to do it? Keep only the yes ones.
- **Find one number for each:** minutes saved, failures reduced, rupees cut or tickets avoided.
- **Mark the permission step:** where did you ask before acting, and who said yes?
- **Tell the best one in two minutes:** ending with the measured before and after.

---

## 12. Key Takeaways

- Initiative means acting on something nobody assigned to you, before anyone asked.
- Assigned projects show execution, so do not present them as initiative.
- A strong story covers noticing, checking it mattered, acting, getting buy in, finishing and measuring.
- Act directly on small, reversible fixes in your area, and propose first for bigger ones.
- The best stories often hide in small daily pain like flaky builds and noisy alerts.
- Next up is **Leading Without Authority**, which shows how to tell stories about getting people to follow you when you are not their manager.

