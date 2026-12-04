# Least-to-Most Prompting

*AI Engineer › Prompting & APIs › Advanced Prompting Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/least-to-most-prompting

The previous lesson covered step-by-step prompting. This lesson covers least-to-most prompting a technique for genuinely hard problems: breaking them into a sequence of easier sub-problems solving each in order and building up to the full answer.

![A hard problem attempted directly compared with being broken into easier sub-problems first resulting in each sub-problem solved and building to the full answer](../images/least-to-most-prompting/1785880233967-687837803.png)

*This is exactly what least-to-most prompting does: breaking a hard problem into easier pieces first then building up to the full solution.*

---

## 1. Introduction

### 1.1 What is it?

Least-to-most prompting means breaking a hard problem into a sequence of simpler sub-problems and solving them in order from easiest to hardest. Every answer is kept and passed into the next step so the last step can solve the original question with all the earlier answers in view. It was introduced in the 2022 paper "Least-to-Most Prompting Enables Complex Reasoning in Large Language Models" by Zhou and colleagues at Google.

### 1.2 Why does it exist?

Least-to-most prompting exists because some problems are genuinely too hard to solve well in one attempt even with chain of thought but become manageable once broken into a sequence of easier steps.

### 1.3 Why should you learn it?

This technique extends what chain of thought alone can handle useful specifically for problems that remain difficult even with basic step-by-step reasoning.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student struggling with a hard math problem often makes progress by first solving a simpler related version of the problem then using that understanding to tackle the harder original. Least-to-most prompting has a model do the same.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's complex data transformation task kept failing even with chain of thought prompting. Breaking it into a sequence of simpler transformation steps each building on the last finally produced correct results.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Chain of thought covered earlier in this module reasons through a problem as given. Least-to-most prompting goes a step further restructuring the problem itself into easier pieces before reasoning even begins.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Least-to-most | Solving a sequence of increasingly harder sub-problems building to a full solution |
| Decomposition | Breaking a hard problem into smaller more manageable sub-problems |
| Sub-problem | A smaller easier piece of a larger harder problem |

### 3.2 Fundamental principles

Chain of thought reasons through the problem as given in one pass. Least-to-most first breaks the problem down and then solves the pieces in separate steps where each step can use all earlier answers.

![Chain of thought reasoning through the problem as given compared with least-to-most breaking the problem down before reasoning at all](../images/least-to-most-prompting/1785880235918-238007283.png)

*This comparison shows exactly what least-to-most adds over plain chain of thought: restructuring the problem itself before tackling it.*

### 3.3 Important components

- Problem decomposition breaking a hard problem into a sequence of easier sub-problems.
- Ordered solving tackling sub-problems from easiest to hardest.
- Combination assembling sub-answers into the full final solution.

### 3.4 The two stages

Least-to-most uses two separate kinds of prompt.

| Stage | Prompt contains | Model returns |
|---|---|---|
| 1. Decomposition | A few examples of breaking a question into sub-questions then the new question | A list of simpler sub-questions |
| 2. Sequential solving | The original question plus every sub-question and answer solved so far then the next sub-question | The answer to that one sub-question |

The last sub-question in stage 2 is always the original question. By then the context already holds the answers it depends on so the hard question has turned into an easy final step.

### 3.5 Why it beats chain of thought on harder problems

Chain of thought examples show how to solve problems of the same size as the examples. When the test problem is longer or harder than any example chain of thought often breaks down. The paper calls the fix easy to hard generalisation. On the SCAN benchmark which turns commands like "jump around left twice" into action sequences least-to-most reached about 99 percent accuracy with only 14 examples while chain of thought stayed near 16 percent. The gain came from solving long commands as a chain of short ones the model already handled well.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify a hard problem with easier sub-parts.
> - Break it into a sequence of simpler sub-problems.
> - Solve each sub-problem in order easiest first.
> - Combine sub-answers into the full solution.

### 4.2 Internal processing

