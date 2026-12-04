# AI Agents vs Agentic Workflows

*AI Engineer › AI Agent Development › Introduction to AI Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-ai-agents-vs-agentic-workflows

By now you know that an agent lets the LLM choose its own steps. But many real AI products use several LLM calls in a row and still are not agents. These are called agentic workflows. Telling the two apart is one of the most useful design skills in this whole course.

![A workflow that runs LLM step 1 then LLM step 2 then a code step in a fixed line and an agent where the LLM decides the next step and loops through a tool until done](../images/aad-ai-agents-vs-agentic-workflows/overview.png)

*A workflow runs steps in a line that a developer drew. An agent loops and decides each step as it goes.*

In this lesson you will see both in one company. You will learn the five common workflow patterns and a quick test to choose between a workflow and an agent.

---

## 1. Understanding Workflows and Agents

The two ideas look alike from the outside because both use LLMs and tools. The difference is in who draws the path.

### 1.1 What Is an Agentic Workflow?

An agentic workflow is a system where LLM calls and tools run along a path that a developer fixed in advance. Each step may use an LLM to read or write or judge something. But the order of steps is decided by code. Every input travels the same road.

### 1.2 What Is an Agent Again?

In an agent the LLM decides the path while it works. It looks at the latest result and chooses the next tool. Two inputs can lead to two very different roads.

### 1.3 Where This Split Comes From

Anthropic made this split popular in its guide *Building Effective Agents*. It describes workflows as systems where LLMs and tools follow predefined code paths. It describes agents as systems where the LLM dynamically directs its own process and tool usage. The guide also advises starting with the simplest solution and adding agent behaviour only when it is truly needed.

Be aware that not everyone uses the words this way. Andrew Ng and many blog posts use *agentic workflow* loosely for any multi step LLM system including full agents. In this course we follow the Anthropic meaning. A workflow has a path fixed in code and an agent chooses its own path.

> 💡 **Think of It Like This**
> 
> Think of a busy dhaba kitchen during lunch. Every order of dal tadka goes through the same stations. One cook boils the dal. Another makes the tadka. A third plates it with rice. Each cook uses skill but the order of stations never changes. That is a workflow.
> 
> Now the owner notices that customers have been complaining all week. Nobody can write the steps for that in advance. He tastes the food and checks the supplier bills and talks to the staff. Each finding tells him where to look next. That is an agent.
> 
> **Repeating the same dish needs a workflow. Solving a new problem needs an agent.**

---

## 2. A Real Story: One Startup Two Problems

A fintech startup in Gurugram is hiring backend engineers. Within one month it faces two problems that look similar but need different designs.

### 2.1 Problem One: Screening 300 Resumes

Ritu runs hiring. Three hundred resumes have arrived for one backend role. Every resume needs the same treatment. Pull out the skills. Score them against the job needs. Send an interview invite to strong profiles and a polite rejection to the rest.

![The resume workflow from resume to an LLM skill extraction step to an LLM scoring step to a red check on score 70 that sends an invite or a rejection](../images/aad-ai-agents-vs-agentic-workflows/resume-workflow.png)

*The screening workflow. Two LLM steps and one fixed rule. Every resume follows the exact same path.*

The steps never change from one resume to the next. So a workflow is perfect here. It is cheap to run and easy to test and Ritu can explain every decision to a candidate.

### 2.2 Problem Two: Why Did Applications Drop?

In March the number of applications suddenly falls from 300 to 172. Varun the engineering manager asks: *What happened?* Nobody can write the steps for this in advance. The answer could be a broken job post or a lower salary band or a bug in the careers page.

This calls for an agent. Each finding decides where to look next.

![The hiring funnel agent comparing February and March by source and finding that Naukri dropped by 128 and then checking that its job post expired](../images/aad-ai-agents-vs-agentic-workflows/funnel-run.png)

*The funnel agent at work. It chose to inspect only the one source that fell.*

> 💡 **Step by Step**
> 
> - The agent counts applications by source for February.
> - It counts them again for March and sees that only Naukri fell. It dropped by 128.
> - Since only one source fell it checks that source's job post and finds it expired on 3 March.
> - It reports the cause and the fix. Renew the post.

Look at step 3. If LinkedIn had fallen instead the agent would have checked LinkedIn. A workflow cannot do that because its path is fixed before it sees any data.

---

## 3. The Key Differences

The two problems at the startup show the differences clearly. Here they are in detail.

- **Who Draws the Path:** In a workflow the developer draws the path in code. In an agent the LLM draws the path at run time based on what it finds.
- **How Predictable It Is:** A workflow takes the same number of steps every time. You can tell Ritu that screening one resume costs exactly two LLM calls. An agent may take three steps today and eight tomorrow.
- **How You Test It:** A workflow is tested step by step like normal software. You check that the scoring step gives sensible scores. An agent is tested by running many full tasks and measuring how often it reaches the right answer.
- **What It Handles:** A workflow shines on high volume work that repeats. An agent shines on open ended problems where the steps depend on findings.

