# Reasoning Under Constraints

*AI Engineer › AI Agent Development › Agent Reasoning Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-reasoning-under-constraints

Every agent works within limits. A voice caller hangs up after a few seconds of silence. A business has a budget for each conversation. A model accepts only so much text and an API allows only so many calls a minute. An agent that reasons the same deep way for every question will blow through these limits on busy days. Reasoning Under Constraints is about deciding how much thinking each request deserves and always having an answer ready when time runs out.

![A question goes to the cheapest level left. If the result is confident enough the agent answers. If not and there is time and money for the next level it tries that level. Otherwise it replies with what it has and a follow up](../images/aad-reasoning-under-constraints/overview.png)

*Start cheap and climb only when needed. When the budget runs out reply with the strongest answer found.*

**Planning Under Constraints** in Module 5 was about rules a plan must obey. This lesson is about limits on the reasoning itself. Time and money and model calls. You will learn the cascade approach and the idea of an anytime answer. You will also build a helpline in Python that meets a three second voice deadline.

---

## 1. Understanding the Limits

A few terms describe how an agent reasons inside a budget.

- **Deadline:** The most time a reply may take. A voice call allows about three seconds and a chat allows longer.
- **Cost cap:** The most money one request may spend on model calls and tools.
- **Cascade:** A ladder of levels from cheap and fast to costly and slow. The agent climbs only when a level is not good enough.
- **Escalation:** Moving up to the next level because the current result is not confident enough.
- **Anytime answer:** The best answer found so far. The agent can return it whenever it must stop.
- **Follow up:** Finishing the deeper work after the reply and sending the result later.

> 💡 **Think of It Like This**
> 
> Think of the enquiry counter at Tirupati railway station during a festival week. The queue is long and everyone wants a quick answer. Platform numbers are read straight off the board in a second.
> 
> A question about seat availability takes a quick look at the computer. A family asking about refund rules for a cancelled group booking gets the main point at once. The clerk takes their phone number and calls back with the full details after the rush.
> 
> **The board and the computer and the call back are the levels of a cascade. The length of the queue is the deadline. Giving the main point now and calling back later is an anytime answer with a follow up.**

---

## 2. A Real Story: The Helpline That Could Not Keep Up

Tirupati receives tens of thousands of pilgrims a day and many more during festival weeks. Most of them have questions before they arrive.

### 2.1 The Setup

A pilgrim helpline in Tirupati answers on voice calls and on WhatsApp. During the festival week it gets about 20,000 questions an hour. Voice callers need a reply within three seconds. The budget is one rupee per question at most.

### 2.2 What Went Wrong

The first agent sent every question to a large model running a full ReAct loop. Each reply took about six seconds. Voice callers heard silence and hung up even for the dress code question. Every question cost about 90 paise so the festival week bill was several times the plan.

### 2.3 A Ladder of Levels

The team built three levels. A cache of common answers is free and instant. A small model with one tool costs five paise and takes about a second. The large model with ReAct is kept for hard questions. Before each step the agent checks its remaining time and money. If the next level does not fit it replies with what it already has.

![A voice call about darshan and rooms for six people with a parent in a wheelchair. The cache has no match. The small model gives a partial answer with confidence 0.5. The big model needs six seconds but only 1.65 are left so the agent replies with its partial answer in 1.35 seconds and sends full details by SMS](../images/aad-reasoning-under-constraints/voice-run.png)

*The agent knew it could not finish in time. It gave what it had and finished the rest after the call.*

> 💡 **Step by Step**
> 
> - A dress code question on a voice call is answered from the cache in 0.05 seconds for nothing.
> - A question about free darshan slots misses the cache. The small model checks the slot tool and replies in 1.35 seconds for five paise.
> - A family with a parent in a wheelchair asks about darshan and rooms on a voice call. The small model is only 50 percent sure.
> - The large model needs six seconds and only 1.65 seconds are left. The agent replies with the partial answer and promises an SMS.
> - After the call the large model plans the rooms and the SMS goes out.
> - The same question on WhatsApp has a twenty second limit. The agent climbs past the cache and the small model to the large model and replies in 7.35 seconds for 95 paise.

---

## 3. The Limits an Agent Reasons Within

Time and money are the obvious limits. Several others shape reasoning just as much.

| Limit | What It Restricts | Helpline Example |
|---|---|---|
| Time | How many steps fit before the reply is due | Three seconds on voice and twenty on chat |
| Money | Which models and how many calls | At most one rupee per question |
| Tool calls | How many lookups one request may make | Three tool calls per question |
| Context size | How much history and data fit in one call | Only the last five messages are sent |
| Rate limits | Calls per minute to a model or an API | The room system allows 50 calls a minute |

A good agent knows its remaining budget at every step. It checks the budget before starting the next step and not after the step has already overrun.

> **Golden Rule**
> 
> Check the time and money left before every step. Never start a step that cannot finish within the budget.

---

## 4. Spending Thinking Where It Pays

Most questions are easy. A few are hard. A cascade lets the easy ones finish cheaply and saves deep reasoning for the hard ones.

