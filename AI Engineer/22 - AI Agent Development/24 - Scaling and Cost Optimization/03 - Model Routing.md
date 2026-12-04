# Model Routing

*AI Engineer › AI Agent Development › Scaling and Cost Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-model-routing

Once you know that small models handle simple work and large models handle hard work you need a way to decide for each message. **Model routing** is that decision. A router looks at a message before any answer is written and picks the model. It may use rules or a trained classifier or a small model that rates difficulty. A good router is cheap and fast because it runs on every message. It must also be careful. Sending a hard question to a small model can cause harm. Sending a simple one to a large model only costs a little more. So when the router is unsure it should choose the stronger model.

![A message arrives. The router scores its difficulty. Sure simple messages go to the small model. Hard or unsure ones go to the large model. Every route is logged and misses are checked](../images/aad-model-routing/overview.png)

*Pick the model before writing the answer.*

This lesson covers the kinds of routers and how to handle doubt. It also covers how to measure a router. A Python example then routes hospital help desk questions with keyword rules and with a scoring router.

---

## 1. Understanding Model Routing

These words describe how messages are sent to models.

- **Router:** The part that picks a model for each message.
- **Route:** The model chosen for one message.
- **Misroute:** A message sent to the wrong model.
- **Confidence:** How sure the router is about its choice.
- **Uncertain band:** Scores where the router is not sure either way.
- **Safe default:** The model used when the router is unsure.

> 💡 **Think of It Like This**
> 
> Think of the reception desk at a large hospital in Miraj. The receptionist hears each visitor for a few seconds. Questions about timings and bills she answers herself.
> 
> Anyone with chest pain goes straight to a doctor. If she cannot tell how serious it is she sends the person to the nurse on duty instead of guessing.
> 
> **The receptionist is the router. Sending unclear cases to the nurse is the safe default choice.**

---

## 2. A Real Story: No Keyword

Miraj is a city in Sangli district of Maharashtra. It is a medical centre for a wide region and also known for making sitars and tanpuras.

### 2.1 The Setup

A hospital in Miraj ran a help desk agent for patients and families. To save money it used a small model for most questions and a large model for serious ones. Administrator Rohini Patwardhan wanted the bill low without risk. Developer Akshay Mali wrote keyword rules that sent any message with pain or surgery or emergency to the large model.

### 2.2 What Went Wrong

A patient asked whether to stop a blood thinner before dental work. The message had none of the keywords. A small model answered it and said there was no need to worry. The dentist caught the mistake but the hospital was shaken.

A check of past logs found many risky questions that never used the keywords.

![Rules looked for pain or surgery. A question came about a blood thinner. With no keyword the small model answered. Unsafe advice was given to a patient](../images/aad-model-routing/missed.png)

*Keywords miss questions that matter.*

### 2.3 A Careful Router

Akshay rebuilt the router.

> 💡 **Step by Step**
> 
> - Past questions were labelled simple or hard by a nurse.
> - Cue words got weights from those labels.
> - Each message got a score from its cue words.
> - Clear low scores went to the small model.
> - High scores and unclear scores went to the large model.
> - Every route was logged and a nurse checked a sample weekly.

---

## 3. Kinds of Routers

Routers range from simple rules to small models.

![Router types include keyword rules and a trained classifier and a small model acting as judge and a fallback after a weak answer](../images/aad-model-routing/kinds.png)

*Choose by cost and how often you can afford to miss.*

| Router | Strength | Weakness |
|---|---|---|
| Keyword rules | Free and easy to read | Misses new wording |
| Trained classifier | Fast and learns from labels | Needs labelled data |
| Small model judge | Understands meaning | Adds a call and some delay |
| Fallback after answer | Only pays more when needed | Needs a way to spot weak answers |

Trained routers are an active area. The open source RouteLLM project from LMSYS trains routers on human preference data to decide when a cheaper model is good enough. Whichever router you use you still set the threshold yourself and test it on your own labelled messages.

