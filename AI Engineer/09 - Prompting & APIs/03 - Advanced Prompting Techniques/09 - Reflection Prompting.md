# Reflection Prompting

*AI Engineer › Prompting & APIs › Advanced Prompting Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/reflection-prompting

The previous lesson covered skeleton of thoughts which structures long answers and speeds them up. This lesson covers reflection prompting which is a different kind of improvement. The model first writes an answer and is then asked to review that answer and revise it before you show anything to the user.

![A first draft answer given to the model to review its own answer resulting in an improved final answer after reflection](../images/reflection-prompting/1785880439659-960392849.png)

*This is exactly what reflection prompting does: having the model review its own first attempt and produce an improved final answer.*

---

## 1. Introduction

### 1.1 What is it?

Reflection prompting is a generate then review then revise pattern. In the first call the model produces a draft answer. In the second call the model receives the task and its own draft and is asked to look for mistakes. In the third call (only when the review found problems) the model rewrites the draft so that every problem in the review is fixed. The three steps can also be squeezed into one prompt but separate calls are easier to control and to log.

### 1.2 Why does it exist?

A model writes its answer token by token and cannot go back and edit a token once it is written. So a slip early in the answer such as a wrong multiplication is carried forward to the end. A review call gets to read the complete draft at once which makes it easier to spot that slip. Reflection gives the model the second look that its one direction generation does not have.

### 1.3 Why should you learn it?

Reflection is the base idea behind many later patterns in this course: self critique with rubrics and iterative refinement and agents that retry after a failed tool call. Learning it now also teaches an important limit early. Research has shown that a model reviewing its own reasoning without any outside signal often fails to find its mistakes and can even change a correct answer to a wrong one. Knowing when reflection really helps saves you from paying for an extra call that adds nothing.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A writer proofreading their own first draft often catches mistakes and weak phrasing they missed while writing it. Reflection prompting has a model do the same kind of self-review before finalizing its answer.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's code generation tool sometimes produced code with small logical errors. Simply asking the model to "review your code" caught only a few of them. The big improvement came when the team ran the unit tests first and gave the failing test output to the review step. With a concrete error message to reflect on the model fixed most failures in one revision.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Self-critique prompting and iterative prompting both covered later in this module build directly on the basic idea introduced here: reviewing and revising a model's own output.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Reflection | A model reviewing and revising its own previously generated answer |
| Initial draft | A model's first attempt at answering a task before any review |
| Review (feedback) | The list of problems found in the draft or a verdict that it is fine |
| Revision | An improved version of the answer produced using the review |
| Intrinsic reflection | Reflection where the model only rereads its own work with no outside information |
| Grounded reflection | Reflection that also uses an outside signal such as test results or a calculator or the source document |

### 3.2 Fundamental principles

A one pass answer treats whatever the model produces first as final. Reflection adds a checkpoint between the draft and the user. Two principles decide whether that checkpoint is worth it. First the review must be specific: tell the model exactly what to check (each number or each claim against the source or each edge case). Second the review works far better when it has something new to look at such as a compiler error or a failing test or the original document. A review that only rereads the same text with the same knowledge tends to approve its own mistakes.

![A one-pass answer treating whatever the model produces first as final compared with reflection having the model review and revise its own first attempt](../images/reflection-prompting/1785880441498-266514583.png)

*This comparison shows exactly what reflection adds over a simple one-pass approach: a genuine chance to catch and fix issues before finalizing.*

### 3.3 Important components

- An initial answer generated as a first attempt at the task.
- A review step asking the model to critically examine that initial answer.
- A revised final answer incorporating any fixes found during review.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Generate an initial answer.
> - Ask the model to review that answer critically.
> - The model identifies any errors or weaknesses.
> - The model produces an improved revised final answer.

### 4.2 Internal processing

The review prompt contains the task and the full draft and a checklist. It asks for a fixed output format: either the exact line VERDICT: OK or a list of problems ending with VERDICT: REVISE. Your code reads that verdict. If it is OK the draft is returned as it is and you save the cost of the revision call. If it is REVISE the revision prompt gets the task and the draft and the review and must fix every listed problem.

![Generating an initial answer asking the model to review it critically model identifying errors or weaknesses model producing an improved revised final answer](../images/reflection-prompting/1785880443286-599367995.png)

*This flow is exactly the two-step process behind reflection prompting: generate then genuinely review and improve.*

### 4.3 Data flow

