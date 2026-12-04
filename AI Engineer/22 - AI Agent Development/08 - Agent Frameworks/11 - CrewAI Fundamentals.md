# CrewAI Fundamentals

*AI Engineer › AI Agent Development › Agent Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-crewai-fundamentals

CrewAI describes agents the way a manager describes a team. Each agent has a role and a goal and a short backstory. Work is written as tasks with a description and the output you expect. A crew puts agents and tasks together and runs them in a process. This way of thinking is easy to explain to people outside engineering. It suits jobs that split naturally into a few specialist steps such as research and then writing.

![kickoff passes the area input to task 1 which researches the price using the market researcher agent with its price tool. Task 1 passes its output as context to task 2 which writes the advisory using the advisory writer agent. Task 2 gives the crew output](../images/aad-crewai-fundamentals/overview.png)

*Each task has an agent. The first task's output reaches the second task as context.*

This lesson covers the core of CrewAI. You will learn agents with roles and tasks with expected outputs. You will also learn crews and processes and how work passes from one task to the next. At the end you will run a two agent crew in Python with a scripted model so no API key is needed.

---

## 1. Understanding CrewAI

These words make up the CrewAI vocabulary.

- **Agent:** A role and a goal and a backstory plus tools and a model. The three texts become part of its prompt.
- **Task:** A description and an expected output and the agent that does it.
- **Context:** A list of earlier tasks whose outputs are given to this task.
- **Crew:** A set of agents and tasks that run together.
- **Process:** How the crew runs its tasks. Sequential or hierarchical.
- **kickoff:** Starts the crew. Its inputs fill placeholders such as area in curly braces.
- **Flow:** CrewAI's way to add fixed steps and branches around crews when you need more control.

> 💡 **Think of It Like This**
> 
> Think of the business desk of a newspaper in Kottayam. A reporter goes to the rubber market and gathers the day's prices. A sub editor turns those notes into a short piece for readers. The news editor decides who does what and in what order.
> 
> The sub editor never invents a price. Every figure comes from the reporter's notes that land on the desk.
> 
> **The reporter and sub editor are agents with roles. Gathering prices and writing the piece are tasks. Notes passed to the desk are context. The whole desk is the crew.**

---

## 2. A Real Story: The Advisory With Made Up Prices

Kottayam is the heart of India's natural rubber belt. Small growers watch weekly prices closely before they sell their sheets.

### 2.1 The Setup

A rubber growers' society in Kottayam sends a weekly advisory to its members on WhatsApp. The first version asked one model call to find the prices and write the advisory together.

### 2.2 What Went Wrong

The model did not always look up the price. One week it wrote that RSS 4 was at Rs 196 a kg when the market was at Rs 186. Many growers held their stock waiting for a price that never came. The society then tried a crew of five agents. A researcher and a writer and an editor and a translator and a reviewer. Each advisory took several minutes and many model calls.

![Comparison of two approaches. One prompt doing two jobs wrote prices it had not looked up and once said Rs 196 when the market was Rs 186 so growers held stock and a later five agent crew was slow. Two agents with clear roles in a sequential crew had the researcher fetch the price with a tool and the writer get it through task context so every price traced to the tool in three model calls](../images/aad-crewai-fundamentals/crew-compare.png)

*Splitting the work fixed the made up prices. A small crew kept it fast.*

### 2.3 A Small Crew

Society secretary Thomas Kurian asked for a crew of two agents.

> 💡 **Step by Step**
> 
> - The market researcher has one tool get_rubber_price.
> - Its task asks for today's RSS 4 price for growers in the given area.
> - The advisory writer has no tools at all.
> - Its writing task lists the research task as context.
> - kickoff fills the area with Pala and Kanjirappally.
> - The researcher calls the tool and reports Rs 186 a kg and why it moved.
> - The writer reads that report from context and writes three short lines.

---

## 3. Agents and Tasks

Agents describe who does the work. Tasks describe the work itself.

