# Debate Pattern

*AI Engineer › LangGraph › Multi-Agent Systems* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/debate-pattern-2

Every pattern so far in this module had agents cooperating toward one goal. The debate pattern does the opposite on purpose. Two agents argue opposite sides of a question. Structured disagreement brings out risks and counterarguments that a single agreeable model rarely raises by itself.

It builds on the independence idea from Reviewer Agent and pushes it further. The reviewer was neutral. Debaters are assigned a side. After one or more rounds a judge picks the stronger case or a synthesis step combines the best points into a balanced conclusion. Research such as Du et al. 2023 on multiagent debate reported better factual accuracy and reasoning when several model instances argued and revised over rounds. In this lesson you will build a debate with LangGraph and LangChain messages.

![An agent arguing for an agent arguing against comparing arguments to reach a more balanced tested conclusion](../images/debate-pattern-2/1786089043286-396292942.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A decision support tool for a startup kept approving every proposal it was shown. Asked whether to move from its own servers to the cloud it listed only benefits. Splitting the job into a FOR agent and an AGAINST agent changed the output. The AGAINST agent raised the monthly bill at current traffic and the data transfer cost. The final recommendation became conditional on a three year cost comparison which was far more useful.

### 1.2 The business problem

> 💡 **The business problem**
> 
> LLMs tend to agree with the framing of the question they are asked. This is often called sycophancy. A single agent asked to evaluate a plan will usually find reasons to support it and miss the strongest objections.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> The debate pattern assigns the objections to an agent whose only job is to find them. The judge then sees both sides at full strength before it concludes.

---

## 2. Core Concepts

### 2.1 Deliberately assigned opposing positions

Each debater gets a system prompt that fixes its side. One argues FOR and one argues AGAINST. This is Module 8's System Prompts topic used in opposite directions. Ask each side for concrete arguments with numbers or examples. A weak caricature of the other side does not test anything.

### 2.2 Multiple rounds of argument and rebuttal

A real debate runs more than one round. In each round a debater sees the proposition and its opponent's last argument and writes a rebuttal. This is the Loop Edge pattern from Module 4 with a round counter in state. Two or three rounds are usually enough. After that the arguments tend to repeat.

### 2.3 A judge or synthesis step

A judge agent reads the full transcript and decides which case is stronger and why. A synthesis step instead merges the best points into one balanced answer. Both are useful. A judge is better for yes or no decisions. Synthesis is better for a recommendation with conditions. LLM judges have known biases. Zheng et al. 2023 found position bias and verbosity bias in LLM as a judge setups. Swapping the order of the two sides and judging twice is a cheap check.

### 2.4 When debate genuinely adds value

A debate costs at least three model calls and often seven or more. Use it for decisions where a missed risk is expensive such as a migration plan or an investment memo. Do not use it for routine questions with one clear answer.

| Role | Sees | Job |
|---|---|---|
| FOR agent | Proposition and the AGAINST agent's last argument | Make and defend the case in favour |
| AGAINST agent | Proposition and the FOR agent's last argument | Make and defend the case against |
| Judge or synthesizer | Proposition and the full transcript | Pick the stronger case or produce a balanced conclusion |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow running a debate pattern**
> 
> - Give one agent a FOR system prompt and another an AGAINST system prompt.
> - Run a fixed number of rounds where each side answers the other's last argument.
> - Pass the proposition and the full transcript to a judge or a synthesis step.
> - Return the conclusion with the main argument from each side so a human can check it.

![Round one with initial positions round two with rebuttals a judge deciding or synthesizing](../images/debate-pattern-2/1786089045305-134984585.png)

---

## 4. Architecture & System Design

### 4.1 Structured disagreement as a design tool

In LangGraph a debate is a small loop. The FOR node and AGAINST node take turns and append to a transcript list with an operator.add reducer. A router counts rounds and sends the transcript to the judge when the limit is reached. Using two different models for the two sides can add real diversity. Two instances of the same model with different prompts still help but they share the same training blind spots.

---

## 5. Examples

### 5.1 A simple example

A one round debate with a judge. FakeListChatModel from langchain_core returns scripted replies in order so this runs without an API key. Swap in ChatOpenAI or any other chat model to run it for real.

```python
from langchain_core.language_models.fake_chat_models import FakeListChatModel
from langchain_core.messages import SystemMessage, HumanMessage

model = FakeListChatModel(responses=[
    "FOR: Moving to the cloud removes the 40 lakh server refresh due next year.",
    "AGAINST: Monthly cloud bills can exceed the refresh cost within 3 years at our traffic.",
    "VERDICT: Migrate only after a 3 year cost model compares both options.",
])

proposition = "Our startup should move from its own servers to the cloud"

def argue(side: str) -> str:
    return model.invoke([
        SystemMessage(content=f"You argue {side} the proposition. One strong argument with a number."),
        HumanMessage(content=proposition),
    ]).content

pro = argue("FOR")
con = argue("AGAINST")
verdict = model.invoke([
    SystemMessage(content="You are a neutral judge. Name the stronger argument and the condition that would change your mind."),
    HumanMessage(content=f"{pro}\n{con}"),
]).content

print(pro)
print(con)
print(verdict)
```

Output:

```text
FOR: Moving to the cloud removes the 40 lakh server refresh due next year.
AGAINST: Monthly cloud bills can exceed the refresh cost within 3 years at our traffic.
VERDICT: Migrate only after a 3 year cost model compares both options.
```

### 5.2 A slightly bigger example

A two round debate as a LangGraph loop. The debaters read from a fixed list so the flow is easy to see. The transcript uses an operator.add reducer so every turn is appended.

```python
import operator
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END

ARGUMENTS = {
    "pro": ["Cloud removes the server refresh cost", "Autoscaling handles festival sale spikes"],
    "con": ["Cloud bills grow with traffic", "Spikes last only a few days a year"],
}

class State(TypedDict):
    transcript: Annotated[list, operator.add]
    round: int
    max_rounds: int

def pro_agent(state: State) -> dict:
    return {"transcript": [f"PRO r{state['round'] + 1}: {ARGUMENTS['pro'][state['round']]}"]}

def con_agent(state: State) -> dict:
    return {"transcript": [f"CON r{state['round'] + 1}: {ARGUMENTS['con'][state['round']]}"], "round": state["round"] + 1}

def judge(state: State) -> dict:
    return {"transcript": [f"JUDGE: read {len(state['transcript'])} turns and wrote the verdict"]}

def route(state: State) -> str:
    return "pro_agent" if state["round"] < state["max_rounds"] else "judge"

builder = StateGraph(State)
builder.add_node("pro_agent", pro_agent)
builder.add_node("con_agent", con_agent)
builder.add_node("judge", judge)
builder.add_edge(START, "pro_agent")
builder.add_edge("pro_agent", "con_agent")
builder.add_conditional_edges("con_agent", route, {"pro_agent": "pro_agent", "judge": "judge"})
builder.add_edge("judge", END)
graph = builder.compile()

result = graph.invoke({"transcript": [], "round": 0, "max_rounds": 2})
print("\n".join(result["transcript"]))
```

Output:

```text
PRO r1: Cloud removes the server refresh cost
CON r1: Cloud bills grow with traffic
PRO r2: Autoscaling handles festival sale spikes
CON r2: Spikes last only a few days a year
JUDGE: read 4 turns and wrote the verdict
```

The router sent control back to the FOR agent after round 1 and to the judge after round 2. In a real system each node would call a model with the proposition and the opponent's last message.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Investment research teams often write a bull case and a bear case for a stock before deciding. An LLM tool can do the same with a bull agent and a bear agent and a synthesis step that lists the strongest point from each side and the risks to watch. The human analyst still makes the call but starts from a balanced view.

---

## 6. Code Implementation

A one round debate with a judge using a real model. The judge sees the proposition and both arguments and must say which is stronger. You need an OpenAI API key to run it.

```python
from langchain_openai import ChatOpenAI
from langchain_core.messages import SystemMessage, HumanMessage

model = ChatOpenAI(model="gpt-4o-mini")

proposition = "Remote work is better for team productivity than in-office work"

for_position = model.invoke([
    SystemMessage(content="You argue FOR the given proposition. Give one strong argument in two sentences."),
    HumanMessage(content=proposition),
])

against_position = model.invoke([
    SystemMessage(content="You argue AGAINST the given proposition. Give one strong argument in two sentences."),
    HumanMessage(content=proposition),
])

judge = model.invoke([
    SystemMessage(content="You are a neutral judge. Say which argument is stronger and why. Then give a balanced conclusion in two sentences."),
    HumanMessage(content=f"Proposition: {proposition}\nFor: {for_position.content}\nAgainst: {against_position.content}"),
])

print("For:", for_position.content)
print("Against:", against_position.content)
print("Judge's conclusion:", judge.content)
```

---

## 7. Libraries & Ecosystem

- SystemMessage and HumanMessage from langchain_core.messages to set each debater's side.
- LangGraph with a transcript list and an operator.add reducer for multi round debates.
- Module 4's Loop Edge pattern and a round counter for the rebuttal rounds.
- FakeListChatModel from langchain_core for testing the debate flow without API calls.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Brings out counterarguments and risks that a single agreeable agent tends to skip.
- Produces a conclusion that states its conditions which is more useful for real decisions.
- Uses tools you already know such as system prompts and loops with no new framework needed.

### 8.2 Limitations

- Expensive because each round adds two model calls plus the judge.
- Two copies of the same model can converge quickly and simply agree with each other.
- The judge can be biased by argument order or length so the verdict needs checking.

### 8.3 Alternatives to consider

When the agents should build one result together rather than argue the final topic in this module Collaboration Pattern is the better fit. For a cheaper check on a single answer the Reviewer Agent from this module is often enough.

---

## 9. Best Practices

- Use debate only for decisions where a missed risk is costly.
- Give each side a strong specific prompt that asks for evidence or numbers.
- Pass the proposition to every call including rebuttals and the judge so no one loses context.
- Limit the number of rounds to two or three and judge twice with the sides swapped when the verdict matters.

---

## 10. Real Company Usage

Debate between model instances is an active research area. Irving et al. 2018 proposed debate as a way to help humans judge AI answers and Du et al. 2023 used multiagent debate to improve factuality and reasoning. In products the same idea appears as bull and bear analysis and as red team versus blue team reviews of plans.

Teams that use debate spend most of their design effort on the judge or synthesis prompt because it decides whether the debate produces insight or just two long opinions.

It is a specialised and costly pattern kept for important decisions rather than used on every query.

---

## 11. Hands-on Project

Here is a two round debate where each rebuttal sees the proposition plus its own opening and the opponent's argument. A synthesis step then combines both sides and states when the other side would be right.

```python
from langchain_openai import ChatOpenAI
from langchain_core.messages import SystemMessage, HumanMessage

model = ChatOpenAI(model="gpt-4o-mini")

proposition = "A startup should prioritize rapid growth over immediate profitability"

for_round_one = model.invoke([
    SystemMessage(content="You argue FOR the proposition. Give one concise argument."),
    HumanMessage(content=proposition),
])

against_round_one = model.invoke([
    SystemMessage(content="You argue AGAINST the proposition. Give one concise argument."),
    HumanMessage(content=proposition),
])

for_rebuttal = model.invoke([
    SystemMessage(content="You argue FOR the proposition. Rebut the opponent's argument in two sentences."),
    HumanMessage(content=f"Proposition: {proposition}\nYour opening: {for_round_one.content}\nOpponent: {against_round_one.content}"),
])

against_rebuttal = model.invoke([
    SystemMessage(content="You argue AGAINST the proposition. Rebut the opponent's argument in two sentences."),
    HumanMessage(content=f"Proposition: {proposition}\nYour opening: {against_round_one.content}\nOpponent: {for_round_one.content}"),
])

synthesis = model.invoke([
    SystemMessage(content="Synthesize the strongest points from both sides into one balanced conclusion. End with the condition under which the other side would be right."),
    HumanMessage(content=(
        f"Proposition: {proposition}\n"
        f"For: {for_round_one.content} | Rebuttal: {for_rebuttal.content}\n"
        f"Against: {against_round_one.content} | Rebuttal: {against_rebuttal.content}"
    )),
])

print("Final synthesis:", synthesis.content)
```

Run this script with an OpenAI API key set and read the synthesis. The text varies on each run. A good synthesis names the strongest argument from each side and ends with a condition such as "growth first makes sense only while funding is easy to raise". If it simply repeats one side the synthesis prompt needs to be stricter.

---

## 12. Production Tips & Debugging

- Keep debate for high stakes decisions and track its cost per run.
- Check that both sides make strong arguments and not strawmen by reading a sample of transcripts.
- Judge twice with the order swapped and flag cases where the verdict changes.
- Log the full transcript with the verdict so a human can audit why a decision was recommended.

> **Common mistake**
> 
> Running a debate on every routine question. It multiplies cost for questions that never needed adversarial testing. Another common bug is sending rebuttal prompts without the proposition. The debater then argues against a sentence out of context and the debate drifts off topic.

---

## 13. Summary

The debate pattern assigns opposite sides to separate agents so that counterarguments and risks come out before a judge or synthesis step reaches a conclusion.

- Run a small fixed number of rounds and pass the proposition into every call.
- Watch for judge biases and keep debate for decisions where the cost is justified.
- The final topic in this module Collaboration Pattern covers agents working together on one shared result.

