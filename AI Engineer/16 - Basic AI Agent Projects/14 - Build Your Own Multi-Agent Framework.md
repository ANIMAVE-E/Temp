# Build Your Own Multi-Agent Framework

*AI Engineer › Basic AI Agent Projects* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-project/build-your-own-multi-agent-framework

One agent trying to research a topic and write a polished summary about it ends up doing two very different jobs badly. Split those jobs across two agents and each one gets simpler and better at its one job.

A multi-agent framework is what makes that split practical. It gives each agent a clear role and a simple way to hand a message off to the next agent so the group moves toward one shared goal without stepping on each other.

This project builds a small multi-agent framework: a researcher agent a writer agent and a coordinator that routes a message between them until the shared goal is met.

By the end you will have a Coordinator that routes messages a Supervisor that decides which agent runs next based on shared context and a loop guard that stops a routing bug from spinning forever.

![A shared goal enters a coordinator that routes it to a researcher agent gets a handoff message back routes it to a writer agent gets another handoff message back and finally delivers the result to the user](images/build-your-own-multi-agent-framework/1786049425360-414725603.png)

*What this project builds: a coordinator routing messages between specialized agents toward one shared goal.*

---

## 1. Real-World Story and the Problem It Solves

> 💡 **Real-world example**
> 
> A team wants an AI assistant that can answer what is new in electric cars with a short well-written summary not a dump of raw facts.
> 
> One agent trying to research and write at the same time tends to either under-research and write confidently about too little or over-research and never actually finish the writing.
> 
> Splitting the job fixes this. A researcher agent gathers facts and only facts. A writer agent turns those facts into prose. Neither one has to do the other's job.

The two agents never call each other directly. They pass messages through a coordinator that decides who works on what next.

That is the same way two people on a team hand off work through a shared task tracker instead of shouting across the room.

The pattern generalizes past two agents. Add a fact-checker an editor or a second researcher and the coordinator handles the extra routing without either original agent changing at all.

---

## 2. Core Concepts

A multi-agent framework is built from a small set of ideas and most of the frameworks in this space are some combination of these.

An agent is one specialized worker with a narrow role like researching or writing. It does not need to know how any other agent works internally.

A message is the unit of communication between agents. It carries a sender a recipient and whatever content the next agent actually needs.

A handoff is one agent finishing its part and addressing a message to whichever agent should work on it next instead of trying to finish the whole job itself.

A coordinator or supervisor routes each message to the right agent and decides when the shared goal has actually been met so the group knows when to stop.

- Specialized agent: one worker with a narrow role not a generalist trying to do everything.
- Message: the unit of communication carrying a sender a recipient and some content.
- Handoff: one agent addressing a message to whichever agent should work on it next.
- Coordinator or supervisor: the piece that routes messages and decides when the group is done.
- Shared context: the state every agent reads from and writes to as the work moves forward.
- Termination condition: the rule that tells the group the shared goal has been met so routing stops.

### 2.1 The message: what travels between agents

![A researcher agent sends a message to a writer agent. The message itself holds three fields: a sender a recipient and a content payload](images/build-your-own-multi-agent-framework/1786049427425-641484633.png)

*The content field is the only part that changes shape from one project to the next.*

### 2.2 The handoff: one agent addressing the next

![A goal arrives at a researcher agent that hands off to a writer agent that hands off the final answer to the user](images/build-your-own-multi-agent-framework/1786049429010-914928095.png)

*Each handoff only names the next recipient it does not need to know the whole chain ahead of it.*

