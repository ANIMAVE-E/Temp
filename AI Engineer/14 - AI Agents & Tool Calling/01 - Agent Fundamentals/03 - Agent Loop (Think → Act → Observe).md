# Agent Loop (Think → Act → Observe)

*AI Engineer › AI Agents & Tool Calling › Agent Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/agent-loop-think-act-observe

The previous lesson broke an agent into its components: an orchestrator a reasoning core a tool layer and a memory layer. This lesson zooms into the one piece of behavior that ties all of those components together over time the loop itself. Think act observe is the actual repeating cycle the orchestrator runs and understanding exactly what happens in each of those three phases is what lets you predict and fix how an agent behaves across many steps.

![A loop diagram showing think leading to act act leading to observe observe leading back to think continuing until the goal is met](../images/agent-loop-think-act-observe/1785914092751-560456333.png)

*Three phases repeating not three steps that happen once. The loop only ends when the goal is actually reached.*

---

## 1. Introduction

### 1.1 What is it?

The agent loop think act observe is the specific three phase cycle a running agent repeats until it finishes its task. Think is the reasoning core deciding what to do next. Act is carrying out that decision usually by calling a tool. Observe is reading the result of that action and folding it back into what the agent knows.

This pattern is sometimes called the sense decide act cycle in robotics and the same idea appears under names like ReAct in language model agents covered later in this category. The names differ but the shape is the same: decide do check repeat.

### 1.2 Why does it exist?

A single think step is not enough for most real tasks because the right next action often depends on the result of the previous one. If an agent thinks once and acts once with no observation in between it cannot adjust when a tool call fails returns unexpected data or reveals that the original plan needs to change.

- Observing after acting lets an agent notice a tool failed and try a different approach instead of pressing on blindly.
- Looping lets an agent handle a task where the number of steps needed is not known in advance.
- Separating think and act into distinct phases makes each one independently inspectable when something goes wrong.

### 1.3 Why should you learn it?

Nearly every agent pattern covered later in this category ReAct plan and execute reflection is a variation on this same think act observe cycle with a different strategy for what happens inside the think phase. Understanding this loop in detail means you already understand the backbone of every one of those patterns before you even reach them.

This also directly explains the most common agent bugs: a stuck loop a wasted API call an agent that ignores a tool result. Every one of those traces back to a specific phase of this exact cycle behaving unexpectedly.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A debugging agent is asked to fix a failing test. It thinks: "run the test to see the error." It acts: runs the test command. It observes: reads the error message a missing import. It thinks again now with that specific error in hand: "add the missing import." It acts again: edits the file. It observes again: reruns the test sees it pass and stops.
> 
> Without the observe phase the agent would have to guess the fix blind with no way to confirm the test actually passed. The loop is what turns a guess into a verified fix.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Businesses need AI systems that check their own work not just produce a plausible looking answer and stop. The observe phase is exactly what makes that possible: it gives the agent a chance to catch its own mistake before handing a final answer back to a user instead of confidently returning something wrong.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a real observe phase feeding back into the next think phase an agent is really just a fixed multi step script with no way to adapt. The think act observe loop is what makes an agent genuinely responsive to the actual results it gets not just the plan it started with.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Think | The reasoning step where the model decides the next action given the current context |
| Act | The step where the agent actually carries out the decided action usually a tool call |
| Observe | The step where the agent reads and records the result of the action just taken |
| Iteration | One full pass through think act observe |
| Step limit | A cap on how many iterations the loop is allowed to run before it is forced to stop |
| Termination condition | The check that decides whether the loop should stop either because the goal is reached or a limit is hit |

### 3.2 Fundamental principles

![A comparison showing a one-shot answer with no chance to correct itself versus a think act observe loop that corrects itself each cycle](../images/agent-loop-think-act-observe/1785914094583-837789880.png)

*A single answer commits to being right the first time. A loop gets to check itself before it commits.*

