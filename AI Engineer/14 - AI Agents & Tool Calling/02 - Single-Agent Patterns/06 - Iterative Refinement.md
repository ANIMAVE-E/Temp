# Iterative Refinement

*AI Engineer › AI Agents & Tool Calling › Single-Agent Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/iterative-refinement

The previous lesson covered Self-Correction where an agent fixes its output against one concrete verifiable signal like a failing test. This lesson covers Iterative Refinement the broader pattern of running several rounds of improvement over any output text a plan an image prompt scoring each round and stopping once further rounds stop paying off whether or not there is a single pass or fail check available.

![A diagram showing three successive versions of an output each scored higher than the last converging on a final output](../images/iterative-refinement/1785915377363-327075119.png)

*Iterative refinement runs several improvement rounds tracking a quality score across each one.*

---

## 1. Introduction

### 1.1 What is it?

Iterative refinement produces an output scores it on some quality dimension produces an improved version scores that and repeats. Unlike self-correction there is not always a binary pass or fail; the loop tracks a score or a set of scores across rounds and stops when the score stops improving by a meaningful amount or when a round limit is reached whichever comes first.

### 1.2 Why does it exist?

Many tasks writing design planning do not have a single objective checker the way code has tests but they still clearly improve with repeated passes. Iterative refinement exists to formalize that improve measure improve again loop for exactly these open-ended tasks giving the agent a principled way to decide when to keep going and when the gains have run out.

### 1.3 Why should you learn it?

Iterative refinement is the pattern underneath most agents that produce genuinely polished output long reports marketing copy design drafts rather than a single best-effort pass. Learning it means learning how to score quality without a binary checker and how to recognize when an agent should stop refining instead of looping forever chasing marginal gains.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **A Sculptor Working in Passes**
> 
> A sculptor does not finish a statue in one motion. They rough out the shape step back assess proportions refine the shape step back again refine the details and stop once further chiseling would risk ruining the piece rather than improving it. Each pass narrows the gap between the current state and the intended result.

### 2.2 Business problem

> 💡 **Single-Pass Output Plateaued Below What Was Possible**
> 
> Teams building content and design agents found that a single generation pass even a good one left quality on the table compared to what a few rounds of deliberate refinement could achieve. But nobody wanted an agent that refined forever burning cost and time on rounds that added nothing.

### 2.3 Why this concept is needed

> 💡 **Knowing When Good Enough Has Been Reached**
> 
> Improvement loops without a stopping rule either quit too early leaving quality on the table or run too long wasting cost on rounds that add nothing. Iterative refinement is needed because it pairs the improvement loop with an explicit measure of progress so the agent knows exactly when to stop.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Round | One full cycle of scoring the current version and producing the next |
| Scorer | The function or model call that rates the current version's quality |
| Refiner | The step that produces an improved version based on the current score or feedback |
| Convergence | The point where scores stop improving by a meaningful margin between rounds |
| Diminishing returns | A pattern where each round adds less improvement than the round before it |
| Best-so-far | The highest-scoring version seen across all rounds kept even if a later round scores worse |

### 3.2 Fundamental principles

The core principle is treating quality as a measurable trackable quantity across rounds not a one-time judgment. Each round should produce a comparable score so the loop can detect when improvement has slowed enough to stop rather than refining on faith. The best version seen so far should always be kept since a later round can occasionally score worse than an earlier one.

![A diagram comparing self-correction that checks against one fixed error target against iterative refinement that tracks a quality score across several rounds and stops when gains diminish](../images/iterative-refinement/1785915379361-725276165.png)

*Self-correction stops at pass or fail; iterative refinement stops when the score curve flattens.*

### 3.3 Important components