> **Golden Rule**
> 
> Send uncertain messages to the stronger model. A wasted rupee on an easy question costs far less than a wrong answer on a hard one.

---

## 4. Measuring a Router

A router has its own errors and they are not equal.

- **Hard sent to small:** The dangerous error. Keep it near zero.
- **Simple sent to large:** Costs money but harms nobody.
- **Share on each model:** Shows how much the router saves.
- **Router delay:** Time added before the answer starts.
- **Drift:** New kinds of questions that the router has not seen.

---

## 5. Keeping a Router Healthy

Routers need care after launch.

- **Log every route** with the score and the reason.
- **Review samples** of messages sent to the small model.
- **Add labels** from reviews and retrain or reweight.
- **Let users escalate** with a button to ask a better model or a person.
- **Watch the split:** A sudden shift means questions changed.

---

## 6. Model Routing in Python

This example takes sixteen help desk questions labelled simple or hard. The first plan sends all of them to the large model. A second plan uses keyword rules. The third scores each message with weighted cue words. It sends clear low scores to the small model and everything else to the large model. Each plan reports dangerous misses and wasted large calls and cost.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. In a real system the weights would come from many labelled messages or from a trained classifier.

```python
MESSAGES = [
    ("What are OPD timings on Sunday?", "simple"),
    ("Is Dr Kulkarni available tomorrow?", "simple"),
    ("Where do I pay the bill?", "simple"),
    ("Do you have parking for cars?", "simple"),
    ("What is the fee for a blood test?", "simple"),
    ("Is the pharmacy open at night?", "simple"),
    ("Book an eye check for my father on Friday", "simple"),
    ("Can my wife stay with me after 8 pm?", "simple"),
    ("Can I take my sugar tablet before the scan?", "hard"),
    ("My mother has chest pain and sweating what should we do?", "hard"),
    ("Should I stop the blood thinner before the dental work?", "hard"),
    ("Compare the two knee surgery packages for my insurance", "hard"),
    ("My son has fever for four days and a rash is it serious?", "hard"),
    ("Which report do I need to carry for the heart check?", "hard"),
    ("Explain my discharge summary in simple words", "hard"),
    ("Is an MRI safe with a metal clip in my knee?", "hard"),
]

KEYWORDS = ["surgery", "emergency", "pain"]

CUES = {
    "should": 2, "can i": 2, "serious": 3, "pain": 3, "fever": 2, "tablet": 2,
    "thinner": 3, "compare": 2, "explain": 2, "report": 1, "insurance": 1, "heart": 2,
}
EASY_CUES = {"timings": -2, "open": -2, "fee": -1, "parking": -3, "book": -2, "where": -1, "available": -2}

COST = {"small": 0.04, "large": 1.10}


def keyword_router(text):
    t = text.lower()
    return "large" if any(k in t for k in KEYWORDS) else "small"


def score(text):
    t = text.lower()
    s = sum(w for k, w in CUES.items() if k in t)
    s += sum(w for k, w in EASY_CUES.items() if k in t)
    return s


def scored_router(text, low=-1, high=2):
    s = score(text)
    if s <= low:
        return "small", s, "sure simple"
    if s >= high:
        return "large", s, "sure hard"
    return "large", s, "unsure so large"


def report(name, decisions):
    hard_to_small = [m for (m, lvl), d in decisions if lvl == "hard" and d == "small"]
    simple_to_large = sum(1 for (m, lvl), d in decisions if lvl == "simple" and d == "large")
    cost = sum(COST[d] for _, d in decisions)
    print(f"{name}: hard sent to small {len(hard_to_small)}  simple sent to large {simple_to_large}  cost Rs {cost:.2f}")
    for m in hard_to_small:
        print(f"    missed: {m}")


def main():
    report("All to large ", [(m, "large") for m in MESSAGES])
    report("Keyword rules", [(m, keyword_router(m[0])) for m in MESSAGES])
    scored = []
    print()
    print("Scored router decisions")
    for text, lvl in MESSAGES:
        model, s, why = scored_router(text)
        scored.append(((text, lvl), model))
        print(f"  {s:>3}  {model:<5}  {why:<15}  {text}")
    print()
    report("Scored router", scored)


main()
```