The fundamental principle is that each phase depends on the phase before it. Think depends on the most recent observation act depends on what think decided and observe depends on what act actually did. Breaking this chain for example skipping the observe phase breaks the agent's ability to adapt at all.

A second equally important principle is that the loop needs a way to stop. Without a clear termination condition an agent can keep thinking and acting indefinitely even after it has already gathered everything it needs to answer.

### 3.3 Important components

- A think function or model call that reads the current context and returns a decision.
- An act function that executes whatever the think phase decided usually by calling a tool.
- An observe step that captures the act phase's result and appends it to the running context.
- A termination check run after every observe that decides whether to loop again or stop.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Think: the reasoning core looks at the goal and everything observed so far and decides the next action.
> - Act: the orchestrator carries out that decision most often by calling a specific tool with specific arguments.
> - Observe: the orchestrator captures whatever that action returned and adds it to the agent's running context.
> - Check: the orchestrator checks whether the goal is now satisfied or whether a step limit has been reached.
> - Repeat: if neither condition is true the loop returns to the think phase with its newly updated context.

### 4.2 Internal processing

Internally the think phase is almost always a single call to a language model given a prompt built from the goal plus the full history of prior think act observe cycles. The act phase looks up the requested tool by name and calls it with the arguments the think phase provided. The observe phase simply formats that tool's return value as text and appends it to the history.

![A flowchart showing the think act observe cycle with a check after observe that either loops back to think or returns the final answer once the goal is reached](../images/agent-loop-think-act-observe/1785914096131-719321475.png)

*Each iteration ends with one question: is the goal reached yet. That single check controls whether the loop continues.*

### 4.3 Data flow

![A diagram showing context and history flowing into the think stage then the act stage then the observe stage that feeds updated context back into the cycle](../images/agent-loop-think-act-observe/1785914097686-578302262.png)

*Context flows in a circle. Every observation becomes part of the context for the next think.*

Context and history feed into think that produces a decision that feeds into act that produces a result that feeds into observe that writes back into context and history ready for the next iteration of the exact same cycle.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

![An architecture diagram showing an incoming goal going to a loop controller that runs think as an LLM call decides between action and answer executes a tool call and observes the result checks a step limit and either loops again or force stops or returns a final answer](../images/agent-loop-think-act-observe/1785914099304-231672059.png)

*A real loop controller does more than cycle forever. It also enforces a hard limit so a confused agent cannot run indefinitely.*

### 5.2 Component interaction

- The next lesson in this module Memory covers in depth exactly what gets stored across iterations of this loop and how it is structured.
- The Single-Agent Patterns module later in this category covers ReAct ReAct being essentially a named structured version of this exact think act observe cycle.
- The Reliability Patterns module later in this category covers retry and fallback patterns for when a specific act phase fails.

### 5.3 Scalability considerations

At scale the biggest cost driver in this loop is usually the number of iterations since each think phase is a full model call. Reducing unnecessary iterations by giving the model better context up front or a smarter first guess matters more for cost than optimizing any single phase's code.

### 5.4 Where it fits in production

In production this loop is almost always wrapped with a hard step limit a timeout and full logging of every iteration since an unbounded loop against a live model API is both a cost risk and a reliability risk if it ever runs against a genuinely unsolvable goal.

---

## 6. Examples

### 6.1 Beginner example

The simplest think act observe loop repeats exactly twice: think once to decide a tool is needed act once to call it observe once then think again to produce the final answer.

```python
def think(context):
    if "observation:" not in context:
        return {"action": "lookup", "args": "capital of France"}
    return {"action": "answer", "text": "The capital of France is Paris."}


def act(action, args):
    facts = {"capital of France": "Paris is the capital of France."}
    return facts.get(args, "no result")


context = "goal: find the capital of France"
decision = think(context)
result = act(decision["action"], decision["args"])
context += f"\nobservation: {result}"
final = think(context)
print(context)
print(final["text"])
```

Output:

