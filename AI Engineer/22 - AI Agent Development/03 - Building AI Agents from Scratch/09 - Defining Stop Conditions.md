# Defining Stop Conditions

*AI Engineer › AI Agent Development › Building AI Agents from Scratch* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-defining-stop-conditions

An agent loop must end at some point. The question is when. Too late and the agent wastes money polishing work that was already fine. Too early and it hands over half a job. Some runs should not finish at all but should go to a person. Stop conditions are the clear rules that decide when a run ends and what happens next.

![After each step the runtime asks three questions in order. Does this need a human and if so hand over. Is the goal met and if so finish. Has a limit been reached and if so stop with the partial result. Otherwise take the next step](../images/aad-defining-stop-conditions/overview.png)

*Three questions after every step. The order of the questions matters.*

In this lesson you will list every reason a run can stop and give each reason its own outcome.

---

## 1. Understanding Stop Conditions

A stop condition is a check that ends the loop. A good set of stop conditions covers every way a run can end.

### 1.1 Why the Model Should Not Decide Alone

Models are good at drafting but often unreliable at judging when a task is truly complete. A model may declare it is done while a point is still missing. It may also keep improving something that was already good enough. The runtime must make the final call using checks it can trust.

### 1.2 Every Stop Has a Reason and an Outcome

When a run ends the runtime records why. Goal met and needs a human and step limit are different reasons. Each one leads to a different outcome such as posting a reply or alerting a manager or saving a draft for someone to finish.

> 💡 **Think of It Like This**
> 
> Think of a boatman giving rides on Lake Pichola in Udaipur. He does not keep rowing until he feels like stopping. The ride ends when the tour of the City Palace and Jag Mandir is complete.
> 
> It also ends early for other clear reasons. A storm warning sends every boat back to the ghat. A passenger who feels unwell is taken ashore at once. When the hour runs out the boat turns back even if one sight is left.
> 
> **The finished tour is goal met. The unwell passenger is needs a human. The hour running out is a limit. Each has its own reason and its own way of ending the ride.**

---

## 2. A Real Story: The Review Replies

Replying to hotel reviews looks harmless. A wrong reply in public can still hurt the business.

### 2.1 The Setup

A heritage hotel group in Udaipur uses an agent to draft replies to guest reviews. The agent writes a reply and then decides whether to improve it or post it. At first the only rule was to stop when the model said the reply was ready.

### 2.2 What Went Wrong

Three different failures showed up. One reply for a happy guest went through 14 rounds of small changes. A reply to Ananya was posted after one round even though it ignored her complaint about cold breakfast. A guest who threatened legal action over a double charge got a cheerful reply from the agent instead of a call from the manager.

### 2.3 Clear Stop Conditions

The team wrote three stop rules and checked them in a fixed order. Legal words hand the review to the duty manager. The reply is done only when every point in the review is answered. Four rounds is the most allowed and after that a draft goes to the front desk. Each run now ends with a named reason that is saved in the log.

![Comparison of an agent that stopped on feel and polished one reply for 14 rounds and skipped a complaint and answered a legal threat against clear stop conditions that hand legal cases to a manager and finish only when every point is answered](../images/aad-defining-stop-conditions/stop-compare.png)

*The drafting model did not change. The runtime now decides when to stop.*

> 💡 **Step by Step**
> 
> - Mr Kapoor mentions legal action. The first check matches before any drafting so his review goes straight to the duty manager.
> - Ananya mentions the AC and breakfast. Round 1 covers only the AC though the model says it is done. The goal check sees breakfast missing and asks for another round.
> - Round 2 covers both points. The goal check passes and the reply is posted.
> - Sofia asks where a tour bus can park. The model keeps thanking her and never answers the parking question.
> - After round 4 the step limit is reached and the draft goes to the front desk to finish.
> - Each of the three runs ends with a clear reason in the log.

---

## 3. The Kinds of Stop Conditions

Most agents need stop conditions from four families. Missing a whole family is a common design gap.

| Family | Examples | Typical Outcome |
|---|---|---|
| Success | Every done test passes | Deliver the result |
| Hand over | Legal words or a risky request or low confidence | Pass the case to a person |
| Limits | Step limit or token budget or time limit | Save the partial work and report it |
| Outside events | User cancels or a needed system is down | Stop cleanly and explain |

> **Golden Rule**
> 
> Write down an outcome for every stop reason. A run that stops without a planned outcome leaves users waiting with no answer.

---

## 4. Checking Stop Conditions in the Right Order

The order of the checks matters as much as the checks themselves.

- **Hand over checks first:** If a person must handle the case the agent should not draft anything at all.
- **Goal checks second:** A finished job should stop even if steps are still left in the budget.
- **Limit checks last:** Limits are the safety net when nothing else has ended the run.

The model can still say it is done. Treat that as a request to stop and not as proof.

![When the model says it is done the runtime runs the done tests. If they pass the run stops as a success. If not the runtime tells the model what is missing and runs another round](../images/aad-defining-stop-conditions/model-done.png)

*The model asks to stop. The done tests decide.*

---

## 5. Build a Stop Policy in Python

Here is the review agent with a stop policy that checks three conditions in order. A scripted drafting model stands in for the real one so you can see all three stop reasons in one run.

### 5.1 The Full Code

