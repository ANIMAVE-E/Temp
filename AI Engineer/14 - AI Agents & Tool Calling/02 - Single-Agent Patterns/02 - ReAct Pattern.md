# ReAct Pattern

*AI Engineer › AI Agents & Tool Calling › Single-Agent Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/react-pattern

The previous lesson covered the tool calling agent where a model returns a structured function name and arguments but the reasoning behind that choice stays hidden inside the model. This lesson covers ReAct short for Reason and Act a prompting pattern that makes the model write out its reasoning as plain text a Thought right before every Action so the entire decision process is visible in the trace rather than locked inside the model.

![A diagram showing a question leading to a written thought an action calling a tool an observation another written thought and a final answer](../images/react-pattern/1785914400618-821673779.png)

*ReAct interleaves visible reasoning with action one written thought before every single tool call.*

---

## 1. Introduction

### 1.1 What is it?

ReAct is an agent pattern where the model is prompted to alternate between writing a short Thought explaining its reasoning and taking an Action based on that thought then reading the resulting Observation before writing its next Thought. The trace looks like Thought Action Observation repeated ending in a final answer once the model has enough information.

It comes from the paper ReAct: Synergizing Reasoning and Acting in Language Models by Shunyu Yao and colleagues at Princeton University and Google Research. It was released in 2022 and published at ICLR 2023. The paper showed that asking a model to reason in words between actions gave better and more traceable results on question answering and decision making tasks than reasoning alone or acting alone.

Today many models are reasoning models that think internally before they answer and some can keep reasoning between tool calls. The ReAct idea still applies to them. The difference is that the thought may be hidden or summarised by the provider instead of written as a Thought line in your prompt. When you need an auditable trace you can still ask for a short visible reason before each action.

### 1.2 Why does it exist?

Before ReAct agent systems either had the model reason silently and only reveal a final action that was hard to debug or acted immediately without any explicit reasoning step that tended to pick worse actions on harder multi step problems. ReAct exists to combine the strengths of both using written reasoning to make better decisions and using action to ground that reasoning in real verifiable information.

- Writing a thought before acting reduces impulsive poorly reasoned tool calls on harder problems.
- Grounding reasoning in real tool observations reduces the model confidently making up facts it does not actually have.
- A visible thought and observation trace makes an agent's behavior auditable by a human reviewing it after the fact.

### 1.3 Why should you learn it?

ReAct is one of the most widely copied agent prompting patterns and versions of it appear inside many production agent frameworks research agents and coding assistants often without being explicitly named. Learning it here means recognizing the same Thought Action Observation shape wherever it shows up later in this category or in a framework you use.

It also gives you a genuinely useful debugging tool for your own agents: even outside a strict ReAct implementation asking a model to write its reasoning before acting is a simple effective technique for making any agent's behavior easier to understand and fix.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Asked "which of these two restaurants has a higher rating" a plain tool calling agent might call a lookup tool for both restaurants and if one call returns unclear data silently guess at the comparison. A ReAct agent instead writes "Thought: I need both ratings before I can compare them" calls the first lookup writes "Thought: I have the first rating now I need the second" calls the second lookup then writes "Thought: I now have both I can compare them" before answering.
> 
> The written thoughts make it obvious if the final answer is wrong exactly where the reasoning went off track something a plain tool calling trace with no written reasoning cannot show you nearly as clearly.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A business deploying an agent needs to trust and audit its decisions especially for anything customer facing or financially sensitive. A written reasoning trace the core idea of ReAct gives a support or compliance team something concrete to review when a customer disputes an agent's decision instead of only a final answer with no visible explanation.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> ReAct is needed because reasoning and acting genuinely improve each other. Reasoning without acting can drift into confident sounding but ungrounded conclusions. Acting without reasoning can pick a plausible looking but ultimately wrong tool. Interleaving both and forcing the reasoning to be written down keeps the agent grounded in real information at every single step.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Thought | A short piece of written reasoning explaining what the model is thinking before it acts |
| Action | The tool call or step the model takes chosen based on the thought that preceded it |
| Observation | The result of the action read back into the trace before the next thought |
| Trace | The full ordered sequence of thoughts actions and observations for one run |
| Grounding | Anchoring reasoning in real observed information rather than the model's unchecked assumptions |
| Few-shot ReAct prompt | A prompt containing worked examples of the Thought Action Observation format to guide the model's output shape |