```python
class Message:
    def __init__(self, sender, recipient, content):
        self.sender = sender
        self.recipient = recipient
        self.content = content

    def __repr__(self):
        return f"Message({self.sender} -> {self.recipient}: {self.content!r})"


class Agent:
    def __init__(self, name):
        self.name = name

    def handle(self, message):
        raise NotImplementedError


class ResearcherAgent(Agent):
    """Gathers facts about a topic, then hands off to the writer."""

    FACTS = {
        "solar panels": [
            "Solar panel efficiency has risen from about 15 percent to over 22 percent in a decade.",
            "Installation costs have dropped by more than half since 2010.",
        ]
    }

    def handle(self, message):
        topic = message.content
        facts = self.FACTS.get(topic, [])
        return Message(self.name, "writer", {"topic": topic, "facts": facts})


class WriterAgent(Agent):
    """Turns researched facts into a short final answer for the user."""

    def handle(self, message):
        topic = message.content["topic"]
        facts = message.content["facts"]
        summary = f"About {topic}: " + " ".join(facts)
        return Message(self.name, "user", summary)


if __name__ == "__main__":
    researcher = ResearcherAgent("researcher")
    writer = WriterAgent("writer")

    goal = Message("user", "researcher", "solar panels")
    print(goal)

    handoff = researcher.handle(goal)
    print(handoff)

    final = writer.handle(handoff)
    print(final)

# Output:
# Message(user -> researcher: 'solar panels')
# Message(researcher -> writer: {'topic': 'solar panels', 'facts': ['Solar panel efficiency has risen from about 15 percent to over 22 percent in a decade.', 'Installation costs have dropped by more than half since 2010.']})
# Message(writer -> user: 'About solar panels: Solar panel efficiency has risen from about 15 percent to over 22 percent in a decade. Installation costs have dropped by more than half since 2010.')

```

---

## 3. How It Works

### 3.1 Routing a task between agents step by step

> 💡 **Step-by-step workflow**
> 
> - The coordinator sends the first message toward the researcher carrying the goal.
> - The researcher gathers facts and hands off a new message addressed to the writer.
> - The coordinator checks whether the newest message's recipient is the user.
> - If not it routes the message to whichever agent is named next.
> - The writer turns the facts into a draft and addresses the result to the user.
> - Once a message is addressed to the user the coordinator delivers it as the final answer.

![The coordinator sends an initial message routes it to the matching agent that handles it and returns a new message for the next hop. If the recipient is not the user this repeats and once it is the final answer is delivered](images/build-your-own-multi-agent-framework/1786049430662-434461609.png)

*The coordinator only routes messages it never does any agent's actual work itself.*

### 3.2 A supervisor deciding which agent goes next

A fixed chain researcher then writer then done works until the shared goal needs a variable number of steps. A supervisor fixes that by looking at what is missing from the shared context not a hardcoded position in a list.

Instead of asking "what comes after the researcher" a supervisor asks "what does the context still need". If facts are missing route to the researcher. If a draft is missing route to the writer. If nothing is missing stop.

That single change is what lets the same supervisor handle a goal that needs one round of research or five without any code changes to the agents themselves.

```python
class SupervisorAgent:
    """Looks at the shared context after every hop and decides which named
    agent should run next, instead of following a fixed chain."""

    def __init__(self, agents):
        self.agents = agents  # name -> callable(context) -> context

    def decide_next(self, context):
        if "facts" not in context:
            return "researcher"
        if "draft" not in context:
            return "writer"
        return None

    def run(self, context, max_hops=10):
        trace = []
        hops = 0
        while hops < max_hops:
            next_agent = self.decide_next(context)
            if next_agent is None:
                trace.append("supervisor: work complete, stopping")
                break
            trace.append(f"supervisor: routing to {next_agent}")
            context = self.agents[next_agent](context)
            hops += 1
        return context, trace


def researcher_step(context):
    context["facts"] = [f"fact about {context['topic']}"]
    return context


def writer_step(context):
    context["draft"] = f"Report on {context['topic']}: " + " ".join(context["facts"])
    return context


if __name__ == "__main__":
    supervisor = SupervisorAgent({"researcher": researcher_step, "writer": writer_step})
    context = {"topic": "wind turbines"}
    final_context, trace = supervisor.run(context)
    for line in trace:
        print(line)
    print("final:", final_context)

# Output:
# supervisor: routing to researcher
# supervisor: routing to writer
# supervisor: work complete, stopping
# final: {'topic': 'wind turbines', 'facts': ['fact about wind turbines'], 'draft': 'Report on wind turbines: fact about wind turbines'}

```

---

## 4. Architecture and System Design

### 4.1 Architecture diagram

![A user goal reaches the coordinator that keeps an agent registry and a shared context checks a loop guard that can stop the run on a hop limit and runs a termination check that delivers the final answer once the goal is met](images/build-your-own-multi-agent-framework/1786049432396-355220184.png)

