# Introduction to Agent Reasoning

*AI Engineer › AI Agent Development › Agent Reasoning Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-introduction-to-agent-reasoning

Ask a good doctor why you have a fever and they will not answer in the first second. They ask a few questions. They think of three or four likely causes and check each one before they write anything. An agent that answers the moment a question arrives skips every one of these checks. Its reply sounds sure but nothing stands behind it. Reasoning is the work an agent does between reading a question and giving its answer.

![A question leads to gathering the facts and then listing possible causes. Each cause is tested against the facts. When one cause fits the agent answers with evidence. When nothing fits it goes back to gather more facts](../images/aad-introduction-to-agent-reasoning/overview.png)

*The agent gathers facts and tests each possible cause before it answers. If nothing fits it looks for more facts.*

This lesson explains what reasoning means inside an agent and why the shape of that reasoning matters. You will meet the reasoning patterns that the rest of **Agent Reasoning Patterns** covers one by one. You will also build a small agent that tests causes against real numbers before it replies.

---

## 1. Understanding Agent Reasoning

A few words appear in every lesson of this module. Here is what each of them means.

- **Reasoning:** The thinking an agent does to move from a question to an answer or an action. It covers gathering facts and comparing options and drawing a conclusion.
- **Reasoning step:** One small move in that thinking. For example fetching last month's reading or ruling out a cause.
- **Hypothesis:** A possible explanation that has not been checked yet. Summer AC use is a hypothesis until the numbers confirm it.
- **Evidence:** A fact from a tool or a record that supports or rules out a hypothesis.
- **Trace:** The written record of every step the agent took and what it found. People read traces to debug agents.
- **Reasoning pattern:** A fixed shape for the reasoning that you build into the agent's code. ReAct and Reflection and Routing are all patterns.

> 💡 **Think of It Like This**
> 
> Think of a mechanic in Ujjain whose customer says the scooter is losing power. A careless mechanic says it needs a new spark plug and starts unscrewing. A good mechanic first asks when it started. Then they check the fuel and the air filter and the plug one by one.
> 
> Each check either rules a cause out or points to it. The good mechanic replaces only the part the checks point to. So the customer pays for one part instead of three.
> 
> **The complaint is the question. The likely causes are hypotheses. Each check is a reasoning step and what it shows is evidence. The order the mechanic follows every time is the reasoning pattern.**

---

## 2. A Real Story: The Bill That Doubled

Electricity companies get thousands of billing questions after every summer month. Many of them have a simple cause that only shows up when someone checks the numbers.

### 2.1 The Setup

The power distribution company in Ujjain runs a WhatsApp help agent for its consumers. Sunita Joshi lives with her family in Freeganj and usually pays less than Rs 2,000 a month. Her June bill says Rs 4,560. She sends one message. My bill is Rs 4,560 this month and it is usually under Rs 2,000. Why?

### 2.2 What Went Wrong

The first version of the agent sent the question to the model and passed the reply straight back. The model said June is peak summer and AC use pushes the bill up. It even advised the family to run the AC for fewer hours. The answer sounded reasonable. It was also wrong. The family paid the full amount and then filed a complaint at the local office.

### 2.3 Reasoning Before Replying

The team rebuilt the agent so it reasons through fixed steps. It pulls the readings first. It lists the usual causes of a high bill and tests each one against the numbers. Only a cause that the evidence supports can appear in the reply.

![Comparison of an agent that blamed summer AC use without checking any reading against an agent that pulled six months of readings and tested four causes and found two swapped digits in the June reading](../images/aad-introduction-to-agent-reasoning/bill-compare.png)

*Same model on both sides. The second agent checked the facts before it replied.*

> 💡 **Step by Step**
> 
> - The agent fetches the last six meter readings and the units used each month.
> - June shows 720 units. The recent average is 268 and last June was 340.
> - It lists four causes. Summer use or a tariff change or old dues or a reading entered wrong.
> - A hot June could add about 30 percent to last year. That allows at most 442 units so summer use is ruled out.
> - The rates have not changed and there are no old dues. Two more causes are ruled out.
> - The meter photo from the reader's app shows 7480. The typed reading was 7840 with two digits swapped.
> - June really used 360 units. The bill should be Rs 2,040 and the agent raises a correction ticket.

