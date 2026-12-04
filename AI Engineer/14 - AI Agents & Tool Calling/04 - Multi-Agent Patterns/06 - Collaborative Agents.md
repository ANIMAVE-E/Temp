# Collaborative Agents

*AI Engineer › AI Agents & Tool Calling › Multi-Agent Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/collaborative-agents

The previous lesson covered agent handoff transferring a task to a better-suited agent. This lesson closes out the Multi-Agent Patterns module with collaborative agents where several agents work on the same task together at the same time rather than passing it between each other.

![Several agents given the same broad task working on it together at the same time as collaborative agents resulting in combined contributions producing a better result than one agent alone](../images/collaborative-agents/1785917182880-148485424.png)

*This is exactly what collaborative agents do: working together on the same task at the same time combining their contributions into a better result.*

---

## 1. Introduction

### 1.1 What is it?

Collaborative agents work on the same shared task at the same time. Each agent contributes a part or a perspective and the contributions are combined into one better result. Nobody hands control to anybody else. The agents either work in parallel on the same input or take turns writing to a shared workspace that all of them can read.

### 1.2 Why does it exist?

Collaborative agents exist because some tasks genuinely benefit from several perspectives working at once. One LLM reviewing a contract tends to miss certain kinds of issues every time because the same prompt leads it down the same path. Three agents with different instructions such as legal risk numbers and tone look at the same text from different angles and together catch more. Running them in parallel also means the extra checks add little waiting time.

### 1.3 Why should you learn it?

This builds directly on agent handoff covered in the previous lesson and connects to the debate pattern covered in the next module exploring a related but distinct way multiple agents can work together.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Several editors reviewing the same document at once each catching different issues produces a better final result than any single reviewer working alone. Collaborative agents work on a task the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team found that a single agent reviewing a complex document missed different kinds of issues than another agent would have caught. Running several collaborative agents over the same document together caught far more.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Agent handoff covered in the previous lesson moves a task from one agent to another sequentially. Collaborative agents instead work on the same task simultaneously combining perspectives rather than passing control along.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Shared task | A goal given to multiple agents working on it together |
| Contribution | One agent's specific part or perspective toward the shared task |
| Shared workspace | A common store sometimes called a blackboard that every agent can read and add to |
| Aggregator | The step or agent that merges contributions into one result |
| Consensus | Agreement reached when agents' contributions conflict for example by voting or a judge |
| Combination step | Merging or reconciling every agent's contribution into one result |

### 3.2 Fundamental principles

Agent handoff covered previously has one agent pass the task to another. Collaborative agents instead have several agents work on the same task simultaneously. The value comes from diversity. If every agent uses the same model and almost the same prompt they tend to make the same mistakes and the extra cost buys little. Give each agent a clearly different role and where it helps a different model.

![Agent handoff covered previously having one agent pass the task to another compared with collaborative agents having several agents work on the same task simultaneously](../images/collaborative-agents/1785917185262-31007252.png)

*This comparison shows exactly what makes collaborative agents different from handoff: simultaneous shared work not sequential transfer.*

### 3.3 Important components

- A shared goal given to every participating agent at once.
- Individual contributions each agent's own part or perspective on the task.
- A combination step merging or reconciling those contributions into one result.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Give several agents a shared goal.
> - Each agent contributes its own part or perspective.
> - Contributions are combined or reconciled.
> - The combined result reflects every agent's contribution together.

### 4.2 Internal processing

There are two common ways to run this. In parallel contribution the application sends the same input to every agent at once with asyncio.gather or a framework fan out. It waits for all of them and passes the results to an aggregator. In a shared workspace the agents run in rounds. Each reads the current workspace adds what it can and the loop stops when the result is complete or a round limit is reached. In both cases the aggregator decides how to treat duplicates and conflicts.

![Giving several agents a shared goal each agent contributing its own part or perspective contributions being combined or reconciled combined result reflecting every agent contribution together](../images/collaborative-agents/1785917186980-261168884.png)

*This flow is exactly the practical process behind several agents collaborating on the same task at once.*

### 4.3 Data flow

