# ReAct: Reasoning and Acting

*AI Engineer › AI Agent Development › Agent Reasoning Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-react-reasoning-and-acting

Some questions cannot be answered in one go. You need a fact first and that fact tells you which fact to look for next. People handle this without noticing. They think for a moment and check something and then think again with what they found. ReAct is the reasoning pattern that makes an agent work the same way. The name joins the two words Reasoning and Acting.

![A question goes to a thought about what is needed. The thought leads to one action which calls a tool. The tool result is the observation. If there is enough to answer the agent gives its final answer. If not it goes back to a new thought](../images/aad-react-reasoning-and-acting/overview.png)

*Think and act and observe in a loop until there is enough to answer.*

This lesson explains the parts of a ReAct loop and why mixing thought with action beats doing either alone. You will see the text format the pattern uses and how the agent reads the model's reply safely. You will also build the full loop in Python with guards for bad output.

---

## 1. Understanding ReAct

ReAct was introduced in a 2022 research paper by Shunyu Yao and colleagues from Princeton and Google. A ReAct agent writes down three kinds of lines again and again. A few other parts keep the loop safe.

- **Thought:** A short note from the model about what it knows so far and what it needs next.
- **Action:** One tool call with its inputs. Only one action is allowed per turn in the classic form.
- **Observation:** The result of the action. The agent's code writes it and never the model.
- **Scratchpad:** The running record of every thought and action and observation so far. It goes back to the model on each turn.
- **Final Answer:** The line the model writes when it has enough. The loop ends here.
- **Step limit:** The most turns the loop may take before it stops and reports that it could not finish.

> 💡 **Think of It Like This**
> 
> Think of someone in Guntur who cannot find their phone at home. They think they last had it in the kitchen. They ask a family member to ring the number. Soon a buzzing sound comes from near the bedroom.
> 
> Now they think again. It must have slipped off the bed. They look under the pillow and find it. Each step was chosen because of what the last step showed.
> 
> **Guessing where it might be is the thought. Ringing the number is the action. Hearing the buzz near the bedroom is the observation. Finding it under the pillow is the final answer.**

---

## 2. A Real Story: Sell Today or Wait

Guntur has one of the biggest chilli markets in Asia. Farmers who keep their crop in cold storage face the same question every few weeks.

### 2.1 The Setup

A farmer producer company near Guntur runs a WhatsApp agent for its members. Ravi Teja grows Teja chilli on eight acres and has 40 quintals in cold storage. He asks the agent a simple question. Should I sell today or wait two weeks?

### 2.2 What Went Wrong

The first agent had no tools. It reasoned nicely about seasons and festivals and then quoted Rs 18,000 per quintal and advised waiting. The real price that morning was Rs 21,400. The second version had tools but no thinking between them. It called every tool it had and pasted six tables of numbers into the chat. Ravi had to work out the answer himself.

### 2.3 Thought Then Action Then Observation

The third version used ReAct. Each thought decides which single fact is needed next. The code runs that tool and shows the model the result. The model then decides the next step with that result in front of it.

