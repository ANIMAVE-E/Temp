# When Not to Use Fine-Tuning

*AI Engineer › AI Agent Development › Agent Learning and Adaptation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-when-not-to-use-fine-tuning

Fine tuning sounds like the serious fix for every weak agent. Often it is the wrong one. Facts that change are a poor fit because weights freeze whatever was true on the training day. The model then states old figures with full confidence and gives no source. Small datasets teach little and may make the model worse. A task whose rules are still being worked out would need retraining after every change. A base model that already does well with a good prompt gains little. **Knowing when not to use fine tuning** saves money and avoids agents that are confidently out of date. Most such problems are better solved with retrieval for facts and prompts for behaviour.

![Find the kind of problem. Changing facts go to retrieval. Behaviour fixes go to prompts. Only a stable skill with many examples is a case to fine tune](../images/aad-when-not-to-use-fine-tuning/overview.png)

*Match the fix to the problem.*

This lesson lists the warning signs against fine tuning and the better options for each. A Python example then follows a fishing harbour helper for a year as rules change month by month.

---

## 1. Understanding the Limits

These words explain where fine tuning falls short.

- **Frozen knowledge:** Facts stored in weights that stay as they were on training day.
- **Retrieval:** Looking up current facts from a source at answer time.
- **Citation:** Showing where an answer came from.
- **Retraining cycle:** Collecting data and training and testing again after a change.
- **Small data:** Too few examples for the model to learn a pattern.
- **Moving target:** A task whose rules are still being decided.

> 💡 **Think of It Like This**
> 
> Think of a harbour office in Yanam. One clerk memorises the fishing ban dates and the diesel subsidy rate at the start of the year. Another reads them from the notice board each time someone asks.
> 
> When the government changes the rate in March the first clerk keeps telling everyone the old figure. The second gives the new one and points to the notice.
> 
> **Memorising is fine tuning on facts. Reading the board is retrieval. Pointing to the notice is a citation.**

---

## 2. A Real Story: Last Year's Subsidy

Yanam is a small part of Puducherry surrounded by the Godavari delta in Andhra Pradesh. Fishing and its harbour are central to life there.

### 2.1 The Setup

A fishers welfare society in Yanam wanted an agent that answered questions about ban dates and diesel subsidy and ice plant rates and insurance deadlines. Secretary Malladi Satyanarayana wanted fewer queues at the office. Developer Swathi Pandu fine tuned a model on two hundred question and answer pairs written in January.

### 2.2 What Went Wrong

In March the diesel subsidy rose and in July the insurance deadline moved. The agent kept giving January figures with full confidence. It could not say where any figure came from. Each change needed new data and another training run.

Some fishers planned trips around the wrong ban dates and missed the insurance deadline.

![Subsidy and ban dates were tuned into weights. The government changed the rates. The agent stated old figures. Fishers planned on wrong dates](../images/aad-when-not-to-use-fine-tuning/frozen.png)

*Weights froze facts that kept moving.*

### 2.3 Switching to Retrieval

Swathi rebuilt the agent around a notice table.

> 💡 **Step by Step**
> 
> - Current rates and dates were kept in one table that staff updated.
> - The agent looked up the table for every question.
> - Each answer named the notice it came from.
> - The prompt held instructions for tone and format.
> - The tuned model was retired.
> - Updates now took minutes instead of a training run.

---

## 3. Warning Signs

Each sign points to a better tool.

![Facts that change often call for retrieval with sources. Few examples call for a prompt with examples. A task still changing calls for iterating on prompts](../images/aad-when-not-to-use-fine-tuning/better.png)

*Better tools for common cases.*

| Warning Sign | Why Tuning Hurts | Better Option |
|---|---|---|
| Facts change often | Weights freeze old facts | Retrieval |
| Answers need sources | Weights cannot cite | Retrieval with citations |
| Under a few hundred examples | Too little to learn | Prompt with examples |
| Rules still changing | Retrain after every change | Prompt iteration |
| Base model already good | Little to gain | Better prompt |
| No test set | No way to tell if it helped | Build evaluation first |

> **Golden Rule**
> 
> Keep changing facts out of model weights. Put them in a store the agent reads so one edit fixes every answer.

### 3.1 Tuning and Retrieval Together

These signs do not mean fine tuning and retrieval compete. They solve different problems. Retrieval supplies facts that change. Fine tuning shapes stable behaviour such as format and tone and how to use retrieved text. A mature agent can use both. The harbour helper could later tune a small model to always answer in two lines and quote the notice while every figure still comes from the table.

Research on large models also shows that teaching brand new facts through fine tuning is slow and unreliable. Models pick up new facts much more slowly than facts they already half knew. Pushing them to learn new facts this way can make them more likely to state wrong things with confidence. That is one more reason to keep facts in a store the agent reads.

---

## 4. Hidden Costs

Fine tuning brings work that is easy to forget.

- **Data work:** Collecting and cleaning and labelling examples.
- **Retraining:** Every change in rules or base model means another run.
- **Hosting:** A tuned model may need its own serving setup.
- **Testing:** Each new version needs a full evaluation.
- **Lock in:** Moving to a better base model means tuning again.

---

## 5. Questions to Ask First

A few questions avoid a wasted run.

- **Is it a knowledge problem?** Then try retrieval.
- **Is it an instruction problem?** Then improve the prompt.
- **Do we have enough clean examples?** If not wait or collect more.
- **Will the task stay the same for months?** If not wait.
- **Can we measure the gain?** If not build tests first.

---

## 6. Frozen Facts in Python