*The loop guard and the termination check are the two safety pieces that keep routing from running forever.*

### 4.2 Preventing agents from looping forever

A routing bug is easy to introduce and hard to notice: an agent that hands a message right back to itself or two agents that keep handing off to each other without making progress.

Two independent limits catch this. A hard cap on total hops stops any run that goes on too long. A repeat check stops the narrower case where the same agent gets routed to over and over with no other agent involved.

Neither limit needs to understand what the agents actually do. They only look at the routing history that makes them safe to apply to any multi-agent system regardless of what its agents are for.

```python
class LoopGuard:
    """Caps total hops and also detects an agent being revisited too many
    times in a row, which usually means a routing bug, not real progress."""

    def __init__(self, max_hops=8, max_repeats=2):
        self.max_hops = max_hops
        self.max_repeats = max_repeats

    def check(self, history_so_far, next_agent):
        if len(history_so_far) >= self.max_hops:
            return False, f"stopping: hit max_hops={self.max_hops}"
        recent = (history_so_far + [next_agent])[-self.max_repeats:]
        if len(recent) == self.max_repeats and all(a == next_agent for a in recent):
            return False, f"stopping: {next_agent} repeated {self.max_repeats} times in a row"
        return True, "ok"


def run_guarded(route_fn, start, guard):
    history = []
    current = start
    while True:
        allowed, reason = guard.check(history, current)
        if not allowed:
            return history, reason
        history.append(current)
        next_agent = route_fn(current)
        if next_agent is None:
            return history, "stopping: reached the user"
        current = next_agent


def flaky_route(agent):
    # Simulates a routing bug: the writer keeps handing back to itself.
    return "writer"


if __name__ == "__main__":
    guard = LoopGuard(max_hops=8, max_repeats=2)
    history, reason = run_guarded(flaky_route, "researcher", guard)
    print("history:", history)
    print(reason)

# Output:
# history: ['researcher', 'writer']
# stopping: writer repeated 2 times in a row

```

---

## 5. Examples

> 💡 **Real-world production example**
> 
> A coding assistant splits a task into a planner agent a coding agent and a review agent with a supervisor deciding which one runs next based on what the shared context is missing.
> 
> The planner hands off a task list. The coding agent hands off a diff. The review agent hands off approval or a list of issues that routes right back to the coding agent if anything failed.
> 
> The loop only ends once the review agent hands off approval that is exactly the termination condition the coordinator watches for.

A customer support system routes a ticket from a triage agent to a specialist agent and finally to a response-writing agent using the same message-passing shape shown in section 3.

A research assistant with a fact-gathering agent and a summarizing agent uses the exact researcher-writer pair built in this project just with a different topic each time.

None of these examples need a different framework. They need the same coordinator and the same handoff mechanism wired up with different agents.

---

## 6. Code Implementation

This section builds the framework from scratch in two layers: a minimal Agent base class first then a Supervisor that routes between a researcher and a writer.

The base class below defines the contract every agent must follow. It does nothing on its own it only guarantees that handle() exists and raises a clear error if a subclass forgets to implement it.

```python
class Message:
    def __init__(self, sender, recipient, content):
        self.sender = sender
        self.recipient = recipient
        self.content = content

    def __repr__(self):
        return f"Message({self.sender} -> {self.recipient}: {self.content!r})"


class Agent:
    """Base class every specialized agent extends. Subclasses only need to
    implement handle(), the base class defines nothing about what work
    actually happens."""

    def __init__(self, name):
        self.name = name

    def handle(self, message):
        raise NotImplementedError(f"{self.name} must implement handle()")

    def __repr__(self):
        return f"Agent({self.name})"


if __name__ == "__main__":
    base = Agent("generic")
    print(base)
    try:
        base.handle(Message("user", "generic", "hello"))
    except NotImplementedError as e:
        print("expected error:", e)

# Output:
# Agent(generic)
# expected error: generic must implement handle()

```

With the base class in place a Supervisor can own the shared context and decide which agent runs next rather than each agent needing to know who comes after it.

The Supervisor below routes between a ResearcherAgent and a WriterAgent using the same missing-context logic from section 3.2 and stops the moment a draft exists.