![A ReAct run for the chilli question. Round one fetches today's price of Rs 21,400. In round two the action is written in the wrong form and the loop asks for a fix. Round three gets two weeks of rent at Rs 4,200. Round four finds prices fell 3 percent on average in the same weeks of past years. The final answer is to sell today](../images/aad-react-reasoning-and-acting/chilli-run.png)

*Every thought picks one tool. The badly written action in round two is caught and fixed by the loop.*

> 💡 **Step by Step**
> 
> - The model thinks it needs today's price first and calls the price tool.
> - Back comes Rs 21,400 per quintal at the Guntur yard.
> - The model thinks about rent for 100 bags but writes the action in a form the code cannot read.
> - The code does not crash. It sends back an observation that explains the right form.
> - The model retries and learns that two weeks of rent is Rs 4,200.
> - It asks for the price trend in these two weeks of past years. Prices fell every time by 3 percent on average.
> - Selling today gives Rs 8,56,000. Waiting likely gives Rs 8,26,120 after rent. The answer is to sell today.

---

## 3. Why Mixing Thinking and Acting Works

Reasoning alone and action alone each fail in their own way. ReAct fixes both by putting them in the same loop.

![Three styles side by side. Reason only thinks well but invents the price. Act only calls every tool and dumps numbers. ReAct lets each thought pick the next tool](../images/aad-react-reasoning-and-acting/three-styles.png)

*Thinking without facts makes things up. Acting without thinking drowns the user in data.*

| Point | Reason Only | Act Only | ReAct |
|---|---|---|---|
| Where facts come from | The model's memory | Every tool at once | Only the tools each thought asks for |
| Main failure | Confident but invented facts | Too many calls and no conclusion | Can wander on long tasks |
| Tool calls | None | All of them | Only the ones needed |
| Can you see why? | Yes but the facts may be false | No | Yes. Every thought sits next to its result |

The thoughts also make the agent easy to debug. When Ravi's answer looks odd the team can read which fact led to which choice. That is much harder when the model jumps straight to an answer.

> **Golden Rule**
> 
> Let each thought ask for only the next fact it needs. Never fetch everything only to be safe.

---

## 4. Building the Loop

A ReAct loop has three moving parts. The prompt teaches the format and the parser reads the reply. Guards stop the loop from going wrong.

### 4.1 The Prompt

The prompt lists the tools with one line on what each does. It shows the exact format for a thought and an action. It also says the model must stop with a Final Answer line. A short worked example in the prompt helps the model follow the format closely.

```text
You can use these tools.
get_price[variety]  today's price at the Guntur yard
storage_cost[bags, days]  cold storage rent
past_trend[variety, days]  how prices moved in the same days of past years

Answer in this form.
Thought: what you know and what you need next
Action: tool_name[arg1, arg2]
You will then see an Observation. Repeat until you can answer.
Finish with
Final Answer: your answer to the farmer
```

### 4.2 Reading the Reply

The code looks for a Final Answer line first. If there is none it reads the action with a strict pattern. The model never writes an observation. If it tries then the code cuts the reply off at that line because a made up observation is an invented fact. With a real model API you can also pass a stop sequence such as `Observation:` so generation halts before the model can invent one.

### 4.3 Guards on Every Turn

Models sometimes break the format or repeat themselves. Each case becomes an observation that tells the model what to fix instead of an error that crashes the agent.

![Each model reply is checked. A final answer is returned. An action in the wrong form or the same action as before becomes an observation that explains how to fix it. A valid new action runs the tool. Both paths lead to the next turn](../images/aad-react-reasoning-and-acting/loop-guards.png)

*Bad output turns into a helpful observation. Only a valid new action reaches a tool.*

---

## 5. ReAct With Native Tool Calling

The original ReAct idea used plain text lines as shown above. Most model APIs now have built in tool calling that returns the action as structured data instead.

- **The thought:** Becomes the short text the model writes before its tool call. You can ask for it in the system prompt.
- **The action:** Arrives as a structured tool call with a name and arguments. No text parsing is needed.
- **The observation:** Goes back as a tool result message tied to that call.
- **What stays the same:** One step at a time with each choice made after seeing the last result. The step limit and the repeat guard are still your job.

So the pattern is the loop and not the text format. The loop you built in **Implementing the Agent Loop** is already a ReAct loop when the model thinks briefly before each call.

> **Golden Rule**
> 
> ReAct is a loop of think and act and observe. The format can change but the loop and its guards stay.

---

## 6. Build a ReAct Agent in Python

This example runs the chilli question with a text ReAct loop. A scripted model stands in for a real one so the run is the same every time. It includes one badly written action so you can see the guard work.

### 6.1 The Full Code

```python
import re

MARKET = {"Teja": 21400}
PAST_CHANGE = {"Teja": [-2.5, -4.1, -2.4]}
RENT_PER_BAG_DAY = 3


def get_price(variety):
    return f"Guntur yard modal price for {variety} today is Rs {MARKET[variety]} per quintal"


def storage_cost(bags, days):
    return f"Cold storage rent for {bags} bags for {days} days is Rs {int(bags) * int(days) * RENT_PER_BAG_DAY}"


def past_trend(variety, days):
    changes = PAST_CHANGE[variety]
    avg = sum(changes) / len(changes)
    return f"In the same {days} days of the last 3 years {variety} moved {changes} percent. Average {avg:.1f} percent"


TOOLS = {"get_price": get_price, "storage_cost": storage_cost, "past_trend": past_trend}

SCRIPT = [
    "Thought: I need today's price before anything else.\nAction: get_price[Teja]",
    "Thought: 40 quintals is 100 bags. Waiting two weeks costs rent.\nAction: storage_cost 100 bags 14 days",
    "Thought: I wrote the action in the wrong form. Retry.\nAction: storage_cost[100, 14]",
    "Thought: Now I need to know where prices usually go in these two weeks.\nAction: past_trend[Teja, 14]",
    "Thought: Price usually falls 3 percent. 21400 less 3 percent is 20758. 40 quintals then gives 830320 minus 4200 rent so 826120. Selling today gives 856000.\nFinal Answer: Sell today. Waiting two weeks is likely to leave you about Rs 29880 poorer after rent.",
]


def fake_model(scratchpad):
    turn = scratchpad.count("Thought:")
    return SCRIPT[turn]


ACTION_RE = re.compile(r"Action:\s*(\w+)\[(.*)\]\s*$")


def react(question, max_steps=6):
    scratchpad = f"Question: {question}\n"
    seen = set()
    for step in range(1, max_steps + 1):
        reply = fake_model(scratchpad).split("\nObservation:")[0]
        scratchpad += reply + "\n"
        print(f"--- step {step}")
        print(reply)
        if "Final Answer:" in reply:
            return reply.split("Final Answer:")[1].strip()
        match = ACTION_RE.search(reply)
        if not match:
            observation = "Could not read the action. Write it as tool_name[arg1, arg2]"
        elif match.group(1) not in TOOLS:
            observation = f"No tool called {match.group(1)}. Tools are {', '.join(TOOLS)}"
        elif match.group(0) in seen:
            observation = "You already ran this exact action. Use the earlier result"
        else:
            seen.add(match.group(0))
            args = [a.strip() for a in match.group(2).split(",")]
            observation = TOOLS[match.group(1)](*args)
        print(f"Observation: {observation}")
        scratchpad += f"Observation: {observation}\n"
    return "Stopped at the step limit without an answer"


def think_only(question):
    return "Teja chilli is around Rs 18000 per quintal and prices rise after Sankranti so wait two weeks."


question = "I have 40 quintals of Teja chilli in cold storage. Should I sell today or wait two weeks?"
print("Think only agent")
print(f"  {think_only(question)}\n")
print("ReAct agent")
answer = react(question)
print(f"\nAnswer to Ravi: {answer}")
```

### 6.2 What You Will See

Save the file as `chilli_react.py` and run `python chilli_react.py`.

```text
Think only agent
  Teja chilli is around Rs 18000 per quintal and prices rise after Sankranti so wait two weeks.

ReAct agent
--- step 1
Thought: I need today's price before anything else.
Action: get_price[Teja]
Observation: Guntur yard modal price for Teja today is Rs 21400 per quintal
--- step 2
Thought: 40 quintals is 100 bags. Waiting two weeks costs rent.
Action: storage_cost 100 bags 14 days
Observation: Could not read the action. Write it as tool_name[arg1, arg2]
--- step 3
Thought: I wrote the action in the wrong form. Retry.
Action: storage_cost[100, 14]
Observation: Cold storage rent for 100 bags for 14 days is Rs 4200
--- step 4
Thought: Now I need to know where prices usually go in these two weeks.
Action: past_trend[Teja, 14]
Observation: In the same 14 days of the last 3 years Teja moved [-2.5, -4.1, -2.4] percent. Average -3.0 percent
--- step 5
Thought: Price usually falls 3 percent. 21400 less 3 percent is 20758. 40 quintals then gives 830320 minus 4200 rent so 826120. Selling today gives 856000.
Final Answer: Sell today. Waiting two weeks is likely to leave you about Rs 29880 poorer after rent.

Answer to Ravi: Sell today. Waiting two weeks is likely to leave you about Rs 29880 poorer after rent.
```

### 6.3 How the Code Works

1. **TOOLS.** Three small functions for the price and the rent and the past trend. Each returns a sentence the model can read.
2. **fake_model.** Returns the next scripted reply based on how many thoughts the scratchpad already has. Swap it for a real model call later.
3. **ACTION_RE.** A strict pattern for tool_name[arguments]. Anything else counts as broken output.
4. **react.** Runs the loop. It cuts off anything the model wrote after its own Observation line so only real tool results reach the scratchpad. It stops on a Final Answer and turns every bad action into an observation. A repeated action is refused and the step limit ends a stuck run.
5. **think_only.** Shows the agent with no tools. It quotes a price nobody checked.

### 6.4 Try These Changes Yourself

1. Change `MARKET` so Teja is at Rs 19,000 and update the last scripted thought to match.
2. Make the scripted model call `get_price[Teja]` twice and watch the repeat guard refuse it.
3. Set `max_steps` to 3 and see the loop stop without an answer.

---

## 7. Common Mistakes

ReAct is simple to start and easy to get subtly wrong. These are the errors teams make most often.

### 7.1 Mistakes Teams Make

- Letting the model write its own observation lines and treating them as real results.
- Crashing on a badly formed action instead of telling the model how to fix it.
- Running with no step limit so a confused model loops until the bill grows.
- Allowing many actions per turn and losing the one step at a time benefit.
- Letting the model do sums inside its thoughts when a calculator tool would be exact.
- Using ReAct for a long task where the scratchpad grows so big that the model loses the goal.

The sums in the last chilli thought were right this time. **Tool-Augmented Reasoning** explains why maths like that should still go to a tool.

> **Golden Rule**
> 
> Only the code writes observations. Anything the model writes after the word Observation is ignored.

---

## 8. Interview Questions

ReAct comes up in almost every agent interview. These answers cover the usual questions.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does ReAct stand for? | Reasoning and Acting. The model thinks and acts and reads the result in a loop. |
| What are the three line types? | Thought and Action and Observation. The loop ends with a Final Answer. |
| Why not reason only? | The model has no fresh facts and may invent them. |
| Why not act only? | The agent calls tools blindly and never connects the results into an answer. |
| How do you handle a badly formed action? | Return an observation that explains the right form so the model can retry. |
| Where does ReAct struggle? | Long tasks where the scratchpad grows and the model drifts from the goal. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- ReAct loops through thought and action and observation until a final answer.
- Each thought chooses one next action based on the latest observation.
- The code writes observations. The model never does.
- Bad output becomes a helpful observation and a step limit ends stuck runs.
- Native tool calling keeps the same loop with structured actions instead of text.

### 9.2 What Comes Next

ReAct decides one step at a time. The next lesson **Plan-and-Execute Pattern** looks at the opposite style where the agent writes all its steps first and compares when each style wins.