This example follows a year at the harbour office. Rules change in six of the twelve months. A model tuned once in January answers from the facts it learned then. A retrieval agent reads the current table and names its source. Each month 50 questions are asked and the share of correct answers is counted. The cost of a fresh training run for each new rule is shown too.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The figures are examples only.

```python
import random

QUESTIONS = ["ban dates", "diesel subsidy", "ice plant rate", "insurance deadline"]
CHANGES = {
    1: {"ban dates": "15 Apr to 14 Jun", "diesel subsidy": "Rs 9 per litre", "ice plant rate": "Rs 120 a block", "insurance deadline": "31 Mar"},
    3: {"diesel subsidy": "Rs 11 per litre"},
    5: {"ice plant rate": "Rs 135 a block"},
    7: {"insurance deadline": "30 Sep"},
    9: {"diesel subsidy": "Rs 12 per litre"},
    11: {"ban dates": "15 Apr to 31 May"},
}
RETRAIN_COST = 40000


def facts_in_month(month):
    facts = {}
    for m in sorted(CHANGES):
        if m <= month:
            facts.update(CHANGES[m])
    return facts


class TunedModel:
    def __init__(self, trained_month):
        self.memory = facts_in_month(trained_month)

    def answer(self, q, month):
        return self.memory[q], None


class RetrievalAgent:
    def answer(self, q, month):
        table = facts_in_month(month)
        return table[q], f"notice board, month {max(m for m in CHANGES if m <= month and q in CHANGES[m])}"


def run_year(agent, rng):
    rows = []
    for month in range(1, 13):
        truth = facts_in_month(month)
        asked = [rng.choice(QUESTIONS) for _ in range(50)]
        right = sum(agent.answer(q, month)[0] == truth[q] for q in asked)
        rows.append(right / 50)
    return rows


def main():
    rng_a = random.Random(5)
    rng_b = random.Random(5)
    tuned = run_year(TunedModel(trained_month=1), rng_a)
    rag = run_year(RetrievalAgent(), rng_b)
    print("month   tuned once   retrieval")
    for m, (a, b) in enumerate(zip(tuned, rag), start=1):
        mark = "  <- rules changed" if m in CHANGES and m > 1 else ""
        print(f"  {m:>2}      {a:>5.0%}       {b:>5.0%}{mark}")
    print(f"year average  tuned {sum(tuned)/12:.0%}  retrieval {sum(rag)/12:.0%}")
    retrains = len([m for m in CHANGES if m > 1])
    print(f"keeping the tuned model current needs {retrains} retrains costing Rs {retrains * RETRAIN_COST:,}")
    print()
    q = "diesel subsidy"
    print(f"December question: {q}")
    print(f"  tuned      {TunedModel(1).answer(q, 12)[0]}  source none")
    a, src = RetrievalAgent().answer(q, 12)
    print(f"  retrieval  {a}  source {src}")


main()
```

### 6.2 What You Will See

Save the file as when_not_to_fine_tune.py and run `python when_not_to_fine_tune.py`.

```text
month   tuned once   retrieval
   1       100%        100%
   2       100%        100%
   3        72%        100%  <- rules changed
   4        78%        100%
   5        48%        100%  <- rules changed
   6        52%        100%
   7        26%        100%  <- rules changed
   8        28%        100%
   9        32%        100%  <- rules changed
  10        24%        100%
  11         0%        100%  <- rules changed
  12         0%        100%
year average  tuned 47%  retrieval 100%
keeping the tuned model current needs 5 retrains costing Rs 200,000

December question: diesel subsidy
  tuned      Rs 9 per litre  source none
  retrieval  Rs 12 per litre  source notice board, month 9
```

### 6.3 How the Code Works

1. **CHANGES.** The months when each rule changed and its new value.
2. **facts_in_month.** Builds the true table for any month.
3. **TunedModel.** Keeps the facts from its training month forever.
4. **RetrievalAgent.** Reads the current table and returns the notice month as a source.
5. **run_year.** Asks 50 questions a month and counts correct answers.

Look at the tuned model. It was right in January and February. After each change it fell further and gave no correct answers by November. Retrieval stayed at 100 percent all year. Keeping the tuned model current would need five retrains costing Rs 200,000. In December it still said Rs 9 per litre while retrieval said Rs 12 and named the notice.

### 6.4 Try These Changes Yourself

1. Retrain the tuned model in month 6 and compare the year average.
2. Add a change every month and compare both agents.
3. Make retrieval fail one month in twelve and see the effect.

---

## 7. Common Mistakes

These mistakes come from reaching for fine tuning too soon.

### 7.1 Mistakes Teams Make

- Teaching changing facts through training.
- Tuning with far too few examples for the task.
- Tuning before the task is settled.
- Expecting a tuned model to cite sources.
- Ignoring retraining and hosting costs.
- Skipping a strong prompt baseline.

> **Golden Rule**
> 
> Build a strong prompt and retrieval baseline first. Fine tuning is only worth it when it clearly beats that baseline.

---

## 8. Interview Questions

These questions check whether you know when not to fine tune.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why not fine tune on changing facts? | Weights freeze the facts from training day. |
| What should hold changing facts? | A store the agent retrieves from. |
| Can a tuned model cite sources? | Not from its weights alone. |
| Why avoid tuning on few examples? | The model learns little and may get worse. |
| Name a hidden cost of tuning. | A new training run whenever rules move. |
| What comes before fine tuning? | A strong prompt and retrieval baseline. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Changing facts belong in retrieval.
- Behaviour tweaks belong in prompts.
- Small or shifting tasks are poor fits.
- Count retraining and hosting costs.
- Beat a strong baseline before tuning.

### 9.2 What Comes Next

Whatever change you make you must prove it helped. The next lesson **Evaluating Agent Improvements** covers how to compare versions fairly.