- Scorer: rates the current version either a single number or a set of criteria scores
- Refiner: produces the next version informed by the score and any specific feedback
- Round history: the record of every version and its score used to detect convergence
- Stopping rule: the logic that decides when improvement has plateaued or a round cap is hit
- Best-so-far tracker: keeps the highest-scoring version even if later rounds regress
- Round budget: the maximum number of rounds allowed bounding cost regardless of convergence

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **From First Draft to Converged Output**
> 
> - The agent produces an initial version of the output.
> - A scorer rates that version either with a numeric score or a structured set of criteria.
> - The score is compared against the previous round's score to measure the size of the improvement.
> - If the improvement is still meaningful a refiner produces a new version informed by the score and any specific feedback.
> - The new version is scored in turn and the cycle repeats.
> - Once the improvement between rounds drops below a threshold or a round limit is reached the loop stops.
> - The highest-scoring version seen across all rounds is returned as the final output.

### 4.2 Internal processing

Internally the scorer typically returns more than a single number often a breakdown by criteria so the refiner knows which dimension to focus on next rather than guessing. LLM scorers are noisy so a more robust stopping rule compares the current score against the average of the last two or three rounds or scores each draft twice and averages. That way a single noisy round does not trigger an early stop or an unnecessary extra round.

![A flowchart showing a version being scored a check for meaningful improvement over the last round a refinement step and a stop condition returning the best version once gains diminish or a round limit is hit](../images/iterative-refinement/1785915381435-615021046.png)

*The loop stops on diminishing returns not on reaching some fixed perfect score.*

### 4.3 Data flow

Data flows through three stages every round: score the current version compare that score against the round history and refine into a new version if the comparison still shows meaningful gain. Because every round produces a comparable score the whole run can be plotted as a curve making it easy to see exactly where the agent stopped improving.

![A diagram showing three stages: score compare refine flowing from a current version to a better version](../images/iterative-refinement/1785915383193-969790681.png)

*Score compare refine: the same three-stage cycle repeated across rounds.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A production iterative refinement system keeps a running score history checks after every round whether the gain is still worthwhile and routes back to a refiner or stops and returns the best version. Tracking this score history in production across many concurrent agent runs is exactly the kind of metric pipeline the Deployment and LLMOps category covers.

![An end-to-end architecture diagram showing a version being scored a score history log a decision on whether the gain is still worthwhile a refiner producing the next version and a stop returning the final version](../images/iterative-refinement/1785915385845-393640161.png)

*The score history is what turns refinement from a fixed loop into a data-driven stopping decision.*

### 5.2 Component interaction

- This is the final lesson of the Single-Agent Patterns module. The next module Workflow Patterns covers sequential parallel and conditional workflows that combine single agents like the ones in this module
- The AI Safety and Evaluation category covers how to build reliable multi-criteria scorers that a refinement loop can trust
- The Prompting and APIs category covers how to write a refiner prompt that improves on specific scored weaknesses rather than rewriting from scratch

### 5.3 Scalability considerations

Each additional round adds cost and latency roughly linearly so a hard round budget is essential in production not just a soft convergence check. Scoring can often run cheaper and faster than refining so investing in a fast reliable scorer pays off across every round of every run.

### 5.4 Where it fits in production

Iterative refinement fits content generation design assistance and long-form writing tools anywhere quality is a spectrum rather than a pass or fail line. It fits poorly in latency-sensitive paths or tasks with a clean objective checker where self-correction or a single reflection pass is faster and just as effective.

---

## 6. Examples

### 6.1 Beginner example

A student asks an agent to write a poem and a scorer rates imagery out of 10. Round one scores 6. Round two is refined with that feedback and scores 8. Round three barely improves to 8.2. The gain of 0.2 is below the minimum gain of 0.5 so the loop stops. It returns round three's version because that is still the best score seen and the threshold only decides when to stop not which version to keep.

```python
scores = [6.0, 8.0, 8.2]
min_gain = 0.5
best_round = 0

for i in range(1, len(scores)):
    gain = scores[i] - scores[i - 1]
    if scores[i] > scores[best_round]:
        best_round = i
    print(f"Round {i + 1}: score {scores[i]} gain {gain:.1f}")
    if gain < min_gain:
        print(f"Gain below {min_gain} so stop and return round {best_round + 1} (score {scores[best_round]})")
        break

```

Running this prints the gain for each round and then the stop decision: Gain below 0.5 so stop and return round 3 (score 8.2).