```python
class Message:
    def __init__(self, sender, recipient, content):
        self.sender = sender
        self.recipient = recipient
        self.content = content


class Agent:
    def __init__(self, name):
        self.name = name

    def handle(self, message):
        raise NotImplementedError


class ResearcherAgent(Agent):
    def handle(self, message):
        topic = message.content
        facts = [f"{topic} adoption has grown every year since 2015.",
                 f"Costs for {topic} have fallen sharply in the last decade."]
        return Message(self.name, "supervisor", {"topic": topic, "facts": facts})


class WriterAgent(Agent):
    def handle(self, message):
        topic = message.content["topic"]
        facts = message.content["facts"]
        draft = f"{topic.title()}: " + " ".join(facts)
        return Message(self.name, "supervisor", {"draft": draft})


class Supervisor:
    """Owns the shared context, decides which agent runs next based on
    what is missing from it, and stops once a draft exists."""

    def __init__(self, agents):
        self.agents = agents

    def next_agent(self, context):
        if "facts" not in context:
            return "researcher"
        if "draft" not in context:
            return "writer"
        return None

    def run(self, topic, max_hops=6):
        context = {"topic": topic}
        trace = []
        hops = 0
        while hops < max_hops:
            target = self.next_agent(context)
            if target is None:
                break
            agent = self.agents[target]
            payload = context["topic"] if target == "researcher" else context
            reply = agent.handle(Message("supervisor", target, payload))
            context.update(reply.content)
            trace.append(f"ran {target}")
            hops += 1
        return context, trace


if __name__ == "__main__":
    supervisor = Supervisor({
        "researcher": ResearcherAgent("researcher"),
        "writer": WriterAgent("writer"),
    })
    context, trace = supervisor.run("battery recycling")
    for line in trace:
        print(line)
    print("final context:", context)

# Output:
# ran researcher
# ran writer
# final context: {'topic': 'battery recycling', 'facts': ['battery recycling adoption has grown every year since 2015.', 'Costs for battery recycling have fallen sharply in the last decade.'], 'draft': 'Battery Recycling: battery recycling adoption has grown every year since 2015. Costs for battery recycling have fallen sharply in the last decade.'}

```

Both agents only know how to handle a message addressed to them. The Supervisor is the only piece that knows the overall shape of the goal.

The two sections below extend this same base in different directions: a shared blackboard instead of point-to-point messages and a termination rule based on quality rather than a fixed hop count.

### 6.1 Going further: a shared blackboard instead of point-to-point messages

Passing the whole context through every message works but it means every agent reads and writes the same growing payload. A blackboard makes that shared state explicit instead of implicit.

```python
class Blackboard:
    """A shared dict every agent reads from and writes to directly,
    instead of passing the full payload through each message."""

    def __init__(self):
        self.data = {}

    def write(self, key, value):
        self.data[key] = value

    def read(self, key, default=None):
        return self.data.get(key, default)


def researcher_agent(blackboard):
    topic = blackboard.read("topic")
    blackboard.write("facts", [f"{topic} is a growing market segment."])


def writer_agent(blackboard):
    topic = blackboard.read("topic")
    facts = blackboard.read("facts", [])
    blackboard.write("draft", f"{topic}: " + " ".join(facts))


if __name__ == "__main__":
    board = Blackboard()
    board.write("topic", "grid-scale batteries")

    researcher_agent(board)
    print("after researcher:", board.data)

    writer_agent(board)
    print("after writer:", board.data)

# Output:
# after researcher: {'topic': 'grid-scale batteries', 'facts': ['grid-scale batteries is a growing market segment.']}
# after writer: {'topic': 'grid-scale batteries', 'facts': ['grid-scale batteries is a growing market segment.'], 'draft': 'grid-scale batteries: grid-scale batteries is a growing market segment.'}

```

### 6.2 Stopping when the supervisor decides the work is actually done

A fixed hop count stops a run but it does not know whether the work is actually good. A quality-based termination checks the content of the shared context itself.

![The Agent Researcher and Writer classes feed into Supervisor.run that reads and writes shared context decides the next agent and checks whether the draft is ready before stopping](images/build-your-own-multi-agent-framework/1786049434060-841648088.png)