In stage 1 the model reads a few examples of decomposition and writes out the sub-questions for the new problem. In stage 2 your program loops over those sub-questions. For each one it builds a prompt containing the original question every earlier sub-question with its answer and the current sub-question. The model only has to answer one small question at a time and the answers it needs are already written in its context. This is different from plan and solve where the plan and the solution come out in one response.

![Identifying a hard problem with easier sub-parts breaking it into simpler sub-problems solving each in order easiest first combining sub-answers into the full solution](../images/least-to-most-prompting/1785880237744-665986317.png)

*This flow is exactly the practical process behind least-to-most prompting turning an overwhelming problem into a manageable sequence.*

### 4.3 Data flow

Least-to-most helps most for problems that feel overwhelming as a whole problems with a clear easy-to-hard structure and tasks where chain of thought alone still struggles. The data flow is question to decomposer to a list of sub-questions. Then a loop sends a growing list of question and answer pairs to the solver. The final answer is the solver's reply to the original question at the end of that list.

![Tasks where least-to-most helps most including problems that feel overwhelming as a whole problems with a clear easy-to-hard structure and tasks where chain of thought alone still struggles](../images/least-to-most-prompting/1785880239550-217915252.png)

*Recognizing these situations is exactly what tells you when a problem needs this deeper level of decomposition.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application facing a genuinely hard problem decomposes it into easier sub-problems first. Each sub-problem gets solved in increasing difficulty and the sub-answers get combined into a complete well-supported solution.

![An application facing a genuinely hard problem problem decomposed into easier sub-problems first each sub-problem solved in increasing difficulty sub-answers combined into a complete solution](../images/least-to-most-prompting/1785880241227-398840664.png)

*This end-to-end view is exactly how least-to-most prompting tackles a problem too hard to solve well in one direct attempt.*

### 5.2 Component interaction

- The next lesson covers skeleton of thoughts drafting a full outline before filling in the details.
- This connects directly to chain of thought covered earlier in this module as the deeper technique for problems chain of thought alone cannot fully handle.
- It also connects to plan and solve prompting covered earlier in this module sharing the idea of structuring a problem before tackling it directly.

### 5.3 Scalability considerations

Least-to-most prompting adds cost from solving multiple sub-problems so it should be reserved for problems genuinely hard enough to need this level of decomposition.

### 5.4 Where it fits in production

Production systems apply least-to-most selectively to their hardest most reasoning-intensive tasks where simpler techniques have already proven insufficient.

---

## 6. Examples

### 6.1 Beginner example

The slide problem from the paper. "Amy climbs a slide in 4 minutes and slides down in 1 minute. The slide closes in 15 minutes. How many times can she slide?" Stage 1 gives the sub-question "How long does each trip take?" Stage 2 answers it as 5 minutes and then answers the original question as 15 / 5 = 3 times.

### 6.2 Intermediate example

Answering "Which of our three warehouses had the highest return rate last quarter?" by first asking "How many orders did each warehouse ship?" then "How many returns did each warehouse get?" and only then comparing the rates. Each sub-answer can be checked against the data before the final comparison.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A complex compliance analysis tool decomposes a hard regulatory question into a sequence of simpler sub-questions solving each before combining them into a final well-supported compliance assessment.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below follows both stages on the slide problem. It builds the decomposition prompt and then solves the sub-questions in order while keeping every earlier question and answer in the prompt. A scripted solver stands in for the model. Its assert confirms that the answer to the first sub-question really is present in the prompt for the final step.

