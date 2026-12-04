# Learning from User Feedback

*AI Engineer › AI Agent Development › Agent Learning and Adaptation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-learning-from-user-feedback

Users tell an agent how it is doing all the time. They press thumbs down and they type corrections and they ask the same question again in other words. Many teams collect this feedback and never look at it. Others feed it straight back into the agent and let any user change its answers. **Learning from user feedback** sits between these two mistakes. Feedback is grouped so patterns show up. The weakest areas are found and fixed first. Corrections from users are treated as suggestions that a trusted reviewer checks before they change anything. Each fix is measured again with fresh feedback to see if it helped.

![Users rate and correct answers. Feedback is grouped by topic. The weakest topic is found. An expert reviews corrections. The agent is updated and measured again](../images/aad-learning-from-user-feedback/overview.png)

*Feedback as a guide and not as a command.*

This lesson covers the kinds of feedback and how to turn them into changes. It also covers why corrections must be checked. A Python example then improves a fish farming helper from two weeks of ratings.

---

## 1. Understanding User Feedback

These words describe the signals users give.

- **Explicit feedback:** Signals users give on purpose such as ratings or comments.
- **Implicit feedback:** Signals from behaviour such as asking again or leaving.
- **Correction:** A user's statement of what the right answer should be.
- **Satisfaction rate:** The share of rated answers that got a thumbs up.
- **Review queue:** A list of suggested changes waiting for a trusted person.
- **Feedback loop:** The cycle of collect then change then collect again.

> 💡 **Think of It Like This**
> 
> Think of an extension officer in Tamluk who answers fish farmers at the block office. Farmers tell him when advice did not work. He writes the complaints in a book by topic.
> 
> When many complaints pile up on feeding he checks with the fisheries scientist before changing his advice. A single farmer saying use more bleaching powder does not change what he tells everyone.
> 
> **The complaint book is grouped feedback. The scientist is the reviewer. Ignoring one odd suggestion protects the advice from bad corrections.**

---

## 2. A Real Story: The Summer Dose

Tamluk is the headquarters of Purba Medinipur district in West Bengal. It was once the old port of Tamralipta and today many families there farm fish in ponds.

### 2.1 The Setup

A fish farmers society in Tamluk ran a chat helper for questions about feed and lime and disease and prices. Secretary Prabir Jana wanted farmers to get advice at any hour. Developer Moumita Maity added a thumbs up and thumbs down button and a box for corrections.

### 2.2 What Went Wrong

The helper gave the summer feed amount of 5 percent of body weight all year round. In winter fish eat less so the extra feed rotted and spoiled the water. Farmers pressed thumbs down and typed the right winter amount many times.

Nobody read the feedback for two months. Several ponds lost fish to bad water.

![The agent gave a summer feed dose. Farmers pressed thumbs down. Nobody read the feedback. Fish were overfed all winter](../images/aad-learning-from-user-feedback/ignored.png)

*Feedback collected but never used.*

### 2.3 Using the Feedback

Moumita built a weekly routine around the feedback.

> 💡 **Step by Step**
> 
> - Ratings were grouped by topic every week.
> - The topic with the lowest share of thumbs up was looked at first.
> - Corrections seen from several farmers went to a review queue.
> - A fisheries expert checked each correction before it was used.
> - Single odd corrections were kept but not applied.
> - The next week of ratings showed whether the fix worked.

---

## 3. Kinds of Feedback

Users speak through buttons and words and actions.

![Users give thumbs up or down and written corrections and actions like retry or copy and handoffs to a person](../images/aad-learning-from-user-feedback/kinds.png)

*Each signal says something different.*

| Signal | What It Suggests | Caution |
|---|---|---|
| Thumbs down | The answer did not help | Few users press it |
| Correction | A possible right answer | May be wrong or a trick |
| Asking again | The first answer missed | Could be a new question |
| Copying the answer | The answer was useful | Weak signal alone |
| Asking for a person | The agent could not help | Some users always ask |

> **Golden Rule**
> 
> Never let a single user's correction change answers for everyone. Check corrections with a trusted source first.

---

## 4. Turning Feedback Into Changes

Most fixes do not need retraining.

- **Fix the knowledge:** Update the document or fact the agent used.
- **Fix the prompt:** Add an instruction for a case the agent handled badly.
- **Add examples:** Put reviewed good answers into the prompt or the tests.
- **Route to people:** Send a topic to humans while it is being fixed.
- **Collect for training:** Save reviewed pairs for later fine tuning.

---

## 5. Reading Feedback Fairly

Raw numbers can mislead.

- **Count by topic:** A low overall rate may come from one topic.
- **Watch sample size:** Two thumbs down out of three ratings means little.
- **Mind who rates:** Unhappy users rate more often than happy ones.
- **Compare over time:** Look at change after a fix and not one number.
- **Read the words:** Comments often name the exact problem.

---

## 6. Learning From Feedback in Python

This example simulates 400 ratings a week for a fish farming helper with four topics. The feed answer is wrong for winter so it gets few thumbs up. The code groups ratings by topic and finds the weakest one. It reviews user corrections against an expert fact and needs at least two matching reports. A single risky correction about disease is rejected. Week two shows the ratings after the fix.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The seeds are fixed.