*The termination check and the routing decision both read the same shared context nothing extra is passed between them.*

```python
class ReviewingSupervisor:
    """Stops the moment a draft actually satisfies a quality check,
    instead of stopping after a fixed number of hops."""

    def __init__(self, min_facts=2):
        self.min_facts = min_facts

    def is_done(self, context):
        return len(context.get("facts", [])) >= self.min_facts and "draft" in context

    def run(self, topic, researcher, writer, max_hops=6):
        context = {"topic": topic, "facts": []}
        trace = []
        hops = 0
        while not self.is_done(context) and hops < max_hops:
            if len(context["facts"]) < self.min_facts:
                context["facts"].append(researcher(topic, len(context["facts"])))
                trace.append(f"researcher added fact {len(context['facts'])}")
            else:
                context["draft"] = writer(topic, context["facts"])
                trace.append("writer produced draft")
            hops += 1
        return context, trace


def researcher_fn(topic, n):
    return f"{topic} fact number {n + 1}"


def writer_fn(topic, facts):
    return f"{topic}: " + "; ".join(facts)


if __name__ == "__main__":
    supervisor = ReviewingSupervisor(min_facts=2)
    context, trace = supervisor.run("fusion power", researcher_fn, writer_fn)
    for line in trace:
        print(line)
    print("done:", supervisor.is_done(context))
    print("final:", context)

# Output:
# researcher added fact 1
# researcher added fact 2
# writer produced draft
# done: True
# final: {'topic': 'fusion power', 'facts': ['fusion power fact number 1', 'fusion power fact number 2'], 'draft': 'fusion power: fusion power fact number 1; fusion power fact number 2'}

```

---

## 7. Testing Your Code

A multi-agent framework is easy to test because each agent is a small isolated class with an obvious checkable output for a given message.

The tests below check three things: the researcher hands off to the writer with the right shape of content the writer hands off a correctly formatted answer to the user and the base Agent class refuses to run without a real handle() implementation.

None of these tests need a real language model. They only need the classes and a couple of fixed inputs.

```python
class Message:
    def __init__(self, sender, recipient, content):
        self.sender = sender
        self.recipient = recipient
        self.content = content


class Agent:
    def __init__(self, name):
        self.name = name

    def handle(self, message):
        raise NotImplementedError


class ResearcherAgent(Agent):
    def handle(self, message):
        return Message(self.name, "writer", {"topic": message.content, "facts": ["fact one", "fact two"]})


class WriterAgent(Agent):
    def handle(self, message):
        facts = message.content["facts"]
        return Message(self.name, "user", f"{message.content['topic']}: " + " ".join(facts))


def test_researcher_hands_off_to_writer():
    researcher = ResearcherAgent("researcher")
    reply = researcher.handle(Message("user", "researcher", "solar"))
    assert reply.recipient == "writer"
    assert reply.content["topic"] == "solar"
    assert len(reply.content["facts"]) == 2


def test_writer_hands_off_to_user():
    writer = WriterAgent("writer")
    reply = writer.handle(Message("researcher", "writer", {"topic": "solar", "facts": ["a", "b"]}))
    assert reply.recipient == "user"
    assert reply.content == "solar: a b"


def test_base_agent_requires_subclass():
    agent = Agent("generic")
    raised = False
    try:
        agent.handle(Message("user", "generic", "x"))
    except NotImplementedError:
        raised = True
    assert raised is True


if __name__ == "__main__":
    test_researcher_hands_off_to_writer()
    test_writer_hands_off_to_user()
    test_base_agent_requires_subclass()
    print("all tests passed")

# Output:
# all tests passed

```

---

## 8. Libraries and Ecosystem

| Library | What it gives you | When to reach for it |
|---|---|---|
| LangGraph multi-agent | A graph of agents as nodes with explicit routing and shared state between them | Multi-agent systems with complex or conditional handoff logic |
| CrewAI | Named agents with roles tasks and built-in handoff between them | Coordinating a small team of specialized agents quickly |
| AutoGen | Multi-agent conversations with configurable turn-taking | Agents that need to go back and forth not just hand off once |
| Semantic Kernel | Agent orchestration with pluggable planners and shared memory | Teams already standardized on the Semantic Kernel ecosystem |