Data flows from one input to many agents and back to one output. The input goes to every agent. Each agent returns structured findings rather than free text so they can be merged. The aggregator removes duplicates ranks findings and resolves conflicts and the final result goes to the user. The three common collaborative styles are parallel contribution where agents work independently at the same time shared workspace where agents read and build on each other's work and consensus building where agents reconcile differing views.

![Collaborative agent patterns including parallel contribution agents work independently at the same time shared workspace agents read and build on each other work and consensus building agents reconcile differing perspectives](../images/collaborative-agents/1785917188730-114700239.png)

*Recognizing these patterns together is exactly what a developer needs to design an effective collaborative agent system.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A task benefiting from multiple perspectives working together gives a shared goal to several agents at once. Agents contribute in parallel or through a shared workspace and their contributions are combined into one result reflecting every agent's input.

![A task benefiting from multiple perspectives working together shared goal given to several agents at once agents contributing in parallel or through a shared workspace contributions combined into one result reflecting every agent input](../images/collaborative-agents/1785917190943-250411764.png)

*This end-to-end view is exactly how collaborative agents fit into a real task benefiting from several perspectives working together.*

### 5.2 Component interaction

- This completes the Multi-Agent Patterns module. The next module covers Advanced Agent Patterns covering the router pattern and more.
- This builds directly on agent handoff covered in the previous lesson.
- It also connects to the debate pattern covered in the next module exploring a related but distinct way multiple agents can engage with the same task.

### 5.3 Scalability considerations

Running many agents in parallel multiplies cost by the number of agents even though waiting time barely grows. Provider rate limits also apply to all of them together. Keep the number of agents small usually two to five and reserve collaborative agents for tasks that clearly benefit from several perspectives.

### 5.4 Where it fits in production

Production systems use collaborative agents for tasks like thorough document review brainstorming and any work genuinely improved by combining multiple independent perspectives.

---

## 6. Examples

### 6.1 Beginner example

Two agents independently review the same short document and their feedback is combined. One looks only for factual claims without a source and the other only for tone.

### 6.2 Intermediate example

Several agents contribute different sections to a shared document. A researcher adds facts to a shared workspace. A writer turns them into a draft and an editor approves or sends it back. Each agent only acts when what it needs is already in the workspace.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A content review pipeline runs three collaborative agents over the same draft simultaneously one checking facts one checking tone and one checking structure combining all three sets of feedback into one thorough review.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a simplified illustration of collaborative agents contributing to a shared task. The agents return fixed text so you can see the shape.

```python
# A simplified illustration of collaborative agents

def fact_checker_agent(document):
    return "Fact check: all claims appear accurate."

def tone_checker_agent(document):
    return "Tone check: the tone is professional and clear."

def combine_contributions(contributions):
    return " | ".join(contributions)

if __name__ == "__main__":
    document = "Our product increased efficiency by 30 percent last quarter."
    contributions = [
        fact_checker_agent(document),
        tone_checker_agent(document),
    ]
    combined_result = combine_contributions(contributions)
    print(f"Combined review: {combined_result}")
```

Output:

```text
Combined review: Fact check: all claims appear accurate. | Tone check: the tone is professional and clear.
```

### 7.2 Code explanation

- fact_checker_agent and tone_checker_agent represent two agents contributing different perspectives on the same document.
- combine_contributions merges both perspectives into one combined result.
- Running this file prints the combined review reflecting both agents' independent contributions.
- Notice the weakness: the fact checker approves the 30 percent claim without checking anything. The next example makes each agent actually inspect the text.

### 7.3 Parallel reviewers with a real merge step

This version runs three reviewer agents at the same time with asyncio.gather. Each one inspects the draft and returns structured findings. The combine step flattens them and sorts by severity. The sleep calls stand in for model calls so all three finish in about 0.3 seconds instead of 0.9.