The test for each cause is simple and the reasoning is short. What mattered was that the agent was not allowed to answer before the tests ran.

![Four possible causes of the high bill each lead to a test result. Summer use is ruled out because 720 units is far above 442. Tariff change is ruled out because rates are the same. Old dues are ruled out because they are zero. Reading entered wrong is supported because 7840 was typed while the meter shows 7480](../images/aad-introduction-to-agent-reasoning/cause-tests.png)

*Three causes fall away when the numbers are checked. Only the swapped reading is left standing.*

---

## 3. Answering Versus Reasoning

An LLM can always produce a fluent answer. Reasoning is what makes that answer worth trusting.

| Point | Answer First | Reason Then Answer |
|---|---|---|
| What it uses | Whatever the model already believes | Facts gathered for this exact question |
| Speed | One model call | A few tool calls and model calls |
| Typical failure | A confident reply that fits most cases but not this one | Takes longer and costs a little more |
| Can someone check it? | No. There is nothing behind the reply | Yes. The trace shows every fact and test |
| Best for | Small talk and general questions | Anything about a real account or order or record |

General knowledge questions are fine to answer directly. What is a unit of electricity needs no reasoning steps. Why is my bill high needs them every time because the answer lives in the consumer's own data.

> **Golden Rule**
> 
> When the answer depends on the user's own data the agent must look at that data before it replies.

---

## 4. The Patterns in This Module

Every agent reasons in some shape even when nobody planned that shape. A reasoning pattern is a shape that teams have tested many times and named. Each pattern below gets its own lesson.

| Pattern | The Core Idea | Reach for It When |
|---|---|---|
| ReAct | Think then act with a tool then read the result and repeat | The next step depends on what the last tool returned |
| Plan and Execute | Write the full list of steps first and then run them | The task is long and the steps are known early |
| Reflection | Review your own draft against a checklist before sending it | The output has rules a first draft often misses |
| Self Correction | Read an error or a failed check and fix the attempt | The world gives clear feedback such as a failed query |
| Generator and Critic | One role writes and a separate role judges | Self review is too kind and quality really matters |
| Evaluator Optimizer | Score each attempt and improve it until it passes | There is a clear score and a target to reach |
| Routing | Classify the request and send it to the right handler | Requests are of very different kinds |
| Tool Augmented Reasoning | Hand maths and lookups to tools instead of guessing | The answer needs exact numbers or fresh facts |
| Structured Decisions | Score options on fixed criteria and record why | The same choice must come out the same way every time |

The patterns fall into four families. Some move the agent toward its goal. Some check work and some choose a path. One makes sure the facts inside the reasoning are right.

![Agent reasoning patterns grouped into four families. Moving toward the goal holds ReAct and Plan and Execute. Checking its own work holds Reflection and Self Correction and Generator and Critic and Evaluator Optimizer. Choosing a path holds Routing and Structured Decisions. Getting the facts right holds Tool Augmented reasoning](../images/aad-introduction-to-agent-reasoning/pattern-map.png)

*Nine patterns in four families. Real agents often combine one from each family.*

Patterns combine well. A support agent might route a request first. The chosen handler then runs a ReAct loop and a critic checks the final reply. The later lessons **Reasoning Under Constraints** and **Selecting the Right Reasoning Pattern** show how to pick and mix them.

---

## 5. Where Reasoning Lives

Reasoning can sit in three places. Strong agents use all three and know which one is doing which job.

- **In the prompt:** You ask the model to think through the problem before it answers. This is called chain of thought prompting. It is cheap and helps on simple tasks. The model can still skip a check because nothing forces it.
- **Inside the model:** Reasoning models think on their own before replying and many APIs let you set how much they think through an effort level or a token budget. This helps with hard logic and maths. You still cannot be sure which facts it looked at.
- **In your code:** The pattern itself is control flow that you write. The code decides that facts are gathered first and that every cause is tested. This is the only place where a step cannot be skipped.