```text
goal: find the capital of France
observation: Paris is the capital of France.
The capital of France is Paris.
```

The second call to think sees the observation line in the context and so it answers instead of looking up again. That one line of context is the whole difference between the two calls.

### 6.2 Intermediate example

A slightly more realistic version wraps think act and observe into an actual loop with a step limit instead of calling each phase by hand. The same run_loop works with any think and act functions. Here it runs once with a unit conversion that finishes and once with a think function that never decides to stop.

```python
def run_loop(goal, think_fn, act_fn, max_steps=5):
    context = f"goal: {goal}"
    for step in range(max_steps):
        decision = think_fn(context)
        if decision["action"] == "answer":
            return decision["text"]
        result = act_fn(decision["action"], decision.get("args"))
        context += f"\nobservation: {result}"
    return "Stopped: reached the step limit."


def convert_think(context):
    if "observation:" not in context:
        return {"action": "km_to_miles", "args": 42.195}
    miles = context.rsplit("observation: ", 1)[1]
    return {"action": "answer", "text": f"A marathon is about {miles} miles."}


def convert_act(action, args):
    return round(args * 0.621371, 1)


def stubborn_think(context):
    return {"action": "km_to_miles", "args": 1}


print(run_loop("How many miles is a marathon?", convert_think, convert_act))
print(run_loop("Never finishes", stubborn_think, convert_act, max_steps=3))
```

Output:

```text
A marathon is about 26.2 miles.
Stopped: reached the step limit.
```

The second run shows why the step limit lives in the loop and not in the model. A think function that never says answer would otherwise run forever.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> GitHub Copilot's coding agent runs this cycle when it works on an assigned issue. It thinks about which file likely needs a change. It acts by editing that file. It observes by running the build and tests and loops back to thinking if they still fail. It stops when the checks pass or a limit is reached and then opens a pull request for review.

---

## 7. Code Implementation

### 7.1 Complete implementation

Below is a complete think act observe loop with proper phase separation a step limit and full logging of every iteration.

```python
def think(context, step):
    """
    Reasoning phase. In production this calls a real LLM with the
    context so far and asks it to choose the next action.
    """
    if step == 0:
        return {"action": "search", "args": "tallest mountain"}
    return {"action": "answer", "text": "Mount Everest is the tallest mountain above sea level."}


def act(action, args):
    """Acting phase. Executes the chosen action against a real tool."""
    tools = {
        "search": lambda q: "Mount Everest, at 8,849 meters, is the tallest mountain above sea level.",
    }
    tool_fn = tools.get(action)
    if tool_fn is None:
        return f"Error: no tool named {action}"
    return tool_fn(args)


def observe(context, result):
    """Observing phase. Folds the result back into the running context."""
    return context + f"\nobservation: {result}"


def run_agent_loop(goal, max_steps=5):
    context = f"goal: {goal}"
    for step in range(max_steps):
        decision = think(context, step)
        print(f"Step {step + 1} think: {decision}")

        if decision["action"] == "answer":
            return decision["text"]

        result = act(decision["action"], decision.get("args"))
        print(f"Step {step + 1} act result: {result}")

        context = observe(context, result)

    return "Loop stopped: reached max steps without an answer."


if __name__ == "__main__":
    answer = run_agent_loop("What is the tallest mountain?")
    print("Final answer:", answer)
```

Output:

```text
Step 1 think: {'action': 'search', 'args': 'tallest mountain'}
Step 1 act result: Mount Everest, at 8,849 meters, is the tallest mountain above sea level.
Step 2 think: {'action': 'answer', 'text': 'Mount Everest is the tallest mountain above sea level.'}
Final answer: Mount Everest is the tallest mountain above sea level.
```

### 7.2 Code explanation

- think act and observe are each their own function matching the three named phases exactly not merged into one block.
- think receives the step number here only to keep this example simple; a real version would only ever look at context.
- observe is intentionally a pure function that returns new context rather than mutating anything making it easy to test.
- The for loop enforces max_steps guaranteeing the loop always terminates even if think never returns an answer action.

