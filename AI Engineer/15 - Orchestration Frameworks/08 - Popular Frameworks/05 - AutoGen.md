# AutoGen

*AI Engineer › Orchestration Frameworks › Popular Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/autogen

The previous lesson covered CrewAI organizing agents into role-based crews. This lesson covers AutoGen a framework built specifically around letting multiple agents converse with each other to solve a task together.

![A task needing several agents to talk to each other solved by AutoGen letting multiple agents converse resulting in the task solved through agent-to-agent conversation](../images/autogen/1785916378065-230408261.png)

*This is exactly what AutoGen provides: letting multiple agents exchange messages and converse their way toward a solution.*

---

## 1. Introduction

### 1.1 What is it?

AutoGen is an open source framework from Microsoft for building applications where multiple agents exchange messages with each other and converse their way toward completing a task.

An agent here means an LLM with a role (its system message) and optionally some tools. Instead of you writing the loop that passes text from one model call to the next AutoGen gives you ready made agents and teams that keep a shared message history and decide who speaks next.

AutoGen started at Microsoft Research in 2023. In January 2025 it was rewritten as version 0.4 with a new layered design. The current packages are autogen-agentchat for high level agents and teams and autogen-core for the low level event driven runtime. Many blog posts still show the older 0.2 style (ConversableAgent and initiate_chat). This lesson uses the current AgentChat API.

### 1.2 Why does it exist?

Some tasks improve when one agent produces work and another checks it. A writer and a reviewer or a coder and a tester catch mistakes that a single model call misses. Writing that loop by hand means tracking message history deciding turn order and deciding when to stop. AutoGen packages those three jobs so you only describe the agents and the stopping rule.

### 1.3 Why should you learn it?

Multi agent conversation is a common interview and project topic. AutoGen gives you a concrete framework for the collaborative agents and debate patterns covered in the AI Agents and Tool Calling sub course. It also teaches you an important production habit: every multi agent loop needs an explicit termination condition.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A team meeting where colleagues discuss challenge and refine an idea together often produces a better outcome than one person working alone. AutoGen lets agents have that same kind of productive conversation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team building a code review tool wanted one agent to write code and another to critique it back and forth until the result was solid. AutoGen's conversational agent model made this natural to build.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> CrewAI covered in the previous lesson organizes agents into a structured crew with defined roles. AutoGen instead centers specifically on natural back-and-forth conversation between agents.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| AssistantAgent | The main built in agent. It wraps a model client with a system message and optional tools and replies to the messages it receives |
| UserProxyAgent | An agent that stands in for a real person. When its turn comes it asks a human for input |
| Team | A group of agents that share one conversation. RoundRobinGroupChat SelectorGroupChat and Swarm are built in team types |
| Termination condition | A rule checked after each message that ends the run. Examples are TextMentionTermination and MaxMessageTermination |
| Model client | The object that talks to an LLM provider such as OpenAIChatCompletionClient from autogen-ext |
| ConversableAgent | The base agent class of the old 0.2 API. You will see it in older tutorials and in the AG2 fork |

### 3.2 Fundamental principles

A single-agent script has one agent work alone with no conversation. AutoGen instead has multiple agents exchange messages to reach a solution.

![Single-agent script having one agent work alone with no conversation compared with AutoGen having multiple agents exchange messages to reach a solution](../images/autogen/1785916380713-353810389.png)

*This comparison shows exactly what makes AutoGen distinct: genuine conversation between agents not one agent working in isolation.*

### 3.3 Important components

- Agents such as AssistantAgent each with a name a system message a model client and optional tools.
- A team such as RoundRobinGroupChat that holds the shared history and picks the next speaker.
- A termination condition that stops the run. Conditions can be combined with | (stop when either is true) and & (stop when both are true).
- An optional UserProxyAgent that lets a person take a turn in the conversation.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define several agents with distinct roles.
> - Agents exchange messages to discuss the task.
> - Agents refine ideas or delegate work through the conversation.
> - The conversation converges on a completed solution.

### 4.2 Internal processing

Inside a team every agent sees the same message thread. When an agent gets its turn AutoGen sends that agent's system message plus the conversation so far to the model. If the model asks for a tool the agent runs the tool and adds the result. The reply is appended to the thread for everyone.