![Three levels in a ladder. The FAQ cache takes 0.05 seconds and costs nothing. With no match the small model with one tool takes 1.3 seconds and costs 5 paise. If that is not confident the big model with ReAct takes 6 seconds and costs 90 paise](../images/aad-reasoning-under-constraints/ladder.png)

*Each step up is slower and costlier. Most questions never need the top step.*

- **Start with the cheapest level:** A cache or a rule answers repeat questions for free.
- **Escalate on low confidence:** Move up only when the current level is unsure or has no answer.
- **Check before escalating:** If the next level does not fit the time or money left then stop.
- **Run independent calls together:** Two lookups that do not depend on each other can run at the same time and save seconds.
- **Fill the cache from the top level:** A good answer from the large model can serve the next thousand callers from the cache.
- **Turn the thinking dial:** Many current models let you set how much they reason before answering. OpenAI reasoning models take a `reasoning` effort setting and Claude takes a thinking token budget. A low setting is another cheap level in the ladder.

The seconds for each level are not fixed in real life. Measure them from your logs and plan with the slow end. Use the 95th percentile and not the average because the average hides the calls that make voice users hang up. Also give every model and tool call a hard timeout. The budget check decides whether to start a step and the timeout stops a step that runs longer than planned.

---

## 5. Always Have an Answer Ready

An agent under a deadline should never reach the end with nothing to say. It keeps the best answer so far at every step.

Once the clock runs down it returns that answer and says clearly that more is coming. The deeper work then runs as a follow up without the deadline. The voice caller in the story heard something useful in under two seconds. Their family got the full plan by SMS two minutes later. The cost of the follow up still counts toward the budget so plan for it from the start.

> **Golden Rule**
> 
> Keep a best answer ready at every step. When the deadline arrives send it with an honest note about what follows.

---

## 6. Build a Budgeted Cascade in Python

This example answers five pilgrim questions on voice and WhatsApp. Each level has a fixed time and cost. The agent checks both before every step.

### 6.1 The Full Code

```python
LEVELS = [
    ("faq_cache", 0.05, 0.00),
    ("small_model_one_tool", 1.30, 0.05),
    ("big_model_react", 6.00, 0.90),
]
DEADLINE = {"voice": 3.0, "whatsapp": 20.0}
MONEY_CAP = 1.00
CONFIDENT = 0.8

QUERIES = [
    ("Q1", "voice", "What is the dress code for darshan?"),
    ("Q2", "voice", "Are Rs 300 darshan slots free on 14 Nov?"),
    ("Q3", "voice", "We are 6 with a parent in a wheelchair. Which darshan and which rooms near the queue complex?"),
    ("Q4", "whatsapp", "We are 6 with a parent in a wheelchair. Which darshan and which rooms near the queue complex?"),
    ("Q5", "whatsapp", "When does the laddu counter open?"),
]

ANSWERS = {
    "faq_cache": {
        "Q1": ("Traditional dress only. Dhoti or kurta pyjama for men and saree or churidar for women", 1.0),
        "Q5": ("Laddu counters open at 4 AM", 1.0),
    },
    "small_model_one_tool": {
        "Q2": ("Yes. 1,240 slots of Rs 300 darshan are free on 14 Nov", 0.95),
        "Q3": ("Senior citizen and disabled darshan has a separate entry. Rooms need a check", 0.5),
        "Q4": ("Senior citizen and disabled darshan has a separate entry. Rooms need a check", 0.5),
    },
    "big_model_react": {
        "Q3": ("Book the disabled darshan slot at 10 AM. Two rooms free at the guest house 400 m from the entry", 0.9),
        "Q4": ("Book the disabled darshan slot at 10 AM. Two rooms free at the guest house 400 m from the entry", 0.9),
    },
}


def reason(qid, channel):
    deadline = DEADLINE[channel]
    spent_s, spent_rs, best = 0.0, 0.0, None
    path = []
    for name, seconds, rupees in LEVELS:
        if spent_s + seconds > deadline:
            path.append(f"skip {name} needs {seconds}s but {deadline - spent_s:.2f}s left")
            break
        if spent_rs + rupees > MONEY_CAP:
            path.append(f"skip {name} over the Rs {MONEY_CAP:.2f} cap")
            break
        spent_s += seconds
        spent_rs += rupees
        answer, conf = ANSWERS[name].get(qid, (None, 0.0))
        path.append(f"{name} {'confidence ' + str(conf) if answer else 'no match'}")
        if answer and (best is None or conf > best[1]):
            best = (answer, conf)
        if best and best[1] >= CONFIDENT:
            break
    reply = best[0] if best else "Let me check"
    follow_up = not best or best[1] < CONFIDENT
    if follow_up:
        reply += ". Full details by SMS in two minutes"
    return reply, path, spent_s, spent_rs, follow_up


total_rs = 0.0
follow_ups = []
for qid, channel, text in QUERIES:
    reply, path, secs, rs, follow_up = reason(qid, channel)
    total_rs += rs
    if follow_up:
        follow_ups.append(qid)
    print(f"{qid} {channel:<8} {text}")
    for step in path:
        print(f"    {step}")
    print(f"    reply in {secs:.2f}s for Rs {rs:.2f}: {reply}\n")

big_s, big_rs = LEVELS[-1][1], LEVELS[-1][2]
for qid in follow_ups:
    total_rs += big_rs
    print(f"Follow up for {qid} runs big_model_react after the call for Rs {big_rs:.2f}")
voice = sum(1 for _, c, _ in QUERIES if c == "voice")
print(f"Cascade total Rs {total_rs:.2f} for {len(QUERIES)} queries including follow ups")
print(f"Big model every time Rs {big_rs * len(QUERIES):.2f} and {big_s}s per reply so all {voice} voice calls miss the {DEADLINE['voice']}s limit")
```