### 7.3 Best coding practices

- Keep think act and observe as separate independently testable functions never merge them into one large block.
- Always log the output of each phase on every iteration since that log is the primary tool for debugging a stuck loop.
- Enforce a step limit at the loop level itself never rely on the model to decide to stop on its own.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

| Library | Best for |
|---|---|
| LangGraph | Modeling think act observe explicitly as nodes and edges in a state graph |
| LangChain agents | Pre-built think act observe loops with configurable step limits |
| LlamaIndex agents | The same loop pattern tuned specifically for retrieval-heavy tasks |
| Custom loop code | Full control often the right choice for a small well understood task |

### 8.2 Frameworks

Provider APIs expose the same loop. With OpenAI's Responses API or Anthropic's Messages API the model's reply contains a tool call. Your code acts by running the tool and the observation goes back as a tool result in the next request. Agent SDKs such as the OpenAI Agents SDK run this cycle for you with a configurable maximum number of turns.

### 8.3 Tools

- LangSmith for viewing every think act observe iteration of a run as a readable trace.
- A simple step counter and timeout wrapper often the only tooling a small well scoped agent actually needs.
- Structured logging with a step number attached essential once a loop needs debugging after the fact.

### 8.4 When to use each

Reach for a framework's built-in loop when you want a working think act observe cycle quickly and are comfortable with its defaults. Reach for a hand rolled loop like the one built in this lesson when you need precise control over the step limit the termination condition or how observations are formatted back into context.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Lets an agent adapt its plan based on real results instead of committing to a fixed sequence upfront.
- Gives a natural place to catch and recover from a failed action right in the observe phase.
- Scales naturally from a one step task to a many step task without changing the underlying loop structure.

### 9.2 Drawbacks

- Each iteration costs at least one model call so a long running loop can become slow and expensive.
- A poorly designed termination condition can cause the loop to stop too early or never stop at all.
- Errors early in the loop can compound since every later think phase is built on top of earlier observations.

### 9.3 Trade-offs

A loop with a low step limit is cheap and fast but may cut off a genuinely complex task before it finishes. A loop with a high step limit can handle harder tasks but risks running long and expensive if the agent gets stuck without making real progress toward the goal.

### 9.4 Common mistakes

- Not including the previous observation in the next think phase's context effectively making the agent blind to its own results.
- Setting no step limit at all that turns one confused agent into an unbounded cost and latency risk.
- Treating every tool error as a normal observation instead of specifically flagging it so the next think phase can react to the failure.

---

## 10. Best Practices

### 10.1 Industry standards

- Always set an explicit tested step limit before an agent loop ever runs against real users.
- Format every observation clearly and consistently so the reasoning core can reliably parse what happened.
- Log the full think act observe trace for every run not a summary since debugging needs the details.

### 10.2 Optimization techniques

- Trim older less relevant observations out of context on long running loops to keep each think call fast and focused.
- Detect and short circuit an obviously repeating loop where the same action and observation repeat back to back.
- Give the think phase a strong initial context reducing the number of iterations needed to reach a good answer.

### 10.3 Performance recommendations

Track the average number of iterations per run as a core performance metric not just total latency. A rising average iteration count is often the earliest warning sign that something about the task the tools or the prompt has quietly gotten harder for the agent to handle.

---

## 11. Real Company Usage

### 11.1 GitHub

GitHub Copilot's coding agent runs a think act observe loop when resolving an assigned issue. It edits code runs the tests and reacts to the results as described earlier in this lesson.

### 11.2 Anthropic

Anthropic's Claude used with tool use follows this loop directly through its API: the model thinks and requests a tool the caller acts and returns the result and Claude observes that result in the next turn of the same conversation.

### 11.3 OpenAI