After each new message the team checks the termination condition. If it is met the run ends and returns a TaskResult with all messages and the stop reason. If not the team picks the next speaker. RoundRobinGroupChat simply goes in a fixed order. SelectorGroupChat asks a model to pick the most suitable next speaker. Swarm lets an agent hand off to another agent by name.

![Defining several agents with distinct roles agents exchanging messages to discuss the task agents refining ideas or delegating work through the conversation conversation converging on a completed solution](../images/autogen/1785916382528-938037105.png)

*This flow is exactly the practical process behind agents conversing their way toward a completed task.*

### 4.3 Data flow

Data moves as messages. The task you pass to run() becomes the first message. Each agent reply is a new message with a source (the agent name) and content. The full list of messages is the state of the conversation and it grows with every turn. This is why token cost rises with each turn: every model call resends the history.

![Key AutoGen features including conversable agents built to exchange messages naturally configurable roles defining what each agent is responsible for and human-in-the-loop support letting a person join the conversation](../images/autogen/1785916384460-558901804.png)

*Recognizing these features together is exactly what a developer needs to understand what makes AutoGen genuinely useful.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application needing several agents to collaborate on a task defines agents with AutoGen and gives them distinct roles. Agents converse delegating and refining work together and the application receives the completed result of that conversation.

![An application needing several agents to collaborate on a task agents defined with AutoGen and given distinct roles agents conversing delegating and refining work together application receiving the completed result of the agent conversation](../images/autogen/1785916386194-443837292.png)

*This end-to-end view is exactly how AutoGen fits into a real application needing agents to collaborate through conversation.*

### 5.2 Component interaction

- The model client is shared by agents or given one per agent so a cheap model can review and a stronger model can write.
- The team owns the history and calls each agent in turn. Agents never call each other directly.
- Termination conditions watch the stream of messages and stop the team.
- CrewAI from the previous lesson organises agents around roles and tasks. AutoGen centres on the shared conversation. The next lesson covers Semantic Kernel which focuses on adding AI to existing applications.

### 5.3 Scalability considerations

Every agent turn resends the growing history to a model. A team of five agents running twenty messages can make twenty model calls with long prompts. Keep teams small. Use MaxMessageTermination or TokenUsageTermination as a hard budget. For long tasks summarise old messages or use a model context that keeps only recent messages.

### 5.4 Where it fits in production

AutoGen fits tasks that gain from review loops: code generation with a tester draft and critique writing or research with a planner and workers. For a fixed step pipeline with no discussion a plain function chain or a graph framework such as LangGraph is simpler and cheaper.

---

## 6. Examples

### 6.1 Beginner example

Two agents a writer and a reviewer. The writer drafts one line. The reviewer either gives one piece of feedback or replies APPROVE. The run stops on APPROVE or after a fixed number of messages.

### 6.2 Intermediate example

A SelectorGroupChat with three agents: a planner a coder and a tester. A model reads the conversation and picks who should speak next. The tester has a code execution tool. The run stops when the tester says TESTS PASSED or after 15 messages.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Microsoft Research built Magentic-One on AutoGen. It is a team led by an Orchestrator agent that plans and assigns work to a WebSurfer a FileSurfer a Coder and a ComputerTerminal agent. It shows the same pattern you are learning here at larger scale: specialised agents a shared conversation and a lead agent that decides who works next.

---

## 7. Code Implementation

### 7.1 Complete implementation

First a plain Python version with no library so you can see the mechanics a team handles for you: shared history turn order and two stopping rules.

```python
from dataclasses import dataclass, field


@dataclass
class Message:
    source: str
    content: str


@dataclass
class Team:
    agents: list
    max_messages: int
    stop_word: str = "APPROVE"
    history: list = field(default_factory=list)

    def run(self, task):
        self.history.append(Message("user", task))
        turn = 0
        while len(self.history) < self.max_messages:
            agent = self.agents[turn % len(self.agents)]
            reply = agent(self.history)
            self.history.append(Message(agent.__name__, reply))
            if self.stop_word in reply:
                return "stop word"
            turn += 1
        return "max messages"


def writer(history):
    feedback = [m.content for m in history if m.source == "reviewer"]
    if not feedback:
        return "UPI lets you send money instantly from your phone."
    return "UPI lets you send money instantly from your phone. Example: paying Rs 40 for chai by scanning the stall's QR code."


def reviewer(history):
    last = history[-1].content
    if "Example" in last:
        return "Clear and concrete now. APPROVE"
    return "Add one concrete example an Indian reader will recognise."


team = Team(agents=[writer, reviewer], max_messages=8)
reason = team.run("Write one line explaining UPI to a first time user.")
for m in team.history:
    print(f"[{m.source}] {m.content}")
print("Stopped because:", reason)
```