Our Ujjain agent used the third kind. The model still wrote the friendly reply to Sunita. The code made sure the reply was built only from causes the evidence supported.

> **Golden Rule**
> 
> Put the steps that must never be skipped in code. Leave only the judgement calls to the model.

### 5.1 Showing Reasoning to Users

Users do not need the full trace. They need the conclusion and the one or two facts that support it. Sunita was told that June's reading was typed as 7840 while the meter shows 7480. That one line made the reply easy to trust. Keep the full trace in your logs for the team that debugs the agent.

---

## 6. Build a Reasoning Agent in Python

This example answers the Ujjain bill question twice. The first agent replies at once. The second gathers facts and tests four causes before it concludes.

### 6.1 The Full Code

```python
TARIFF = [(100, 4.0), (200, 5.5), (None, 7.0)]
FIXED = 120

READINGS = {"Jan": 6050, "Feb": 6260, "Mar": 6490, "Apr": 6760, "May": 7120, "Jun": 7840}
LAST_JUNE_UNITS = 340
METER_PHOTO = {"Jun": 7480}
TARIFF_CHANGED = False
OLD_DUES = 0

QUESTION = "My bill is Rs 4560 this month. It is usually under Rs 2000. Why?"


def bill(units):
    total, left = FIXED, units
    for size, rate in TARIFF:
        part = left if size is None else min(left, size)
        total += part * rate
        left -= part
    return round(total)


def units_for(month):
    months = list(READINGS)
    before = months[months.index(month) - 1]
    return READINGS[month] - READINGS[before]


def answer_first(question):
    return "June is peak summer so AC use pushes the bill up. Try running the AC for fewer hours."


def swaps(number):
    s = str(number)
    out = []
    for i in range(len(s) - 1):
        t = s[:i] + s[i + 1] + s[i] + s[i + 2:]
        if t != s:
            out.append(int(t))
    return out


def test_summer(facts):
    limit = round(facts["last_june"] * 1.3)
    return facts["june_units"] <= limit, f"{facts['june_units']} units but a hot June should be at most {limit}"


def test_tariff(facts):
    return TARIFF_CHANGED, "rates are the same as last year"


def test_dues(facts):
    return OLD_DUES > 0, f"old dues on this bill are Rs {OLD_DUES}"


def test_reading(facts):
    entered = READINGS["Jun"]
    for r in swaps(entered):
        if r == METER_PHOTO["Jun"]:
            return True, f"entered {entered} but the meter photo shows {r}"
    return False, "entered reading matches the meter photo"


CAUSES = [
    ("Summer AC use", test_summer),
    ("Tariff change", test_tariff),
    ("Old dues added", test_dues),
    ("Reading entered wrong", test_reading),
]


def reasoning_agent(question):
    recent = [units_for(m) for m in ["Feb", "Mar", "Apr", "May"]]
    facts = {"june_units": units_for("Jun"), "recent_avg": round(sum(recent) / len(recent)), "last_june": LAST_JUNE_UNITS}
    print("Step 1  Gather facts")
    print(f"        June {facts['june_units']} units  recent average {facts['recent_avg']}  last June {facts['last_june']}")
    print(f"        Billed Rs {bill(facts['june_units'])}")
    print("Step 2  List possible causes")
    for name, _ in CAUSES:
        print(f"        {name}")
    print("Step 3  Test each cause against the facts")
    supported = []
    for name, test in CAUSES:
        ok, why = test(facts)
        print(f"        {'SUPPORTED' if ok else 'RULED OUT'}  {name}: {why}")
        if ok:
            supported.append(name)
    print("Step 4  Conclude and act")
    if supported == ["Reading entered wrong"]:
        right = METER_PHOTO["Jun"] - READINGS["May"]
        print(f"        June used {right} units so the bill should be Rs {bill(right)} not Rs {bill(facts['june_units'])}")
        print(f"        Ticket MP-UJN-2291 raised to correct reading {READINGS['Jun']} to {METER_PHOTO['Jun']}")
    else:
        print(f"        Evidence points to {supported or 'nothing'} so hand over to a person")


print(f"Consumer: {QUESTION}\n")
print("Answer first agent")
print(f"  Reply: {answer_first(QUESTION)}")
print("  Facts checked: 0\n")
print("Reasoning agent")
reasoning_agent(QUESTION)
```

