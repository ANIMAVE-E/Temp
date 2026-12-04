# Actionability

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/actionability

Helpfulness in the previous lesson checked whether an answer serves the user's real goal. This lesson covers Actionability which is a narrower check. It asks whether the user can take a concrete next step from the answer right away instead of being left with vague advice.

![A user holding an answer ready to actually do something with it actionability checking whether they can genuinely act on it right away clear concrete next steps instead of vague unusable advice](../images/actionability/1785956578893-723948707.png)

*This is exactly what actionability checks: whether a user can genuinely take a concrete next step from an answer right away.*

---

## 1. Introduction

### 1.1 What is it?

Actionability checks whether a response contains steps the user can actually carry out. An actionable step names a specific action and the exact place or value involved. Good answers also put steps in order and tell the user how to know it worked and what to do if it did not. "Check your network settings" is not actionable. "Open Settings then Wi-Fi then tap your network and switch Private Wi-Fi address off" is.

### 1.2 Why does it exist?

Models often produce advice that sounds helpful but cannot be followed. It names a category of fix without naming the fix. Helpfulness may still give such an answer a middling score because it is on topic. Actionability exists to catch this pattern directly for requests where the user needs to do something.

### 1.3 Why should you learn it?

Troubleshooting bots and IT helpdesks and coding assistants and onboarding guides live or die on actionability. A vague answer turns into a follow-up question or a support ticket. Actionability is one of the two specific pieces of Helpfulness in this module along with User Satisfaction in the next lesson.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Your scooter will not start and a friend says "it's probably something electrical". That is related but useless. Another friend says "check the 15 amp fuse under the seat and if it is black replace it". You can act on that in five minutes. Actionability checks a model's answer for this kind of concrete usable guidance.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An IT helpdesk bot answered VPN problems with "check your network settings and try again". Logs showed that 45 percent of these chats had a follow-up like "which settings?" within two minutes. An actionability check flagged the pattern and the team rewrote the prompt to give the exact menu path and one test to confirm the fix.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Helpfulness judges whether the user's goal is served overall. Actionability is needed to check the more specific question of whether the user can literally do something with the answer right now.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Concrete step | A specific action with the exact place or value such as a menu path or command |
| Vague advice | Guidance that names a category of fix but not the fix itself |
| Success check | A way for the user to confirm the step worked |
| Fallback | What to do if the step does not solve the problem |
| Action intent | A request where the user needs to do something rather than just learn something |
| Follow-up rate | Share of answers followed by a clarifying question such as "how?" or "where?" |

### 3.2 Fundamental principles

Four principles make actionability checks useful.