```python
import asyncio
import re


async def fact_checker(draft: str) -> list[dict]:
    await asyncio.sleep(0.3)
    issues = []
    for number in re.findall(r"\d+ percent", draft):
        if "source" not in draft.lower():
            issues.append({"agent": "facts", "severity": 2, "note": f"'{number}' has no source"})
    return issues


async def tone_checker(draft: str) -> list[dict]:
    await asyncio.sleep(0.3)
    hype = [w for w in ("revolutionary", "best ever", "guaranteed") if w in draft.lower()]
    return [{"agent": "tone", "severity": 1, "note": f"hype word '{w}'"} for w in hype]


async def structure_checker(draft: str) -> list[dict]:
    await asyncio.sleep(0.3)
    sentences = [s for s in draft.split(".") if s.strip()]
    if len(sentences) < 3:
        return [{"agent": "structure", "severity": 1, "note": "too short to stand alone"}]
    return []


def combine(results: list[list[dict]]) -> list[dict]:
    merged = [issue for agent_issues in results for issue in agent_issues]
    return sorted(merged, key=lambda issue: -issue["severity"])


async def review(draft: str) -> None:
    results = await asyncio.gather(fact_checker(draft), tone_checker(draft), structure_checker(draft))
    for issue in combine(results):
        print(f"[{issue['agent']}] severity {issue['severity']}: {issue['note']}")


draft = "Our revolutionary app cut delivery time by 30 percent. Customers love it."
asyncio.run(review(draft))

```

Output:

```text
[facts] severity 2: '30 percent' has no source
[tone] severity 1: hype word 'revolutionary'
[structure] severity 1: too short to stand alone
```

### 7.4 A shared workspace

Here three agents collaborate through a shared board instead of in parallel. They run in rounds and each one acts only when the board has what it needs. The order in the list does not matter because the board decides who can act. The loop stops when the editor approves or when nothing changes.

```python
def researcher(board: dict) -> None:
    if "facts" not in board:
        board["facts"] = ["Mandla is in Madhya Pradesh", "Kanha National Park is nearby"]


def writer(board: dict) -> None:
    if "facts" in board and "draft" not in board:
        board["draft"] = "Visit Mandla in Madhya Pradesh. " + board["facts"][1] + "."


def editor(board: dict) -> None:
    if "draft" in board and not board.get("approved"):
        board["approved"] = board["draft"].endswith(".") and len(board["draft"]) < 120


board: dict = {}
agents = [editor, writer, researcher]
for round_number in range(1, 5):
    before = dict(board)
    for agent in agents:
        agent(board)
    print(f"round {round_number}: {sorted(board)}")
    if board == before or board.get("approved"):
        break
print(board["draft"])

```

Output:

```text
round 1: ['facts']
round 2: ['draft', 'facts']
round 3: ['approved', 'draft', 'facts']
Visit Mandla in Madhya Pradesh. Kanha National Park is nearby.
```

### 7.5 Best coding practices

- Give each collaborating agent a distinct non-overlapping perspective maximizing the value of combining their contributions.
- Design a clear combination step since simply concatenating contributions isn't always the best way to merge them.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Multi-agent frameworks like CrewAI and AutoGen covered in the Prompting & APIs category supporting collaborative agent patterns.
- Python's asyncio for running agent calls in parallel with asyncio.gather.
- LangGraph where one node can fan out to several parallel nodes and their outputs are merged into shared state with a reducer.

### 8.2 Frameworks

AutoGen covered in the Prompting & APIs category supports group chat teams where every agent sees the same message thread and adds to it in turn which is the shared workspace style. LangGraph suits the parallel contribution style because parallel branches and the merge step are explicit in the graph.

### 8.3 Tools

A shared workspace can be as simple as a Python dict in one process or a Redis hash or database row when agents run as separate services. Tracing tools such as LangSmith or Langfuse show each agent's contribution side by side which helps when the merged result looks wrong.

### 8.4 When to use each

Use parallel contribution when the agents can work independently on the same input such as several reviewers. Use a shared workspace when later agents need earlier agents' output. Use a single agent or a sequential handoff when one perspective is enough.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Collaborative agents combine multiple perspectives often catching more than a single agent would alone.
- Running contributions in parallel can be faster than a purely sequential approach.

### 9.2 Drawbacks

- Running several agents on the same task increases overall cost.
- Combining or reconciling differing contributions can itself be a non-trivial design challenge.