### 3.2 Fundamental principles

![A comparison showing hidden reasoning that is hard to audit versus ReAct written reasoning that produces a traceable thought by thought record](../images/react-pattern/1785914402762-925551224.png)

*The single biggest shift ReAct makes is turning invisible reasoning into a readable reviewable trace.*

The core principle behind ReAct is that reasoning and acting are not separate phases handled by separate systems they are woven together turn by turn each one improving the other. A thought sharpens the next action and an observation from that action sharpens the next thought.

A second principle is format consistency. ReAct relies on the model reliably producing the same Thought Action Observation structure every turn that is usually achieved through few-shot examples in the prompt showing the model exactly what that structure should look like.

### 3.3 Important components

- A prompt template that instructs the model to alternate Thought and Action usually with worked examples.
- A parser that extracts the action and its arguments from the model's free text Thought and Action output.
- A tool execution step that runs the parsed action and produces an observation.
- A stopping rule that recognizes when the model has written a final answer instead of another action.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Prompt the model with the question and a template asking it to alternate Thought and Action usually with a few worked examples.
> - The model writes a Thought explaining its current reasoning followed by an Action describing what it wants to do.
> - Parse the Action out of the model's text and execute the corresponding tool.
> - Append the tool's result as an Observation to the growing trace and send the updated trace back to the model.
> - Repeat until the model writes a final answer instead of another action then return that answer.

### 4.2 Internal processing

Internally each ReAct turn is a single model call that receives the entire trace so far every prior thought action and observation and is asked to produce the next thought and action as plain text following the same format. A regular expression or a simple text parser then extracts the structured action name and arguments from that free text output.

![A flowchart showing a question leading to a written thought a decision on whether an action is needed taking the action and recording an observation looping back to another thought or producing a final answer](../images/react-pattern/1785914404945-467246447.png)

*The loop only differs from the general agent loop in one way: the thought is written out as visible text not hidden inside the model.*

### 4.3 Data flow

![A diagram showing one ReAct step breaking into a thought an action and an observation](../images/react-pattern/1785914406863-269024357.png)

*Every single step in a ReAct trace has exactly these three labeled parts that is what makes the trace so easy to read afterward.*

Each step in the trace produces exactly three pieces of data a thought explaining the reasoning an action describing the chosen tool call and an observation recording what actually happened and all three are appended to the trace before the next step begins.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

![An architecture diagram showing a user question going into a ReAct prompt template an LLM generating a thought and action the action parsed from text a tool executed the observation appended back to the prompt template and a check for whether a final answer has been reached](../images/react-pattern/1785914409219-231929068.png)

*A production ReAct system needs a reliable text parser between the model's free text output and the real tool execution step.*

### 5.2 Component interaction

- The next lesson in this module Plan-and-Execute covers a pattern that separates planning from execution more explicitly than ReAct's turn by turn interleaving.
- The Tool Calling Agent lesson earlier in this module covers structured function calling that many modern ReAct implementations use instead of free text action parsing.
- The Reflection Pattern lesson later in this module builds on the same idea of visible reasoning but applies it to reviewing a completed answer rather than each individual step.

### 5.3 Scalability considerations

Because ReAct writes out a full thought on every single step its traces grow longer and therefore more expensive than a plain tool calling agent doing the same task. Production systems often trim older thoughts and observations out of the prompt once they are no longer relevant keeping the trace bounded as a task grows longer.

### 5.4 Where it fits in production

ReAct fits best in production for tasks where interpretability genuinely matters research assistants complex multi step lookups or any agent whose decisions might need to be reviewed later since the visible reasoning trace is the whole point of the pattern.

---

## 6. Examples

### 6.1 Beginner example

The simplest ReAct example is a single Thought Action Observation cycle to answer a factual question that needs one lookup.

```python
trace = """
Question: What is the capital of Australia?
Thought: I am not fully certain, I should look this up.
Action: search[capital of Australia]
Observation: Canberra is the capital of Australia.
Thought: I now have the answer.
Final Answer: Canberra
"""
print(trace)
```

Output:

```text
Question: What is the capital of Australia?
Thought: I am not fully certain, I should look this up.
Action: search[capital of Australia]
Observation: Canberra is the capital of Australia.
Thought: I now have the answer.
Final Answer: Canberra
```

In a real run the model writes only the Thought and Action lines. Your code writes the Observation line after running the tool. The model never gets to invent its own observation.

