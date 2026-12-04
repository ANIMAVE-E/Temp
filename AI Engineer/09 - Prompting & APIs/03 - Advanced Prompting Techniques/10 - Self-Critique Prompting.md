# Self-Critique Prompting

*AI Engineer › Prompting & APIs › Advanced Prompting Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/self-critique-prompting

The previous lesson covered reflection prompting a general review step. This lesson covers self-critique prompting a more structured version of that idea: scoring an answer against explicit criteria and producing specific actionable feedback for revision.

![An answer to check scored against explicit criteria resulting in specific actionable feedback for revision](../images/self-critique-prompting/1785880541825-122499159.png)

*This is exactly what self-critique prompting does: scoring an answer against explicit criteria to produce specific actionable feedback rather than a vague review.*

---

## 1. Introduction

### 1.1 What is it?

Self-critique prompting means asking a model to check an answer against a written list of named criteria (a rubric) such as accuracy or completeness or tone. For each criterion the model says whether the answer passes and if not exactly what is wrong. The failed criteria then become a precise to do list for a revision call. The answer being checked is usually the model's own draft which is where the name comes from.

### 1.2 Why does it exist?

Self-critique prompting exists because a vague "review this" request often produces a vague review. Explicit criteria give the model something specific to check producing far more useful actionable feedback.

### 1.3 Why should you learn it?

Rubric based checking is everywhere in AI engineering. The same idea powers LLM as a judge evaluation and guardrail checks and the training method behind several well known assistants. Learning to write sharp criteria and to read a structured critique in code is a skill you will reuse in the evaluation and safety modules later in this course.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A teacher grading against a specific rubric checking each criterion one by one gives far more useful feedback than simply saying "this could be better." Self-critique prompting brings that same rubric-based approach to a model reviewing its own work.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An online store used plain reflection on its customer support replies and got reviews like "the reply could be more helpful". Nothing in that review told the revision what to change. The team switched to three written criteria: use the exact order details and include the compensation the policy promises and never blame anyone. Reviews became specific such as "the Rs 50 voucher is missing" and the revised replies fixed exactly those points.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Reflection prompting covered in the previous lesson introduced the basic idea of self-review. Self-critique prompting makes that review far more effective by defining exactly what to check for.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Self-critique | Checking an answer against explicit criteria and producing specific feedback for each one |
| Criterion | A specific named standard an answer is checked against |
| Rubric | The full written list of criteria with a clear pass rule for each |
| Actionable feedback | Feedback specific enough to directly guide a revision |
| Self preference bias | The tendency of a model to rate its own writing more generously than other writing |

### 3.2 Fundamental principles

Plain reflection is a general review with a vague instruction. Self-critique replaces the vague instruction with a rubric. A good criterion is checkable: two careful people reading the same answer would agree whether it passes. "Mentions the refund amount from the policy" is checkable while "is helpful" is not. A second principle is to let code check whatever code can check. Word limits and required fields and valid links do not need a model at all and code never makes mistakes on them.

![Plain reflection being a general review with a vague instruction compared with self-critique using explicit criteria to produce scored and actionable feedback](../images/self-critique-prompting/1785880543781-469217404.png)

*This comparison shows exactly what self-critique adds over plain reflection: specific criteria that make the review far more useful.*

### 3.3 Important components

- Explicit criteria named clearly like accuracy completeness or clarity.
- A scoring or checking step evaluating the answer against each criterion individually.
- Specific feedback identifying exactly which criteria were not fully met.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define explicit criteria the answer must meet.
> - Score the answer against each criterion.
> - Identify specific gaps or weaknesses.
> - Revise the answer to address each identified gap.

### 4.2 Internal processing

The critique prompt contains the facts the answer should rely on and the answer itself and the list of criteria with their pass rules. It asks for the result as JSON with one entry per criterion containing passed and feedback. Your code parses the JSON and keeps only the failed entries. It adds any failures from plain code checks such as a length limit. If the list is empty the answer is accepted. Otherwise the revision prompt receives the answer and the list of gaps with an instruction to fix exactly those gaps and change nothing else.

![Defining explicit criteria the answer must meet scoring the answer against each criterion identifying specific gaps revising the answer to address each gap](../images/self-critique-prompting/1785880545398-486155523.png)

