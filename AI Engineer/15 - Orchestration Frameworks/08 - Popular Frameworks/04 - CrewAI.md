# CrewAI

*AI Engineer › Orchestration Frameworks › Popular Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/crewai

The previous topic covered DSPy that optimizes a single prompt or pipeline against a metric. Some problems though are naturally suited to a team rather than one pipeline research then writing then editing each needing a different focus. CrewAI is built for exactly that: it lets you define a crew of role-playing agents that collaborate on a task the way a small human team would.

![A researcher writer and editor agent each contribute to tasks coordinated by a crew process producing a final output](../images/crewai/1785915422213-384015336.png)

*CrewAI coordinates specialized agents with distinct roles into a collaborating crew*

---

## 1. Introduction

### 1.1 What is it?

CrewAI is an open source Python framework for building multi agent systems. Each agent has a role a goal and a backstory that shape its behaviour plus optional tools. Tasks describe work with an expected output and are assigned to agents. A crew runs the tasks with a process either sequential or hierarchical until a final result is produced. CrewAI also has Flows an event driven way to combine crews with normal Python steps. It is its own framework and does not depend on LangChain.

### 1.2 Why does it exist?

A single agent asked to research write and edit a report tends to do all three tasks at a mediocre level because one prompt is trying to hold too many responsibilities at once. CrewAI exists to split that work across agents with narrow well-defined roles the same reason human teams have specialists instead of one generalist doing everything.

### 1.3 Why should you learn it?

Many business workflows such as content production research reports and customer onboarding naturally break down into role based steps. You saw the general multi agent idea in the Multi Agent Systems lesson of the previous module. CrewAI gives you a structured and quick way to build that pattern. Its role goal and task vocabulary also shows up in many other agent tools so it is a good first framework for multi agent work.

---

## 2. Real-World Story and Problem It Solves

### 2.1 Real-life example

> 💡 **One agent trying to do three jobs badly**
> 
> A team built a single agent to research a topic write an article and then edit it for tone. The output was mediocre at all three the research was shallow because the agent was rushing toward writing and the editing pass barely caught anything since the same agent had just written the draft. Splitting the work into a researcher a writer and an editor agent in CrewAI immediately improved quality at each step.

### 2.2 Business problem

> 💡 **Complex workflows need specialization**
> 
> Businesses running content pipelines research workflows or multi-step approvals needed a way to model distinct responsibilities without writing a custom orchestration system from scratch for every workflow. CrewAI's role based agent model let teams describe a workflow the way they would describe a human team's responsibilities.

### 2.3 Why this concept is needed

> 💡 **Role clarity improves output quality**
> 
> Just like a well-run team performs better when responsibilities are clear an LLM agent performs better when its prompt is scoped to one clear role instead of juggling multiple unrelated responsibilities. CrewAI makes that role clarity part of the framework itself rather than something you have to enforce manually in a single sprawling prompt.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Agent | An LLM powered worker with a role a goal a backstory an LLM and optional tools |
| Task | A unit of work with a description an expected output and an assigned agent |
| Context | Earlier tasks whose outputs are passed into a task. Set with the context parameter |
| Crew | A group of agents and tasks run together with kickoff() |
| Process | Sequential runs tasks in order. Hierarchical adds a manager that delegates tasks and needs manager_llm or manager_agent |
| Tool | A function an agent can call such as search or a database lookup. Custom tools use the @tool decorator |
| Flow | An event driven workflow that mixes crews single LLM calls and plain Python steps with shared state |
| Backstory | A short description that shapes an agent's tone and priorities |

### 3.2 Fundamental principles

CrewAI is built on the idea that a well-defined role improves an agent's focus and output quality the same way a job description helps a new hire understand what is expected of them. Each agent gets a role like researcher or editor a goal describing what success looks like and a backstory that nudges its tone and priorities. Tasks are then assigned to the right agent and a process sequential or hierarchical decides how work flows between agents until the crew produces a final result.