| Point | Agentic Workflow | AI Agent |
|---|---|---|
| Who decides the order of steps | The developer in code | The LLM while running |
| Steps per input | Fixed | Varies |
| Cost per input | Known in advance | Changes from task to task |
| Best for | Repeating tasks at high volume | Open problems with unknown steps |
| Testing | Test each step | Test many full runs |
| Example at the startup | Resume screening | Finding why applications dropped |

---

## 4. Five Common Workflow Patterns

The same Anthropic guide lists five workflow patterns that appear again and again in real products. Knowing them by name helps you design faster. The **Agentic Workflows and Orchestration** module later in this course builds each one in code.

### 4.1 The Five Patterns

| Pattern | How It Works | Example |
|---|---|---|
| Prompt chaining | The output of one LLM call becomes the input of the next | Write an outline then check it then write the full article |
| Routing | One LLM call classifies the input and sends it down a matching path | Send billing tickets and technical tickets to different handlers |
| Parallelization | Several LLM calls run at the same time and their results are combined | Check a resume for skills and for red flags together |
| Orchestrator and workers | A central LLM splits a task into parts and hands them to worker LLMs | Update the same function across many code files |
| Evaluator and optimizer | One LLM writes and another reviews in a loop until it passes | Polish a Hindi to English translation until the reviewer approves |

### 4.2 Where Workflows Start to Look Like Agents

Notice the last two patterns. In orchestrator and workers the central LLM decides how to split the task. In evaluator and optimizer the loop runs until a check passes. Both give the LLM a little control over the path. They sit closest to agents on the scale.

### 4.3 Mixing Both

Real products often put one inside the other. A support system may use routing as a workflow to sort tickets. Then the hard tickets go to an agent that investigates. Choosing well for each part is better than forcing one style everywhere.

---

## 5. How to Choose

You will face this choice in almost every AI project. Here is a quick way to decide.

### 5.1 The One Question Test

![A decision that asks whether the steps can be written in advance and leads to a workflow when yes and to an agent when the steps rely on what is found](../images/aad-ai-agents-vs-agentic-workflows/choose.png)

*Ask one question. Can you write the steps before you see the data?*

Imagine writing the steps on a whiteboard before the task starts. If you can do it and the steps hold for nearly every input then build a workflow. When the right next step depends on what the last step found then you need an agent.

### 5.2 Signs You Need an Agent

- The task sounds like a question such as *why* or *find out*.
- Different inputs need different tools.
- The number of steps is unknown at the start.
- A human expert would need to think between steps.

### 5.3 Signs a Workflow Is Enough

- The same steps work for nearly every input.
- Volume is high and cost per item matters.
- Every decision must be easy to explain or audit.
- You can list all the steps before writing any code.

> **Golden Rule**
> 
> Try a workflow first. Move to an agent only when the steps truly cannot be written in advance.

---

## 6. Build Both in Python

Let us build both of the startup's systems in one file. Here the screening workflow runs the same three steps for every resume. The funnel agent decides each step from the data it has already seen. The `decide` function plays the LLM role as in earlier lessons.

### 6.1 The Full Code

```python
REQUIRED = ["python", "sql", "docker", "aws"]

RESUMES = [
    {"name": "Aditya", "text": "Backend developer. Python and SQL and Docker on AWS for 3 years."},
    {"name": "Sneha", "text": "Frontend developer. React and CSS and some Python."},
]

APPLICATIONS = {
    "february": {"naukri": 140, "linkedin": 110, "referral": 50},
    "march": {"naukri": 12, "linkedin": 110, "referral": 50},
}

JOB_POSTS = {"naukri": "expired on 3 March", "linkedin": "live", "referral": "live"}


def extract_skills(text):
    return [skill for skill in REQUIRED if skill in text.lower()]


def score(skills):
    return round(100 * len(skills) / len(REQUIRED))


def screening_workflow(resume):
    skills = extract_skills(resume["text"])
    points = score(skills)
    action = "send interview invite" if points >= 70 else "send polite rejection"
    return f"{resume['name']}: skills {skills} score {points} -> {action}"


def count_by_source(month):
    return APPLICATIONS[month]


def check_job_post(source):
    return {"source": source, "status": JOB_POSTS[source]}


TOOLS = {"count_by_source": count_by_source, "check_job_post": check_job_post}


def decide(memory):
    if "february" not in memory:
        return {"tool": "count_by_source", "args": {"month": "february"}, "save_as": "february"}
    if "march" not in memory:
        return {"tool": "count_by_source", "args": {"month": "march"}, "save_as": "march"}
    drops = {s: memory["february"][s] - memory["march"][s] for s in memory["february"]}
    worst = max(drops, key=drops.get)
    if drops[worst] <= 0:
        return {"finish": "No source dropped. The funnel looks normal."}
    if "post" not in memory:
        print(f"    Agent thinks: {worst} fell by {drops[worst]}. Checking its job post.")
        return {"tool": "check_job_post", "args": {"source": worst}, "save_as": "post"}
    post = memory["post"]
    if post["status"] != "live":
        return {"finish": f"Applications fell because the {worst} job post {post['status']}. Renew it to win back about {drops[worst]} applications a month."}
    return {"finish": f"{worst} fell by {drops[worst]} but its post is live. A human should look deeper."}


def run_agent(max_steps=6):
    memory = {}
    for step in range(1, max_steps + 1):
        decision = decide(memory)
        if "finish" in decision:
            return decision["finish"]
        name = decision["tool"]
        result = TOOLS[name](**decision["args"])
        memory[decision["save_as"]] = result
        print(f"  Step {step}: {name}({decision['args']}) -> {result}")
    return "Stopped: step limit reached."


if __name__ == "__main__":
    print("Workflow. The same steps for every resume:")
    for resume in RESUMES:
        print(" ", screening_workflow(resume))
    print()
    print("Agent. Steps chosen from what the data shows:")
    print("Answer:", run_agent())
```

