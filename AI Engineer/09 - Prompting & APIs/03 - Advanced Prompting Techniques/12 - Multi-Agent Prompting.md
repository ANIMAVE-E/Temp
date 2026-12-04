# Multi-Agent Prompting

*AI Engineer › Prompting & APIs › Advanced Prompting Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/multi-agent-prompting

The previous lesson covered iterative prompting where one prompt keeps refining an answer across rounds. This final lesson of the Advanced Prompting Techniques module covers multi-agent prompting. Here the task is split across several model roles such as a writer and a critic. Each role has its own instructions and its own conversation and the roles pass work to each other.

![A writer role and a critic role both contributing to a shared task resulting in a combined result from both roles collaborating](../images/multi-agent-prompting/1785880771464-771701309.png)

*This is exactly what multi-agent prompting does: assigning distinct roles like a writer and a critic that collaborate together on one shared task.*

---

## 1. Introduction

### 1.1 What is it?

Multi-agent prompting means solving a task with several separate model calls that each play a defined role. Each role (often called an agent) gets its own system prompt that describes its job and its own message history. A coordinator which is usually plain code decides which role runs next and what each role receives. The roles can all use the same underlying model. What makes them different agents is their instructions and the information they see.

### 1.2 Why does it exist?

One prompt that must write and fact check and polish at the same time tends to do each job half well. It also grades its own work with the same context that produced it. Separate roles fix both problems. Each prompt is short and focused on one job. A critic that sees only the facts and the draft (not the writer's reasoning) is a more independent reviewer than the writer checking itself.

### 1.3 Why should you learn it?

This lesson closes out the Advanced Prompting Techniques module. It is also the foundation for the AI Agents and Tool Calling part of the course later on where agents also call tools and frameworks such as LangGraph and CrewAI manage the coordination. Understanding the plain prompt version first makes those frameworks much easier to follow.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A writer and an editor working together on a piece each focused on their own distinct responsibility typically produce a better result than one person trying to write and edit simultaneously. Multi-agent prompting brings that same division of labor to a model.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's single prompt product description generator kept adding claims that were not in the product data such as "cooks 50 percent faster". Asking the same prompt to "only use the facts" helped a little. Splitting the job into a writer role and a separate critic role that compared every claim with the facts and sent problems back to the writer removed almost all invented claims.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Reflection self-critique and iterative prompting all covered earlier in this module use one model reviewing its own work. Multi-agent prompting extends this by giving different roles genuinely distinct responsibilities and perspectives.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Multi-agent prompting | Structuring a task around several distinct collaborating model roles |
| Agent role | A specific responsibility given to one model call through its own system prompt |
| Coordinator (orchestrator) | The code or model that decides which role runs next and what it receives |
| Handoff | Passing output from one role to another as part of the collaboration |
| Debate | A pattern where several roles answer independently and then critique each other before a final answer |

### 3.2 Fundamental principles

A single role has one perspective handle the entire task. Multi-agent prompting gives several roles each a different part. Three principles matter. Each role should have one clear job and a clear output format so the next role can use it. Each role should see only the information it needs which keeps prompts short and reviews independent. And the coordinator needs a stop rule such as the critic replying APPROVED or a round limit so roles cannot pass work back and forth forever.

![A single role having one perspective handle the entire task compared with multi-agent having several distinct roles each handle a different part](../images/multi-agent-prompting/1785880773567-521534857.png)

*This comparison shows exactly what multi-agent prompting adds over a single role handling everything: distinct specialized perspectives working together.*

### 3.3 Important components

- Distinct roles each with a clear separate responsibility and its own system prompt.
- A coordinator that runs the roles in order and decides when to stop.
- Handoff messages that carry exactly what the next role needs.
- A combination step assembling each role's contribution into a final result.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define distinct roles for the task.
> - Assign each role its own responsibility.
> - Roles exchange outputs as needed.
> - The final result combines every role's contribution.

### 4.2 Internal processing

Each role call is an ordinary model call with a role specific system prompt and a user message built by the coordinator. For a writer and critic setup the coordinator sends the facts to the writer. It then sends the facts and the draft to the critic. If the critic approves the draft is returned. Otherwise the coordinator sends the facts and the draft and the critic's problems back to the writer and repeats up to a round limit. The roles never talk directly. All communication goes through the coordinator which makes it easy to log and control.

![Defining distinct roles for the task assigning each role its own responsibility roles exchanging outputs as needed final result combining every role's contribution](../images/multi-agent-prompting/1785880775807-467040684.png)

*This flow is exactly the collaborative process behind multi-agent prompting dividing a task across specialized roles working together.*

### 4.3 Data flow

Common roles used in multi-agent prompting include a generator producing an initial draft and a critic reviewing that draft and a coordinator managing the overall flow. Other common patterns are a pipeline (researcher then writer then editor) and a debate (several roles answer then argue then a judge decides).

![Common roles used in multi-agent prompting including a generator producing an initial draft a critic reviewing that draft and a coordinator managing the overall flow](../images/multi-agent-prompting/1785880777635-459943358.png)

*Recognizing these common roles is exactly what helps design a well-structured multi-agent prompting setup for a given task.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application handling a task suited to multiple perspectives uses separate prompts for each distinct role. Roles exchange outputs as needed and a final result gets assembled from all collaborating roles.

![An application handling a task suited to multiple perspectives separate prompts for each distinct role roles exchanging outputs as needed final result assembled from all collaborating roles](../images/multi-agent-prompting/1785880779327-809716678.png)

*This end-to-end view is exactly the foundation that agent frameworks covered later in this course build into full multi-agent systems.*

### 5.2 Component interaction

- The next module covers Structured Outputs starting with JSON generation.
- This connects directly to role prompting covered in an earlier module as the basis for defining each distinct agent's perspective.
- It also connects to multi-agent systems and CrewAI covered later in this category as full frameworks built around this same collaborative pattern.

### 5.3 Scalability considerations

Every role call is a separate model request and handoffs repeat context so tokens grow quickly. Anthropic reported that its multi-agent research system used roughly 15 times more tokens than a normal chat. Roles that do not depend on each other (for example three researchers on three sub topics) can run in parallel to save time. Roles that depend on each other must run in sequence.

### 5.4 Where it fits in production

Production systems apply multi-agent prompting to tasks genuinely benefiting from distinct perspectives like content generation with separate writing and review roles.

---

## 6. Examples

### 6.1 Beginner example

Use a writer role to draft a product description from a list of facts and a critic role that replies APPROVED or lists every claim not supported by the facts. Loop until approved or three rounds pass. Section 7 builds exactly this.

### 6.2 Intermediate example

Use a researcher role that turns a long document into bullet point facts and a writer role that turns those facts into a polished summary for a manager. Because the writer sees only the extracted facts it cannot copy irrelevant details from the document and its prompt stays short.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A content pipeline uses a generator role to draft articles then a fact checker role that compares each claim with the source notes and finally an editor role that fixes tone and length. Each role has its own prompt and the coordinator logs every handoff so editors can see which role introduced or removed a sentence.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below runs a writer and a critic with a coordinator loop. Each role has its own system prompt. A scripted fake model makes it run without an API key: the writer's first draft invents a claim and misses facts and the critic sends it back and the second draft is approved.

```python
ROLES = {
    "writer": "You are a product copywriter for an Indian shopping site. Write one short product description using only the given facts.",
    "critic": (
        "You are a strict reviewer. Check the description against the facts. "
        "If it is accurate and specific reply exactly APPROVED. "
        "Otherwise reply with one line per problem starting with '- '."
    ),
}

FACTS = "5 litre stainless steel pressure cooker. Works on gas and induction. 5 year warranty. Price Rs 2499."

SCRIPTED = {
    ("writer", 1): "This pressure cooker cooks food significantly faster and is great for every kitchen.",
    ("critic", 1): "- 'significantly faster' is not in the facts\n- missing size and induction support and warranty",
    ("writer", 2): "A 5 litre stainless steel pressure cooker that works on both gas and induction stoves and comes with a 5 year warranty.",
    ("critic", 2): "APPROVED",
}


class FakeModel:
    def __init__(self):
        self.calls = {"writer": 0, "critic": 0}

    def __call__(self, role: str, system: str, user: str) -> str:
        self.calls[role] += 1
        return SCRIPTED[(role, self.calls[role])]


def run_agent(model, role: str, user: str) -> str:
    return model(role, ROLES[role], user)


def coordinator(model, max_rounds: int = 3) -> str:
    draft = run_agent(model, "writer", f"Facts: {FACTS}")
    for round_number in range(1, max_rounds + 1):
        review = run_agent(model, "critic", f"Facts: {FACTS}\nDescription: {draft}")
        print(f"Round {round_number} writer: {draft}")
        print(f"Round {round_number} critic: {review}")
        if review.strip() == "APPROVED":
            return draft
        draft = run_agent(model, "writer", f"Facts: {FACTS}\nPrevious description: {draft}\nFix these problems:\n{review}")
    return draft


if __name__ == "__main__":
    final = coordinator(FakeModel())
    print("Final:", final)
```

Expected output:

```text
Round 1 writer: This pressure cooker cooks food significantly faster and is great for every kitchen.
Round 1 critic: - 'significantly faster' is not in the facts
- missing size and induction support and warranty
Round 2 writer: A 5 litre stainless steel pressure cooker that works on both gas and induction stoves and comes with a 5 year warranty.
Round 2 critic: APPROVED
Final: A 5 litre stainless steel pressure cooker that works on both gas and induction stoves and comes with a 5 year warranty.
```

To use a real model add this function and call coordinator(openai_model). The role's system prompt goes in the instructions parameter of the Responses API and the handoff message goes in input. The same model plays both roles. It needs the OPENAI_API_KEY environment variable.

```python
from openai import OpenAI

client = OpenAI()


def openai_model(role: str, system: str, user: str) -> str:
    response = client.responses.create(model="gpt-5-mini", instructions=system, input=user)
    return response.output_text
```

### 7.2 Code explanation

- ROLES holds one system prompt per role. The critic's prompt fixes its output format (APPROVED or a list of problems) so the coordinator can read it.
- FakeModel returns scripted replies per role and per call. Any function with the signature (role, system, user) can replace it.
- run_agent makes one role call with that role's system prompt.
- coordinator is plain code. It sends facts to the writer and the draft to the critic and loops until the critic approves or max_rounds is reached.
- The critic never sees the writer's instructions. It judges only the facts and the draft which keeps its review independent.

### 7.3 Best coding practices

- Give each role a clearly separate well defined responsibility avoiding overlap that causes confusion.
- Fix the output format of each role so the next step can parse it.
- Keep the coordinator in code with a round limit unless you truly need a model to decide the order.
- Log each role's input and output so you can see exactly how the collaboration produced the final result.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- CrewAI and AutoGen covered later in this category are frameworks built for multi-agent collaboration with roles and conversations between agents.
- LangGraph covered later in this category models roles as nodes and handoffs as edges in a graph.
- The OpenAI Agents SDK provides agents with instructions and handoffs between them.

### 8.2 Frameworks

Semantic Kernel covered later in this category also supports structuring tasks around multiple collaborating roles.

### 8.3 Tools

Prompt evaluation tools covered later in this category help measure whether a multi-agent setup actually outperforms a single-role approach.

### 8.4 When to use each

Use multi-agent prompting for tasks genuinely benefiting from distinct perspectives. Use a single role for simpler tasks where splitting responsibilities adds unnecessary complexity.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Distinct roles can each focus deeply on their own responsibility often producing better results than one role doing everything.
- The pattern scales naturally to more complex tasks by adding further specialized roles.

### 9.2 Drawbacks

- Cost multiplies with each additional role since every role involves its own model call.
- Coordinating handoffs between roles adds real implementation complexity.
- Errors can spread: a wrong fact from one role is trusted by the next. Research on failed multi-agent runs points to unclear role specifications and poor coordination as common causes.

### 9.3 Trade-offs

Multi-agent prompting trades meaningfully higher cost and complexity for the benefit of genuinely specialized collaborating perspectives on a task.

### 9.4 Common mistakes

- Using multiple roles for a simple task that a single role could handle just as well.
- Defining roles with overlapping or unclear responsibilities causing confusion in the collaboration.
- Letting roles hand work back and forth without a stop rule or round limit.
- Passing the entire history to every role instead of only what it needs.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice reserves multi-agent prompting for tasks genuinely complex enough to benefit from distinct specialized perspectives.

### 10.2 Optimization techniques

Keep the number of roles as small as the task genuinely requires since each additional role adds cost and coordination complexity.

### 10.3 Performance recommendations

Test a multi-agent setup against a single-role baseline for the same task confirming the added complexity actually produces better results.

---

## 11. Real Company Usage

### Anthropic

In 2025 Anthropic described its multi-agent research system in which a lead agent plans the research and starts several subagents that search in parallel. Anthropic reported that it beat a single agent setup on its internal research evaluation while using far more tokens.

### OpenAI

OpenAI's Agents SDK released in 2025 is built around agents with their own instructions and handoffs from one agent to another. It grew out of Swarm an earlier experimental library for the same idea.

### MIT and Google research

The 2023 paper "Improving Factuality and Reasoning in Language Models through Multiagent Debate" (Du et al. from MIT and Google Brain) had several model instances answer and then read and critique each other's answers over rounds. It reported better accuracy on maths and factual questions than a single model.

### ChatDev and MetaGPT

ChatDev and MetaGPT are open source research projects from 2023 that build software with role based agents such as a product manager and an architect and a programmer and a tester. Each role has its own prompt and hands documents to the next.

### Amazon

Amazon Bedrock Agents supports multi-agent collaboration where a supervisor agent splits a request and routes parts to specialist agents and then combines their answers.

### Microsoft

Microsoft Research created AutoGen an open source framework for applications where several agents converse to solve a task. Microsoft's Semantic Kernel also provides an agent framework with multi-agent orchestration.

### 11.7 Production architecture

A typical production architecture defines clear non-overlapping roles for a multi-agent task with a coordinator managing handoffs between them.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small two-role generator-critic collaboration tool that drafts content and reviews it for a specific quality issue.

### 12.2 Step-by-step implementation

1. Write a writer system prompt and a critic system prompt with a fixed output format.
2. Write a coordinator function that sends facts to the writer and the draft to the critic.
3. Loop until the critic replies APPROVED or a round limit is hit.
4. Run 10 products through a single prompt version and through the two role version.
5. Compare the number of unsupported claims and the token cost of both.

### 12.3 Production-ready approach

A production-ready approach defines clear non-overlapping roles tests against a single-role baseline and manages handoffs and cost carefully.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is overlapping role responsibilities where two roles end up duplicating or contradicting each other's work.

### 13.2 Debugging techniques

When a multi-agent collaboration produces inconsistent results review whether each role's responsibility is genuinely distinct and clearly defined.

### 13.3 Monitoring

Monitor cost and latency across all roles combined since a multi-agent setup can quickly become expensive if not carefully scoped.

### 13.4 Logging

Log each role's individual output and every handoff between roles making the full collaboration trail available for debugging.

### 13.5 Security

Review what information gets passed between roles especially if any role has different access permissions or trust levels.

### 13.6 Cost optimization

Keep the role count minimal and justified since cost scales directly with the number of model calls involved in the collaboration.

---

## 14. Summary

### 14.1 Key takeaways

- Multi-agent prompting splits a task across several roles that each have their own system prompt and context.
- A coordinator (usually code) runs the roles and decides when to stop.
- Separate roles give focused prompts and more independent reviews.
- It adds cost and complexity so test it against a single prompt baseline.

### 14.2 Important points to remember

- Define clear non-overlapping responsibilities for each role.
- Test against a single-role baseline to confirm the added complexity is worth it.
- The next module covers Structured Outputs starting with JSON generation.

### 14.3 Quick revision

Multi-agent prompting structures a task around several distinct collaborating model roles each with a clear responsibility working best on genuinely complex tasks. This completes the Advanced Prompting Techniques module. The next module covers Structured Outputs starting with JSON generation.