```python
DECOMPOSE_EXAMPLE = """Q: Elsa has 5 apples. Anna has 2 more apples than Elsa. How many apples do they have together?
To solve "How many apples do they have together?", we need to first solve: "How many apples does Anna have?"
"""


def build_decompose_prompt(question):
    return f"{DECOMPOSE_EXAMPLE}\nQ: {question}\n"


def build_solve_prompt(question, solved):
    lines = [question, ""]
    for sub_q, sub_a in solved:
        lines.append(f"Q: {sub_q}")
        lines.append(f"A: {sub_a}")
    return "\n".join(lines)


def least_to_most(question, sub_questions, solver):
    solved = []
    for sub_q in sub_questions + [question]:
        prompt = build_solve_prompt(question, solved) + f"\nQ: {sub_q}\nA:"
        answer = solver(prompt, sub_q)
        solved.append((sub_q, answer))
    return solved


SCRIPTED_ANSWERS = {
    "How long does each trip take?":
        "It takes Amy 4 minutes to climb and 1 minute to slide down. 4 + 1 = 5. So each trip takes 5 minutes.",
}


def fake_solver(prompt, sub_q):
    if sub_q in SCRIPTED_ANSWERS:
        return SCRIPTED_ANSWERS[sub_q]
    assert "each trip takes 5 minutes" in prompt
    return "The slide closes in 15 minutes. Each trip takes 5 minutes. 15 / 5 = 3. So Amy can slide 3 times."


if __name__ == "__main__":
    question = (
        "Amy climbs to the top of a slide in 4 minutes. It takes her 1 minute to slide down. "
        "The slide closes in 15 minutes. How many times can she slide before it closes?"
    )
    print("--- stage 1: decomposition prompt ---")
    print(build_decompose_prompt(question))
    sub_questions = ["How long does each trip take?"]

    print("--- stage 2: solving in order ---")
    for sub_q, answer in least_to_most(question, sub_questions, fake_solver):
        print(f"Q: {sub_q}")
        print(f"A: {answer}")

```

Running it prints the following output.

```text
--- stage 1: decomposition prompt ---
Q: Elsa has 5 apples. Anna has 2 more apples than Elsa. How many apples do they have together?
To solve "How many apples do they have together?", we need to first solve: "How many apples does Anna have?"

Q: Amy climbs to the top of a slide in 4 minutes. It takes her 1 minute to slide down. The slide closes in 15 minutes. How many times can she slide before it closes?

--- stage 2: solving in order ---
Q: How long does each trip take?
A: It takes Amy 4 minutes to climb and 1 minute to slide down. 4 + 1 = 5. So each trip takes 5 minutes.
Q: Amy climbs to the top of a slide in 4 minutes. It takes her 1 minute to slide down. The slide closes in 15 minutes. How many times can she slide before it closes?
A: The slide closes in 15 minutes. Each trip takes 5 minutes. 15 / 5 = 3. So Amy can slide 3 times.
```

### 7.2 Code explanation

- build_decompose_prompt puts one worked decomposition example before the new question. A real model would reply with the sub-question list.
- build_solve_prompt writes the original question followed by every solved pair. This accumulated context is the heart of least-to-most.
- least_to_most loops over the sub-questions and then the original question itself and appends each new answer to solved.
- fake_solver answers from a script. In a real system it would be one model call per sub-question.
- The final answer of 3 slides is reached only because the 5 minute trip time from the first step is already in the prompt.

### 7.3 Best coding practices

- Keep every earlier question and answer pair in context and not just the latest answer since later steps may need any of them.
- Make the original question the last sub-question so the final call answers exactly what the user asked.
- Check the decomposition before solving. A missing or wrongly ordered sub-question cannot be fixed by later steps.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain runnables or a plain Python loop for chaining a decomposition call into a sequence of solving calls.
- promptfoo or a labelled test set for measuring whether decomposition actually beats a chain of thought baseline on your task.

### 8.2 Frameworks

DSPy lets you write the decomposer and the solver as two modules with their own signatures which makes the two stages easy to test separately.

### 8.3 Tools

Prompt playgrounds let you compare a direct attempt against a least-to-most decomposed version for the same hard problem.

### 8.4 When to use each

Use least-to-most for problems where chain of thought alone still struggles. Use simpler techniques for problems that are already solved well without this extra decomposition.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Least-to-most can solve genuinely hard problems that chain of thought alone gets wrong.
- The sequence of sub-answers provides a transparent reviewable path to the final solution.

### 9.2 Drawbacks