### 6.2 What You Will See

Save the file as `hiring.py` and run `python hiring.py`.

```text
Workflow. The same steps for every resume:
  Aditya: skills ['python', 'sql', 'docker', 'aws'] score 100 -> send interview invite
  Sneha: skills ['python'] score 25 -> send polite rejection

Agent. Steps chosen from what the data shows:
  Step 1: count_by_source({'month': 'february'}) -> {'naukri': 140, 'linkedin': 110, 'referral': 50}
  Step 2: count_by_source({'month': 'march'}) -> {'naukri': 12, 'linkedin': 110, 'referral': 50}
    Agent thinks: naukri fell by 128. Checking its job post.
  Step 3: check_job_post({'source': 'naukri'}) -> {'source': 'naukri', 'status': 'expired on 3 March'}
Answer: Applications fell because the naukri job post expired on 3 March. Renew it to win back about 128 applications a month.
```

### 6.3 How the Code Works

1. **The workflow.** `screening_workflow` always runs extract then score then one rule. In a real product the first two steps would be LLM calls. The order never changes.
2. **The agent tools.** `count_by_source` and `check_job_post` are simple lookups that stand in for a hiring database and a job board API.
3. **Data driven steps.** `decide` works out which source fell the most and only checks the post for that source. The step depends on the data.
4. **Honest endings.** When the post is live the agent says that a human should look deeper instead of inventing a reason.

### 6.4 Try These Changes Yourself

1. Change the Naukri post status to live. The agent should say that a human should look deeper.
2. Make March numbers the same as February. The agent should report that the funnel looks normal.
3. Add a fifth skill to `REQUIRED` and see how the workflow scores change for both resumes.

---

## 7. Real World Examples

Here is how this split shows up in products that companies build every day.

### 7.1 Workflow or Agent?

| Product | Best Design | Why |
|---|---|---|
| Summarise every support call into a ticket | Workflow | Same steps for every call |
| Translate product pages into Tamil and Marathi | Workflow with an evaluator loop | Fixed steps plus a quality check |
| Sort incoming emails into departments | Routing workflow | Classify then forward |
| Investigate why a payment failed for one customer | Agent | Each finding decides the next check |
| Fix a bug reported in a GitHub issue | Agent | Needs search and edits and tests in an unknown order |

---

## 8. Common Mistakes

Teams often reach for an agent because it sounds more advanced. That usually leads to these problems.

### 8.1 Mistakes Teams Make

- Building an agent for resume screening or other repeating work and then paying for extra LLM calls on every item.
- Building a fixed workflow for an investigation task and then adding endless special branches.
- Calling every multi step LLM pipeline an agent in design documents.
- Skipping step level tests in a workflow because the team assumes LLM steps cannot be tested.
- Not putting a step limit on the agent part of a mixed system.

> **Golden Rule**
> 
> Draw the steps on a whiteboard before you write code. If the drawing holds for every input build a workflow. If it keeps branching build an agent.

---

## 9. Interview Questions

System design rounds for AI roles often include this choice. Explaining it with an example makes your answer stand out.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an agentic workflow? | A system where LLM calls and tools follow a path fixed in code by a developer. |
| How is it different from an agent? | In an agent the LLM decides the path at run time based on what it finds. |
| Name the five workflow patterns from the Anthropic guide. | Prompt chaining and routing and parallelization and orchestrator workers and evaluator optimizer. |
| When would you choose a workflow? | When the steps are known in advance and volume or auditability matters. |
| When would you choose an agent? | When the next step depends on findings and cannot be written beforehand. |

---

## 10. Quick Revision

These points cover everything you need from this lesson. Read them once and you are ready to move on.

### 10.1 Points to Remember

- A workflow runs LLM and tool steps along a path fixed in code.
- An agent lets the LLM choose the path while it works.
- Workflows are cheaper and more predictable and easier to test.
- Agents handle open problems where each step depends on the last result.
- The five workflow patterns are chaining and routing and parallelization and orchestrator workers and evaluator optimizer.
- Start with a workflow and move to an agent only when needed.

### 10.2 What Comes Next

You have now compared agents with software and chatbots and assistants and workflows. In the next lesson **Components of an AI Agent** you will open an agent and study every part inside it.