![A single agent handling every step alone compared with CrewAI's specialized researcher writer and editor agents coordinated by a process](../images/crewai/1785915425676-470889876.png)

*A single monolithic agent versus a CrewAI crew of specialized agents*

### 3.3 Important components

- Agents with a role goal backstory LLM tools and limits such as max_iter
- Tasks with a description expected_output and optional context output_pydantic and guardrails
- A crew that groups agents and tasks and runs them with kickoff(inputs=...)
- A sequential or hierarchical process that governs how tasks are coordinated
- Tools from crewai-tools or your own @tool functions
- Flows for production workflows with branching state and several crews

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **How a CrewAI crew completes a workflow**
> 
> - You define each agent with a role goal and backstory.
> - You define tasks each with a description and an expected output assigned to specific agents.
> - You group the agents and tasks into a crew along with a chosen process.
> - In sequential mode the crew runs tasks in order passing each output to the next task as context.
> - In hierarchical mode a manager agent decides which agent handles which task and in what order.
> - Each agent can call tools while working on its task such as a search tool for the researcher.
> - The crew combines the results of all tasks into a final deliverable.

### 4.2 Internal processing

Internally each agent runs a loop. CrewAI builds a prompt from the agent's role goal and backstory the task description the expected output the outputs of context tasks and the available tools. The LLM either calls a tool or gives a final answer. Tool results are added and the loop continues until there is a final answer or max_iter is reached which is 25 by default in recent versions. In a sequential process each task's output becomes context for later tasks. In a hierarchical process a manager agent delegates tasks to the other agents and reviews their results.

![A task is assigned by role the researcher gathers information the writer drafts the editor reviews looping back until quality is acceptable](../images/crewai/1785915431792-716006717.png)

*Step by step flow of a CrewAI workflow across specialized agents*

### 4.3 Data flow

Data flows through three core pieces. Agents hold the role specific behavior. Tasks define discrete units of work with expected outputs. The process ties agents and tasks together deciding the order of execution and how outputs from one task feed into the next.

![CrewAI core splits into agents tasks and process](../images/crewai/1785915435556-141263118.png)

*The three core building blocks of CrewAI*

---

## 5. Architecture and System Design

### 5.1 Architecture diagram

In production an API endpoint or a scheduled job starts a crew with kickoff and inputs. Each agent calls its LLM provider and its tools such as search APIs databases or internal services using the tool calling pattern from the Function Calling and Tool Calling module. Results are returned as a CrewOutput with the final text each task's output structured Pydantic output if requested and token usage. Larger systems wrap several crews inside a Flow with saved state.

![A crew manager coordinates a researcher writer and editor agent each able to call tools and an LLM provider producing a combined final deliverable](../images/crewai/1785915437846-352614854.png)

*End to end architecture of a CrewAI powered multi-agent workflow*

### 5.2 Component interaction

- Next lesson AutoGen offers a different multi agent model built around agents that talk to each other in conversations
- CrewAI agents call tools using the tool calling pattern from the Function Calling and Tool Calling module
- A DSPy program or a LlamaIndex query engine from the previous lessons can be wrapped as a CrewAI tool
- The AI Agents and Tool Calling track later in the course covers multi agent patterns in more depth

### 5.3 Scalability considerations

Each agent in a crew is an independent set of LLM calls so cost and latency scale roughly with the number of agents and tasks in the workflow. Sequential processes are easier to reason about but slower while hierarchical processes add a manager agent's overhead in exchange for more dynamic task allocation.

### 5.4 Where it fits in production

CrewAI typically sits at the workflow orchestration layer for tasks that naturally split into specialized roles such as content pipelines research assistants or multi-step review processes often behind an API that triggers a crew run and returns the combined result.

---

## 6. Examples

### 6.1 Beginner example

A one agent crew. The {topic} placeholders in the goal and task are filled from the inputs given to kickoff. The LLM is set with a provider/model string. It needs the crewai package and an OPENAI_API_KEY.

```python
from crewai import LLM, Agent, Crew, Task

llm = LLM(model="openai/gpt-5-mini")

researcher = Agent(
    role="Researcher",
    goal="Find three accurate facts about {topic}",
    backstory="You are careful and only state facts you are confident about.",
    llm=llm,
)

facts = Task(
    description="List three key facts about {topic} for a college student.",
    expected_output="A numbered list of exactly three facts",
    agent=researcher,
)

crew = Crew(agents=[researcher], tasks=[facts])
result = crew.kickoff(inputs={"topic": "the Chandrayaan-3 mission"})
print(result.raw)
print(result.token_usage)
```

result.raw is the final text and result.token_usage shows how many tokens the run used. Always print the token usage while learning because multi agent runs can use more tokens than you expect.

### 6.2 Intermediate example

Two agents with a custom tool and structured output. The advisor uses a catalogue search tool. The counsellor receives the advisor's result through context and must return a Recommendation object.

```python
from crewai import LLM, Agent, Crew, Process, Task
from crewai.tools import tool
from pydantic import BaseModel

llm = LLM(model="openai/gpt-5-mini")


@tool("Course catalogue search")
def search_catalogue(keyword: str) -> str:
    """Search the course catalogue and return matching course names with fees."""
    catalogue = {
        "python": "Python Basics - Rs 2,999; Python for Data Analysis - Rs 4,999",
        "sql": "SQL for Beginners - Rs 1,999",
    }
    return catalogue.get(keyword.lower(), "No matching course")


class Recommendation(BaseModel):
    course: str
    fee: str
    reason: str


advisor = Agent(
    role="Course advisor",
    goal="Find courses that match the student's interest",
    backstory="You only recommend courses that exist in the catalogue.",
    tools=[search_catalogue],
    llm=llm,
)
writer = Agent(
    role="Student counsellor",
    goal="Explain the best option to the student in simple words",
    backstory="You write short friendly replies for students in India.",
    llm=llm,
)

find = Task(
    description="The student wants to learn {interest}. Use the catalogue tool to find matching courses.",
    expected_output="Matching course names with fees",
    agent=advisor,
)
recommend = Task(
    description="Pick the single best course for a beginner and explain why.",
    expected_output="One recommended course with its fee and a one line reason",
    agent=writer,
    context=[find],
    output_pydantic=Recommendation,
)

crew = Crew(agents=[advisor, writer], tasks=[find, recommend], process=Process.sequential)
result = crew.kickoff(inputs={"interest": "python"})
print(result.pydantic)
```

The tool's docstring tells the agent when to use it so write it clearly. output_pydantic makes CrewAI validate the final answer against the Recommendation model so your code gets fields instead of free text.

### 6.3 Real-world production example

> 💡 **A content production crew**
> 
> A marketing team runs a three agent crew: a researcher that collects facts from approved sources a writer that drafts a blog post and an editor that checks tone and facts against the research. The editor's task has a guardrail that rejects drafts with claims missing from the research notes. A person approves the final post before it is published. A Flow runs the crew every morning for each topic in a queue.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable crew built with real CrewAI classes. ScriptedLLM subclasses CrewAI's BaseLLM and returns a fixed reply for each role so the crew runs without an API key. The researcher writer and editor run in sequence and each later task receives earlier outputs as context.

```python
from crewai import Agent, BaseLLM, Crew, Process, Task

SCRIPTED = {
    "Researcher": "Final Answer: 1. UPI launched in 2016. 2. It is run by NPCI. 3. It links many bank accounts to one app.",
    "Writer": "Final Answer: UPI was launched in 2016 and is run by NPCI. One app can link accounts from many banks, which makes paying shops and friends simple.",
    "Editor": "Final Answer: APPROVED. UPI was launched in 2016 by NPCI. One app can link accounts from many banks, so paying shops and friends is simple.",
}


class ScriptedLLM(BaseLLM):
    calls: list = []

    def call(self, messages, tools=None, callbacks=None, available_functions=None, from_task=None, from_agent=None, response_model=None):
        role = from_agent.role if from_agent else "Researcher"
        self.calls.append(role)
        return SCRIPTED[role]

    def supports_function_calling(self):
        return False


llm = ScriptedLLM(model="scripted")

researcher = Agent(role="Researcher", goal="Collect accurate facts about {topic}", backstory="You check every fact against official sources.", llm=llm)
writer = Agent(role="Writer", goal="Write a short clear paragraph about {topic}", backstory="You write for first year college students.", llm=llm)
editor = Agent(role="Editor", goal="Check the paragraph against the facts", backstory="You reject any claim that is not in the research notes.", llm=llm)

research = Task(description="List three facts about {topic}.", expected_output="A numbered list of three facts", agent=researcher)
draft = Task(description="Write one paragraph about {topic} using only the research facts.", expected_output="One paragraph of two or three sentences", agent=writer, context=[research])
review = Task(description="Check the paragraph against the facts and fix any problem.", expected_output="APPROVED followed by the final paragraph", agent=editor, context=[research, draft])

crew = Crew(agents=[researcher, writer, editor], tasks=[research, draft, review], process=Process.sequential)

if __name__ == "__main__":
    result = crew.kickoff(inputs={"topic": "UPI payments"})
    for task_output in result.tasks_output:
        print(f"{task_output.agent}: {task_output.raw[:60]}...")
    print("final:", result.raw)
    print("LLM calls in order:", llm.calls)
```

Running it prints the lines below. CrewAI may also print warnings about approximate token counts for the custom model.

```text
Researcher: 1. UPI launched in 2016. 2. It is run by NPCI. 3. It links m...
Writer: UPI was launched in 2016 and is run by NPCI. One app can lin...
Editor: APPROVED. UPI was launched in 2016 by NPCI. One app can link...
final: APPROVED. UPI was launched in 2016 by NPCI. One app can link accounts from many banks, so paying shops and friends is simple.
LLM calls in order: ['Researcher', 'Writer', 'Editor']
```

### 7.2 Code explanation

- ScriptedLLM implements call the one method every CrewAI LLM must provide. from_agent tells it which agent is calling so it can return that role's scripted reply. A real project uses LLM(model=...) instead.
- Each Agent gets a role goal and backstory. The {topic} placeholders are filled from kickoff inputs.
- The writer's task lists research in context and the editor's task lists both earlier tasks so their prompts include those outputs.
- Process.sequential runs the tasks in the order given which the LLM call list confirms.
- kickoff returns a CrewOutput. tasks_output holds each task's result and raw holds the final answer.

### 7.3 Best coding practices

- Give each agent a narrow role and only the tools that role needs
- Write clear task descriptions with an explicit expected_output
- Pass outputs between tasks with context instead of copying text into descriptions
- Use output_pydantic or output_json when code needs to read the result
- Use a hierarchical process only when the order of tasks really must be decided at run time
- Set max_iter and max_rpm limits and log token_usage for every run

---

## 8. Libraries and Ecosystem

### 8.1 Popular libraries

- crewai: agents tasks crews processes flows and the LLM class
- crewai-tools: ready made tools for web search scraping files PDFs and databases

### 8.2 Frameworks

- CrewAI itself for role based multi agent collaboration and CrewAI Flows for event driven workflows
- LlamaIndex or a vector database exposed as a tool when agents need retrieval over your documents

### 8.3 Tools

- Search and web scraping tools for research agents
- File PDF and database tools for agents that read or write structured content
- Tracing integrations such as Langfuse or other observability tools for inspecting every agent step

### 8.4 When to use each

Use CrewAI when a task naturally breaks into distinct roles that would map cleanly onto a small human team. For a task with a single clear reasoning path a single agent or a plain chain is usually simpler. Reach for a hierarchical process only when task assignment genuinely needs to adapt based on intermediate results.

---

## 9. Advantages and Limitations

### 9.1 Benefits

- Role based agents tend to produce more focused higher quality output per step
- Sequential and hierarchical processes cover a wide range of real workflow shapes
- Easy to reason about since each agent's responsibility maps to a clear role
- Encourages breaking complex tasks into smaller well-scoped pieces

### 9.2 Drawbacks

- More agents means more LLM calls that increases latency and cost
- Coordinating many agents can introduce its own failure modes like one agent misinterpreting another's output
- Debugging a multi-agent run requires tracing through every agent's contribution not just one prompt

### 9.3 Trade-offs

CrewAI trades the simplicity and low cost of a single agent for the quality gains of specialization. For simple single-step tasks a single agent is faster and cheaper. For tasks that genuinely need distinct expertise at each step a crew usually produces noticeably better results.

### 9.4 Common mistakes

- Giving too many agents overlapping responsibilities causing redundant or conflicting output
- Writing vague task descriptions that leave the expected output ambiguous
- Using a hierarchical process when a simple sequential process would have worked fine
- Not validating the final combined output before treating it as production ready

---

## 10. Best Practices

### 10.1 Industry standards

Teams typically keep crews small three to five agents with clearly separated responsibilities and log every task's input and output so a bad final result can be traced back to the specific agent and step that caused it.

### 10.2 Optimization techniques

- Run independent tasks in parallel where the workflow does not require strict ordering
- Cache tool results shared across agents to avoid redundant calls
- Use a cheaper model for simpler agent roles and reserve stronger models for complex reasoning steps

### 10.3 Performance recommendations

- Keep task descriptions concise verbose descriptions increase token cost without improving quality
- Limit context passed between tasks to what is actually relevant to the next step
- Track total crew latency and cost per run to catch regressions after adding new agents

---

## 11. Real Company Usage

### 11.1 IBM

IBM has published developer tutorials on building multi agent systems with CrewAI and watsonx.ai models can be used as the LLM behind CrewAI agents.

### 11.2 Amazon Web Services

AWS has published blog posts and samples showing how to build CrewAI agents on Amazon Bedrock models.

### 11.3 DeepLearning.AI

DeepLearning.AI offers short courses on building multi agent systems with CrewAI taught with CrewAI's founder João Moura.

### 11.4 CrewAI enterprise platform

CrewAI Inc offers a commercial platform for deploying monitoring and managing crews in companies alongside the open source library.

### 11.5 Ollama and local models

CrewAI agents can use local models served by Ollama. This is useful for teams that cannot send data to external APIs or want to test crews without API costs.

### 11.6 Open source community

CrewAI is open source under the MIT licence and its crewAI-examples repository on GitHub has many ready made crews for tasks such as trip planning job posting and stock analysis.

### 11.7 Production architecture

Across these examples the common pattern is a small crew of specialised agents each scoped to one part of a workflow coordinated by a sequential or hierarchical process often inside a Flow with human review as a final checkpoint for anything published or sent to customers.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a research report crew with three agents a researcher that gathers key facts on a topic a writer that drafts a short report and an editor that reviews it for accuracy and tone before finalizing it.

### 12.2 Step-by-step implementation

1. Define a researcher agent with a role focused on gathering accurate facts and a search tool
2. Define a writer agent with a role focused on clear well structured drafting
3. Define an editor agent with a role focused on checking every claim against the research
4. Create research draft and review tasks with expected outputs and connect them with context
5. Assemble a sequential crew and run it with kickoff(inputs={'topic': ...})
6. Print each task output and token_usage and compare the cost with a single agent doing all three jobs

### 12.3 Production-ready approach

For production add a review step where a human can approve or reject the editor's final output log every agent's contribution for auditability and set per-agent timeouts so one stuck agent does not stall the entire crew run.

---

## 13. Production Tips and Debugging

### 13.1 Common bugs

- An agent misreading context from a previous task because of a vague task description
- Tasks assigned to the wrong agent because of overlapping role definitions
- A hierarchical run failing because neither manager_llm nor manager_agent was set
- An agent hitting max_iter while it keeps calling a tool that returns errors

### 13.2 Debugging techniques

- Log every task's input context and output separately to trace where quality drops
- Test each agent in isolation with a fixed task before running the full crew
- Review the manager agent's task assignment decisions in hierarchical mode to confirm they make sense

### 13.3 Monitoring

Track per-agent latency cost and output quality separately since one slow or low-quality agent can bottleneck the entire crew's final result. Watch for hierarchical processes that reassign tasks more often than expected.

### 13.4 Logging

Log the role task description input context and output for every agent in every run so a bad final deliverable can be traced back to the specific agent and step responsible.

### 13.5 Security

Restrict which tools each agent can call based on its actual role and validate any data agents pull from external tools before it is passed along as context to other agents in the crew.

### 13.6 Cost optimization

Keep crews as small as the task genuinely requires use cheaper models for simpler roles like formatting or summarizing and cache shared tool results instead of letting multiple agents repeat the same lookup.

---

## 14. Summary

### 14.1 Key takeaways

- CrewAI coordinates specialized agents with defined roles goals and backstories into a collaborating crew
- Sequential and hierarchical processes cover both simple and dynamic workflow shapes
- Specialization tends to produce higher quality output than a single generalist agent

### 14.2 Important points to remember

- Keep agent roles narrow and task descriptions specific
- More agents means more cost and latency so scope crews to what the task actually needs
- Next up is AutoGen that takes a more flexible conversation driven approach to multi-agent collaboration

### 14.3 Quick revision

CrewAI models multi-agent workflows the way you would model a small human team with distinct roles clear tasks and a process that coordinates how work flows between them. It shines on workflows that naturally split into specialized steps. Next we move to AutoGen that offers a more open-ended conversational approach to agents working together.

![This lesson was CrewAI the next lesson is AutoGen](../images/crewai/1785915440249-389602317.png)

*Continue to the next lesson AutoGen*