---

## 9. Advantages and Limitations

| Aspect | Advantage | Limitation |
|---|---|---|
| Specialization | Each agent is simpler to prompt and test because it does one narrow job | More agents means more coordination overhead to design and maintain |
| Traceability | Every handoff is a visible message easy to log and replay | A poorly designed termination condition can still route forever without a guard |
| Reusability | A researcher or writer agent built for one project can be reused in another | Agents that quietly depend on undocumented context keys are hard to reuse safely |

---

## 10. Best Practices

- Give every agent one clear job an agent doing two unrelated things is a sign it should be split.
- Keep messages self-contained an agent should not need to ask a previous agent for missing context.
- Cap the number of handoffs a bug in the routing logic should not spin forever between two agents.
- Base termination on the actual shared context not just a fixed number of hops.
- Log every handoff sender recipient and a short summary of the content since debugging a multi-agent run without a trace is close to impossible.
- Test each agent in isolation before wiring the whole group together through the coordinator.

---

## 11. Common Mistakes and How to Avoid Them

Most multi-agent bugs come from treating message passing and termination as an afterthought instead of a first-class part of the design.

| Mistake | Why it hurts | Fix |
|---|---|---|
| One agent trying to research and write at the same time | Neither job gets done as well as it would on its own | Split into agents with one clear responsibility each as shown in section 6 |
| No limit on handoffs between agents | A routing bug turns into an infinite loop between two agents | Add a loop guard that caps hops and detects repeats as shown in section 4.2 |
| Stopping only on a fixed hop count | A run can stop before the work is actually finished or waste hops after it already is | Base the stop condition on the shared context as shown in section 6.2 |

---

## 12. Real Company Usage

Coding assistants that split planning coding and reviewing across separate agents are running this exact pattern each agent handing its output to the next through a shared context.

Customer support platforms that route a ticket from a triage agent to a specialist agent and finally to a response-writing agent use the same message-passing shape built in this project.

---

## 13. Hands-on Project: Build and Extend It

Build the Agent base class and the Supervisor from section 6 first then confirm your output matches what is shown above before extending either one.

- Add a fact-checking agent that runs between the researcher and the writer.
- Give the researcher a second topic and confirm the whole chain still works unchanged.
- Add a loop guard to the Supervisor from section 6 using the LoopGuard class from section 4.2.
- Swap the point-to-point messages for the Blackboard pattern from section 6.1.
- Add a rule that lets an agent hand a message back to a previous agent not just forward to the next one.
- Let two agents run in parallel when neither one depends on the other's output yet.

![A base framework is extended in four directions: a fact-checking agent a shared blackboard a loop guard and parallel agents](images/build-your-own-multi-agent-framework/1786049435691-692229657.png)

*Each extension is independent add them one at a time and test after each.*

---

## 14. Production Tips and Debugging

Structured logs are the difference between debugging a stuck multi-agent run in five minutes and re-running it with print statements sprinkled in.

Log the hop number the sender the recipient and a short summary of the content as one JSON line per handoff. That format is easy to search and easy to ship to any log aggregator.

When a run stalls in production the hop number is usually the fastest way to tell whether an agent is stuck in a loop or the shared context is simply missing something no agent can supply.

```python
import json


def log_handoff(sender, recipient, content_summary, hop):
    record = {
        "hop": hop,
        "sender": sender,
        "recipient": recipient,
        "summary": content_summary,
        "ts": 1732000000,  # fixed for deterministic output in this demo
    }
    print(json.dumps(record))


if __name__ == "__main__":
    log_handoff("user", "researcher", "goal: battery recycling", hop=1)
    log_handoff("researcher", "writer", "2 facts gathered", hop=2)
    log_handoff("writer", "user", "draft ready, 1 paragraph", hop=3)

# Output:
# {"hop": 1, "sender": "user", "recipient": "researcher", "summary": "goal: battery recycling", "ts": 1732000000}
# {"hop": 2, "sender": "researcher", "recipient": "writer", "summary": "2 facts gathered", "ts": 1732000000}
# {"hop": 3, "sender": "writer", "recipient": "user", "summary": "draft ready, 1 paragraph", "ts": 1732000000}

```

