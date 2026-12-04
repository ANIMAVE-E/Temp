# Microsoft Behavioral

*Behavioural Interview › Company-Specific Behavioral*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/microsoft-behavioral

Farhan had four years at a logistics software company in Noida, building the shipment tracking service used by about 3,000 small businesses. In March, Farhan reached the final interview day for an SDE II role at the Microsoft India Development Center in Hyderabad. The coding rounds went well, including a graph problem solved in 25 minutes.

The trouble came in the parts that were not about code. One interviewer asked, *"Tell me about a time you failed."* Farhan described a release where a partner courier API changed without notice, and ended with, "So honestly it was not really our fault." Another asked what Farhan had learned recently. Farhan said, "I read tech blogs regularly." Two weeks later the recruiter shared that the team had gone with another candidate. The feedback was polite and short: *"Strong problem solving. We wanted to see more learning and reflection."*

Farhan had prepared stories, but they were stories about being right. This topic explains what Microsoft was listening for, where it shows up in the loop, and how Farhan reshaped the same experiences six months later.

![Map of this topic. In the centre is Microsoft Behavioral. Around it are six parts: growth mindset, learn it all rather than know it all. The loop, where behavioral questions sit in every round. Culture pillars, customer obsessed, diverse and inclusive, One Microsoft. Two answers, fixed versus growth mindset signals. Story shape, the gap, the learning and the change. And Farhan's second loop, what changed.](../images/microsoft-behavioral/1796017370734-201944808.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Microsoft Means by Growth Mindset

> 💡 **In one line**
> 
> At Microsoft, a growth mindset means you treat skills as things you build through effort, feedback and mistakes, so the interview listens for how you learn and change, not only for how good you already are.

The idea comes from the psychologist Carol Dweck, whose book *Mindset* describes the difference between a fixed mindset (ability is set, so failure is a threat) and a growth mindset (ability grows, so failure is information). After Satya Nadella became CEO in 2014, Microsoft made this the centre of its culture. Nadella has often described the shift publicly as moving from being "know it alls" to being "learn it alls", and wrote about it in the book *Hit Refresh*.

For you as a candidate, this changes what a good story looks like. At many companies a strong story shows a hard problem solved well. At Microsoft the same story is stronger when it also shows what you did not know at the start, how you found out and what you now do differently.

---

## 2. Where Behavioral Questions Show Up in the Loop

Microsoft does not usually keep behavioral questions in one separate round. Most interviewers on the final day spend the first 10 to 15 minutes on your experience and stories, then move to coding or design. So every round carries some behavioral weight.

![The Microsoft interview flow in two rows. First row: a 30 minute recruiter call, then a technical screen with coding plus one story, then the loop of four to five rounds mixing coding, design and stories, highlighted in yellow. Second row: a senior final round, often called the As Appropriate round, highlighted in yellow, and then the hire decision, where all feedback is read together.](../images/microsoft-behavioral/1796017371477-544515002.png)

*Stories appear in almost every round, and a senior interviewer often closes the day.*

Many public candidate accounts describe a final conversation with a senior engineer or manager, often called the **As Appropriate** or AA round. It usually happens only when earlier rounds go well, and it leans heavily on judgement, learning and how you work with others. Formats vary by team and level, so ask your recruiter what your day looks like.

> **Note**
> 
> Because stories appear in several rounds, you need more than three. Different interviewers may ask about failure or conflict. Repeating the same story to three people looks thin when the panel compares notes.

---

## 3. The Culture Pillars and What They Sound Like in a Story

Microsoft's mission is to empower every person and every organization on the planet to achieve more. Its public culture pages describe growth mindset along with a few related themes. Each one has a clear sound in an interview answer.

| Theme | What it means | What it sounds like in your story |
|---|---|---|
| Growth mindset | Learning from effort, feedback and failure | "I did not know X, so I spent two evenings with the team that owned it." |
| Customer obsessed | Starting from the user's real problem | "I joined three support calls before changing the screen." |
| Diverse and inclusive | Seeking out other views and making room for them | "The quietest person on the call had the best idea, so I asked them to lead the demo." |
| One Microsoft | Working across team boundaries for a shared goal | "The fix lived in another team's service, so I wrote the patch and asked them to review it." |
| Making a difference | Impact that matters beyond your own task | "The change cut failed deliveries by 18 percent for small sellers." |

Do not name these themes out loud. Let the details carry the signal.

---

## 4. Fixed Signals and Growth Signals

Interviewers are not trained to catch keywords. They notice patterns in how you talk about mistakes, feedback and other people. Small phrases give a lot away.

| You say | What the interviewer hears | Growth version |
|---|---|---|
| "It was not really our fault." | Protects the ego, learns nothing | "The API change surprised us, but our missing contract test was mine to own." |
| "I already knew how to do it." | Nothing new was learned | "I had used it before, but not at this scale, so I tested at ten times load first." |
| "My manager did not get it." | Blames others for a disagreement | "I had not explained the cost clearly, so I came back with numbers." |
| "I read tech blogs." | Vague, no real learning | "Last month I learned Rust's ownership model to review a teammate's service." |
| "I have no real weaknesses." | Not self aware | "I used to skip design docs. Now I write a one pager before any change over a week." |

---

## 5. Questions You Will Hear and What They Test

The questions themselves are ordinary. What changes is the follow up, which almost always heads toward learning.

| Question | What it really tests |
|---|---|
| "Tell me about a time you failed." | Whether you own the part that was yours and changed something after |
| "What is something you learned recently and how?" | Whether learning is a habit with real effort, not a claim |
| "Tell me about feedback that was hard to hear." | Whether you get defensive or act on it |
| "Describe a time you worked with a team you did not control." | One Microsoft behaviour across boundaries |
| "Tell me about a time you changed your mind." | Whether data and other views can move you |
| "How did you make sure the customer problem was solved?" | Customer focus beyond shipping the code |

---

## 6. The Same Question, Two Answers

Here is the exact question Farhan got wrong: *"Tell me about a time you failed."*

#### Farhan's first answer

> We had an outage when one of our courier partners changed their API without telling us. Tracking updates stopped for some customers. Our team fixed it quickly once we found the issue. So honestly it was not really our fault, but we handled it well.

The answer describes an event, not a failure. The blame goes outside, the team gets the credit, and there is nothing learned. A follow up like "What would you do differently?" has nowhere to go.

#### The answer Farhan gave six months later

> Last year I added a cache in front of our shipment status service to cut partner API calls. I set a 30 minute expiry because I assumed courier status changes slowly. I had not checked. For 40 minutes on a sale day, about 3,000 sellers saw parcels as "in transit" after they were delivered, and support got 260 tickets. I rolled it back myself. Then I did what I had skipped: I pulled two weeks of status change data and found 20 percent of updates came within five minutes. I rebuilt the cache to clear on partner webhooks, and tested it on one courier for a week before rolling it out. API calls still fell by 60 percent. Since then I check real data before setting any expiry or timeout, and I added that question to our design doc template.

This answer names a real mistake, owns it in the first person, shows exactly how Farhan learned (two weeks of data) and ends with a habit that outlived the incident. Every follow up has somewhere to go.

> 💡 **Why the second answer wins at Microsoft**
> 
> It shows the full growth loop: an assumption, a cost, a real learning step and a lasting change. The numbers make it believable, and the closing habit tells the interviewer that Farhan will keep improving after joining.

---

## 7. Turning Any Story Into a Growth Story

You do not need new stories for Microsoft. You need to shape the ones you have so the learning is visible. This six part arc works for failure, conflict, feedback and project questions.

![The growth story arc in two rows. First row: the situation, kept short with a number. Then the gap, what you did not know, highlighted in yellow. Then how you learned, from people, data or docs, highlighted in yellow. Second row: what you tried, including what failed. Then the result, measured. Finally, what you do now, a habit that stayed, shown as the outcome.](../images/microsoft-behavioral/1796017372108-643902910.png)

*The yellow middle of the arc is where Microsoft stories are usually thin. Spend your time there.*

1. **Keep the situation short.** One or two sentences with a number, such as users affected or days left.
2. **Name the gap honestly.** "I assumed", "I did not know" or "I had never worked with" are strong openings at Microsoft.
3. **Show the learning step.** Who you asked, what data you pulled, what you read or tried in a sandbox.
4. **Include a misstep if there was one.** A first attempt that did not work makes the story more real.
5. **Give a measured result.** Time saved, tickets reduced, latency cut.
6. **End with what stayed.** A checklist, a template, a new habit or something you taught others.

---

## 8. Follow Ups and the Senior Final Round

Follow ups at Microsoft tend to pull toward reflection. If the AA or senior round happens, expect fewer questions and deeper digging on each one.

| Follow up | What a strong reply includes |
|---|---|
| "What would you do differently now?" | A specific change, not "communicate better" |
| "How did you learn that?" | The actual source: a person, a log, a doc, an experiment |
| "Who disagreed with you?" | Their view in fair terms and what you took from it |
| "How did you share what you learned?" | A doc, a talk, a review comment, a template change |
| "What is something you are learning right now?" | A current, concrete skill with a reason it matters |

The last one catches many people. Keep one honest, current learning example ready, ideally linked to the role you are applying for.

---

## 9. Do and Avoid

**✅ Pros**

- Do: say "I assumed" or "I did not know" and then show how you found out.
- Do: give credit to people who taught you or disagreed with you.
- Do: show a habit or process that changed after the story ended.
- Do: prepare at least six stories, since several rounds will ask.

**❌ Cons**

- Avoid: failure stories where the cause was entirely someone else.
- Avoid: saying "growth mindset" out loud as a label for your answer.
- Avoid: endings that stop at "and we fixed it" with no reflection.
- Avoid: telling the same story to every interviewer on the loop.

---

## 10. What Farhan Changed

Farhan rewrote seven stories using the growth arc. The events did not change. The framing did. The courier API outage turned into the cache story, which was the part Farhan actually owned. A disagreement with a product manager about delivery estimates became a story about being wrong on what sellers needed and learning it from 12 support call recordings.

Farhan also picked a real current learning goal, Azure Service Bus, because the target team used it, and spent three weeks building a small retry queue with it. That became the answer to "What are you learning right now?"

In the second loop for a different Microsoft team in Hyderabad, four of five interviewers asked something behavioral. Farhan used four different stories. The senior final round spent 20 minutes on the cache incident alone, asking how the data was pulled and how the template change was received. The offer came two weeks later, and the recruiter mentioned the panel liked "how openly Farhan talked about mistakes and what came out of them".

---

## 11. Try This Today

Pick your strongest project story and run it through the growth arc. It takes about 20 minutes.

- **Find the assumption:** write down one thing you believed at the start that turned out to be wrong or untested.
- **Write the learning step:** who you asked or what data you looked at, with a date or a number.
- **Add the habit:** one thing you still do today because of this story.
- **Check your language:** remove any sentence that blames another team or ends at "we fixed it".
- **Prepare one current learning:** a skill you are learning this month, how, and why it matters for the role.

---

## 12. Key Takeaways

- Microsoft's culture centres on growth mindset, the shift from know it all to learn it all.
- Behavioral questions appear in most rounds, so prepare six or more distinct stories.
- Strong answers show the gap, the learning step and a habit that stayed.
- Blaming others, vague learning claims and stories about always being right are fixed mindset signals.
- Keep one honest, current learning example ready for the senior final round.
- Next up is **Uber Behavioral**, which covers Uber's culture values and what its behavioral round evaluates.