### 6.2 Intermediate example

A more realistic example parses the Action out of a model's free text output using a simple pattern match then executes the real tool it names.

```python
import re

def parse_action(model_output):
    match = re.search(r"Action:\s*(\w+)\[(.*?)\]", model_output)
    if not match:
        return None
    return {"tool": match.group(1), "input": match.group(2)}

model_output = "Thought: I should search for this.\nAction: search[tallest building in the world]"
action = parse_action(model_output)
print(action)
```

Output:

```text
{'tool': 'search', 'input': 'tallest building in the world'}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Amazon Bedrock Agents use a ReAct style orchestration by default. For each step the agent's prompt asks the foundation model to reason about the user request choose an action group or knowledge base call and then read the result before reasoning again. Bedrock's trace view shows these rationale steps so a developer can see why each action was taken.

---

## 7. Code Implementation

### 7.1 Complete implementation

Below is a complete ReAct loop that alternates thought and action using a stand-in model function. It needs two lookups so the trace shows two full Thought Action Observation cycles. Parse failures and unknown tools come back to the model as an error observation instead of being silently skipped.

```python
import re


def search_tool(query):
    """Fake search tool with canned answers, standing in for a real API."""
    facts = {
        "tallest mountain": "Mount Everest is the tallest mountain above sea level at 8,849 metres.",
        "everest location": "Mount Everest is on the border of Nepal and China.",
    }
    return facts.get(query.lower().strip(), "no information found")


TOOLS = {"search": search_tool}


def fake_react_model(trace):
    """
    Stand-in for a real LLM call. In production this sends the full
    trace so far and asks the model to continue with the next
    Thought and Action, or a Final Answer.
    """
    observations = trace.count("Observation:")
    if observations == 0:
        return "Thought: I need to know which mountain is the tallest.\nAction: search[tallest mountain]"
    if observations == 1:
        return "Thought: It is Mount Everest. Now I need its location.\nAction: search[everest location]"
    return "Thought: I have both facts.\nFinal Answer: Mount Everest, on the Nepal and China border"


def parse_action(text):
    match = re.search(r"Action:\s*(\w+)\[(.*?)\]", text)
    if not match:
        return None
    return match.group(1), match.group(2)


def parse_final_answer(text):
    match = re.search(r"Final Answer:\s*(.*)", text)
    return match.group(1) if match else None


def run_react(question, max_steps=5):
    trace = f"Question: {question}\n"

    for step in range(max_steps):
        model_output = fake_react_model(trace)
        trace += model_output + "\n"

        final = parse_final_answer(model_output)
        if final:
            print(trace)
            return final

        action = parse_action(model_output)
        if action is None:
            observation = "Error: use the format Action: tool[input]"
        elif action[0] not in TOOLS:
            observation = f"Error: unknown tool {action[0]}"
        else:
            observation = TOOLS[action[0]](action[1])
        trace += f"Observation: {observation}\n"

    return "Stopped: reached max steps without a final answer."


if __name__ == "__main__":
    answer = run_react("Where is the tallest mountain in the world?")
    print("Final answer:", answer)
```

Output:

```text
Question: Where is the tallest mountain in the world?
Thought: I need to know which mountain is the tallest.
Action: search[tallest mountain]
Observation: Mount Everest is the tallest mountain above sea level at 8,849 metres.
Thought: It is Mount Everest. Now I need its location.
Action: search[everest location]
Observation: Mount Everest is on the border of Nepal and China.
Thought: I have both facts.
Final Answer: Mount Everest, on the Nepal and China border