Output:

```text
[user] Write one line explaining UPI to a first time user.
[writer] UPI lets you send money instantly from your phone.
[reviewer] Add one concrete example an Indian reader will recognise.
[writer] UPI lets you send money instantly from your phone. Example: paying Rs 40 for chai by scanning the stall's QR code.
[reviewer] Clear and concrete now. APPROVE
Stopped because: stop word
```

Now the same idea with the real AutoGen AgentChat API. Install it with pip install "autogen-agentchat" "autogen-ext[openai]" and set OPENAI_API_KEY. This version calls a paid model so its output changes on every run.

```python
import asyncio

from autogen_agentchat.agents import AssistantAgent
from autogen_agentchat.conditions import MaxMessageTermination, TextMentionTermination
from autogen_agentchat.teams import RoundRobinGroupChat
from autogen_agentchat.ui import Console
from autogen_ext.models.openai import OpenAIChatCompletionClient


async def main():
    model_client = OpenAIChatCompletionClient(model="gpt-4o-mini")

    writer = AssistantAgent(
        name="writer",
        model_client=model_client,
        system_message="You write short clear explanations for Indian beginners. Revise your draft when the reviewer gives feedback.",
    )
    reviewer = AssistantAgent(
        name="reviewer",
        model_client=model_client,
        system_message="You review drafts. Give one specific piece of feedback. When the draft is good reply with the word APPROVE.",
    )

    termination = TextMentionTermination("APPROVE") | MaxMessageTermination(8)
    team = RoundRobinGroupChat([writer, reviewer], termination_condition=termination)

    await Console(team.run_stream(task="Write one line explaining UPI to a first time user."))
    await model_client.close()


if __name__ == "__main__":
    asyncio.run(main())
```

### 7.2 Code explanation

- In the simulation Team.history is the shared thread and turn % len(self.agents) gives round robin order.
- The run stops either when a reply contains APPROVE or when max_messages is reached. Real teams need both rules.
- In the AutoGen version each AssistantAgent gets a name a model client and a system message that defines its role.
- TextMentionTermination("APPROVE") | MaxMessageTermination(8) means stop on whichever happens first.
- team.run_stream() yields messages as they arrive and Console prints them. Use await team.run(task=...) when you only need the final TaskResult.
- Closing the model client at the end releases its network connections.

### 7.3 Best coding practices

- Always combine a success condition with a hard limit such as MaxMessageTermination.
- Give each agent a clear distinct role in its system message and tell the reviewer exactly what word to use when done.
- Pass tools only to the agent that needs them.
- Use a cheaper model for simple roles to cut cost.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- autogen-agentchat: the high level API with agents teams and termination conditions.
- autogen-core: the low level event driven runtime for building custom agents and distributed setups.
- autogen-ext: extensions such as model clients for OpenAI Azure OpenAI and others plus code executors.
- AutoGen Studio: a low code web UI for building and testing teams without writing much code.

### 8.2 Frameworks

Two related projects matter. AG2 is a community fork of the old 0.2 API maintained by some of the original creators so code with ConversableAgent and initiate_chat usually belongs to AG2 or old AutoGen. Microsoft Agent Framework is the newer Microsoft framework that Microsoft presents as the successor to both AutoGen and Semantic Kernel. AutoGen itself now mainly receives fixes so check the project README before starting a large new project.

### 8.3 Tools

The Console helper streams a team run in the terminal which is the quickest way to debug. AutoGen Studio lets you inspect runs visually. autogen-core can emit OpenTelemetry traces so runs show up in standard tracing tools.

### 8.4 When to use each

Use AutoGen when agents need to discuss and refine work in a shared conversation. Use CrewAI when you think in roles and tasks. Use LangGraph when you need explicit control over every step and state. Use a plain function chain when the steps never change.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- AutoGen makes genuine agent-to-agent conversation and collaboration straightforward to build.
- Its human-in-the-loop support lets a person join and guide the conversation when needed.

