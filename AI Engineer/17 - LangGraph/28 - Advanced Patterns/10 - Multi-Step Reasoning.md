# Multi-Step Reasoning

*AI Engineer › LangGraph › Advanced Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/multi-step-reasoning-2

Every capstone so far in this module was built for one kind of task. Research. Code. Documents. Workflows. Events. Multi-Step Reasoning is the most general one. It takes a hard question that cannot be answered well in one model call and breaks it into sub-questions using Task Decomposition from Module 17. It answers each one with structured output from Module 19 and runs them in parallel with fan-out from Module 14. A final step combines the findings into one answer.

This is the last of the 216 topics in the LangGraph section of the course. It deliberately pulls together reasoning patterns from Module 17 and structured output from Module 19 with parallel execution from Module 14 and tracing from Module 21. After this the course moves on to Deployment and LLMOps where you learn to serve these agents in production.

![Multi-Step Reasoning breaks a hard question into sub-answers then combines them into one final answer](../images/multi-step-reasoning-2/1786095983231-353404906.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A founder of a small SaaS company asked an assistant whether they should expand sales into Pune. A single model call gave a confident paragraph that mixed up market size and competition and never mentioned that the team had only two sales people. A Multi-Step Reasoning agent first split the question into three parts. How big is the market. How strong is the competition. Do we have the capacity. Each part was answered separately with a confidence level. The final answer said the market looked good but capacity was the real risk and needed checking first. That was far more useful than the single paragraph.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Hard questions need several separate threads of reasoning. In a single call the model tends to blend them together and skip the awkward ones. You also cannot see which part of the answer is weak because everything comes back as one block of text.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Breaking the question apart forces every important angle to get its own focused answer. Structured sub-answers with a confidence field show where the reasoning is weak. Tracing keeps every step visible so a person can check how the final answer was reached instead of trusting it blindly.

---

## 2. Core Concepts

### 2.1 Decomposition from Module 17

A decomposition node asks the model to split the main question into a small number of sub-questions that can each be answered on its own. Two to four is usually right. Fewer and you have not really broken the problem down. More and the cost grows while the sub-questions start to overlap. Cap the number in code as well as in the prompt because models do not always follow count instructions.

### 2.2 Structured sub-answers from Module 19

Each sub-answer comes back as a Pydantic object with the question and the answer and a confidence field. Using Literal low medium or high for confidence instead of free text means the synthesis step and your own code can rely on exactly three values. A low confidence answer is a signal that the agent needs real data such as a retrieval step from Module 18 or a tool call before anyone should act on it.

### 2.3 Answering in parallel from Module 14

Sub-questions are independent so there is no reason to answer them one by one. A routing function returns one Send object per sub-question. LangGraph runs those branches in parallel and an operator.add reducer on sub_answers collects their results. The synthesis node runs once after all branches finish. This cuts the wait roughly to the time of the slowest sub-answer.

### 2.4 Combining into one final answer

A synthesis node reasons over all the sub-answers together just like the synthesis step in the Research Pipeline earlier in this module. Tell it to base the answer only on the findings and to say which weak finding matters most. Otherwise the model may quietly add new claims that none of the sub-answers support.

### 2.5 Tracing the whole reasoning chain from Module 21

With tracing on every sub-question and its answer and the final prompt are recorded. When a user disagrees with the final answer you can see whether the problem was a missing sub-question or a wrong sub-answer or a bad synthesis.

| Reasoning Stage | Built In | What It Adds |
|---|---|---|
| Breaking the question into sub-questions | Module 17 Task Decomposition | Every angle gets its own focused answer |
| Answering each sub-question | Module 19 Structured Output | Predictable shape with a confidence field |
| Running the answers at the same time | Module 14 Parallel Execution | Lower latency through Send and a reducer |
| Combining the findings | Research Pipeline synthesis step | One recommendation grounded in the findings |
| Recording the chain | Module 21 Observability | A trail you can audit and debug |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow a complete Multi-Step Reasoning agent**
> 
> - The decompose node splits the question into two to four sub-questions.
> - A routing function sends each sub-question to its own branch with Send.
> - Each branch answers one sub-question with a structured SubAnswer including confidence.
> - A reducer collects all sub-answers into the shared state.
> - The synthesize node combines the findings into one recommendation and names the weakest point.
> - Tracing keeps the full chain for review.

![A complex question broken into sub-questions each answered in turn combined into one final structured answer](../images/multi-step-reasoning-2/1786095985236-492814981.png)

---

## 4. Architecture & System Design

### 4.1 Decompose then answer then synthesise

This shape is the same one you saw in the Planner Executor and Research Pipeline capstones. Here it is applied to open ended reasoning. The difference from Planner Executor is that sub-questions do not depend on each other so they can run in parallel instead of in order.

Two extensions are common in production. The first gives each branch tools or a retriever so sub-answers come from real data rather than the model's memory. The second adds a check after synthesis in the style of the Reflection Agent from this module. It sends the answer back for another round when too many findings are low confidence. Add these only when you need them because each one adds calls and cost.

---

## 5. Examples

### 5.1 A simple example

This example shows the fan-out and fan-in mechanics without any model. decompose returns two fixed sub-questions and Send starts one branch for each. The operator.add reducer gathers the results.

```python
import operator
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import Send

class State(TypedDict):
    question: str
    sub_questions: list[str]
    sub_answers: Annotated[list[str], operator.add]

class SubState(TypedDict):
    sub_question: str

def decompose(state: State) -> dict:
    return {"sub_questions": ["How big is the market?", "Who are the competitors?"]}

def fan_out(state: State) -> list[Send]:
    return [Send("answer_one", {"sub_question": q}) for q in state["sub_questions"]]

def answer_one(state: SubState) -> dict:
    return {"sub_answers": [f"answer to: {state['sub_question']}"]}

builder = StateGraph(State)
builder.add_node("decompose", decompose)
builder.add_node("answer_one", answer_one)
builder.add_edge(START, "decompose")
builder.add_conditional_edges("decompose", fan_out, ["answer_one"])
builder.add_edge("answer_one", END)
graph = builder.compile()

result = graph.invoke({"question": "Should we enter the Pune market?"})
print(len(result["sub_answers"]), "sub answers collected")
for a in sorted(result["sub_answers"]):
    print(a)

# Output:
# 2 sub answers collected
# answer to: How big is the market?
# answer to: Who are the competitors?

```

Both branches wrote to sub_answers and the reducer appended both results instead of one overwriting the other. Without the Annotated reducer LangGraph would raise an error because two parallel nodes updated the same key in one step. The order in which parallel branches finish is not guaranteed so the example sorts before printing.

### 5.2 A slightly bigger example

The synthesis prompt is where weak findings must be made visible. This helper turns structured sub-answers into a prompt and flags the low confidence ones.

```python
from typing import Literal
from pydantic import BaseModel

class SubAnswer(BaseModel):
    question: str
    answer: str
    confidence: Literal["low", "medium", "high"]

def build_synthesis_prompt(question: str, answers: list[SubAnswer]) -> str:
    lines = []
    for a in answers:
        flag = "  [NEEDS CHECKING]" if a.confidence == "low" else ""
        lines.append(f"- {a.question} -> {a.answer} (confidence: {a.confidence}){flag}")
    weak = sum(a.confidence == "low" for a in answers)
    return (
        f"Question: {question}\n"
        "Findings:\n" + "\n".join(lines) + "\n"
        f"{weak} finding(s) are low confidence. Say how they affect the recommendation."
    )

answers = [
    SubAnswer(question="How large is the Pune market for our product?", answer="About 1,200 mid sized firms", confidence="medium"),
    SubAnswer(question="How strong is local competition?", answer="Two established players with low prices", confidence="high"),
    SubAnswer(question="Do we have sales capacity?", answer="Unclear from the data given", confidence="low"),
]
print(build_synthesis_prompt("Should we expand into Pune next year?", answers))

# Output:
# Question: Should we expand into Pune next year?
# Findings:
# - How large is the Pune market for our product? -> About 1,200 mid sized firms (confidence: medium)
# - How strong is local competition? -> Two established players with low prices (confidence: high)
# - Do we have sales capacity? -> Unclear from the data given (confidence: low)  [NEEDS CHECKING]
# 1 finding(s) are low confidence. Say how they affect the recommendation.

```

The synthesis model now cannot miss that sales capacity is unknown. It must explain how that gap affects the recommendation.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Deep research features in assistants such as ChatGPT and Gemini and Perplexity follow a similar idea at a larger scale. They plan sub-questions and search for each one and then write a combined report with sources. An internal strategy tool can use the same pattern with company data. Each sub-question is answered from internal reports through retrieval and the final memo lists the confidence of each finding next to the recommendation.

---

## 6. Code Implementation

The two building blocks are a decomposition call and a structured answer call for one sub-question.

```python
from typing import Literal
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI

class SubQuestions(BaseModel):
    questions: list[str] = Field(description="Two to four specific sub-questions that together answer the main question")

class SubAnswer(BaseModel):
    question: str
    answer: str
    confidence: Literal["low", "medium", "high"]

model = ChatOpenAI(model="gpt-4o-mini", temperature=0)
decompose_model = model.with_structured_output(SubQuestions)
answer_model = model.with_structured_output(SubAnswer)

def decompose(question: str) -> list[str]:
    result = decompose_model.invoke(
        "Break this question into two to four sub-questions that can each be answered on its own. "
        "Do not overlap them.\n\nQuestion: " + question
    )
    return result.questions[:4]

def answer_sub_question(sub_question: str) -> SubAnswer:
    return answer_model.invoke(
        "Answer this sub-question in two or three sentences. Set confidence to low if you would "
        "need data you do not have.\n\nSub-question: " + sub_question
    )

```

Both prompts are specific. The decomposition prompt asks for non overlapping sub-questions and the code keeps at most four. The answer prompt tells the model when to choose low confidence so the field means something.

---

## 7. Libraries & Ecosystem

- pydantic from Module 19 for SubQuestions and SubAnswer including a Literal confidence field.
- langgraph.types.Send from Module 14 to fan out one branch per sub-question.
- An Annotated list with operator.add as the reducer to fan the answers back in.
- Retrievers from Module 18 or tools from Module 9 when sub-answers must come from real data.
- LangSmith tracing from Module 21 to keep the full reasoning chain.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Covers every important angle of a hard question instead of blending them.
- Shows which part of the answer is weak through the confidence field.
- Parallel branches keep latency close to a single sub-answer.
- Leaves a reasoning trail that can be audited.

### 8.2 Limitations

- Uses more model calls than one pass. For three sub-questions that is five calls in total.
- A decomposition that misses an important sub-question weakens the final answer no matter how good the other answers are.
- Without retrieval or tools the sub-answers are still only the model's own knowledge and can be wrong with high confidence.
- Many parallel calls can hit provider rate limits so you may need to cap concurrency.

### 8.3 Alternatives to consider

For a simple question with one clear answer a single well written call is cheaper and just as good. For tasks where each step depends on the previous result use Planner Executor instead because those steps cannot run in parallel.

---

## 9. Best Practices

- Use this pattern only for questions that really have several independent parts.
- Limit the number of sub-questions in both the prompt and the code.
- Give each sub-answer a fixed confidence scale and pass it to the synthesis step.
- Tell the synthesis step to use only the findings and to name the weakest one.
- Ground sub-answers with retrieval or tools whenever the question depends on facts.

---

## 10. Real Company Usage

Deep research products from OpenAI and Google and Perplexity are public examples of decomposing a question and researching parts separately before writing one combined answer.

The LangChain team publishes an open source deep research agent built on LangGraph that plans sub-topics and researches them in parallel before writing a report. It is a useful reference for a larger version of this lesson's graph.

Teams that use this pattern in their own tools usually keep the full trace with each answer. Reviewers can then see which findings were weak instead of only the final recommendation.

---

## 11. Hands-on Project

Here is a complete Multi-Step Reasoning agent. It decomposes the question and answers every sub-question in parallel with structured output. It then synthesises one recommendation that names the weakest finding. It needs an OpenAI API key.

```python
import operator
from typing import Annotated, Literal, TypedDict
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END
from langgraph.types import Send

model = ChatOpenAI(model="gpt-4o-mini", temperature=0)

class SubQuestions(BaseModel):
    questions: list[str] = Field(description="Two to four specific sub-questions that together answer the main question")

class SubAnswer(BaseModel):
    question: str
    answer: str
    confidence: Literal["low", "medium", "high"]

decompose_model = model.with_structured_output(SubQuestions)
answer_model = model.with_structured_output(SubAnswer)

class State(TypedDict, total=False):
    question: str
    sub_questions: list[str]
    sub_answers: Annotated[list[dict], operator.add]
    final_answer: str

class SubState(TypedDict):
    sub_question: str

def decompose_node(state: State) -> dict:
    result = decompose_model.invoke(
        "Break this question into two to four sub-questions that can each be answered on its own.\n\n"
        "Question: " + state["question"]
    )
    return {"sub_questions": result.questions[:4]}

def fan_out(state: State) -> list[Send]:
    return [Send("answer_one", {"sub_question": q}) for q in state["sub_questions"]]

def answer_one_node(state: SubState) -> dict:
    result = answer_model.invoke(
        "Answer this sub-question in two or three sentences. Set confidence to low if you would "
        "need data you do not have.\n\nSub-question: " + state["sub_question"]
    )
    return {"sub_answers": [result.model_dump()]}

def synthesize_node(state: State) -> dict:
    findings = "\n".join(
        f"- {a['question']} -> {a['answer']} (confidence: {a['confidence']})"
        for a in state["sub_answers"]
    )
    final = model.invoke(
        f"Question: {state['question']}\nFindings:\n{findings}\n\n"
        "Give one recommendation in under 120 words. Base it only on the findings and say "
        "which low confidence finding should be checked first."
    )
    return {"final_answer": final.content}

builder = StateGraph(State)
builder.add_node("decompose", decompose_node)
builder.add_node("answer_one", answer_one_node)
builder.add_node("synthesize", synthesize_node)
builder.add_edge(START, "decompose")
builder.add_conditional_edges("decompose", fan_out, ["answer_one"])
builder.add_edge("answer_one", "synthesize")
builder.add_edge("synthesize", END)
graph = builder.compile()

result = graph.invoke({"question": "Should a small Indian SaaS company with 400 customers raise its prices this year?"})
print("Sub-answers:")
for a in result["sub_answers"]:
    print(f"  [{a['confidence']}] {a['question']}")
print("\nFinal answer:\n" + result["final_answer"])

```

The run prints each sub-question with its confidence and then the final answer. The exact sub-questions differ from run to run but you should see three or four of them such as churn risk and competitor pricing and customer value. Open the trace in LangSmith and you will see the answer_one branches running side by side before synthesize starts. Try asking a simple factual question too. You will see that decomposition adds cost without making the answer better.

---

## 12. Production Tips & Debugging

- If the final answer looks wrong check the trace in order. First the sub-questions. Then the sub-answers. Then the synthesis prompt.
- Count low confidence answers per run and alert when the share rises because it often means the agent is missing data.
- Set max_concurrency in the run config if parallel branches hit rate limits.
- Log the number of model calls and tokens per question to keep cost visible.

> **Common mistake**
> 
> Using full decomposition for every question. Simple questions then cost four or five calls instead of one and the answers are no better. Route simple questions to a single call and keep this pattern for the hard ones.

---

## 13. Summary

Multi-Step Reasoning splits a hard question into sub-questions and answers them in parallel with structured output that includes confidence. It then combines the findings into one recommendation with a full trace behind it.

- Send and an operator.add reducer give you parallel answers that are collected safely.
- A confidence field and a strict synthesis prompt make weak reasoning visible instead of hidden.
- Ground sub-answers with retrieval or tools when facts matter and keep the pattern for genuinely complex questions.
- This closes Module 28 Advanced Patterns and the 216 topic LangGraph section. Next you move to Deployment and LLMOps starting with API Serving.