### 6.2 Intermediate example

A marketer asks an agent to refine ad copy across three criteria: clarity persuasiveness and length. Each round scores all three the refiner focuses on whichever criterion scored lowest and the loop stops once every criterion is above a set bar or four rounds have run whichever comes first.

### 6.3 Real-world production example

> 💡 **Refining Generated Product Descriptions at Scale**
> 
> An e-commerce company's agent generates product descriptions scores each draft on SEO relevance tone match and factual accuracy against the product spec and refines through up to three rounds. Descriptions that plateau below the quality bar after three rounds are flagged for human review instead of looping indefinitely keeping cost predictable across millions of listings.

---

## 7. Code Implementation

### 7.1 Complete implementation

```python
# A minimal Iterative Refinement loop that scores a product blurb
# against a rubric and stops once the score stops improving.

from dataclasses import dataclass, field

RUBRIC = {
    "names the product": lambda d: "AquaPure" in d,
    "states a concrete benefit": lambda d: "litres" in d,
    "mentions the price": lambda d: "₹" in d,
    "has a call to action": lambda d: "Order" in d,
    "is under 30 words": lambda d: len(d.split()) <= 30,
}

FIXES = {
    "states a concrete benefit": "It purifies 15 litres of water every hour.",
    "mentions the price": "Now just ₹8,999.",
    "has a call to action": "Order today for free installation.",
}


@dataclass
class RefinementLoop:
    max_rounds: int = 5
    min_gain: float = 0.5
    history: list = field(default_factory=list)

    def score(self, draft: str) -> tuple:
        # In production this is a scoring LLM call or an evaluator.
        # Here each rubric check that passes is worth an equal share of 10.
        missing = [name for name, check in RUBRIC.items() if not check(draft)]
        score = 10 * (len(RUBRIC) - len(missing)) / len(RUBRIC)
        return score, missing

    def refine(self, draft: str, missing: list) -> str:
        # In production this is an LLM call given the draft and the
        # failed criteria. Here we fix the first fixable criterion.
        for name in missing:
            if name in FIXES:
                return f"{draft} {FIXES[name]}"
        return draft

    def run(self, initial_draft: str) -> tuple:
        draft = initial_draft
        best_score, missing = self.score(draft)
        best_draft = draft
        self.history.append((0, best_score, missing))

        for round_num in range(1, self.max_rounds + 1):
            draft = self.refine(draft, missing)
            current_score, missing = self.score(draft)
            gain = current_score - self.history[-1][1]
            self.history.append((round_num, current_score, missing))

            if current_score > best_score:
                best_draft, best_score = draft, current_score

            if gain < self.min_gain:
                break

        return best_draft, best_score


if __name__ == "__main__":
    loop = RefinementLoop()
    initial = (
        "AquaPure is a great water purifier that everyone in your family "
        "will absolutely love using every day."
    )
    final_draft, final_score = loop.run(initial)

    for round_num, s, missing in loop.history:
        print(f"Round {round_num}: score {s:.1f} missing {missing}")

    print(f"\nStopped after {len(loop.history) - 1} refinement round(s).")
    print(f"Best score: {final_score:.1f}")
    print(f"Final draft: {final_draft}")

```

Running it prints four rounds. The score climbs from 4.0 to 6.0 to 8.0 as the benefit and the price are added. In round 3 the call to action is added but the blurb now has 33 words so the under 30 words check fails and the score stays at 8.0. The gain is 0 so the loop stops and returns the round 2 draft which reached 8.0 first. This is a very common real pattern: fixing one criterion breaks another and the best-so-far tracker protects you from returning the worse version. A real LLM refiner would be told to rewrite the whole blurb within 30 words instead of only appending a sentence.

### 7.2 Code explanation

- RUBRIC holds explicit checkable criteria and score() turns the number of passed checks into a score out of 10 plus the list of failed criteria
- refine() stands in for a real refiner LLM call and fixes one failed criterion per round the way a prompt focused on the weakest dimension would
- run() loops refine and score up to max_rounds tracking every round's score and missing criteria in history
- The loop keeps best_draft and best_score independently of the final round so a regression or plateau in a later round never loses the best result
- It stops early once the gain between rounds drops below min_gain avoiding rounds that add little value