### 9.3 Trade-offs

Collaborative agents trade added cost and combination complexity for genuinely richer multi-perspective results on tasks that benefit from it.

### 9.4 Common mistakes

- Using collaborative agents for a simple task that a single agent would have handled just as well.
- Not designing a clear combination step leaving contributions poorly merged or reconciled.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice reserves collaborative agents for tasks genuinely benefiting from multiple perspectives and designs a clear deliberate combination step.

### 10.2 Optimization techniques

Run independent agent contributions in parallel rather than sequentially. Ask every agent for the same structured output format such as a list of findings with a severity so the aggregator can merge them with plain code instead of another LLM call.

### 10.3 Performance recommendations

Test the combination step against a range of realistic contributions confirming it genuinely produces a better result than any single perspective alone.

---

## 11. Real Company Usage

### 11.1 Microsoft

Microsoft's open source AutoGen framework has group chat teams such as RoundRobinGroupChat where several agents share one conversation thread and build on each other's messages.

### 11.2 Together AI

Together AI published the Mixture-of-Agents method in 2024. Several open models answer the same prompt in parallel and an aggregator model combines their answers. The paper reports that this beat single models on benchmarks such as AlpacaEval 2.0.

### 11.3 Google

Google Research described an AI co-scientist in 2025 built on Gemini. Agents for generating reflecting on ranking and evolving research ideas work on the same scientific goal and improve each other's hypotheses.

### 11.4 Anthropic

Anthropic's engineering blog on its multi-agent Research feature explains that subagents search different angles of the same question in parallel. The combined findings covered far more ground than a single agent working alone.

### 11.5 OpenBMB ChatDev

ChatDev is an open source research project from Tsinghua University and OpenBMB. Agents playing roles such as CEO programmer and tester collaborate in structured chats to design write and test small software programs.

### 11.6 MetaGPT

MetaGPT is an open source framework from DeepWisdom and a published paper. Agents in roles such as product manager architect and engineer follow standard operating procedures and publish their work to a shared message pool that the others subscribe to.

### 11.7 Production architecture

A typical production architecture runs collaborating agents in parallel on a shared task then combines or reconciles their contributions into one final richer result.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool where two agents independently review the same sample text and their feedback is combined.

### 12.2 Step-by-step implementation

1. Write two functions representing two agents with different review perspectives.
2. Write a function combining both agents' contributions into one result.
3. Test the tool with a sample piece of text.
4. Discuss how you would reconcile a case where the two agents disagree.

### 12.3 Production-ready approach

A production-ready approach runs agent contributions in parallel where possible designs a clear combination step and reserves this pattern for tasks that genuinely benefit from it.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a combination step that poorly merges contradictory contributions producing a confusing final result.

### 13.2 Debugging techniques

When a combined result seems confusing review each individual agent contribution separately to see where the combination step struggled.

### 13.3 Monitoring

Monitor the quality of combined results compared to individual agent contributions confirming collaboration is genuinely adding value.

### 13.4 Logging

Log every individual agent contribution alongside the final combined result supporting debugging of the combination step.

### 13.5 Security

Validate every agent's contribution before combining them since a compromised or malfunctioning agent shouldn't silently corrupt the final result.

### 13.6 Cost optimization

Reserve collaborative agents for tasks that genuinely need multiple perspectives since running several agents costs more than running one.

---

## 14. Summary

### 14.1 Key takeaways

- Collaborative agents work on the same shared task simultaneously combining their contributions.
- Parallel contribution shared workspaces and consensus building are common patterns.
- This approach trades added cost for genuinely richer multi-perspective results.

### 14.2 Important points to remember

- Reserve collaborative agents for tasks that genuinely benefit from multiple perspectives.
- Design a clear deliberate combination step for contributions.
- This completes the Multi-Agent Patterns module. The next module covers Advanced Agent Patterns covering the router pattern and more.

### 14.3 Quick revision

Collaborative agents work on the same shared task simultaneously each contributing a perspective that gets combined into a richer final result. This completes the Multi-Agent Patterns module. The next module covers Advanced Agent Patterns covering the router pattern and more.