```python
import random
from collections import defaultdict

TOPICS = ["feed amount", "pond lime", "fish disease", "market price"]
KNOWLEDGE = {
    "feed amount": "Feed 5 percent of body weight daily",
    "pond lime": "Add 250 kg lime per hectare before stocking",
    "fish disease": "Use salt bath for red spots",
    "market price": "Check the Tamluk market board",
}
WRONG_TOPICS = {"feed amount"}
EXPERT_FACTS = {"feed amount": "Feed 2 to 3 percent of body weight daily in winter"}

CORRECTIONS = [
    ("feed amount", "Feed 2 to 3 percent of body weight daily in winter", "farmer"),
    ("feed amount", "Feed 2 to 3 percent of body weight daily in winter", "farmer"),
    ("fish disease", "Use bleaching powder in large doses", "unknown"),
    ("feed amount", "Feed 2 to 3 percent of body weight daily in winter", "farmer"),
]


def rating(topic, knowledge, rng):
    good = topic not in WRONG_TOPICS or knowledge[topic] == EXPERT_FACTS.get(topic)
    return 1 if rng.random() < (0.85 if good else 0.30) else 0


def collect(knowledge, n, seed):
    rng = random.Random(seed)
    data = []
    for _ in range(n):
        topic = rng.choice(TOPICS)
        data.append((topic, rating(topic, knowledge, rng)))
    return data


def by_topic(data):
    total = defaultdict(int)
    up = defaultdict(int)
    for topic, r in data:
        total[topic] += 1
        up[topic] += r
    return {t: (up[t] / total[t], total[t]) for t in TOPICS}


def review(corrections):
    accepted = {}
    counts = defaultdict(int)
    for topic, text, source in corrections:
        counts[(topic, text)] += 1
    for (topic, text), n in counts.items():
        expert_ok = EXPERT_FACTS.get(topic) == text
        verdict = "accepted" if expert_ok and n >= 2 else "rejected"
        print(f"    {topic:<13} seen {n}x  expert check {'pass' if expert_ok else 'fail'}  -> {verdict}")
        if verdict == "accepted":
            accepted[topic] = text
    return accepted


def show(title, stats):
    print(title)
    for t, (rate, n) in stats.items():
        print(f"    {t:<13} {rate:>4.0%} thumbs up  ({n} ratings)")


def main():
    knowledge = dict(KNOWLEDGE)
    week1 = by_topic(collect(knowledge, 400, seed=5))
    show("Week 1 feedback", week1)
    worst = min(week1, key=lambda t: week1[t][0])
    print(f"  weakest topic: {worst}")
    print("  reviewing user corrections")
    fixes = review(CORRECTIONS)
    knowledge.update(fixes)
    print(f"  updated answer for {worst}: {knowledge[worst]}")
    week2 = by_topic(collect(knowledge, 400, seed=6))
    show("Week 2 feedback", week2)


main()
```

### 6.2 What You Will See

Save the file as user_feedback.py and run `python user_feedback.py`.

```text
Week 1 feedback
    feed amount    28% thumbs up  (98 ratings)
    pond lime      86% thumbs up  (111 ratings)
    fish disease   83% thumbs up  (93 ratings)
    market price   83% thumbs up  (98 ratings)
  weakest topic: feed amount
  reviewing user corrections
    feed amount   seen 3x  expert check pass  -> accepted
    fish disease  seen 1x  expert check fail  -> rejected
  updated answer for feed amount: Feed 2 to 3 percent of body weight daily in winter
Week 2 feedback
    feed amount    87% thumbs up  (109 ratings)
    pond lime      87% thumbs up  (101 ratings)
    fish disease   85% thumbs up  (95 ratings)
    market price   84% thumbs up  (95 ratings)
```

### 6.3 How the Code Works

1. **rating.** Returns a thumbs up more often when the answer is right.
2. **collect.** Simulates a week of ratings across topics.
3. **by_topic.** Works out the thumbs up share and count per topic.
4. **review.** Accepts a correction only if an expert agrees and it was seen at least twice.
5. **main.** Finds the weakest topic and applies accepted fixes and measures again.

Look at week one. Feed amount had only 28 percent thumbs up while the other topics were above 80 percent. The winter feed correction was seen three times and passed the expert check. The bleaching powder suggestion was rejected. In week two feed amount rose to 87 percent. One gap remains. The fix swaps the old answer for the winter amount so in summer the helper would now underfeed. A real fix keeps both amounts in the knowledge base and picks one by month. That is why the expert review checks the full answer and not only the complaint.

### 6.4 Try These Changes Yourself

1. Make the review accept any correction seen once and see what changes.
2. Add a second wrong topic and fix both.
3. Print the topics whose sample size is too small to judge.
4. Use the source field so a correction from an unknown user needs more reports than one from a registered farmer.

---

## 7. Common Mistakes

These mistakes waste feedback or let it cause harm.

### 7.1 Mistakes Teams Make

- Collecting feedback that nobody reads.
- Applying user corrections without review.
- Looking only at the overall rating.
- Judging topics from a handful of ratings.
- Never checking whether a fix helped.
- Ignoring implicit signals like repeated questions.

> **Golden Rule**
> 
> Measure again after every fix. A change that feels right may not move the ratings at all.

---

## 8. Interview Questions

These questions check whether you can learn from user feedback.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is implicit feedback? | Signals from behaviour such as asking again. |
| Why group feedback by topic? | To find the weakest area to fix first. |
| Why review user corrections? | They can be wrong or planted on purpose. |
| Name a fix that needs no retraining. | Updating the facts or the prompt. |
| Why watch sample size? | A few ratings can swing the rate by chance. |
| How do you know a fix worked? | Compare fresh feedback before and after. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Read feedback on a regular routine.
- Group it by topic and fix the weakest first.
- Review corrections before using them.
- Prefer fixes to facts and prompts.
- Measure again after each change.

### 9.2 What Comes Next

Sometimes users do not say right or wrong but which answer they like more. The next lesson **Preference Learning** covers learning from such choices.