Final answer: Mount Everest, on the Nepal and China border
```

### 7.2 Code explanation

- trace accumulates the full text history of the run which is exactly what gets resent to the model on every step.
- parse_action uses a simple regular expression to pull a tool name and its input out of the model's free text Action line.
- parse_final_answer checks for a Final Answer line which is how the loop knows to stop.
- A missing or unknown action becomes an error Observation so the model can correct itself on the next step instead of repeating the same output forever.
- The for loop enforces max_steps the same safety limit covered in the earlier Agent Loop lesson in this category.

### 7.3 Best coding practices

- Include a few worked examples of the exact Thought Action Observation format in your prompt since models follow a shown format far more reliably than a described one.
- Make your action parser tolerant of minor formatting variation since a model will not always match the format perfectly.
- Always cap the number of steps exactly as in any other agent loop covered earlier in this category.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

| Library | Best for |
|---|---|
| LangChain | A built-in ReAct agent implementation with prompt templates and parsers included |
| LangGraph | Modeling a ReAct loop as an explicit graph with custom parsing and error handling |
| LlamaIndex | A ReAct agent variant tuned for retrieval-heavy document based questions |
| Custom loop code | Full control over the prompt format and parser often clearer for a small specific task |

### 8.2 Frameworks

In LangChain 1.x create_agent from langchain.agents builds a ReAct style agent. It uses the model's native tool calling for the Action step instead of parsing text and the model's reasoning and tool messages form the trace. The older text parsing create_react_agent from LangChain 0.x now lives in the langchain_classic package and LangGraph's prebuilt create_react_agent has been superseded by create_agent.

```python
from langchain.agents import create_agent
from langchain_core.tools import tool


@tool
def search(query: str) -> str:
    """Look up a short fact about a place or thing."""
    facts = {"capital of australia": "Canberra is the capital of Australia."}
    return facts.get(query.lower().strip(), "no information found")


agent = create_agent(
    model="openai:gpt-5-mini",
    tools=[search],
    system_prompt="Before each tool call explain in one short sentence why you need it.",
)

result = agent.invoke({"messages": [{"role": "user", "content": "What is the capital of Australia?"}]})
for message in result["messages"]:
    message.pretty_print()