*This flow is exactly the structured rubric-style process behind self-critique prompting.*

### 4.3 Data flow

Common criteria used in self-critique include accuracy and correctness and completeness of the answer and clarity and tone. Choose two to five that match what actually goes wrong in your task. Data then flows as: answer plus facts plus rubric into the critique call and JSON results out and failed criteria into the revision call and the revised answer out.

![Common criteria used in self-critique including accuracy and correctness completeness of the answer and clarity and tone](../images/self-critique-prompting/1785880547344-693511571.png)

*Choosing among these common criteria is exactly the practical decision behind designing an effective self-critique step for a given task.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application needing a rigorously checked answer applies explicit scoring criteria to the answer. Specific gaps get identified against each criterion and the answer gets revised to address every identified gap.

![An application needing a rigorously checked answer explicit scoring criteria applied to the answer specific gaps identified against each criterion answer revised to address every gap](../images/self-critique-prompting/1785880548989-394586642.png)

*This end-to-end view is exactly how self-critique prompting fits into a system that needs a genuinely rigorous checkable review process.*

### 5.2 Component interaction

- The next lesson covers iterative prompting repeating generation and revision multiple rounds.
- This connects directly to reflection prompting covered in the previous lesson as its more structured criteria-driven extension.
- It also connects to prompt evaluation covered later in this category sharing the idea of scoring output against explicit standards.

### 5.3 Scalability considerations

Each extra criterion adds a little to the critique prompt and to its output. A rubric of three to five criteria in one call is usually enough. For long answers or many criteria you can split the critique into several parallel calls (one per criterion) which gives more focused checks at the cost of more requests.

### 5.4 Where it fits in production

Production systems define a fixed set of criteria matching their specific quality standards applying self-critique consistently across all high-value outputs.

---

## 6. Examples

### 6.1 Beginner example

Check a generated summary against two criteria: it covers the three key points listed in the brief and it stays under 100 words. The first criterion goes to the model and the second is a one line word count in Python.

### 6.2 Intermediate example

Check generated code against criteria like correct output on the given examples and handling of empty input and following the team's naming style. Run the examples in code first and give the model only the criteria that need judgement such as style.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A legal document summary assistant checks each generated summary against a fixed rubric: every party named correctly and every date and amount matching the source and a caveat that the summary is not legal advice. Failed criteria are fixed in one revision and summaries that still fail go to a human reviewer.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below critiques a customer support reply against a three criterion rubric and also applies a code check for length. A scripted fake model returns the critique as JSON so the program runs without an API key. The failed criteria are collected and sent to a revision call.

```python
import json

CRITERIA = {
    "accuracy": "Uses the order ID and the new delivery date exactly as given in the facts.",
    "completeness": "Apologises and gives the new date and offers the Rs 50 voucher from the policy.",
    "tone": "Polite and calm and does not blame the customer or the courier.",
}

CRITIQUE_PROMPT = """Facts: {facts}
Reply to check:
{reply}

Check the reply against each criterion below. Be strict.
{criteria}

Return only JSON in this shape:
{{"results": [{{"criterion": "<name>", "passed": true or false, "feedback": "<what to fix or empty>"}}]}}"""

REVISE_PROMPT = """Facts: {facts}
Reply:
{reply}
Fix exactly these problems and change nothing else:
{gaps}"""

FACTS = "Order ID A1042. Original date 12 March. New delivery date 15 March. Policy: delays of 2 days or more get a Rs 50 voucher."
DRAFT = "Hi! Sorry for the delay on order A1042. The courier messed up. Your parcel will now reach you on 15 March."

SCRIPTED = {
    "Check the reply": json.dumps({"results": [
        {"criterion": "accuracy", "passed": True, "feedback": ""},
        {"criterion": "completeness", "passed": False, "feedback": "The Rs 50 voucher for a 3 day delay is missing."},
        {"criterion": "tone", "passed": False, "feedback": "Do not blame the courier."},
    ]}),
    "Fix exactly": "Hi! We are sorry that order A1042 is delayed. It will now reach you on 15 March. As an apology we have added a Rs 50 voucher to your account.",
}


def fake_model(prompt: str) -> str:
    for marker, reply in SCRIPTED.items():
        if marker in prompt:
            return reply
    raise ValueError("unexpected prompt")


def code_checks(reply: str) -> list[str]:
    gaps = []
    if len(reply.split()) > 60:
        gaps.append("length: Keep the reply under 60 words.")
    return gaps


def critique(reply: str, model) -> list[str]:
    criteria = "\n".join(f"- {name}: {rule}" for name, rule in CRITERIA.items())
    raw = model(CRITIQUE_PROMPT.format(facts=FACTS, reply=reply, criteria=criteria))
    results = json.loads(raw)["results"]
    gaps = [f"{r['criterion']}: {r['feedback']}" for r in results if not r["passed"]]
    return gaps + code_checks(reply)


def self_critique(reply: str, model) -> tuple[str, list[str]]:
    gaps = critique(reply, model)
    if not gaps:
        return reply, gaps
    revised = model(REVISE_PROMPT.format(facts=FACTS, reply=reply, gaps="\n".join(gaps)))
    return revised, gaps


if __name__ == "__main__":
    final, gaps = self_critique(DRAFT, fake_model)
    print("Gaps found:")
    for gap in gaps:
        print("-", gap)
    print("Revised reply:", final)
    print("Words:", len(final.split()))
```