Data flows in one direction with one branch. The task goes into the draft prompt. The draft and the task go into the review prompt (plus any outside evidence such as test output). The review produces a verdict. On OK the draft is the answer. On REVISE the task and draft and review go into the revision prompt and its output is the answer. Reflection helps most for tasks prone to small catchable errors and high stakes answers worth extra scrutiny and writing that benefits from revision.

![Where reflection prompting helps most including tasks prone to small catchable errors high-stakes answers worth extra scrutiny and writing that benefits from revision](../images/reflection-prompting/1785880445074-611278207.png)

*Recognizing these situations is exactly what tells you when the extra cost of a review step is worth the improved reliability.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application generating a high-value response has an initial answer generated then reviewed. The model critiques its own first attempt and a revised improved answer gets returned as the final result.

![An application generating a high-value response initial answer generated then reviewed model critiquing its own first attempt revised improved answer returned as the final result](../images/reflection-prompting/1785880446772-516199053.png)

*This end-to-end view is exactly how reflection prompting fits into a real system valuing accuracy over raw speed.*

### 5.2 Component interaction

- The next lesson covers self-critique prompting a more structured criteria-driven review process.
- This connects directly to chain of thought covered earlier in this module since a reasoning trail can itself be the subject of a reflection review.
- It also connects to iterative prompting covered later in this module extending this idea to multiple rounds of review and revision.

### 5.3 Scalability considerations

Reflection adds one review call to every request and a revision call to the ones that fail review. The review call reads the whole draft so its input is larger than the original prompt. Expect roughly two to three times the tokens and latency of a single pass. Using a smaller and cheaper model for the review is a common way to cut this cost when the checklist is simple.

### 5.4 Where it fits in production

Production systems apply reflection selectively to genuinely important or error-prone outputs rather than to every single request.

---

## 6. Examples

### 6.1 Beginner example

Summarise a news article and then ask the model to check the summary against the article. The review prompt asks for every number and name in the summary to be found in the article and for any statement that is not supported to be listed. Because the article is in the prompt this is grounded reflection and it catches invented details well.

### 6.2 Intermediate example

Generate a Python function then run its unit tests. If any test fails put the failing test name and the error message into the review prompt and ask the model to explain the cause and then rewrite the function. Run the tests again on the revision. This is the same loop that coding assistants use and it works because the error message is real evidence the model did not have while writing the first draft.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A code generation tool runs a reflection pass only when generated code fails linting or tests. The review prompt includes the exact error output and asks for a fix. Code that passes on the first try skips reflection entirely so the extra cost is paid only where it helps.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below runs a full draft then review then revise cycle. A scripted fake model makes it runnable without an API key: its draft contains a deliberate multiplication slip and its review catches it. The last line recomputes the bill in plain Python which is the kind of outside check that makes reflection trustworthy.

```python
DRAFT_PROMPT = (
    "Task: {task}\n"
    "Solve the task step by step. End with a line 'FINAL: <answer>'."
)

REVIEW_PROMPT = (
    "Task: {task}\n"
    "Draft answer:\n{draft}\n"
    "Review the draft. Recalculate every number yourself.\n"
    "If everything is correct reply with exactly: VERDICT: OK\n"
    "Otherwise list each problem on its own line starting with '- ' and end with: VERDICT: REVISE"
)

REVISE_PROMPT = (
    "Task: {task}\n"
    "Draft answer:\n{draft}\n"
    "Review:\n{review}\n"
    "Write a corrected answer that fixes every problem in the review. End with a line 'FINAL: <answer>'."
)

SCRIPTED_REPLIES = {
    "Solve the task": "Notebooks: 3 x 45 = 125\nPens: 2 x 20 = 40\nSubtotal: 165\nGST 18%: 29.70\nFINAL: Rs 194.70",
    "Review the draft": "- 3 x 45 is 135 not 125 so the subtotal and GST are wrong\nVERDICT: REVISE",
    "Write a corrected": "Notebooks: 3 x 45 = 135\nPens: 2 x 20 = 40\nSubtotal: 175\nGST 18%: 31.50\nFINAL: Rs 206.50",
}


def fake_model(prompt: str) -> str:
    for marker, reply in SCRIPTED_REPLIES.items():
        if marker in prompt:
            return reply
    raise ValueError("unexpected prompt")


def final_line(answer: str) -> str:
    for line in answer.splitlines():
        if line.startswith("FINAL:"):
            return line.removeprefix("FINAL:").strip()
    return answer.strip()


def reflect(task: str, model) -> dict:
    draft = model(DRAFT_PROMPT.format(task=task))
    review = model(REVIEW_PROMPT.format(task=task, draft=draft))
    if review.strip().endswith("VERDICT: OK"):
        return {"draft": draft, "review": review, "final": draft, "revised": False}
    final = model(REVISE_PROMPT.format(task=task, draft=draft, review=review))
    return {"draft": draft, "review": review, "final": final, "revised": True}


if __name__ == "__main__":
    task = "A customer buys 3 notebooks at Rs 45 each and 2 pens at Rs 20 each. Add 18% GST. What is the total bill?"
    result = reflect(task, fake_model)
    print("Draft answer:", final_line(result["draft"]))
    print("Review:")
    print(result["review"])
    print("Revised:", result["revised"])
    print("Final answer:", final_line(result["final"]))
    print("Python check:", f"Rs {(3 * 45 + 2 * 20) * 1.18:.2f}")
```

