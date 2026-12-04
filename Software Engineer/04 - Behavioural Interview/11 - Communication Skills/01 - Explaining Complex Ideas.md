# Explaining Complex Ideas

*Behavioural Interview › Communication Skills*

Source: https://algorithmxlr8.io/software-engineer/cs-core/behavioral-interview/explaining-complex-ideas

Jyoti had five years as a data engineer at a logistics company in Chennai that moved about 40,000 parcels a day. The delivery time shown to customers was often wrong by 45 minutes or more, because truck locations reached the system in batches every 30 minutes. Jyoti had a fix ready: move the location feed to an event stream. It needed three months and around ₹18 lakh of infrastructure.

Jyoti presented it to the Vice President of Operations with 22 slides. They covered Kafka partitions, consumer lag, exactly once delivery and a comparison of three message brokers. Twenty minutes in, the VP stopped the meeting: *"I understand this is important to you. I still don't understand why my trucks will reach faster."* The project was pushed to the next quarter.

Engineers like Jyoti lose good projects this way every week, and interviewers know it. That is why "explain something complex to a non technical person" is one of the most common communication questions in product company interviews. This topic shows what the question really tests and how to answer it well.

![Map of this topic. At the top is explaining complex ideas. Below it are six parts: what it tests, clarity for non engineers. Why engineers struggle, the curse of knowledge. A simple method, goal, picture, number and check. Two answers, weak versus strong. The live test, explain it right now. And Jyoti's second pitch, what changed.](../images/explaining-complex-ideas/1796017085961-921427093.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What This Question Really Tests

> 💡 **In one line**
> 
> Explaining a complex idea means giving a listener exactly the understanding they need to make their decision, in their words, without making them learn your field first.

Notice that the goal is not to teach everything. The VP did not need to know what a partition is. The VP needed to know what would change for customers, what it would cost and what could go wrong. A good explanation is measured by whether the listener can act on it.

Interviewers care because senior engineering work depends on this skill. You will explain trade offs to product managers, outages to support teams, budgets to directors and risks to clients. An engineer who cannot do it needs someone else to translate, and that slows the whole team down.

---

## 2. Why Strong Engineers Struggle With It

Psychologists call it the **curse of knowledge**: once you understand something deeply, it becomes hard to remember what it felt like not to know it. Jyoti had lived inside the location pipeline for a year. Words like lag and batch felt obvious. To the VP, each one was a small wall.

| What the engineer says | What the listener hears | A plainer version |
|---|---|---|
| "Consumer lag is up to 30 minutes" | Something technical is slow | "We learn where a truck is half an hour late" |
| "We need horizontal scaling" | More money for servers | "We can add machines on sale days instead of buying for the peak" |
| "The cache hit rate dropped" | Nothing | "The app started asking the database every time instead of remembering answers" |
| "It's eventually consistent" | It might be wrong? | "A change shows up everywhere within a few seconds, not instantly" |

The fix is not to dumb things down. It is to translate each idea into something the listener already knows and cares about.

---

## 3. Questions You Will Hear

- "Tell me about a time you explained a complex technical idea to a non technical person."
- "Describe a time you had to get buy in from business stakeholders for a technical decision."
- "Tell me about a time someone misunderstood your explanation. What did you do?"
- "How do you explain technical debt to a product manager?"
- "Explain to me, as if I worked in sales, what an API is."

The last one is a live test, covered in Section 6. The others want a past story, and the follow ups show whether the explanation actually worked.

| Follow up | What they are really checking |
|---|---|
| "How did you know they understood?" | Whether you checked, or just assumed |
| "What did you leave out, and why?" | Whether you choose detail on purpose |
| "What analogy did you use?" | Whether you can actually simplify, not just claim it |
| "What happened after the meeting?" | Whether the explanation led to a decision |
| "Would you explain it differently now?" | Whether you learn from how people react |

---

## 4. A Simple Method That Works

After the failed meeting, Jyoti built the next version around five steps. Interviewers recognise this shape immediately, because it is how good communicators think.

![Five steps in two rows. Top row: first, audience, who is listening. Second, highlighted, their goal, what decision do they own. Third, one picture, an analogy from their world. Bottom row: fourth, one number, the cost, time or risk. Fifth, highlighted, check, ask them to say it back. This leads to the outcome, a decision made, understood and agreed.](../images/explaining-complex-ideas/1796017086834-68087595.png)

*Start from the listener's decision, not from your system.*

- **Audience:** who is in the room and what do they already know?
- **Their goal:** what decision do they need to make, or what do they need to do differently after this?
- **One picture:** a single analogy from their world, not three.
- **One number:** the cost, time saved or risk that matters most to them.
- **Check:** ask them to explain it back, or ask what is still unclear.

> **Note**
> 
> The check step is the one most people skip, and it is the one interviewers ask about most. Saying "they nodded" is not evidence. Saying "the VP explained it to the CFO the next day" is.

---

## 5. The Same Question, Two Answers

The question: *"Tell me about a time you explained a complex technical idea to a non technical person."*

#### Jyoti's first answer

> In my company I often have to explain technical things to business people. I try to avoid jargon and use simple language. For example, I explained our streaming architecture to the operations team and they understood it well. I think communication is very important for an engineer.

No listener, no idea, no analogy, no proof that anyone understood. The phrase "they understood it well" is exactly what the interviewer will poke at, and there is nothing behind it.

#### Jyoti's answer, eight months later

> Last year I needed the VP of Operations to approve ₹18 lakh to make truck location data live. My first pitch was 22 slides on Kafka and it failed, because I explained the system instead of the problem. For the second meeting I used one picture: today our dispatch screen is like a cricket score that refreshes every 30 minutes, so the customer is told the truck is at Guindy when it is already at Velachery. I showed one number: 31 percent of delivery times we showed were off by more than 45 minutes, and those drove about 2,500 "where is my parcel" calls a week. I cut the deck to four slides and kept the technical appendix ready but closed. At the end I asked the VP how they would explain it to the CEO, and the answer was close to mine. It was approved that day. Three months after launch, the average delivery time error dropped from 47 to 12 minutes and those calls fell by about 1,800 a week.

The strong answer includes a failure, a specific listener, the exact analogy, the number that mattered to that listener, a real check and a measured result.

> 💡 **Why the second answer wins**
> 
> It does not just say Jyoti explained something well. It shows the explanation itself, so the interviewer can judge the clarity directly. And the check, asking the VP to explain it to the CEO, proves understanding instead of assuming it.

---

## 6. The Live Test: Explain It Right Now

Some interviewers skip the story and test the skill in the room: *"Explain how the internet works to someone who has never used a computer"* or *"Explain a database index to a shopkeeper."* This is common in rounds for engineers who will work with clients or product teams.

A good live answer to *"Explain caching to someone in sales"* might sound like this:

> You know how you keep your top 20 clients' numbers on speed dial instead of searching the whole contact list each time? Caching is the same. The app keeps the answers people ask for most in fast memory, so it does not have to go to the slow main store every time. The catch is that if a client changes their number, speed dial can be out of date for a while. So we decide how long each answer can be trusted before we look it up again.

Notice that it includes the trade off (stale data) in plain words. Leaving it out would make the explanation simpler but wrong.

| Live prompt | Analogy that works | Trade off to mention |
|---|---|---|
| What is an API? | A restaurant menu and waiter: you order, the kitchen stays hidden | You can only order what is on the menu |
| What is a database index? | The index at the back of a textbook | Every new page means updating the index too |
| What is load balancing? | Several billing counters at a supermarket with one queue manager | The manager itself must never go down |
| What is technical debt? | Skipping servicing on a delivery van to do more trips this week | Each skipped service makes the next breakdown costlier |

---

## 7. Choosing the Right Level of Detail

The same idea needs a different opening for different listeners. Before any explanation, ask who is listening and what they own.

![Choosing detail by audience. The top question is who is listening. Three branches: an executive, who owns budget and risk, so lead with cost, risk and date. Operations or sales, who own daily work, so lead with what changes on Monday. An end user or client, who owns their problem, so lead with what they will notice. All three lead to the same final rule: details only if asked, keep the rest ready.](../images/explaining-complex-ideas/1796017087438-986493471.png)

*Lead with what the listener owns. Keep the deep detail ready but closed.*

In the interview, mentioning how you adjusted for the audience is a strong signal. "For the VP I led with cost and customer calls. For the dispatch team the next week, I led with what their screen would show" tells the interviewer you think about listeners deliberately.

---

## 8. Do and Avoid

**✅ Pros**

- Do start from the listener's decision or problem.
- Do use one analogy from their world and stick with it.
- Do include the main trade off in plain words.
- Do show how you checked that they understood.
- Do mention what happened after, such as an approval or a changed process.

**❌ Cons**

- Avoid starting with the architecture or the tools.
- Avoid stacking three analogies that confuse each other.
- Avoid simplifying so far that the explanation becomes wrong.
- Avoid "they understood it well" with no evidence.
- Avoid making the listener look slow in your story.

---

## 9. Building Your Own Story

You need one prepared story and the habit of explaining a few common ideas live. To build the story:

1. **List three times** you explained something technical to someone outside engineering: a manager from another team, a client, support, sales or a family member running a business.
2. **Pick the one with a decision attached**, such as an approval, a changed plan or a problem avoided.
3. **Write down the exact analogy** you used. If you did not use one, note what you said instead.
4. **Find your evidence** of understanding: a question they asked, a summary they wrote, what they did next.
5. **Add the result** with a number if possible, and one thing you would do differently.

---

## 10. What Jyoti Changed

Jyoti did not stop being technical. Jyoti changed where explanations started. After the first meeting failed, Jyoti spent a week sitting with the dispatch team, listened to support calls and learned which number the VP reported every Monday. That number, "where is my parcel" calls, became the centre of the second pitch.

When Jyoti later interviewed at a SaaS company in Bengaluru, the hiring manager asked the exact question from Section 5. Jyoti told the two meeting story, including the failed first one. The follow up was *"Explain consumer lag to me as if I ran a courier office."* Jyoti used the cricket score analogy again and added the trade off: live data costs more to run. The feedback in the offer call was simple: "Explains things the way our customers would need them explained."

---

## 11. Try This Today

Take 15 minutes and do this out loud, not in your head.

- **Pick one concept from your work:** a queue, a cache, a retry, a migration, anything you use daily.
- **Choose a listener:** your parent, a shopkeeper or a salesperson.
- **Explain it in under 60 seconds:** with one analogy and one trade off. Record it on your phone.
- **Play it back:** count the jargon words. Every one is a spot to translate.

---

## 12. Key Takeaways

- A good explanation gives the listener what they need to decide, not everything you know.
- Beat the curse of knowledge by translating each term into something the listener already knows.
- Use the five steps: audience, their goal, one picture, one number, check.
- In stories, show the actual analogy and real proof that the listener understood.
- For live tests, include the main trade off so the simple version stays correct.
- Next up is **Giving Feedback**, which covers telling a teammate something hard in a way that actually helps them improve.