Expected output:

```text
Gaps found:
- completeness: The Rs 50 voucher for a 3 day delay is missing.
- tone: Do not blame the courier.
Revised reply: Hi! We are sorry that order A1042 is delayed. It will now reach you on 15 March. As an apology we have added a Rs 50 voucher to your account.
Words: 30
```

To use a real model add the function below to the same file and pass openai_model instead of fake_model. It turns on JSON mode for the critique call so the reply is valid JSON. The next module on structured outputs shows stronger options such as a full JSON schema. It needs the OPENAI_API_KEY environment variable.

```python
from openai import OpenAI

client = OpenAI()


def openai_model(prompt: str) -> str:
    options = {"model": "gpt-5-mini", "input": prompt}
    if "Return only JSON" in prompt:
        options["text"] = {"format": {"type": "json_object"}}
    response = client.responses.create(**options)
    return response.output_text
```

### 7.2 Code explanation

- CRITERIA is the rubric. Each criterion has a name and a pass rule written so that it can be checked.
- CRITIQUE_PROMPT asks for JSON with one result per criterion so the program can read the critique without guessing.
- code_checks handles the length rule in plain Python because a word count needs no model.
- critique merges the failed model criteria and the failed code checks into one list of gaps.
- self_critique accepts the reply when there are no gaps and otherwise sends the gaps to REVISE_PROMPT which tells the model to fix only those problems.

### 7.3 Best coding practices

- Choose criteria specific to the task rather than generic ones that do not meaningfully distinguish good from bad answers.
- Write each criterion as a pass rule that two people would apply the same way.
- Ask for the critique as JSON and parse it in code instead of reading free text.
- Check with code anything code can check such as length and required fields and formats.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Prompt evaluation tools covered later in this category use the same rubric idea to score outputs at scale (often called LLM as a judge).
- Structured output support covered in the next module (JSON mode and JSON schemas and Pydantic models) makes critique results reliable to parse.

### 8.2 Frameworks

Agent frameworks covered later in this category often include a critic or evaluator step that checks an agent's output against criteria before it is returned or retried.

### 8.3 Tools

Prompt playgrounds let you test how specific well-defined criteria change the usefulness of a model's self-review compared to a vague request.

### 8.4 When to use each

Use self-critique when specific checkable quality standards exist for a task. Use plain reflection for simpler tasks where formal criteria feel unnecessary.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Explicit criteria produce far more specific actionable feedback than a vague review request.
- A fixed set of criteria applied consistently makes quality checks repeatable and comparable across outputs.

### 9.2 Drawbacks

- Defining good task specific criteria takes real upfront thought and effort.
- It adds more tokens and cost than a simpler plain reflection step.
- Models tend to judge their own writing generously (self preference bias) so a critique can pass weak answers. A different model or a stricter rubric helps.

### 9.3 Trade-offs

Self-critique trades some added setup effort and cost for meaningfully more specific useful and consistent review feedback.