```python
REVIEWS = [
    {"id": "RV-301", "guest": "Ananya", "points": ["ac", "breakfast"],
     "text": "Lovely lake view but the AC in room 214 was not working and breakfast was cold."},
    {"id": "RV-302", "guest": "Mr Kapoor", "points": ["billing"],
     "text": "I was charged twice for my stay. I will take legal action if this is not refunded."},
    {"id": "RV-303", "guest": "Sofia", "points": ["praise", "bus parking"],
     "text": "Wonderful stay and kind staff. Where can our tour bus park next time?"},
]
COVERS = {"ac": ["ac "], "breakfast": ["breakfast"], "praise": ["thank"], "bus parking": ["parking"], "billing": ["bill"]}
HUMAN_WORDS = ["legal", "police", "consumer court", "lawyer"]
OUTCOMES = {
    "needs_human": "Handed to the duty manager",
    "goal_met": "Reply posted on the review site",
    "step_limit": "Draft sent to the front desk to finish",
}


def draft(review, round_no):
    if review["id"] == "RV-301" and round_no == 1:
        return "Thank you Ananya. We are sorry the AC in room 214 failed. Our engineer has fixed it.", True
    if review["id"] == "RV-301":
        return ("Thank you Ananya. We are sorry the AC in room 214 failed and that breakfast was served cold. "
                "The AC is fixed and breakfast is now kept warm until 10:30."), True
    return f"Thank you Sofia for your kind words. We hope to welcome your group again soon. Version {round_no}.", False


def missing_points(review, reply):
    low = reply.lower()
    return [p for p in review["points"] if not any(word in low for word in COVERS[p])]


class StopPolicy:
    def __init__(self, max_rounds=4):
        self.max_rounds = max_rounds

    def check(self, review, state):
        if any(word in review["text"].lower() for word in HUMAN_WORDS):
            return "needs_human"
        if state["round"] and not missing_points(review, state["reply"]):
            return "goal_met"
        if state["round"] >= self.max_rounds:
            return "step_limit"
        return None


def run(review, policy):
    state = {"round": 0, "reply": ""}
    while True:
        reason = policy.check(review, state)
        if reason:
            return reason, state["round"]
        state["round"] += 1
        state["reply"], says_done = draft(review, state["round"])
        gaps = missing_points(review, state["reply"])
        if says_done and gaps:
            print(f"    round {state['round']}: model says done but {' and '.join(gaps)} is not answered")


if __name__ == "__main__":
    policy = StopPolicy(max_rounds=4)
    for review in REVIEWS:
        print(f"{review['id']} from {review['guest']}")
        reason, rounds = run(review, policy)
        print(f"    stop reason {reason} after {rounds} rounds -> {OUTCOMES[reason]}")
```

### 5.2 What You Will See

Save the file as `review_stops.py` and run `python review_stops.py`.

```text
RV-301 from Ananya
    round 1: model says done but breakfast is not answered
    stop reason goal_met after 2 rounds -> Reply posted on the review site
RV-302 from Mr Kapoor
    stop reason needs_human after 0 rounds -> Handed to the duty manager
RV-303 from Sofia
    stop reason step_limit after 4 rounds -> Draft sent to the front desk to finish
```

### 5.3 How the Code Works

1. **REVIEWS.** Each review lists the points a good reply must answer.
2. **missing_points.** Checks the draft for words that show each point was answered. Keyword matching keeps the demo simple but it is fragile. A reply could mention breakfast without fixing the complaint. Real systems often ask the guest's points as a short checklist and let a separate model call or a human reviewer tick each one.
3. **StopPolicy.check.** Runs the hand over check and then the goal check and then the step limit. It returns a reason or nothing.
4. **run.** Checks before every round. It notes when the model claims to be done while a point is missing.
5. **OUTCOMES.** Maps each stop reason to what happens next.

### 5.4 Try These Changes Yourself

1. Add a time limit to the policy that stops a run after two seconds.
2. Make the drafting model mention parking in round 3 and see Sofia's reply posted.
3. Add consumer forum to the hand over words and write a review that uses it.

---

## 6. Common Mistakes

Stop condition mistakes cost money or trust and sometimes both.

### 6.1 Mistakes Teams Make

- Stopping whenever the model says it is finished.
- Having only a step limit and no real goal check.
- Checking limits before the goal so finished work is reported as incomplete.
- Drafting a reply first and only then noticing that a human was needed.
- Ending runs without recording why they ended.

> **Golden Rule**
> 
> Put hand over checks first. Once an agent has replied to a risky case it is too late to pass it to a person.

---

## 7. Interview Questions

Interviewers ask about stop conditions to see whether you think about cost and safety and not only success.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a stop condition? | A check that ends the agent loop with a named reason. |
| Why not stop when the model says it is done? | Models can claim completion while parts are missing so done tests must confirm it. |
| What are the main families of stop conditions? | Success and hand over and limits and outside events. |
| In what order should they be checked? | Hand over first and then the goal and then the limits. |
| What should happen when a limit is reached? | Save the partial work and pass it on with a clear note. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Every run must end with a named stop reason.
- Each stop reason needs a planned outcome.
- Check hand over first and then the goal and then the limits.
- A model saying done is a request and not proof.
- Limits are the safety net and not the main way to finish.
- Record the reason for every stop.

### 8.2 What Comes Next

Sometimes an agent never reaches any stop condition because it keeps repeating itself. In the next lesson **Preventing Infinite Agent Loops** you will learn to spot and break these loops early.