```

This needs an OpenAI API key. The system prompt asks for a one line reason before each call which keeps the visible Thought part of ReAct while the Action uses structured tool calling.

### 8.3 Tools

- LangSmith for viewing a ReAct agent's full thought by thought trace as a readable expandable timeline.
- A regular expression tester genuinely useful while tuning an action parser against real model output.
- Prompt versioning tools since a ReAct prompt's exact wording has a real measurable effect on how reliably the model follows the format.

### 8.4 When to use each

Reach for create_agent when you want a working ReAct style agent quickly with native tool calling and tracing. Reach for a hand rolled ReAct loop like the one built in this lesson when you need a custom text format tighter control over parsing errors or a prompt tuned specifically for your domain. A hand rolled loop is also a good way to learn exactly what the framework does for you.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Produces a readable auditable trace of exactly why the agent took each action.
- Grounds the model's reasoning in real observations reducing confidently stated but incorrect claims.
- Tends to choose better actions on harder multi step tasks than acting without any written reasoning.

### 9.2 Drawbacks

- Writing out a thought on every step increases token usage and cost compared to plain tool calling.
- Relies on free text parsing for the action that is less robust than structured function calling.
- A model that ignores the requested format can break the parser an issue structured tool calling avoids.

### 9.3 Trade-offs

ReAct trades some cost and reliability since it depends on free text formatting and adds extra written reasoning for a meaningfully more interpretable and often more accurate agent particularly on harder tasks needing several dependent steps. For simple single step lookups the plain tool calling agent from the previous lesson is often a better cheaper fit.

### 9.4 Common mistakes

- Not including worked examples in the prompt leading to inconsistent Thought and Action formatting from the model.
- Writing an action parser that is too strict breaking on any minor deviation from the expected text format.
- Letting the trace grow without bound on a long task wasting tokens on thoughts that are no longer relevant.

---

## 10. Best Practices

### 10.1 Industry standards

- Use few-shot examples showing the exact Thought Action Observation format you expect the model to follow.
- Keep each thought short and focused since a long rambling thought adds cost without adding useful reasoning.
- Log the full trace of every run for later review since the trace is the entire value proposition of ReAct.

### 10.2 Optimization techniques

- Trim older no longer relevant thoughts and observations out of the trace on long running tasks.
- Combine ReAct with structured tool calling where the provider supports it keeping the visible reasoning but a more reliable action format.
- Cache repeated observations for identical tool calls within a single run.

### 10.3 Performance recommendations

Compare a ReAct agent's accuracy and cost directly against a plain tool calling agent on your actual task before committing to it since the extra written reasoning genuinely helps on some tasks and is pure overhead on others.

---

## 11. Real Company Usage

### 11.1 Google Research and Princeton

The ReAct paper came from researchers at Princeton University and Google Research. Its Thought Action Observation format became the template that most later agent frameworks followed.

### 11.2 LangChain

LangChain popularised ReAct agents for developers. Its current create_agent function runs the same reason act observe loop on top of native tool calling.

### 11.3 OpenAI

OpenAI's reasoning models think before calling a tool. With the Responses API their reasoning items can be passed back between tool calls so the model keeps its chain of thought across a multi step task. This is the ReAct idea built into the model instead of the prompt.

### 11.4 Anthropic

Anthropic supports interleaved thinking where Claude reasons between tool calls. It has also published guidance on a simple think tool that gives Claude a place to write down its reasoning in the middle of a tool using task.

### 11.5 Microsoft

Microsoft's AutoGen framework supports agents that reason before acting in its research and coding examples. Microsoft Agent Framework now carries AutoGen's ideas forward.

### 11.6 Amazon

Amazon Bedrock Agents use ReAct style orchestration by default as described in section 6.3 and show the model's rationale for each step in their trace.

### 11.7 Production architecture

Every one of these implementations follows the same architecture shown in section 5 of this lesson: a prompt template enforcing the Thought Action Observation format a parser extracting the action and a loop that keeps appending observations until a final answer appears.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a ReAct agent that answers a multi part trivia question needing two separate lookups writing a visible thought before each one following the pattern from the code implementation section above.

### 12.2 Step-by-step implementation

1. Define a search tool with a small hard coded set of facts covering both parts of your trivia question.
2. Write a prompt template with one worked example showing the Thought Action Observation format.
3. Write a parser that extracts the action and its input from the model's free text output.
4. Wrap thought generation action parsing and tool execution into a loop with a step limit.
5. Test the agent on the full two part question confirming the trace shows two distinct thought and action cycles.

### 12.3 Production-ready approach

A production version would replace the fake search tool with a real search API replace the stand-in model function with a real model call using several few-shot examples and store the full trace alongside the final answer for later auditing.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- The model produces a Thought without a following Action or Final Answer leaving the parser with nothing to act on.
- The action parser's regular expression is too strict and fails on a minor harmless formatting variation.
- The trace grows so long on a hard task that older still relevant observations get pushed out of context.

A classic ReAct bug is the model writing its own Observation line and then continuing as if a tool had run. It invents a result instead of waiting for the real one. Fix it by cutting the model's output at the first Observation line or by using a stop sequence where the model supports it so that only your code ever writes observations.

### 13.2 Debugging techniques

Read the trace top to bottom exactly as a human reviewer would. Because ReAct writes out its reasoning debugging is often as simple as finding the first thought that reflects a misunderstanding that is usually much clearer here than in an agent with no visible reasoning at all.

### 13.3 Monitoring

Track the rate of parser failures where the model's output does not match the expected Thought Action Observation format since a rising rate usually signals a prompt or model change that needs attention.

### 13.4 Logging

Store the full trace every thought action and observation alongside the final answer for every run since the trace itself is often the most valuable debugging and auditing artifact this pattern produces.

### 13.5 Security

Treat a parsed action exactly like any other tool call validating its arguments before execution since free text parsing is if anything an easier target for a malformed or manipulated input than structured function calling.

### 13.6 Cost optimization

Keep thoughts short by instruction and example and trim the trace of older no longer relevant steps since both directly reduce the token cost that comes from writing out reasoning on every single turn.

---

## 14. Summary

### 14.1 Key takeaways

- ReAct interleaves a written Thought with every Action making an agent's reasoning visible rather than hidden.
- Grounding reasoning in real tool observations reduces confidently stated but incorrect answers.
- The resulting trace is one of the most useful debugging and auditing tools available for an agent system.

### 14.2 Important points to remember

- Use few-shot examples in your prompt to reliably get the Thought Action Observation format from the model.
- ReAct costs more tokens than plain tool calling so weigh that against how much interpretability your task actually needs.
- The next lesson Plan-and-Execute looks at a pattern that separates planning from execution even more explicitly than ReAct does.

### 14.3 Quick revision

ReAct means Reason and Act: write a thought take an action read the observation repeat. The written reasoning is what makes an agent's decisions traceable and often more accurate on harder tasks. The next lesson Plan-and-Execute looks at separating the planning step from execution even further laying out a full plan before acting on any of it.

---

![A diagram pointing from this lesson ReAct Pattern to the next lesson Plan-and-Execute](../images/react-pattern/1785914411203-286623861.png)

*Next up: separating planning from execution even more explicitly.*