### 9.4 Common mistakes

- Using generic unclear criteria that do not actually distinguish good answers from weak ones.
- Not actually revising the answer based on identified gaps leaving the critique step without real impact.
- Asking the model to check things code can check perfectly such as word counts.
- Parsing a free text critique with fragile string matching instead of asking for JSON.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice defines a fixed task-specific set of quality criteria applying self-critique consistently across all high-value outputs.

### 10.2 Optimization techniques

Keep the number of criteria manageable since too many can dilute focus and increase cost without proportional benefit.

### 10.3 Performance recommendations

Track which criteria most often catch real issues refining the criteria set over time based on what actually proves useful.

---

## 11. Real Company Usage

### Anthropic

Anthropic's Constitutional AI method (Bai et al. 2022) is the best known use of self-critique. During training the model critiques its own responses against a written list of principles and then revises them and the revised responses are used to train the next version of the model.

### OpenAI

In 2024 OpenAI described CriticGPT a model trained to write critiques of ChatGPT's code answers. OpenAI reported that people reviewing code with help from CriticGPT caught more bugs than people working alone.

### Meta

Meta's Self-Rewarding Language Models paper (Yuan et al. 2024) had a model score its own candidate answers with an LLM as a judge prompt that used an explicit points based rubric. Those scores were then used to keep training the model.

### G-Eval research

G-Eval (Liu et al. 2023 from Microsoft researchers) asked GPT-4 to score text against written evaluation criteria with step by step evaluation instructions. It showed that rubric based model scoring can agree well with human ratings on summarisation tasks.

### Amazon

Amazon Bedrock offers model evaluation with an LLM as a judge option that scores responses on named metrics such as correctness and completeness. It is the same rubric idea packaged as a managed service.

### Microsoft

Microsoft's Azure AI evaluation tools include built in AI assisted evaluators for qualities such as groundedness and relevance and coherence. Each evaluator is a model prompted with a specific scoring rubric.

### 11.7 Production architecture

A typical production architecture keeps the rubric in version control next to the prompt. It runs the critique on important outputs and logs every criterion result. It sends answers that still fail after one revision to a human or a safe fallback reply.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small self-critique tool that checks a generated answer against a defined set of criteria and produces specific actionable feedback.

### 12.2 Step-by-step implementation

1. Pick a task such as support replies and write three criteria with clear pass rules.
2. Add one code check such as a word limit.
3. Ask the model for the critique as JSON and parse it.
4. Send only the failed criteria to a revision prompt.
5. Run 20 test cases and count how often each criterion fails and how often the revision fixes it.

### 12.3 Production-ready approach

A production-ready approach defines a stable task-specific criteria set applies it consistently and tracks which criteria most often catch real issues over time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is criteria so generic that nearly every answer passes them making the critique step effectively useless.

### 13.2 Debugging techniques

When self-critique rarely identifies any gaps review whether the criteria are specific and strict enough. Test the critique on answers you know are bad. If it passes them the rubric or the prompt needs work.

### 13.3 Monitoring

Monitor how often each specific criterion catches a real issue refining or replacing criteria that rarely contribute anything useful.

### 13.4 Logging

Log the full critique results including which criteria passed and which failed supporting review and refinement of the criteria set over time.

### 13.5 Security

Include safety or compliance-related criteria explicitly for any task where those concerns genuinely matter.

### 13.6 Cost optimization

Keep the criteria set focused and specific since each additional criterion adds tokens to every critique request.

---

## 14. Summary

### 14.1 Key takeaways

- Self-critique prompting checks an answer against explicit named criteria rather than a vague review.
- Ask for the critique as JSON and send only the failed criteria to the revision.
- Let code check what code can check and keep model judgement for the rest.
- Well chosen and checkable criteria are essential for the technique to add real value.

### 14.2 Important points to remember

- Choose specific task-relevant criteria rather than generic ones.
- Actually use identified gaps to drive a real revision.
- The next lesson covers iterative prompting repeating generation and revision multiple rounds.

### 14.3 Quick revision

Self-critique prompting checks an answer against explicit named criteria producing far more specific and actionable feedback than a vague review. The next lesson covers iterative prompting repeating generation and revision multiple rounds.