### 7.3 Best coding practices

- Always track the best-so-far version separately from the current round's version
- Use a minimum-gain threshold not just a round cap so the loop stops as soon as returns diminish
- Score on multiple explicit criteria when quality has more than one dimension rather than a single vague number
- Log every round's score so the full improvement curve can be reviewed after the fact

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- DSPy's dspy.Refine module which reruns a module with feedback until a reward function passes a threshold and its optimizers which improve prompts round by round against a metric
- LangChain's refine style summarisation now usually written as a LangGraph loop (the older RefineDocumentsChain lives in the langchain_classic package)
- Pydantic structured outputs to get per-criterion scores back from a scoring model as typed data

### 8.2 Frameworks

- LangGraph for building an explicit score compare refine graph with a conditional stop edge
- AutoGen and its successor Microsoft Agent Framework for multi-round writer and reviewer conversations that converge on a refined answer
- Promptfoo and similar evaluation tools for scoring output quality across iterations

### 8.3 Tools

- Evaluation frameworks like Ragas or DeepEval to build multi-criteria scorers
- Experiment tracking tools to log score curves across many refinement runs
- A/B testing tools to validate that refined output actually performs better with real users

### 8.4 When to use each

- Use a rubric-based scorer like the ones evaluation frameworks provide when quality has clear checkable criteria
- Use a simpler heuristic scorer like the code above for quick prototypes where an LLM-based scorer is not yet justified
- Use experiment tracking tools once refinement loops run at scale to catch regressions in average round count or final score across many runs

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Works on open-ended tasks with no single objective checker
- Produces a measurable improvement curve instead of a single unverified guess at quality
- Naturally avoids wasting rounds once gains diminish

### 9.2 Drawbacks

- Requires a scorer that itself can be biased or inconsistent
- Costs scale with the number of rounds and a bad stopping rule can run far more rounds than needed
- Diminishing-returns detection can trigger too early on a noisy scorer

### 9.3 Trade-offs

- A stricter minimum-gain threshold stops earlier and saves cost but risks leaving real improvement on the table
- A more thorough multi-criteria scorer gives better refinement direction but costs more to run every round

### 9.4 Common mistakes

- Using a round cap as the only stopping rule ignoring what the score curve actually shows
- Discarding the best-so-far version and returning whatever the final round happened to produce
- Scoring with a single vague number when the task really has several distinct quality dimensions

---

## 10. Best Practices

### 10.1 Industry standards

- Always keep a best-so-far version independent of which round produced it
- Log the full score history for every run not just the final score

### 10.2 Optimization techniques

- Use a fast cheap scorer for early rounds and reserve a thorough scorer for later rounds nearer convergence
- Batch scoring calls when refining many outputs in parallel

### 10.3 Performance recommendations

- Set both a round cap and a minimum-gain threshold never just one
- Tune the minimum-gain threshold against real score noise not an arbitrary guess

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic's Building Effective Agents guide describes an evaluator-optimizer workflow where one model call generates a response and another evaluates it and gives feedback in a loop. Its examples include literary translation and complex search tasks that need several rounds. The course covers that pattern in depth in the Advanced Agent Patterns module.

### 11.2 Google DeepMind

AlphaEvolve from Google DeepMind improves algorithms by repeatedly asking Gemini models to modify code and then scoring every candidate with automated evaluators. The best programs are kept and refined further. DeepMind reported it found a way to multiply 4 by 4 complex matrices with 48 scalar multiplications improving on a result from 1969.

### 11.3 Midjourney

Midjourney's Vary and Upscale buttons turn image generation into a human scored refinement loop. The user picks the best of four images and asks for variations of it and repeats until satisfied. The person is the scorer and best-so-far tracker.

### 11.4 Stanford DSPy