Expected output:

```text
Draft answer: Rs 194.70
Review:
- 3 x 45 is 135 not 125 so the subtotal and GST are wrong
VERDICT: REVISE
Revised: True
Final answer: Rs 206.50
Python check: Rs 206.50
```

To try it with a real model add this function to the same file and call reflect(task, openai_model). It uses the OpenAI Python SDK and the Responses API (covered in the OpenAI APIs module) and needs the OPENAI_API_KEY environment variable. A real model will not always make the slip so run several tasks and compare the drafts with the finals.

```python
from openai import OpenAI

client = OpenAI()


def openai_model(prompt: str) -> str:
    response = client.responses.create(model="gpt-5-mini", input=prompt)
    return response.output_text
```

### 7.2 Code explanation

- DRAFT_PROMPT and REVIEW_PROMPT and REVISE_PROMPT are the three prompts of the pattern. The review prompt forces a fixed verdict line so code can read it.
- fake_model returns scripted replies based on which prompt it receives. Any function that takes a prompt and returns text can replace it.
- reflect runs the draft and the review and only calls the model a third time when the review ends with VERDICT: REVISE.
- final_line pulls the answer out of the FINAL: line so you can compare the draft and the final answer.
- The Python check computes (3 x 45 + 2 x 20) x 1.18 = 206.50 directly. Whenever a fact can be checked with code you should check it with code rather than trust a review.

### 7.3 Best coding practices

- Give the reflection step explicit criteria to check against rather than a vague "review this" instruction.
- Ask for a machine readable verdict so you can skip the revision when the draft is already fine.
- Feed real evidence into the review whenever you have it: test failures or tool errors or the source text.
- Log the draft and the review and the final answer together so you can see exactly what reflection changed.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain covered later in this category lets you pipe prompts and models together (prompt | model) which makes the draft and review and revise calls easy to compose.
- LangGraph covered later in this category models reflection as a loop between a generate node and a reflect node with a stop condition and LangChain publishes reflection agent examples built this way.

### 8.2 Frameworks

Agent frameworks covered later in this category often add a reflection step after a failed tool call. The agent reads the error and writes a short note about what went wrong before trying again.

### 8.3 Tools

Prompt playgrounds let you directly compare a one-pass answer against a reflected revised version for the same task.

### 8.4 When to use each

Use reflection for genuinely important or error-prone tasks. Skip it for simple low-stakes tasks where the extra cost is not justified.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reflection catches errors and weaknesses a single-pass answer might have missed.
- It is a general-purpose technique applicable to a wide range of different tasks.

### 9.2 Drawbacks

- It adds at least one extra call so cost and latency rise to roughly two to three times a single pass.
- Intrinsic reflection is unreliable on reasoning tasks. A 2023 Google DeepMind study found that models asked to recheck their own answers with no outside feedback often did not improve and sometimes changed correct answers to wrong ones.
- A model can "review" its own answer and approve it without catching a real flaw.

### 9.3 Trade-offs

Reflection trades higher cost for improved reliability. The trade is clearly worth it when the review has outside evidence or a precise checklist and when errors are costly. It is often not worth it for open ended reasoning where the model has nothing new to check against.

### 9.4 Common mistakes

- Applying reflection to every request regardless of stakes adding unnecessary cost across the board.
- Asking for a vague review without specific criteria reducing how effectively the model actually catches problems.
- Always running the revision call even when the review found nothing which can make a good answer worse.
- Trusting a self review for facts that a simple program or lookup could verify.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice applies reflection selectively to genuinely high-value or error-prone tasks where the extra cost is clearly justified.