### 9.2 Drawbacks

- A conversation without a turn limit can go back and forth longer than useful adding cost.
- Debugging a multi-agent conversation can be harder than debugging a single agent's behavior.

### 9.3 Trade-offs

AutoGen trades cost and some unpredictability for richer collaboration. A two agent review loop might cost three to four times a single call but can catch errors a single call misses. Measure whether the quality gain is worth it for your task.

### 9.4 Common mistakes

- Not setting a maximum turn limit letting a conversation run longer than useful.
- Giving agents overlapping roles confusing who is responsible for what in the conversation.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice sets clear turn limits gives each agent a distinct role and logs conversations for review and debugging.

### 10.2 Optimization techniques

Keep the number of participating agents focused since too many participants make a conversation harder to follow and more expensive to run.

### 10.3 Performance recommendations

Test conversation flows against a range of sample tasks confirming agents reliably converge on a useful result within a reasonable number of turns.

---

## 11. Real Company Usage

### 11.1 Microsoft Research

Microsoft Research created AutoGen and described it in the 2023 paper AutoGen: Enabling Next-Gen LLM Applications via Multi-Agent Conversation. The project is open source on GitHub under the microsoft organisation.

### 11.2 Magentic-One

Magentic-One is a generalist multi agent system from Microsoft Research built on AutoGen. An Orchestrator agent plans and hands work to agents that browse the web read files write code and run it.

### 11.3 AutoGen Studio

AutoGen Studio is Microsoft's low code interface on top of AutoGen. Teams use it to prototype agent teams and watch conversations before writing production code.

### 11.4 AG2 community

The AG2 project continues the classic 0.2 style API as a community fork. Many existing tutorials and projects that use ConversableAgent run on AG2.

### 11.5 Microsoft Agent Framework

Microsoft Agent Framework brings ideas from AutoGen and Semantic Kernel into one framework. Ideas you learn here such as agents teams and termination carry over to it.

### 11.6 Production architecture

A typical production setup defines two to four agents with distinct roles a combined termination condition with a hard message limit tools only on the agents that need them and logging of every message and token count for review.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool simulating a two-agent conversation converging on a refined result.

### 12.2 Step-by-step implementation

1. Start from the plain Python simulation and add a third agent a fact checker who speaks after the writer.
2. Add a stop word for the fact checker and keep the hard message limit.
3. Port it to AutoGen with three AssistantAgent objects in a RoundRobinGroupChat.
4. Switch to SelectorGroupChat and compare which agent speaks when.
5. Add a UserProxyAgent so you can approve the final answer yourself.

### 12.3 Production-ready approach

A production-ready approach defines clear agent roles sets a turn limit and logs the full conversation for debugging and review.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a loop that never ends because the reviewer never says the exact stop word. Another is a team where the selector keeps choosing the same agent. A third is mixing 0.2 code (initiate_chat) with 0.4 packages which fails with import errors.

### 13.2 Debugging techniques

When a conversation seems stuck review the full message log to see exactly where it stopped making forward progress.

### 13.3 Monitoring

Monitor average conversation length and how often conversations converge successfully especially after changing agent roles or prompts.

### 13.4 Logging

Log every message exchanged between agents supporting debugging of unproductive or looping conversations.

### 13.5 Security

Validate any tool calls or actions agents take as part of the conversation since multi-agent output should still be treated carefully.

### 13.6 Cost optimization

Every turn resends the full history so cost grows faster than the number of turns. Set a message limit use TokenUsageTermination for a token budget and give simple roles a cheaper model.

---

## 14. Summary

### 14.1 Key takeaways

- AutoGen lets multiple agents share one conversation and work toward a task.
- The current API is AgentChat (version 0.4 and later) with AssistantAgent teams and termination conditions.
- Always combine a success stop condition with a hard message limit.
- AG2 continues the old 0.2 API and Microsoft Agent Framework is Microsoft's successor framework.

### 14.2 Important points to remember

- Give each agent a clear distinct role.
- Set a maximum turn limit for every conversation.
- The next lesson covers Semantic Kernel integrating AI capability into existing applications.

### 14.3 Quick revision

AutoGen runs teams of agents over a shared message thread. A team picks the next speaker and checks a termination condition after every message. The next lesson covers Semantic Kernel which adds AI capability to existing applications.

