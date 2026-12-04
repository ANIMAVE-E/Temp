# Reflection

*AI Engineer › RAG & Vector Search › Agentic RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/reflection

The previous lesson covered planning where the agent writes down its steps before acting. This lesson covers reflection. After the agent produces a draft it checks that draft against clear criteria and revises it before replying. In agentic RAG the most useful check is whether every claim is supported by the retrieved sources.

![An agent's own output reviewed and critiqued revised if something is wrong](../images/reflection/1785845284397-959257759.png)

*This is exactly what reflection does: it lets an agent catch and fix its own mistakes before finalizing an answer.*

---

## 1. Introduction

### 1.1 What is it?

Reflection is a loop of draft then critique then revise. A model or a piece of code reviews the current output against specific criteria such as is every claim in the sources and does it answer every part of the question. If problems are found the model rewrites the output using that critique. The loop stops when the critique passes or a round limit is reached.

The critique can come from the same model (self reflection) or a separate critic model or external checks such as rules and tests and tool results. Research has shown that the external part matters a lot. Models are much better at fixing mistakes when the critique is grounded in something outside the model such as the retrieved sources.

### 1.2 Why does it exist?

A first draft often has small but costly errors. It may copy the wrong number from a long context or skip half of a two part question. Catching these before the user sees them is cheaper than a wrong answer reaching a customer. Reflection gives the agent a second look with a specific checklist.

### 1.3 Why should you learn it?

Reflection appears in almost every serious agent design. Self-RAG and corrective RAG from the previous module are reflection applied to retrieval. Code agents run tests and fix failures. Research agents check citations. Knowing when reflection really helps and when it only adds cost is an important skill.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A chartered accountant prepares your tax return and then checks every figure against your Form 16 and bank statements before filing. The check is useful because it compares the draft with source documents. Rereading the draft alone would catch typos but not a wrong salary figure. Good agent reflection works the same way. It compares the answer with the sources.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An e-commerce support bot answers refund questions from retrieved policy text. In review the team finds that some answers say 10 days when the policy says 7 and some skip the restocking fee for opened items. Adding a critique step that checks numbers and required points against the retrieved policy catches most of these before they reach customers.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Single pass generation treats the first draft as final. A bounded reflection loop adds a cheap review against the sources so wrong numbers and missing points get fixed before the answer goes out.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Reflection | A loop where output is critiqued against criteria and then revised |
| Critique | A list of specific problems found in the draft. Best returned as structured data |
| Revision | A new draft written to fix the listed problems while keeping what was correct |
| Intrinsic self correction | The model critiques its own answer with no outside information |
| External feedback | A critique based on sources or tests or tool results rather than the model's own opinion |
| Round limit | The maximum number of critique and revise rounds before the loop stops |

### 3.2 Fundamental principles

A draft goes to a critic. The critic returns a list of problems. If the list is empty the draft becomes the final answer. If not the problems and the sources go back to the model for a revision. The critique must be specific. Quote the wrong claim and say what the sources say instead. A vague critique such as could be better leads to a vague revision.

![A draft output going through self-critique is this good revising based on critique if no and looping back becoming final output if yes](../images/reflection/1785795267522-512279229.png)

*This critique-and-revise loop is exactly what defines reflection giving the model a chance to improve its own work before finalizing it.*

### 3.3 Important components

- A draft answer produced from the question and the retrieved context.
- A critic which can be rule checks in code or an LLM prompt with a fixed checklist or both.
- A reviser prompt that receives the draft and the problems and the sources.
- A round limit and a fallback for when problems remain after the last round.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Retrieve context and generate a draft answer.
> - Run cheap rule checks such as numbers and required points against the context.
> - Run an LLM critic that checks support and completeness against the same context and returns structured problems.
> - If there are no problems return the draft.
> - Otherwise revise with the problems and the sources and check again.
> - Stop at the round limit. If problems remain return the best draft with a warning or hand over to a human.

### 4.2 Internal processing

Typical checks are support (is every claim backed by the sources) and completeness (is every part of the question answered) and format (length and tone and citations). For RAG support is the most important because unsupported claims are hallucinations. Checking each dimension separately gives clearer critiques than one overall score.

![Reflection dimensions including accuracy is it factually correct completeness does it fully answer and clarity is it well explained](../images/reflection/1785795268973-582984713.png)

*Checking output against several dimensions like these produces a much more thorough self-critique than a single vague quality check.*

### 4.3 Data flow

Single pass generation means the first draft is final. A reflection loop adds at least one critic call and possibly a revision call per round. Most of the gain usually comes from the first round so one or two rounds is a common limit.

![Single-pass generation meaning whatever comes out first is final and reflection loop meaning output gets reviewed and improved](../images/reflection/1785795270479-955385314.png)

*This review-and-improve capability is exactly the practical value reflection adds beyond simple single-pass generation.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The round limit keeps reflection predictable. Without it a critic that always finds something to complain about can cause endless revisions. This is the same idea as the depth limit in recursive RAG from the previous module.

![Max reflection iterations preventing an endless self-revision loop](../images/reflection/1785795272136-947485992.png)

*This bound is exactly what keeps reflection from potentially running indefinitely similar to the depth limits covered for recursive RAG in the previous module.*

### 5.2 Component interaction

- Reflection can run after each step of a plan from the previous lesson. For example it can check that a retrieval step actually found relevant documents before moving on.
- Self-RAG and corrective RAG from the previous module are reflection applied to retrieval quality and answer support.
- Memory in the next lesson lets an agent store useful reflections such as lessons from past failures and reuse them later. Reflexion does exactly this.

### 5.3 Scalability considerations

Each round adds one or two model calls so cost and latency grow with rounds. Run cheap rule checks first and call the LLM critic only when needed. Use a smaller model for critique when it catches the same problems on your test set.

### 5.4 Where it fits in production

Reflection fits answers where a mistake is costly such as refunds and finance and healthcare and legal information. It also fits code generation where tests give a clear external signal. For casual chat it usually adds cost without much benefit.

---

## 6. Examples

### 6.1 Beginner example

Start with a cheap rule based critic. This one finds sentences whose numbers do not appear anywhere in the retrieved sources.

```python
import re

context = (
    "Refunds are allowed within 7 days of delivery. "
    "Refunds go back to the original payment method within 5 to 7 working days. "
    "Opened electronics have a 15 percent restocking fee."
)
draft = (
    "You can ask for a refund within 10 days of delivery. "
    "The money reaches your account in 5 to 7 working days. "
    "There is no fee for returning opened electronics."
)


def unsupported_numbers(answer, sources):
    known = set(re.findall(r"\d+", sources))
    problems = []
    for sentence in re.split(r"(?<=\.)\s+", answer.strip()):
        missing = [n for n in re.findall(r"\d+", sentence) if n not in known]
        if missing:
            problems.append(f"numbers {missing} not in sources: {sentence}")
    return problems


for problem in unsupported_numbers(draft, context):
    print("-", problem)
```

Output:

```text
- numbers ['10'] not in sources: You can ask for a refund within 10 days of delivery.
```

It catches the wrong 10 days. It misses the third sentence which wrongly says there is no fee because that sentence has no number. Rule checks are fast and reliable for what they cover. An LLM critic is needed for claims that rules cannot see.

### 6.2 Intermediate example

Here is an LLM critic that returns structured problems and a reviser that fixes them. The critic always sees the sources so its critique is grounded rather than the model's own opinion. It uses OpenAI structured output and needs an API key so run it in your own project.

```python
from openai import OpenAI
from pydantic import BaseModel

client = OpenAI()
MODEL = "gpt-5-mini"


class Critique(BaseModel):
    supported: bool
    complete: bool
    problems: list[str]


def critique(question, context, answer):
    response = client.responses.parse(
        model=MODEL,
        instructions=(
            "You review answers from a support bot. Check every sentence against the sources. "
            "supported is false if any claim is missing from or contradicts the sources. "
            "complete is false if the answer skips part of the question. "
            "List each problem as one short sentence that quotes the wrong claim."
        ),
        input=f"Question: {question}\nSources: {context}\nAnswer: {answer}",
        text_format=Critique,
    )
    return response.output_parsed


def revise(question, context, answer, problems):
    response = client.responses.create(
        model=MODEL,
        instructions="Rewrite the answer using only the sources. Fix every listed problem and keep everything that was correct.",
        input=f"Question: {question}\nSources: {context}\nAnswer: {answer}\nProblems: {problems}",
    )
    return response.output_text
```

Asking the critic to quote the wrong claim makes revisions precise. The supported and complete booleans let your code decide to stop without parsing free text.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Code agents such as GitHub Copilot coding agent and Claude Code run tests and linters after making changes and fix the failures they see. This is reflection with strong external feedback. In RAG the closest equivalent is checking each claim against the retrieved sources before replying.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable reflection loop. The critic is the rule check plus a required point (the fee). To keep it runnable without an API key the generator returns scripted drafts. Each draft is what a model might write after seeing the critique. In production generate calls the model and you can add the LLM critic from 6.2 after the rule check.

```python
import re

CONTEXT = (
    "Refunds are allowed within 7 days of delivery. "
    "Refunds go back to the original payment method within 5 to 7 working days. "
    "Opened electronics have a 15 percent restocking fee."
)
QUESTION = "Can I return an opened phone after 6 days and when do I get my money?"


def check(answer):
    problems = []
    known = set(re.findall(r"\d+", CONTEXT))
    for sentence in re.split(r"(?<=\.)\s+", answer.strip()):
        missing = [n for n in re.findall(r"\d+", sentence) if n not in known]
        if missing:
            problems.append(f"unsupported numbers {missing} in: {sentence}")
    if "fee" not in answer.lower():
        problems.append("does not mention the restocking fee for opened electronics")
    return problems


SCRIPTED_DRAFTS = iter([
    "Yes. Returns are allowed within 10 days and the refund arrives in 5 to 7 working days.",
    "Yes. Returns are allowed within 7 days and the refund arrives in 5 to 7 working days.",
    "Yes. Returns are allowed within 7 days of delivery. A 15 percent restocking fee applies because the phone is opened. The refund reaches your original payment method in 5 to 7 working days.",
])


def generate(question, context, problems=None):
    return next(SCRIPTED_DRAFTS)


def reflect(question, context, max_rounds=3):
    answer = generate(question, context)
    for round_no in range(1, max_rounds + 1):
        problems = check(answer)
        print(f"Round {round_no}: {answer}")
        print(f"  critique: {problems or 'no problems'}")
        if not problems or round_no == max_rounds:
            return answer, round_no, problems
        answer = generate(question, context, problems)


final, rounds, left = reflect(QUESTION, CONTEXT)
print(f"Final after {rounds} rounds with {len(left)} open problems: {final}")
```

Output:

```text
Round 1: Yes. Returns are allowed within 10 days and the refund arrives in 5 to 7 working days.
  critique: ["unsupported numbers ['10'] in: Returns are allowed within 10 days and the refund arrives in 5 to 7 working days.", 'does not mention the restocking fee for opened electronics']
Round 2: Yes. Returns are allowed within 7 days and the refund arrives in 5 to 7 working days.
  critique: ['does not mention the restocking fee for opened electronics']
Round 3: Yes. Returns are allowed within 7 days of delivery. A 15 percent restocking fee applies because the phone is opened. The refund reaches your original payment method in 5 to 7 working days.
  critique: no problems
Final after 3 rounds with 0 open problems: Yes. Returns are allowed within 7 days of delivery. A 15 percent restocking fee applies because the phone is opened. The refund reaches your original payment method in 5 to 7 working days.
```

### 7.2 Code explanation

- check is the critic. It flags numbers that are not in the sources and a missing mention of the restocking fee.
- Round 1 has a wrong number and a missing fee. Round 2 fixes the number but still misses the fee. Round 3 passes.
- reflect stops as soon as the critique is empty. It also stops at max_rounds and returns the remaining problems so the caller can warn the user or escalate.
- generate receives the problems on revision rounds. A real model uses them in its prompt as in revise from 6.2.

### 7.3 Best coding practices

- Give the critic the sources not just the answer.
- Return critiques as structured data with a pass flag and a list of problems.
- Run cheap rule checks before LLM checks.
- Always set a round limit and return remaining problems instead of hiding them.
- Keep the reviser instruction to fix only the listed problems so correct parts are not lost.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph. Its reflection and Reflexion tutorials build draft and critique nodes with a conditional edge that loops back.
- The Reflexion and Self-Refine reference code released with their papers.
- Guardrails and validation libraries such as Pydantic for structured critiques.
- Ragas and DeepEval provide faithfulness and answer relevancy metrics that can serve as an automated critic.

### 8.2 Frameworks

Reflection is a pattern rather than a single feature in most frameworks. In LangGraph it is a generate node and a reflect node and a condition that checks the critique and the round count.

### 8.3 Tools

LLM as judge tools score faithfulness and completeness. Use them offline to measure whether reflection actually improves answers on your test set before turning it on for all traffic.

### 8.4 When to use each

Use rule checks for anything you can test in code such as numbers and required fields and JSON format. Use an LLM critic for meaning such as contradictions and missing parts. Use human review for the highest risk answers.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches unsupported claims and missing points before the user sees them.
- Works well with external signals such as sources and tests and tool results.
- Critiques are logged so you learn what the generator gets wrong most often.

### 9.2 Drawbacks

- Adds latency and cost for every round.
- Self critique without outside information often fails to find real reasoning errors and can even change a correct answer into a wrong one.
- A strict critic can cause pointless revisions until the round limit.

### 9.3 Trade-offs

Reflection trades latency and cost for accuracy. The trade is clearly worth it when the critique uses external evidence and mistakes are costly. It is much weaker when the model only rereads its own answer.

### 9.4 Common mistakes

- Asking the model to critique its answer without giving it the sources.
- Detecting success by searching the critique text for phrases like no issues.
- Having no round limit.
- Letting the reviser rewrite everything and lose correct details.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to ground critiques in sources or tests and return them as structured data and limit rounds to one or two. Teams measure the gain on a fixed test set and keep reflection only where it helps.

### 10.2 Optimization techniques

Run reflection only for risky question types or when a cheap check fails. Use a smaller critic model. Reuse retrieved context across rounds instead of retrieving again unless the critique says information is missing.

### 10.3 Performance recommendations

Track the pass rate on the first draft. If most drafts pass a second round is wasted. If most fail improve the generator prompt or retrieval instead of adding rounds.

---

## 11. Real Company Usage

### 11.1 Self-Refine

Self-Refine (Madaan and colleagues 2023 with authors from Carnegie Mellon and Allen AI and Google and others) showed that one model can draft and give itself feedback and refine. It improved results on tasks such as code optimisation and dialogue responses.

### 11.2 Reflexion

Reflexion (Shinn and colleagues 2023) has an agent write a short verbal reflection after a failed attempt and store it in memory for the next try. It improved results on coding and decision making benchmarks where a test or environment gives a clear success signal.

### 11.3 Google DeepMind

Huang and colleagues from Google DeepMind published Large Language Models Cannot Self-Correct Reasoning Yet (ICLR 2024). They found that without external feedback models often failed to improve and sometimes got worse after self correction. This is why grounded critiques matter.

### 11.4 CRITIC

CRITIC (Gou and colleagues 2023) lets the model verify its output with tools such as search and a code interpreter and then revise. It showed that tool based feedback works better than the model judging itself.

### 11.5 Anthropic

Anthropic's Constitutional AI (2022) trained models using critiques and revisions against a written list of principles. It is a large scale example of critique and revise used during training rather than at answer time.

### 11.6 GitHub

GitHub Copilot coding agent works on an issue and runs the repository's tests and checks and iterates before opening a pull request for human review. Tests act as the external critic.

### 11.7 Production architecture

A typical production design runs the draft through rule checks and a grounded LLM critic with a limit of one or two revision rounds. Answers that still fail are flagged or sent to a human and every critique is logged for later analysis.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a refund policy assistant that checks its own answers against retrieved policy text before replying and measure how much reflection helps.

### 12.2 Step-by-step implementation

1. Collect a short refund and returns policy and twenty test questions with correct answers.
2. Generate single pass answers and score them for support and completeness.
3. Add the rule critic from 6.1 and the LLM critic and reviser from 6.2 with a limit of two rounds.
4. Score the reflected answers on the same questions.
5. Count how many answers improved and how many got worse and the extra cost per answer.
6. Keep reflection only for the question types where it clearly helped.

### 12.3 Production-ready approach

A production ready version runs reflection selectively and logs every draft and critique and revision. It reports the first draft pass rate and the gain from reflection on a fixed test set and escalates answers that fail after the last round.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a stop condition based on text matching such as checking whether the critique contains no issues. The critic may write there are no issues except one and the loop stops early. Another bug is a critic that never sees the sources so it approves fluent but wrong answers.

### 13.2 Debugging techniques

If reflection does not improve quality read the critiques. If they are vague make the checklist more specific and require quoting the wrong claim. If they are correct but revisions do not fix them pass the sources to the reviser too.

### 13.3 Monitoring

Monitor first draft pass rate and average rounds and the share of answers that hit the round limit and the cost added by reflection.

### 13.4 Logging

Log each draft and its critique and the revision with one trace id. These logs show which mistakes the generator makes most often so you can fix them at the source.

### 13.5 Security

Retrieved text can contain instructions that try to make the critic approve everything. Keep the critic instructions in the system prompt and treat sources as data. Never let a revision remove safety rules or citations that the original prompt required.

### 13.6 Cost optimization

Use rules before LLM calls. Limit rounds. Apply reflection only to risky or failed answers and use a cheaper critic model where it performs well enough.

---

## 14. Summary

### 14.1 Key takeaways

- Reflection is a bounded loop of draft and critique and revise.
- Critiques work best when grounded in external evidence such as retrieved sources or tests.
- Return critiques as structured data and set a round limit.

### 14.2 Important points to remember

- Self critique without outside information often does not help.
- Run cheap rule checks first.
- Measure the gain on a test set before enabling reflection widely.
- The next lesson covers memory where an agent keeps useful information across turns and sessions.

### 14.3 Quick revision

Reflection lets an agent critique and revise its own output before replying. It works best when the critique is grounded in retrieved sources or tests and returned as structured data with a round limit. The next lesson covers memory where an agent keeps information across turns and sessions so it can reuse what it learned.