- It costs more than a single-pass approach since multiple sub-problems must be solved.
- Decomposing a problem well is itself a non-trivial skill and a poor decomposition can hurt rather than help.

### 9.3 Trade-offs

Least-to-most trades higher cost and setup effort for the ability to solve genuinely difficult multi-part problems more reliably.

### 9.4 Common mistakes

- Applying least-to-most to problems already handled well by simple chain of thought adding unnecessary cost.
- Poorly ordering sub-problems so later steps do not actually build usefully on earlier ones.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice reserves least-to-most decomposition for genuinely hard problems where simpler reasoning techniques have already proven insufficient.

### 10.2 Optimization techniques

Design the sub-problem sequence carefully testing that each step genuinely builds on and simplifies the next.

### 10.3 Performance recommendations

Measure accuracy gains from least-to-most against a plain chain of thought baseline confirming the extra cost is genuinely justified.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers Zhou and colleagues introduced least-to-most prompting in 2022 and showed large gains over chain of thought on SCAN symbolic tasks and math word problems.

### 11.2 OpenAI

The paper's experiments ran on OpenAI's GPT-3.5 series models such as code-davinci-002 through the API which shows the technique needs no special model access.

### 11.3 Meta

Question decomposition is widely used in retrieval systems where a complex question is split into simpler search queries before an answer is written. Many open source RAG frameworks offer a query decomposition step for this.

### 11.4 Research follow ups

Later methods such as decomposed prompting and self-ask build on the same idea of answering simpler follow up questions before the main question.

### 11.5 Amazon

On platforms such as Amazon Bedrock least-to-most is built in application code as a decomposition call followed by a loop of solving calls.

### 11.6 Microsoft

The same applies on Microsoft Azure OpenAI where the two stages are ordinary chat calls chained together by your code.

### 11.7 Production architecture

A typical production architecture reserves least-to-most decomposition for its hardest reasoning tasks given the added cost of solving multiple sub-problems.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small least-to-most solver that breaks a hard multi-part calculation into a sequence of simpler sub-calculations.

### 12.2 Step-by-step implementation

1. Pick a hard multi-part calculation problem.
2. Break it into a sequence of simpler sub-calculations.
3. Solve each sub-calculation passing results forward as context.
4. Combine sub-answers into the final result.

### 12.3 Production-ready approach

A production-ready approach reserves least-to-most for genuinely hard problems designs sub-problem sequences carefully and measures accuracy gains against simpler baselines.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a poorly ordered sub-problem sequence where a later step does not actually have the context it needs from earlier steps.

### 13.2 Debugging techniques

When the final answer is wrong despite correct-looking sub-answers check whether every earlier question and answer pair was actually included in the final prompt. A common slip is passing only the latest answer forward.

### 13.3 Monitoring

Monitor accuracy on hard problems using least-to-most against a simpler baseline confirming the extra cost continues to be justified.

### 13.4 Logging

Log every sub-problem and its answer making the full decomposition trail available for review when something goes wrong.

### 13.5 Security

Review the sub-problem decomposition for tasks involving sensitive data since intermediate steps may expose more detail than the final answer alone.

### 13.6 Cost optimization

Apply least-to-most only to problems genuinely hard enough to need it since the added cost scales with the number of sub-problems solved.

---

## 14. Summary

### 14.1 Key takeaways

- Least-to-most prompting breaks a hard problem into a sequence of easier sub-problems solved in order.
- It extends what plain chain of thought can handle useful for genuinely difficult multi-part problems.
- The extra cost of solving multiple sub-problems should be justified by measurable accuracy gains.

### 14.2 Important points to remember

- Order sub-problems genuinely from easiest to hardest.
- Carry forward relevant context between sub-problem steps.
- The next lesson covers skeleton of thoughts drafting a full outline before filling in the details.

### 14.3 Quick revision

Least-to-most prompting breaks a hard problem into a sequence of easier sub-problems solving them in order and combining results into a full solution. The next lesson covers skeleton of thoughts drafting a full outline before filling in the details.

