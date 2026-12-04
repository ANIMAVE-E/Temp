# High Pressure Situations

*Behavioural Interview › Problem Solving & Decision Making*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/high-pressure-situations

Tarun had four years as a backend engineer at a travel booking company in Gurugram with about 30 lakh monthly users. On the Friday before Diwali, at 7:40 in the evening, Tarun was on call when the payments dashboard turned red. In 25 minutes, 2,300 bookings were stuck in *payment pending*. Customers had been charged, but their tickets were not confirmed, and support had already received 400 tickets.

Tarun fixed it that night. Months later, in an interview at a quick commerce company in Bengaluru, the interviewer asked: *"Tell me about a time you worked under real pressure."* Tarun said, "I am someone who stays calm under pressure. During sale seasons I handle many issues and I always make sure things get resolved." The interviewer waited for a story that never came. The rejection note said: "Claims, but no example."

Tarun had one of the best pressure stories anyone could ask for and did not tell it. This topic shows how to talk about pressure in a way the interviewer can see, check and score.

![Map of this topic. A black header node reads High Pressure Situations and points to six parts. What it tests, actions not feelings. Two kinds of pressure, deadlines and incidents. Sample answers, weak and strong. The working loop, scope, act, update, check. Signals they score, strong signs and red flags. And Tarun's Diwali incident, what changed.](../images/high-pressure-situations/1796017087482-688301225.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What This Question Really Tests

> 💡 **In one line**
> 
> A pressure question checks what you actually did when time was short and the stakes were high: how you picked priorities, kept people informed, made safe decisions and still got a result.

Nobody is scored on feeling calm. Interviewers cannot see feelings. They can only hear actions. "I stayed calm" earns nothing. "I posted the first update at 7:48 and asked a teammate to send one every 15 minutes" shows calm without saying the word.

The question comes in many forms:

- "Tell me about a time you had to deliver under a very tight deadline."
- "Describe the most stressful incident you have handled."
- "Tell me about a time you had too much on your plate. What did you drop?"
- "Walk me through a production issue where you were the first responder."

---

## 2. Two Kinds of Pressure

Pressure stories come in two shapes. Knowing which one you are telling helps you choose the right details.

|  | Deadline pressure | Incident pressure |
|---|---|---|
| Time scale | Days or weeks | Minutes or hours |
| What is at risk | A launch, a client promise, a demo | Users, money, data, trust |
| Main skill shown | Planning, cutting scope, raising risk early | Triage, clear communication, safe fixes |
| Classic mistake | Hiding the slip until the last day | Changing many things at once in a panic |
| Best ending | What shipped, what moved, what you changed in planning | Time to recover, impact numbers, the follow up fix |

If you have both kinds, prepare one of each. Many interviewers ask a deadline question first and an incident question later, or the other way round.

---

## 3. The Working Loop Under Pressure

People who stay effective under pressure tend to run the same small loop again and again. It is worth describing this loop inside your story, because it is exactly what the interviewer wants to see.

![A loop in two rows. The first row runs left to right: pause and scope, what is broken and for whom. Triage, biggest impact first, highlighted yellow. Act on one thing, a small safe step. The second row continues: update people at a fixed time in plain words, highlighted yellow. Check the result, did the numbers move. Loop or close, the next step or wrap up, shown in black.](../images/high-pressure-situations/1796017088211-832692364.png)

*Effective people repeat a short loop. The yellow steps are the ones panic usually skips.*

1. **Pause and scope.** Spend two minutes finding out what is broken and for whom before touching anything.
2. **Triage.** Pick the problem with the biggest user or money impact, not the most interesting one.
3. **Act on one thing.** Make one small, reversible change, so you know what caused any improvement.
4. **Update people.** Tell support, your manager or the client what you know, on a fixed schedule.
5. **Check the result.** Look at the numbers, not your hopes.
6. **Loop or close.** Repeat, or wrap up with a summary and follow ups.

> **Note**
> 
> Google's public Site Reliability Engineering book describes separate incident roles, such as an incident commander, an operations lead and a communications lead. Mentioning that you split work this way, even informally, is a strong sign that you know how good teams handle pressure.

---

## 4. The Same Question, Two Answers

The question Tarun got: *"Tell me about a time you worked under real pressure."*

#### Tarun's first answer

> I am someone who stays calm under pressure. During sale seasons there are many issues and a lot of load, and I always make sure things get resolved quickly. My manager often relies on me in such times.

This answer is a list of claims about personality. There is no day, no problem, no action and no result. The interviewer cannot ask "why did you do that?" because nothing was done.

#### Tarun's rewritten answer

> Friday before Diwali last year, at 7:40 PM, I was on call when 2,300 bookings got stuck in payment pending within 25 minutes. Customers were charged but had no tickets. I first spent three minutes checking where the backlog was and found the bank callback queue was not being consumed. I posted in the incident channel at 7:48 and asked a teammate, Neha, to send updates to support and our product head every 15 minutes, so I could stay on the fix. The cause was a config change from that afternoon that cut queue consumers from 12 to 4. I rolled it back and the backlog started draining by 8:10. Then I wrote a script to recheck every stuck booking against the bank status API. I was tempted to just run it, but I asked a second engineer to review it first, because a mistake there could double confirm bookings. We ran it at 8:50 and by 9:20 all 2,300 bookings were confirmed with no double charges. The next week I added an alert on consumer lag, which has fired twice since, both times before users noticed.

The strong answer never says "calm". It shows calm through the order of actions: scope first, one change at a time, a fixed update cadence, a review that Tarun refused to skip even with customers waiting, and a lasting fix.

> 💡 **Why the second answer wins**
> 
> Pressure pushes people to skip steps. The strongest moment in Tarun's story is the step Tarun did not skip: getting the script reviewed while 2,300 customers waited. That single choice tells the interviewer more about judgement than any claim of staying cool.

---

## 5. Signals Interviewers Score

Interviewers usually have a short list of positive and negative signals for this question. Here is what tends to sit on that list.

| Strong signal | Red flag |
|---|---|
| Scoped the problem before acting | Started changing things straight away |
| Asked for help early and split roles | Hero mode, did everything alone and proud of it |
| Gave updates on a fixed schedule | Went silent until it was fixed |
| Kept one safety check even under time pressure | Skipped all reviews because it was urgent |
| Named the cost, such as a cut feature or a moved date | Pretended nothing was given up |
| Handed over or rested after a long stretch | Brags about working 30 hours straight |
| Fixed the root cause the following week | Story ends the moment the fire is out |

Notice the hero red flag. Many Indian engineers tell stories of staying up all night alone as proof of commitment. Interviewers at good product companies often read that as poor planning or poor teamwork. Tell the late night if it happened, but show that you pulled in the right people.

---

## 6. Telling a Deadline Pressure Story

Deadline stories are less dramatic but very common, especially for engineers who have not been on call. The best ones show that you raised the risk early and offered options instead of just working harder.

![Deadline flow. A black node reads deadline looks at risk. It leads to a yellow node: raise it early, with numbers not mood. From there three options: cut scope and ship the core first; add help, only if work splits cleanly; or move the date, with a new firm date. All three lead to a grey diamond where the owner agrees on one option, which leads to a black node: deliver and report what shipped and what follows.](../images/high-pressure-situations/1796017088870-998213720.png)

*In a deadline story the key moment is raising the risk early, with options ready.*

A good deadline story sounds like this in short: "Ten days before a client demo, I saw we were four days behind. I told my manager that day with the task list, and offered two options: drop the export feature or move the demo by a week. We dropped export, shipped the rest on time, and delivered export six days later."

The weak version is "we worked late every night and somehow made it". It shows effort but not judgement, and it hints that the team got lucky.

---

## 7. Follow Ups You Should Expect

| Follow up | What they are checking | What a good reply includes |
|---|---|---|
| "What did you do first, in the first five minutes?" | Whether you scoped before acting | A specific first check, such as a dashboard or log |
| "Who else was involved?" | Teamwork under stress | Names or roles and what each person did |
| "What did you choose not to do?" | Prioritisation | One thing you deliberately left for later |
| "How did you feel?" | Honesty and self awareness | A short honest answer, then what you did with it |
| "What would you do differently?" | Learning | One concrete change, not "nothing" |

For "How did you feel?", a little honesty helps. "My heart was racing for the first ten minutes" is fine. What matters is the next sentence, which should be about an action.

---

## 8. Do and Avoid

**✅ Pros**

- Do give the exact time, date and scale of the pressure.
- Do show your first step and why you took it.
- Do mention who you pulled in and how you shared updates.
- Do name one safety step you kept despite the rush.
- Do end with the lasting fix, not just the recovery.

**❌ Cons**

- Avoid describing yourself as calm or good under pressure without proof.
- Avoid hero stories where you worked alone for a whole night.
- Avoid blaming the person whose change caused the problem.
- Avoid inventing urgency; a normal sprint is not a high pressure story.
- Avoid ending at the moment things went back to normal.

---

## 9. What Tarun Changed

After the rejection, Tarun stopped preparing adjectives and started preparing timelines.

- Wrote the Diwali incident as a minute by minute timeline from the incident channel history, then cut it to the six moments that mattered.
- Prepared a second, deadline story: a visa document upload feature where Tarun cut OCR from the first release and shipped it two weeks later.
- Added numbers to both: bookings stuck, minutes to recover, tickets raised, days saved.
- Practised with a friend who interrupted at random points to ask "what did you do next, and why?"

Two months later Tarun interviewed at a fintech in Bengaluru. The hiring manager asked about the hardest incident Tarun had handled. Tarun told the Diwali story in under three minutes, then spent another eight answering follow ups about the review decision and the consumer lag alert. The offer came for an SDE 2 role on the payments team, and the feedback said Tarun showed "clear thinking and good instincts under pressure".

---

## 10. Try This Today

Spend 20 minutes building your own pressure story.

- **Pick the moment:** an incident or a deadline where something real was at stake.
- **Write a timeline:** five to seven moments with rough times or days.
- **Mark the first step:** what you checked before acting, and why.
- **Mark the people:** who you pulled in and how you kept others informed.
- **Mark the one safe step:** a check you refused to skip even in a hurry.
- **Write the ending:** the numbers on recovery and the fix that stopped it happening again.

Then tell it to someone and ask them to interrupt you twice with "why?".

---

## 11. Key Takeaways

- Pressure questions are scored on actions, never on how calm you say you were.
- Know whether your story is a deadline story or an incident story, and pick details to match.
- Show the loop: scope, triage, one change, update, check.
- Pull in help and keep a fixed update rhythm; hero stories often count against you.
- End with the lasting fix and real numbers.
- Next up is **Crisis Management**, which goes one step further into leading people through a genuine outage, security incident or project collapse.