### 10.2 Optimization techniques

Give the review step specific things to check for like accuracy completeness or edge cases rather than a generic request to review.

### 10.3 Performance recommendations

Measure how often reflection changes the final answer and whether the changes are improvements. Compare accuracy with and without reflection on a fixed test set. A low change rate or no accuracy gain means the step is not paying for itself on that task.

---

## 11. Real Company Usage

### Google DeepMind

The 2023 paper "Large Language Models Cannot Self-Correct Reasoning Yet" from Google DeepMind and the University of Illinois tested intrinsic self correction on reasoning benchmarks. It found that without outside feedback the models often failed to improve and sometimes got worse. It is the main evidence for grounding your reflection step.

### OpenAI

OpenAI's reasoning models starting with o1 are trained to think before answering. OpenAI described the o1 models as learning to recognise and correct their own mistakes inside that hidden reasoning. With such models an extra prompt level reflection step often adds less than it does with older chat models so test before adding it.

### Self-Refine research

Self-Refine (Madaan et al. 2023) used one model to write a draft then give feedback on it then refine it in a loop. It reported gains on tasks such as dialogue responses and code readability and sentiment rewriting where quality is judged as a whole rather than by one correct number.

### Reflexion research

Reflexion (Shinn et al. 2023) had agents write a short verbal reflection after a failed attempt and keep it in memory for the next attempt. The failure signal came from the environment such as unit test results for coding tasks. It is a well known example of grounded reflection in agents.

### LangChain

LangChain has published tutorials on reflection agents built with LangGraph including a basic generate and reflect loop and a Reflexion style agent. They are a practical starting point once you reach the LangGraph lessons.

### Coding assistants

Coding assistants commonly run code or tests and feed the errors back to the model for another attempt. This is reflection with an outside signal and it is the most reliable form of the pattern.

### 11.7 Production architecture

A typical production architecture applies a reflection step only to important or error prone outputs and feeds it whatever evidence is available. It tracks the change rate and the accuracy gain so the step can be removed if it stops helping.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small three step tool that solves bill calculation tasks with a draft then a review then a revision. Then add a Python calculator check and compare how often each version gets the right total.

### 12.2 Step-by-step implementation

1. Write 20 bill calculation tasks with known correct totals.
2. Run the draft prompt alone and record its accuracy.
3. Add the review and revise prompts and record the new accuracy and how many answers changed.
4. Add the computed total from Python into the review prompt as evidence and record the accuracy again.
5. Compare the three numbers and the token cost of each version.

### 12.3 Production-ready approach

A production-ready approach applies reflection selectively to high-value tasks gives the review step specific criteria and logs both initial and revised answers.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a reflection step that simply restates the original answer without genuinely reviewing it for errors. Another is a revision that "fixes" a correct draft because the review prompt pushed the model to find something wrong. Allow and expect the answer VERDICT: OK.

### 13.2 Debugging techniques

When reflection does not seem to improve results check whether the review prompt gives specific enough criteria to actually catch problems.

### 13.3 Monitoring

Monitor how often reflection actually changes the final answer using this rate as a signal of whether the step is adding real value.

### 13.4 Logging

Log both the initial and revised answers together making it easy to review exactly what reflection improved.

### 13.5 Security

Be aware that a reflection step processing sensitive content doubles the exposure of that content to the model and any logging involved.

### 13.6 Cost optimization

Run the revision call only when the review asks for it and consider a cheaper model for the review. Apply reflection only where its accuracy benefit clearly outweighs the extra calls.

---

## 14. Summary

### 14.1 Key takeaways

- Reflection prompting has a model generate an initial answer then review it and revise it when the review finds problems.
- It works best with a specific checklist and outside evidence such as tests or source text.
- Intrinsic self review without outside feedback is unreliable on reasoning tasks.
- It costs extra calls so apply it selectively to important or error prone tasks.

### 14.2 Important points to remember

- Give the review step specific criteria rather than a vague request.
- Measure how often reflection actually changes the final answer.
- The next lesson covers self-critique prompting a more structured criteria-driven review process.

### 14.3 Quick revision

Reflection prompting has a model draft an answer then review it against clear criteria then revise it only if needed. It catches errors a single pass might miss especially when the review sees outside evidence. The next lesson covers self-critique prompting a more structured criteria-driven review process.