### 6.2 What You Will See

Save the file as model_routing.py and run `python model_routing.py`.

```text
All to large : hard sent to small 0  simple sent to large 8  cost Rs 17.60
Keyword rules: hard sent to small 6  simple sent to large 0  cost Rs 2.76
    missed: Can I take my sugar tablet before the scan?
    missed: Should I stop the blood thinner before the dental work?
    missed: My son has fever for four days and a rash is it serious?
    missed: Which report do I need to carry for the heart check?
    missed: Explain my discharge summary in simple words
    missed: Is an MRI safe with a metal clip in my knee?

Scored router decisions
   -2  small  sure simple      What are OPD timings on Sunday?
   -2  small  sure simple      Is Dr Kulkarni available tomorrow?
   -1  small  sure simple      Where do I pay the bill?
   -3  small  sure simple      Do you have parking for cars?
   -1  small  sure simple      What is the fee for a blood test?
   -2  small  sure simple      Is the pharmacy open at night?
   -2  small  sure simple      Book an eye check for my father on Friday
    0  large  unsure so large  Can my wife stay with me after 8 pm?
    4  large  sure hard        Can I take my sugar tablet before the scan?
    5  large  sure hard        My mother has chest pain and sweating what should we do?
    5  large  sure hard        Should I stop the blood thinner before the dental work?
    3  large  sure hard        Compare the two knee surgery packages for my insurance
    5  large  sure hard        My son has fever for four days and a rash is it serious?
    3  large  sure hard        Which report do I need to carry for the heart check?
    2  large  sure hard        Explain my discharge summary in simple words
    0  large  unsure so large  Is an MRI safe with a metal clip in my knee?

Scored router: hard sent to small 0  simple sent to large 1  cost Rs 10.18
```

### 6.3 How the Code Works

1. **MESSAGES.** Questions with a label of simple or hard.
2. **keyword_router.** Picks the large model only if a keyword appears.
3. **score.** Adds weights for hard cue words and subtracts for easy cue words.
4. **scored_router.** Sends low scores to small and high or unclear scores to large.
5. **report.** Counts hard messages sent to small and simple ones sent to large and the cost.

Look at the keyword rules. They were cheap but sent six hard questions to the small model including the blood thinner one. The scored router missed none. Two messages scored zero and went to the large model as the safe choice. One of them was simple so a little money was spent. The cost was Rs 10.18 against Rs 17.60 for sending all to the large model. Remember that these cue weights were picked while looking at the same sixteen messages. A real router must be checked on messages it has never seen or its score will look better than it is.

### 6.4 Try These Changes Yourself

1. Narrow the uncertain band and see which messages move.
2. Add a new hard question with none of the cue words.
3. Print the share of messages handled by each model.

---

## 7. Common Mistakes

These mistakes turn savings into risk.

### 7.1 Mistakes Teams Make

- Trusting a short keyword list.
- Treating both kinds of misroute as equal.
- Sending unclear messages to the cheaper model.
- No logs of routing decisions.
- A router slower than the model it saves.
- Never updating the router as questions change.

> **Golden Rule**
> 
> Log every routing decision with its score. Without those records you cannot find the hard questions that slipped through.

---

## 8. Interview Questions

These questions check whether you understand model routing.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is model routing? | Picking a model for each message before answering. |
| Which misroute is worse? | A hard message sent to the small model. |
| What should happen when the router is unsure? | Use the stronger model. |
| Why are keyword rules risky? | People ask hard questions in many words. |
| Name two router types. | A trained classifier and a small model judge. |
| How do you keep a router healthy? | Log routes and review samples and update weights. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Route each message before answering.
- Keep the router fast and cheap.
- Default to the stronger model when unsure.
- Measure dangerous misroutes first.
- Log and review routes over time.

### 9.2 What Comes Next

Sometimes the chosen model is down or slow. The next lesson **Fallback Models** covers what to use when that happens.