| Field | Belongs To | What It Does |
|---|---|---|
| role | Agent | A short title such as Market researcher |
| goal | Agent | What the agent is trying to achieve |
| backstory | Agent | A line of background that shapes its style |
| tools | Agent | Functions marked with `@tool` that it may call |
| description | Task | What to do. May include placeholders filled at kickoff |
| expected_output | Task | The shape of a good answer |
| context | Task | Earlier tasks whose outputs this task receives |

A clear expected output does a lot of work. Three short lines stops the writer from producing a long essay. Price and why it moved tells the researcher exactly what to report.

---

## 4. Crews and Processes

A crew runs its tasks in one of two processes.

![In a sequential process tasks run in the listed order. In a hierarchical process a manager agent assigns and checks tasks](../images/aad-crewai-fundamentals/process.png)

*Sequential follows your order. Hierarchical lets a manager agent decide.*

| Process | How It Runs | Good For |
|---|---|---|
| Sequential | Tasks run in the order you list them | Clear pipelines such as research and then write |
| Hierarchical | A manager agent hands tasks to agents and reviews results | Open ended jobs where the order is not known |

Sequential is easier to predict and test. Hierarchical adds a manager model call around every step so it costs more. Start with sequential unless the order truly cannot be fixed.

> **Golden Rule**
> 
> Start with a sequential process and the fewest agents that can do the job. Add agents only when a single agent clearly fails.

---

## 5. Passing Work Between Tasks

The writer must see the researcher's findings. CrewAI passes them in two ways.

- **Context on a task:** List earlier tasks in context and their outputs are added to this task's prompt.
- **Order in a sequential crew:** Each task can also see the output of the task just before it.
- **Inputs at kickoff:** Placeholders such as area in curly braces are filled in every description.
- **Task outputs:** The crew result holds every task's output so you can log and check each one.

In the code the writer finds the price and the rise inside its prompt. They came from the researcher's output through context. If the research task were removed the writer would say the price is not known.

---

## 6. Keeping Crews Small

Every agent in a crew adds cost and delay and another place for errors.

- **Count the calls:** The two agent crew used three model calls. The five agent crew used many more.
- **Give tools only to agents that need them:** The writer has none so it cannot wander off to search.
- **Use Flows for fixed logic:** When some steps never need a model put them in a Flow around the crew.
- **Prefer one agent when one is enough:** A crew is worth it only when roles truly differ.

> **Golden Rule**
> 
> Every number an agent writes should trace back to a tool result. Give the writing agent its facts through context and no tools of its own.

---

## 7. Build a Two Agent Crew in Python

This example runs the Kottayam advisory crew with a scripted model. It answers in the text format CrewAI expects so the tool and the context are real.

### 7.1 The Full Code

Install CrewAI with `pip install crewai` on Python 3.10 or newer.

```python
import os
import re

os.environ["CREWAI_DISABLE_TELEMETRY"] = "true"
os.environ["OTEL_SDK_DISABLED"] = "true"
os.environ["CREWAI_TRACING_ENABLED"] = "false"

from crewai import Agent, Crew, Process, Task
from crewai.llms.base_llm import BaseLLM
from crewai.tools import tool

PRICES = {"RSS 4": 186, "RSS 5": 181, "latex 60 percent": 128}
CALLS = []


@tool("get_rubber_price")
def get_rubber_price(grade: str) -> str:
    """Return today's Kottayam market price per kg for a rubber grade."""
    return f"{grade} is Rs {PRICES[grade]} a kg today"


class ScriptedLLM(BaseLLM):
    def call(self, messages, tools=None, callbacks=None, available_functions=None, **kwargs):
        text = str(messages)
        role = "researcher" if "Market researcher" in text else "writer"
        CALLS.append(role)
        if role == "researcher":
            if "a kg today" not in text:
                return 'Thought: I need the RSS 4 price\nAction: get_rubber_price\nAction Input: {"grade": "RSS 4"}'
            return "Thought: I have the price\nFinal Answer: RSS 4 at Rs 186 a kg. Up Rs 4 from last week on low arrivals after rain"
        found = re.search(r"RSS 4 at Rs (\d+) a kg\. Up Rs (\d+)", text)
        if not found:
            return "Thought: No research reached me\nFinal Answer: Price not known yet"
        area = re.search(r"growers in ([A-Za-z ]+?)(?:\.|\\n|$)", text).group(1)
        price, rise = found.groups()
        return (f"Thought: I can write the advisory from the research\nFinal Answer: Rubber advisory for {area}. "
                f"RSS 4 sells at Rs {price} a kg and is up Rs {rise}. Sell sheets you have dried well. Hold wet stock until it dries.")

    def supports_function_calling(self):
        return False


llm = ScriptedLLM(model="scripted")
researcher = Agent(role="Market researcher", goal="Find today's rubber prices and the reason they moved", backstory="Tracks the Kottayam rubber market", tools=[get_rubber_price], llm=llm)
writer = Agent(role="Advisory writer", goal="Write a short advisory farmers can act on", backstory="Writes simple notes for small growers", llm=llm)

research = Task(description="Find today's RSS 4 price for growers in {area}", expected_output="Price and why it moved", agent=researcher)
advise = Task(description="Write a three line advisory for growers in {area}", expected_output="Three short lines", agent=writer, context=[research])

crew = Crew(agents=[researcher, writer], tasks=[research, advise], process=Process.sequential, verbose=False)
result = crew.kickoff(inputs={"area": "Pala and Kanjirappally"})

for task_output in result.tasks_output:
    print(f"{task_output.agent}:")
    print(f"  {task_output.raw}")
print()
print(f"Model calls in order: {' > '.join(CALLS)}")
```