![Helpfulness covered in the previous lesson checking whether an answer serves the user's real need compared with Actionability checking whether the user can actually take a concrete next step from it](../images/actionability/1785956581419-259557908.png)

*This comparison shows exactly how actionability drills into a more specific practical piece of overall helpfulness.*

- Apply it only to action intents. Asking "what is a VPN?" needs an explanation and not steps.
- Specificity beats completeness of theory. One exact step the user can take now is worth more than a list of possible causes.
- Steps must be doable by this user. Telling a customer to edit a server config they cannot access is not actionable.
- A good actionable answer closes the loop with a success check and a fallback.

### 3.3 Important components

- An intent classifier that decides whether actionability applies.
- A checklist of concrete step and specificity and order and success check and fallback.
- A checker that uses rules or an LLM judge to fill the checklist.
- The follow-up rate from production logs as a real world signal.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A user needs to actually do something based on an answer.
> - A model produces a response that may or may not include concrete steps.
> - The response is checked for whether a real next step can actually be taken.
> - An actionability score reflects whether the user can genuinely move forward from it.

### 4.2 Internal processing

First the request is classified as an action intent or an information intent. For action intents the response is checked against the checklist. Rules can spot imperative verbs and menu paths and commands and numbers. An LLM judge fills a JSON checklist with true or false for each item. The actionability score is the share of items met and any response without a concrete step fails no matter what else it has.

![A user needing to actually do something based on an answer a model producing a response that may or may not include concrete steps the response checked for whether a real next step can actually be taken an actionability score reflecting whether the user can genuinely move forward from it](../images/actionability/1785956583597-237700198.png)

*This flow is exactly the practical process behind checking whether an answer gives a user a genuinely usable next step.*

### 4.3 Data flow

Responses for action intents flow into the checklist judge and results are stored with the intent. In parallel the logs are scanned for clarifying follow-ups in the next user turn. Both numbers go to the dashboard per intent. Intents with low scores and high follow-up rates are the first to fix.

![Why actionability matters even for a genuinely helpful answer including a vague unusable answer leaving a user stuck despite sounding helpful overall being especially important for instructional or troubleshooting-style requests and directly predicting whether a user needs a frustrating follow-up question](../images/actionability/1785956586001-260462670.png)

*Recognizing these benefits together is exactly why actionability is checked as its own distinct practical dimension.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A user request genuinely requiring a concrete next step has the model's response checked for whether a real specific action can actually be taken. Vague non-actionable advice is identified and flagged directly producing a score reflecting whether the user can genuinely move forward without a follow-up.

![A user request genuinely requiring a concrete next step the model's response checked for whether a real specific action can actually be taken vague non-actionable advice identified and flagged directly an actionability score reflecting whether the user can genuinely move forward without a follow-up](../images/actionability/1785956591611-879789784.png)

*This end-to-end view is exactly how actionability confirms whether a user can genuinely move forward without needing further help.*

### 5.2 Component interaction

- The next lesson covers User Satisfaction which measures how real users feel about the experience.
- Actionability is one of the two specific pieces of Helpfulness from the previous lesson.
- It connects to Completeness from earlier in this module because a missing step is also a completeness gap.

### 5.3 Scalability considerations

Rules run on every response at almost no cost. The LLM checklist judge runs on a sample of action intents. The follow-up rate comes free from logs and covers all traffic.

### 5.4 Where it fits in production

Actionability matters most for troubleshooting and how-to and coding and onboarding flows. It matters little for pure information questions where no action is needed.

---

## 6. Examples

### 6.1 Beginner example

A rule based checker looks for signs of concrete steps: an imperative verb at the start of a sentence and a specific element such as a menu path or a command or a number.

```python
import re

IMPERATIVES = ("open", "tap", "click", "run", "restart", "go", "select", "enter", "switch", "replace")

def actionability_signals(text):
    sentences = [s.strip() for s in re.split(r"(?<=[.!?])\s+", text) if s.strip()]
    steps = [s for s in sentences if s.lower().startswith(IMPERATIVES)]
    specific = bool(re.search(r"(->|`[^`]+`|\d)", text))
    return {"steps": len(steps), "specific": specific, "actionable": bool(steps) and specific}

vague = "Just check your settings and it should work."
concrete = ("Open Settings -> Wi-Fi and tap your network. Switch Private Wi-Fi Address off. "
            "Run `ping 8.8.8.8` and you should see replies within 50 ms.")
print("vague:", actionability_signals(vague))
print("concrete:", actionability_signals(concrete))

```

Output:

```text
vague: {'steps': 0, 'specific': False, 'actionable': False}
concrete: {'steps': 3, 'specific': True, 'actionable': True}
```

The vague answer has no imperative step and nothing specific. The concrete answer has three steps and a menu path and a command with a success check.

### 6.2 Intermediate example

Production logs give a free actionability signal. If the next user message asks how or where or which the previous answer probably was not actionable.

```python
import re
from collections import defaultdict

CLARIFY = re.compile(r"^(how|where|which|what do you mean)\b", re.IGNORECASE)

turns = [
    ("vpn_issue", "Which settings exactly?"),
    ("vpn_issue", "ok it works now"),
    ("vpn_issue", "Where do I find that?"),
    ("vpn_issue", "How do I do that on Windows?"),
    ("password_reset", "thanks, done"),
    ("password_reset", "got the email"),
    ("password_reset", "How long is the link valid?"),
]

stats = defaultdict(lambda: [0, 0])
for intent, next_message in turns:
    stats[intent][1] += 1
    if CLARIFY.match(next_message.strip()):
        stats[intent][0] += 1

for intent, (clarify, total) in stats.items():
    print(f"{intent}: follow-up rate {clarify}/{total} = {clarify / total:.0%}")

```

Output:

```text
vpn_issue: follow-up rate 3/4 = 75%
password_reset: follow-up rate 1/3 = 33%
```

VPN answers trigger a clarifying follow-up three times out of four so that intent needs more concrete steps first. The regex is a rough proxy. "How long is the link valid?" is a reasonable new question rather than a sign of vagueness so treat the rate as a pointer to read logs and not as a final score.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The IT helpdesk team adds a rule to its prompt: for any how-to or troubleshooting request give numbered steps with exact menu paths and end with how to confirm it worked. The checklist judge pass rate for VPN issues rises from 30 percent to 85 percent and the follow-up rate drops from 45 percent to 12 percent.

---

## 7. Code Implementation

### 7.1 Complete implementation

This implementation applies a checklist judge only to action intents. The judge returns JSON with true or false for each item and the score is the share of items met. A response with no concrete step scores zero. The original version returned the raw judge text and treated every request the same. A fake judge stands in for the model so the code runs offline.

```python
import json

CHECKLIST = ["concrete_step", "specific_target", "ordered", "success_check"]

JUDGE_TEMPLATE = """Check this support reply.
concrete_step: gives at least one action the user can do now
specific_target: names the exact menu, setting, command or value
ordered: steps are in the order the user should do them
success_check: tells the user how to confirm it worked
Reply: {reply}
Return only JSON with these four keys and true or false values."""

def actionability(intent, reply, judge):
    if intent != "action":
        return {"applies": False}
    verdict = json.loads(judge(JUDGE_TEMPLATE.format(reply=reply)))
    checks = {item: bool(verdict[item]) for item in CHECKLIST}
    score = sum(checks.values()) / len(CHECKLIST) if checks["concrete_step"] else 0.0
    return {"applies": True, "checks": checks, "score": score}

def fake_judge(prompt):
    reply = prompt.split("Reply: ")[1].split("\n")[0].lower()
    return json.dumps({
        "concrete_step": any(v in reply for v in ("open", "tap", "run")),
        "specific_target": "->" in reply or "`" in reply,
        "ordered": reply.count(".") >= 2,
        "success_check": "you should see" in reply,
    })

if __name__ == "__main__":
    cases = [
        ("action", "Just check your settings and it should work."),
        ("action", "Open Settings -> VPN. Tap Reconnect. You should see Connected in green."),
        ("info", "A VPN encrypts traffic between your device and the office network."),
    ]
    for intent, reply in cases:
        print(actionability(intent, reply, fake_judge))

```

Output:

```text
{'applies': True, 'checks': {'concrete_step': False, 'specific_target': False, 'ordered': False, 'success_check': False}, 'score': 0.0}
{'applies': True, 'checks': {'concrete_step': True, 'specific_target': True, 'ordered': True, 'success_check': True}, 'score': 1.0}
{'applies': False}
```

### 7.2 Code explanation

- CHECKLIST splits actionability into four yes or no checks so you can see exactly what an answer is missing.
- actionability skips information intents so explanations are not punished for having no steps.
- A reply with no concrete step scores 0.0 even if other checks pass. The vague reply fails on every item.
- The concrete VPN reply passes all four checks and scores 1.0. The information reply returns applies False.

### 7.3 Best coding practices

- Classify intent first so actionability is only scored where action is needed.
- Give the judge the user's platform or role so it can tell whether the steps are doable for this user.
- Track the follow-up rate from logs next to the judge score.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- DeepEval GEval and Ragas AspectCritic can run a custom actionability criterion or a checklist as an LLM judged metric.
- promptfoo llm-rubric assertions can require steps and a success check in test cases for how-to prompts.
- Simple Python regex checks catch missing commands or menu paths cheaply on every response.

### 8.2 Frameworks

Evaluation Frameworks from Module 1 of this course can bundle actionability with helpfulness and completeness and apply it only to tagged action intents.

### 8.3 Tools

Conversation logs in tracing tools such as LangSmith or Langfuse make it easy to compute the follow-up rate per intent and to read the answers behind a high rate.

### 8.4 When to use each

Use rules for cheap signals on all traffic. Use the checklist judge on sampled action intents. Use the follow-up rate as the real world check that the other two are measuring the right thing.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches answers that sound helpful but cannot be followed.
- Directly predicts follow-up questions and support tickets.
- The checklist tells prompt engineers exactly what to add.

### 9.2 Drawbacks

- Not every request genuinely requires a concrete immediate action making this check task-dependent.
- Judging genuine actionability can require domain-specific knowledge to be accurate.

### 9.3 Trade-offs

Actionability checking trades some task-dependent applicability for catching a real practical gap in instructional answers.

### 9.4 Common mistakes

- Applying actionability checks to a purely informational request where no concrete action is actually needed.
- Accepting vague generic advice as sufficient without checking for a real specific step.

---

## 10. Best Practices

### 10.1 Industry standards

Teams that run troubleshooting assistants usually ask for numbered steps with exact paths or commands plus a success check. They score actionability only on action intents.

### 10.2 Optimization techniques

Put the user's platform and role in the context so the model can name real menus and commands. Add one or two examples of an ideal step by step answer in the prompt.

### 10.3 Performance recommendations

Track follow-up rate per intent and fix the worst intents first. A drop in follow-ups is the clearest proof that actionability improved.

---

## 11. Real Company Usage

### 11.1 GitHub Copilot code review

GitHub Copilot code review can attach suggested changes to its comments. The developer can apply them directly instead of working out the fix from a description. It is a clear example of turning feedback into an action the user can take at once.

### 11.2 Google error message guidelines

Google's technical writing course on error messages teaches writers to explain how to fix the problem and not only what went wrong. The same rule applies to assistant answers for troubleshooting.

### 11.3 Rust compiler messages

The Rust compiler is known for error messages that include help notes and often show the exact code change that fixes the error. Developers can act on them without searching elsewhere.

### 11.4 Python "Did you mean" hints

Since Python 3.10 many NameError and AttributeError messages suggest the likely correct name. A small concrete hint makes the error far more actionable.

### 11.5 Production architecture

A typical setup classifies intent and runs rule checks on every action intent reply. It runs a checklist judge on a sample and tracks the follow-up rate per intent with the worst intents reviewed every week.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an actionability evaluation for an IT helpdesk bot that handles VPN and email and printer issues.

### 12.2 Step-by-step implementation

1. Collect 30 troubleshooting questions and 10 information questions and tag each with its intent.
2. Run the rule checker and the checklist judge on the bot's current answers.
3. Compute the follow-up rate per intent from a week of logs.
4. Rewrite the prompt to require exact paths and a success check and a fallback.
5. Rerun both checks and compare checklist pass rates and follow-up rates.

### 12.3 Production-ready approach

In production keep rule checks on all traffic and the judge on a sample. Review the top three intents by follow-up rate every week.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are advice that names a category of fix without the fix and steps for the wrong operating system or app version. Another is steps that need admin rights the user does not have.

### 13.2 Debugging techniques

Read the follow-up messages for a failing intent. They tell you exactly what was missing such as which menu or which command or which platform.

### 13.3 Monitoring

Monitor checklist pass rate and follow-up rate per intent and alert when either moves sharply after a prompt or model change.

### 13.4 Logging

Log the intent label and checklist verdicts and the next user message so actionability can be recomputed and audited later.

### 13.5 Security

More actionable must not mean more dangerous. Steps that delete data or change security settings or move money need warnings and confirmation and some should only be done by staff.

### 13.6 Cost optimization

Each avoided follow-up saves a full model turn and each avoided ticket saves far more. Concrete first answers are usually the cheapest answers overall.

---

## 14. Summary

### 14.1 Key takeaways

- Actionability checks whether the user can take a concrete next step from an answer.
- Good actionable answers name exact actions and targets in order with a success check.
- Score it only for action intents and track the follow-up rate as a real world signal.

### 14.2 Important points to remember

- Use a checklist so you know what each answer is missing.
- Make sure the steps are doable and safe for this user.
- The next lesson covers User Satisfaction which measures how real users feel about the experience.

### 14.3 Quick revision

Actionability checks whether an answer gives concrete steps a user can carry out now instead of vague advice. Check intent first and score a clear checklist and confirm with the follow-up rate. The next lesson covers User Satisfaction which measures how real users feel about the experience.