DSPy optimizers such as MIPROv2 propose new instructions and examples for a prompt score each candidate on a dev set with a metric you define and keep the best one. That is iterative refinement applied to the prompt itself rather than to one output.

### 11.5 Self-Refine research

The Self-Refine paper (Madaan et al. 2023) ran generate feedback refine loops on tasks like code optimisation and dialogue. It found most of the gain came in the first few rounds which is why a minimum-gain rule plus a small round cap is the usual production choice.

### 11.6 E-commerce catalogue teams

Teams that generate product descriptions for large catalogues commonly score each draft against the product spec and style rules and refine for a small fixed number of rounds. Drafts that still fall below the bar go to human review. Exact setups are rarely published but the shape matches section 5.

### 11.7 Production architecture

### These examples all follow the architecture from section 5: a scorer measuring the current version a history tracking progress across rounds a best-so-far record and a stopping decision based on whether further rounds are still worth the cost.

These systems all follow the architecture from section 5: a scorer measuring the current version a history tracking progress across rounds and a stopping decision based on whether further rounds are still worth the cost.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a content refinement agent that drafts a short blog intro scores it on clarity hook strength and length against target criteria and refines it across rounds until scores plateau or a round cap is hit.

### 12.2 Step-by-step implementation

1. Write a generator prompt that drafts a blog intro from a topic
2. Write a scorer prompt that rates the draft on clarity hook strength and length against explicit criteria
3. Store each round's scores in a history list alongside the draft
4. Write a refiner prompt that improves the draft focusing on whichever criterion scored lowest
5. Add a stopping rule combining a minimum-gain threshold and a hard round cap
6. Track and return the best-scoring version across all rounds not just the last one

### 12.3 Production-ready approach

In production persist every round's draft scores and timing to a database and expose the score curve in a dashboard so product owners can see exactly how much each additional refinement round is actually worth before deciding on a default round budget.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- A scorer that returns wildly inconsistent scores for near-identical drafts breaking the stopping rule
- A refiner that overwrites earlier improvements instead of building on them

### 13.2 Debugging techniques

- Plot the score history for a sample of runs to check the curve actually flattens rather than bouncing randomly
- Manually compare the best-so-far version against the final round's version to confirm the tracker is working correctly

### 13.3 Monitoring

- Track the average number of rounds run per task since a rising average often means the scorer or refiner needs tuning
- Track the average score gain per round to catch a scorer or refiner that has stopped adding value

### 13.4 Logging

- Log every round's draft score and gain over the previous round
- Log which stopping condition triggered minimum-gain or round cap for every completed run

### 13.5 Security

- Make sure the scorer does not leak internal scoring criteria into user-facing refined output
- Validate that refined drafts still meet content policy checks since refinement can drift content over several rounds

### 13.6 Cost optimization

- Use a cheaper model for scoring than for refining since scoring is a simpler judgment task
- Lower the round cap for lower-stakes content where marginal quality gains matter less

---

## 14. Summary

### 14.1 Key takeaways

- Iterative refinement runs several scored rounds of improvement stopping once gains diminish
- It generalizes self-correction to tasks without a single binary pass or fail check
- Always track the best-so-far version separately from whatever the last round produced

### 14.2 Important points to remember

- A good stopping rule combines a minimum-gain threshold with a hard round cap
- Multi-criteria scoring gives the refiner clearer direction than a single vague quality number
- This is the final lesson in the Single-Agent Patterns module. The next module Workflow Patterns covers sequential parallel and conditional workflows.

### 14.3 Quick revision

Iterative refinement means scoring an output refining it scoring the new version and repeating until further rounds stop paying off. It is the general-purpose improvement loop behind agents that produce genuinely polished open-ended output. This closes out the Single-Agent Patterns module. The next module Workflow Patterns covers sequential parallel and conditional workflows that combine single agents like the ones covered here into larger systems.

---

![A diagram pointing from this module Single-Agent Patterns to the next module Workflow Patterns](../images/iterative-refinement/1785915387804-660650517.png)

*Next up: combining single agents into sequential parallel and conditional workflows.*