---

## 15. Performance at Scale

A single multi-agent conversation running one hop at a time is fine for one user. A platform running thousands of independent conversations at once needs a way to spread that work across a fixed pool of workers.

Each conversation is independent of every other one so this scales by batching run a fixed number of conversations at a time and pull the next one as soon as a worker frees up.

```python
from collections import deque


def run_many_conversations(topics, worker_count):
    """Simulates running many independent multi-agent conversations across
    a fixed pool of workers, batching so at most worker_count run at once."""
    queue = deque(topics)
    batches = []
    while queue:
        batch = [queue.popleft() for _ in range(min(worker_count, len(queue)))]
        batches.append(batch)
    return batches


if __name__ == "__main__":
    topics = [f"topic_{i}" for i in range(1, 8)]
    batches = run_many_conversations(topics, worker_count=3)
    for i, batch in enumerate(batches, start=1):
        print(f"batch {i}: {batch}")

# Output:
# batch 1: ['topic_1', 'topic_2', 'topic_3']
# batch 2: ['topic_4', 'topic_5', 'topic_6']
# batch 3: ['topic_7']

```

![Many independent conversations sit in a queue a worker pool pulls from that queue each worker runs its own supervisor instance and every instance writes its results to a shared results store](images/build-your-own-multi-agent-framework/1786049437172-452436576.png)

*Each supervisor instance stays independent only the results store is shared.*

---

## 16. Frequently Asked Questions

Q: Why not just use one agent with a long detailed prompt instead of splitting into several?

A: A single prompt trying to research and write at once tends to blur both jobs. Separate agents with narrow roles are each easier to prompt well easier to test and easier to replace individually.

Q: Does the coordinator or supervisor need to know what each agent actually does?

A: No. It only needs to know each agent's name and how to route a message to it or in the Supervisor's case what the shared context is missing. Neither one needs to know a researcher looks up facts internally.

Q: What stops two agents from handing messages back and forth forever?

A: A loop guard like the one in section 4.2 that caps total hops and also catches an agent being routed to repeatedly with no progress.

Q: Is a fixed hop count enough for a termination condition?

A: It stops a run but it does not know whether the work is actually finished. Section 6.2 shows a termination check that looks at the shared context instead stopping only once a draft actually exists.

Q: Can agents run in parallel instead of one after another?

A: Yes if they do not depend on each other's output. The Supervisor here runs one agent at a time for clarity but nothing about messages or shared context requires that only an agent waiting on another agent's result does.

---

## 17. Quick Reference

The table below is a fast lookup for the core pieces built in this project useful when wiring a multi-agent framework into a bigger system.

| Piece | Role |
|---|---|
| Message | Carries a sender a recipient and content between agents |
| Agent | Base class every specialized agent extends defines the handle() contract |
| Supervisor.run(topic) | Routes between agents based on what the shared context is missing |
| Blackboard | A shared dict agents read and write directly instead of passing full payloads |
| LoopGuard | Caps total hops and catches an agent being repeated without progress |

---

## 18. Self-Check: Test Your Understanding

1. Explain in one sentence why splitting research and writing into two agents beats one agent doing both.

2. Walk through what next_agent returns in section 6's Supervisor when the context has facts but no draft yet.

3. Describe what could go wrong if the Supervisor from section 6 had no loop guard and next_agent had a bug.

4. Explain the difference between the message-passing style in section 2 and the blackboard style in section 6.1.

5. Describe a real task from your own work that could be modeled as two or three specialized agents and name what each one's message would carry.

---

## 19. Summary

A multi-agent framework is a set of narrow specialized agents plus a coordinator or supervisor that routes messages between them toward one shared goal.

The researcher and writer pair built here is small on purpose. The same message-passing and handoff shape scales to far larger teams of agents each one still doing exactly one job.

A loop guard and a real termination condition are not optional extras they are what keeps a multi-agent system from spinning forever or stopping before the work is actually done.

Once messages handoffs and supervised routing feel obvious the bigger multi-agent frameworks in this course will look like variations on this same loop not entirely new ideas.