### 6.2 What You Will See

Save the file as `bill_reasoning.py` and run `python bill_reasoning.py`.

```text
Consumer: My bill is Rs 4560 this month. It is usually under Rs 2000. Why?

Answer first agent
  Reply: June is peak summer so AC use pushes the bill up. Try running the AC for fewer hours.
  Facts checked: 0

Reasoning agent
Step 1  Gather facts
        June 720 units  recent average 268  last June 340
        Billed Rs 4560
Step 2  List possible causes
        Summer AC use
        Tariff change
        Old dues added
        Reading entered wrong
Step 3  Test each cause against the facts
        RULED OUT  Summer AC use: 720 units but a hot June should be at most 442
        RULED OUT  Tariff change: rates are the same as last year
        RULED OUT  Old dues added: old dues on this bill are Rs 0
        SUPPORTED  Reading entered wrong: entered 7840 but the meter photo shows 7480
Step 4  Conclude and act
        June used 360 units so the bill should be Rs 2040 not Rs 4560
        Ticket MP-UJN-2291 raised to correct reading 7840 to 7480
```

### 6.3 How the Code Works

1. **bill.** Applies the three tariff slabs and the fixed charge to a number of units.
2. **answer_first.** Stands in for a model that replies with no facts. It returns the same summer answer every time.
3. **CAUSES.** Pairs each possible cause with a test function. Each test returns whether the cause is supported and a short reason.
4. **swaps.** Builds every reading you get by swapping two neighbouring digits. This catches the most common typing mistake.
5. **reasoning_agent.** Gathers the facts and runs every test and then acts only when exactly one cause is supported. Any other result goes to a person.

### 6.4 Try These Changes Yourself

1. Set `OLD_DUES` to 1800 and see the agent hand the case to a person because two causes are now supported.
2. Change the June photo reading to 7840 and watch every cause get ruled out.
3. Add a fifth cause for a faulty meter that is supported when the units are more than three times the recent average.

---

## 7. Common Mistakes

Most reasoning problems come from letting the model answer before the facts are in. A few come from too much reasoning on simple questions.

### 7.1 Mistakes Teams Make

- Sending account questions straight to the model with no data fetched.
- Asking the model to think step by step and assuming that means it checked anything.
- Testing only the first cause that comes to mind and stopping there.
- Running long reasoning on small talk and making every reply slow.
- Showing users the full trace instead of the conclusion and its key fact.
- Keeping no trace at all so nobody can tell why the agent said what it said.

> **Golden Rule**
> 
> A reply about the user's own data must point to the fact it came from.

---

## 8. Interview Questions

Interviewers use these questions to see whether you treat reasoning as a design choice or as a prompt trick.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is reasoning in an AI agent? | The steps that take the agent from a question to an answer or action. Gathering facts and testing options and concluding. |
| What is a reasoning pattern? | A tested shape for that thinking that is built into the agent's code. ReAct and Reflection are two examples. |
| Why is answer first risky? | The reply fits the common case but not the user's real situation. Nothing stands behind it. |
| Where should the must do steps live? | In code. A prompt can ask for a check but only code can force it. |
| What should users see from the reasoning? | The conclusion and the key facts behind it. The full trace stays in the logs. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Reasoning is the work between reading a question and giving an answer.
- Gather facts and list causes and test each one before concluding.
- Questions about a person's own account always need reasoning steps.
- Nine named patterns fall into four families of moving and checking and choosing and fact getting.
- Reasoning can live in the prompt or inside the model or in your code. Code is the only place a step cannot be skipped.

### 9.2 What Comes Next

The most widely used pattern mixes thinking with tool calls one step at a time. The next lesson **ReAct: Reasoning and Acting** shows how it works and how to build its loop.