### 7.2 What You Will See

Save the file as `rubber_crew.py` and run `python rubber_crew.py`. Recent CrewAI versions may also print a warning that the token count for the model named scripted is approximate. That warning goes to the error stream and is harmless here because no real model is used.

```text
Market researcher:
  RSS 4 at Rs 186 a kg. Up Rs 4 from last week on low arrivals after rain
Advisory writer:
  Rubber advisory for Pala and Kanjirappally. RSS 4 sells at Rs 186 a kg and is up Rs 4. Sell sheets you have dried well. Hold wet stock until it dries.

Model calls in order: researcher > researcher > writer
```

### 7.3 How the Code Works

1. **The environment lines.** Turn off telemetry and tracing so the example runs fully offline.
2. **get_rubber_price.** A tool made with CrewAI's `@tool` decorator.
3. **ScriptedLLM.** A subclass of BaseLLM. It replies in Thought and Action and Final Answer lines like a real model would.
4. **researcher and writer.** Two agents. Only the researcher has the tool.
5. **research and advise.** Two tasks. advise lists research in its context.
6. **kickoff.** Fills the area placeholder and runs the tasks in order.

### 7.4 Try These Changes Yourself

1. Remove context from the advise task and see what the writer can still find.
2. Add a latex price task for the researcher and pass both tasks to the writer.
3. Change the process to hierarchical and read the extra setting CrewAI then requires.

---

## 8. Common Mistakes

CrewAI makes adding agents so easy that teams often add too many.

### 8.1 Mistakes Teams Make

- Building a crew of many agents for a job two could handle.
- Giving every agent every tool.
- Leaving expected_output vague so answers come back in random shapes.
- Forgetting context so later tasks never see earlier results.
- Using a hierarchical process when the order of tasks is already known.
- Not counting model calls per crew run.

> **Golden Rule**
> 
> Measure the calls and seconds per crew run before adding another agent. Each agent must earn its place.

---

## 9. Interview Questions

These questions check whether you understand how CrewAI organises agents.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What defines a CrewAI agent? | A role and a goal and a backstory plus its tools and model. |
| How does one task use another's result? | List the earlier task in its context. |
| What is the difference between the two processes? | Sequential follows your order. Hierarchical uses a manager agent to assign work. |
| What does expected_output do? | Tells the agent the shape of a good answer. |
| Why keep crews small? | Each agent adds model calls and time and another place for errors. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- CrewAI agents have roles and goals and backstories.
- Tasks have descriptions and expected outputs and agents.
- Context passes one task's output to another.
- Start with a sequential process and few agents.
- Keep facts flowing from tools and not from the writer's imagination.

### 10.2 What Comes Next

You have now met five frameworks. The next lesson **Framework Capabilities and Limitations** compares what each one does well and where each one falls short.