### 6.2 What You Will See

Save the file as `pilgrim_helpline.py` and run `python pilgrim_helpline.py`.

```text
Q1 voice    What is the dress code for darshan?
    faq_cache confidence 1.0
    reply in 0.05s for Rs 0.00: Traditional dress only. Dhoti or kurta pyjama for men and saree or churidar for women

Q2 voice    Are Rs 300 darshan slots free on 14 Nov?
    faq_cache no match
    small_model_one_tool confidence 0.95
    reply in 1.35s for Rs 0.05: Yes. 1,240 slots of Rs 300 darshan are free on 14 Nov

Q3 voice    We are 6 with a parent in a wheelchair. Which darshan and which rooms near the queue complex?
    faq_cache no match
    small_model_one_tool confidence 0.5
    skip big_model_react needs 6.0s but 1.65s left
    reply in 1.35s for Rs 0.05: Senior citizen and disabled darshan has a separate entry. Rooms need a check. Full details by SMS in two minutes

Q4 whatsapp We are 6 with a parent in a wheelchair. Which darshan and which rooms near the queue complex?
    faq_cache no match
    small_model_one_tool confidence 0.5
    big_model_react confidence 0.9
    reply in 7.35s for Rs 0.95: Book the disabled darshan slot at 10 AM. Two rooms free at the guest house 400 m from the entry

Q5 whatsapp When does the laddu counter open?
    faq_cache confidence 1.0
    reply in 0.05s for Rs 0.00: Laddu counters open at 4 AM

Follow up for Q3 runs big_model_react after the call for Rs 0.90
Cascade total Rs 1.95 for 5 queries including follow ups
Big model every time Rs 4.50 and 6.0s per reply so all 3 voice calls miss the 3.0s limit
```

### 6.3 How the Code Works

1. **LEVELS.** The three levels in order with the seconds and rupees each one takes.
2. **DEADLINE and MONEY_CAP.** The limits for each channel and for each question.
3. **ANSWERS.** Stand in for what each level would return along with its confidence.
4. **reason.** Climbs the levels while time and money allow. It keeps the most confident answer and stops at 0.8. When it must stop early it adds a follow up note.
5. **The summary lines.** Add the cost of follow ups and compare the cascade with running the large model every time.

### 6.4 Try These Changes Yourself

1. Raise the voice deadline to 8 seconds and see the wheelchair question finish on the call.
2. Set `MONEY_CAP` to 0.50 and watch the WhatsApp question stop before the large model.
3. Add `("Q1", "whatsapp", "What is the dress code for darshan?")` to `QUERIES` and confirm it is answered from the cache. In this toy the cache is keyed by question id so reuse Q1.

---

## 7. Common Mistakes

Teams often notice limits only after a busy day breaks the agent.

### 7.1 Mistakes Teams Make

- Running the deepest reasoning on every question including the simplest ones.
- Checking the deadline after a step instead of before starting it.
- Returning nothing at the deadline instead of a partial answer.
- Forgetting the cost of follow ups when planning the budget.
- Using the same deadline for voice and chat and email.
- Never filling the cache so the same hard question is reasoned from scratch every time.

> **Golden Rule**
> 
> Set a different deadline for each channel. A voice caller and an email sender have very different patience.

---

## 8. Interview Questions

These questions test whether you can keep an agent fast and affordable under load.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What limits does agent reasoning face? | Time and money and tool calls and context size and rate limits. |
| What is a cascade? | Levels from cheap to costly. The agent climbs only when a level is not confident. |
| When should an agent escalate? | When the result is not confident and the next level fits within what remains of the budget. |
| What is an anytime answer? | The best answer so far that the agent can return whenever it must stop. |
| How do follow ups help? | Deep work finishes after the reply so the user is not kept waiting. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Every request has limits on time and money and calls.
- A cascade answers easy questions cheaply and saves deep reasoning for hard ones.
- Check the budget before each step and never start one that cannot finish.
- Keep a best answer ready and add a follow up when the deadline arrives.
- Set limits per channel and count follow up costs in the budget.

### 9.2 What Comes Next

You have now seen many reasoning patterns. The next lesson **Selecting the Right Reasoning Pattern** shows how to choose between them for a given task.