OpenAI's Responses API follows the same structure. When the model requests a function call the response ends with that call and your code runs the tool. It then sends the output back as a function_call_output item so the model can observe it and continue.

### 11.4 Replit

Replit Agent runs a comparable loop while building an application. It writes code runs it observes errors in the output and adjusts the next edit based on what actually failed.

### 11.5 Google

Google's Jules coding agent built on Gemini follows the same loop shape. It plans a change edits files in a cloud virtual machine runs the code or tests and checks the result before proposing a final change.

### 11.6 Amazon

Amazon Q Developer runs a similar loop when fixing code proposing a change running the project's tests and observing the result before deciding whether another iteration is needed.

### 11.7 Production architecture

Every one of these systems relies on the same architecture covered in section 5 of this lesson: a controller running the think act observe cycle with a hard step limit so a real production agent can be trusted not to run forever even when a task turns out to be harder than expected.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small unit conversion agent that thinks about which conversion is needed acts by calling a conversion tool and observes the result looping until it has a final correct answer for a multi step conversion question.

### 12.2 Step-by-step implementation

1. Write a think function that inspects the context and decides whether a conversion tool call or a final answer is needed.
2. Write an act function that performs a real unit conversion like miles to kilometers given the think phase's arguments.
3. Write an observe function that appends the conversion result to the running context in a consistent parseable format.
4. Wrap all three in a loop with a step limit following the pattern shown in the code implementation section above.
5. Test the agent on a question needing two conversions in sequence confirming it loops exactly as many times as needed.

### 12.3 Production-ready approach

A production version would replace the hand written think function with a real model call add structured logging with a step number and timestamp on every iteration and add a fallback response for the case where the step limit is reached without a final answer.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- The observe phase formats a result in a way the think phase's prompt does not clearly present so the model effectively never sees it.
- A step limit is set so low that a genuinely multi step task gets cut off before it can finish.
- An error inside act is swallowed silently instead of being surfaced as an observation leaving the agent to reason on missing data.

### 13.2 Debugging techniques

Read a failing run one iteration at a time: what did think decide what did act actually do what did observe record. Almost every strange final answer can be traced to exactly one iteration where the chain between these three phases broke.

### 13.3 Monitoring

Track the distribution of iteration counts across all runs along with how often runs hit the step limit without finishing since both are strong early signals of a task or a tool that has become harder for the loop to handle.

### 13.4 Logging

Log each phase with its own label think act or observe its step number and a shared run ID so a full iteration by iteration trace can be reconstructed cleanly for any run.

### 13.5 Security

Validate every argument the think phase produces before the act phase executes it since a model's output is not fully trusted input and a crafted or malformed argument should never reach a sensitive tool unchecked.

### 13.6 Cost optimization

Since every think phase is a model call reducing the average number of iterations per run is usually the single biggest lever for cost. A better initial prompt or a smarter first tool choice often cuts iterations more effectively than optimizing any individual call.

---

## 14. Summary

### 14.1 Key takeaways

- Think act observe is the repeating three phase cycle that drives an agent forward one iteration at a time.
- Each phase depends directly on the one before it that is what lets an agent adapt instead of following a fixed script.
- A real loop always needs a termination condition and a hard step limit to stay safe in production.

### 14.2 Important points to remember

- Keep think act and observe as separate independently testable phases in your own code.
- Log every iteration in full since debugging a stuck or wrong agent means reading that trace phase by phase.
- The next lesson Memory looks closely at exactly what this loop stores across iterations and how that storage is structured.

### 14.3 Quick revision

Think decides act does observe records and the cycle repeats until the goal is reached or a step limit stops it. This loop is the backbone behind nearly every agent pattern covered later in this category. The next lesson Memory looks at exactly what gets carried from one iteration of this loop to the next.

---

![A diagram pointing from this lesson Agent Loop to the next lesson Memory](../images/agent-loop-think-act-observe/1785914100872-977825681.png)

*Next up: a closer look at what the loop actually remembers between iterations.*

