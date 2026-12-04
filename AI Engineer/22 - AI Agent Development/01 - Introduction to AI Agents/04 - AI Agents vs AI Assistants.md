# AI Agents vs AI Assistants

*AI Engineer › AI Agent Development › Introduction to AI Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-ai-agents-vs-ai-assistants

You have probably used an AI assistant already. It may have suggested the next line of your code or written the first draft of an email. People often use the words assistant and agent as if they mean the same thing. They do not. The real difference is about one simple question: who is driving?

![A scale of AI autonomy from an assistant that suggests ideas to an assistant that writes drafts to an agent that acts after approval to an agent that acts within limits to a fully autonomous system](../images/aad-ai-agents-vs-ai-assistants/overview.png)

*AI help sits on a scale of freedom. Assistants live on the left. Agents live on the right. The red end with no human checks is rarely safe.*

In this lesson you will learn where assistants end and agents begin on this scale. You will also see why most real agents stop one step before the red box.

---

## 1. Understanding Assistants and Agents

Both assistants and agents use an LLM and both can use tools. What separates them is how much of the work the human still does.

### 1.1 What Is an AI Assistant?

An AI assistant works alongside a person and responds to that person's requests. It suggests and drafts and answers. The person reads each output and decides what to do next. Every step begins with a human request and ends with a human decision.

A code completion tool is a good example. It suggests the next few lines while you type. You press Tab to accept or keep typing to ignore it. You are always in charge.

### 1.2 What Is an AI Agent?

An agent receives a goal and then drives the steps itself. It decides what to search and what to compare and what to do when something fails. The person sets the goal and the limits at the start. After that the person only steps in at agreed checkpoints such as approving a payment.

### 1.3 The One Question That Separates Them

Ask yourself who chooses the next step. When the human chooses every step it is an assistant. When the AI chooses the steps toward a goal it is an agent. Everything else follows from that one answer.

> 💡 **Think of It Like This**
> 
> Think of a new junior in a CA office in Ahmedabad. In the first month the senior says *pull out last year's GST return* and the junior does exactly that and waits. Then the senior says *now compare the input credit* and the junior does that and waits again. The senior directs every move.
> 
> A year later the senior simply says *file this client's GST return before the 20th and show me before you submit*. The junior now gathers the papers and checks the numbers and fixes the mismatches alone. The senior only reviews the finished filing.
> 
> **In the first month the junior was an assistant. A year later the junior works like an agent. The skill is the same. The freedom is different.**

---

## 2. A Real Story: The Jaipur Family Trip

Planning a family trip is something almost everyone has done. It is a perfect task to compare the two styles because it has many small steps.

### 2.1 The Plan

Nisha lives in Ahmedabad. She wants to take her parents and her son to Jaipur for two nights in March. There are four people in total. The whole budget for train tickets and the hotel is ₹30,000. Her parents need a hotel with good reviews so she wants a rating of at least 4.

### 2.2 With an Assistant

Nisha opens an AI assistant and asks for trains from Ahmedabad to Jaipur. It lists two trains. She asks for hotels near the old city. It lists three. Now she has to work out the return fare for four people and the hotel cost for two nights. The first hotel she likes turns out to be over budget. She asks again and compares again and finally books everything by hand. It takes her about forty minutes and fifteen messages.

### 2.3 With an Agent

The next time Nisha uses a travel agent built on the same LLM. She types one message: *Plan a 2 night Jaipur trip for 4 people from Ahmedabad. Keep trains and hotel under ₹30,000. Hotel rating 4 or above. Ask me before you pay.*

![Comparison of Nisha planning the Jaipur trip with an AI assistant where she drives every step and with an AI agent that plans within the budget and asks once before paying](../images/aad-ai-agents-vs-ai-assistants/trip-compare.png)

*The same trip planned two ways. With the assistant Nisha did the work. With the agent she only set the goal and gave one approval.*

> 💡 **Step by Step**
> 
> - The agent searches trains and finds that the cheapest return fare for four people is ₹9,600.
> - It searches hotels and drops one because its rating is only 3.4.
> - It tries the best rated hotel first. That makes the total ₹32,600 which is over budget.
> - It moves to the next hotel. Now the total is ₹22,600 which fits.
> - It shows Nisha the plan and the total and asks whether to book.
> - After her yes it books the train and the hotel and shares the booking number.

Notice step 3. Nobody told the agent what to do when the first plan failed. It noticed the problem and fixed it alone. That ability to adjust without a human prompt is the mark of an agent.

---

## 3. The Key Differences

The trip story shows four clear differences. Each one is worth knowing by name.

### 3.1 Who Drives the Steps

![An assistant loop where the human asks and the assistant replies and the human decides and an agent path where the human sets a goal and the agent acts in a loop until an approval check](../images/aad-ai-agents-vs-ai-assistants/who-drives.png)

*With an assistant the human is inside every round. With an agent the human sits at the start and at the approval checkpoint.*

With the assistant Nisha went round the loop again and again. With the agent she appeared only twice. Once to set the goal and once to approve the payment.

### 3.2 How Long It Works Alone

An assistant works for one reply and then stops. An agent can work for many steps and sometimes for many minutes without hearing from a human. The longer an AI works alone the more it behaves like an agent.

### 3.3 Who Is Responsible for Mistakes

With an assistant the human checks each output before acting on it. A bad suggestion is simply ignored. With an agent the AI acts first and the human reviews later. That is why agents need budgets and limits and approval points that assistants never needed.

### 3.4 How You Talk to It

You give an assistant instructions. You give an agent a goal. *Show me hotels* is an instruction. *Find a hotel that keeps us under budget* is a goal.

| Point | AI Assistant | AI Agent |
|---|---|---|
| Who chooses the next step | The human | The AI |
| What you give it | Instructions one at a time | A goal with limits |
| Works alone for | One reply | Many steps |
| Human role | Inside every round | At the start and at checkpoints |
| Handles a failed step | Waits for the human | Adjusts the plan itself |
| Safety needs | Light because a human checks everything | Budgets and limits and approvals |

---

## 4. Levels of Autonomy

Assistant and agent are not two boxes. They are two regions on a scale. Knowing the levels helps you choose exactly how much freedom to give.

### 4.1 The Five Levels

| Level | What the AI Does | Example |
|---|---|---|
| 1. Suggest | Offers ideas. The human does everything | Suggesting the next words in an email |
| 2. Draft | Produces a full draft for the human to edit and use | Writing a first version of a cover letter |
| 3. Act after approval | Plans and prepares and then waits for a yes before acting | Nisha's trip agent asking before payment |
| 4. Act within limits | Acts alone inside clear limits and reports later | Auto approving refunds below ₹500 |
| 5. Fully autonomous | Acts on anything with no checks | Rarely safe for real money or real data |

### 4.2 Where Real Products Sit

Most good agents today sit at level 3 or level 4. They work alone for the boring steps and stop for a human before anything costly or hard to undo. Level 5 is mostly found in demos. Moving up a level should be earned by good results at the level below.

### 4.3 Choosing the Right Level

Ask how bad the worst mistake could be. If the worst case is a slightly awkward email draft then level 2 or level 4 is fine. If the worst case is a wrong bank transfer then stay at level 3 with an approval step.

> **Golden Rule**
> 
> Give an AI only as much freedom as its worst possible mistake allows. Raise the level slowly and only after it has proved itself.

---

## 5. Build Both Modes in Python

Let us build Nisha's trip planner in both styles. In assistant mode each function call answers one request and Nisha does the rest. In agent mode the loop searches and plans and fixes the budget problem and asks once before booking. As before a `decide` function stands in for the LLM.

![The trip agent flow from the goal to searching trains and hotels to building a plan with a red budget check that loops back and a red approval check before booking](../images/aad-ai-agents-vs-ai-assistants/trip-flow.png)

*The flow your code will follow. One red check guards the budget and the other guards the payment.*

### 5.1 The Full Code

```python
TRAINS = [
    {"name": "Night Mail", "fare_per_person": 1200},
    {"name": "Day Superfast", "fare_per_person": 1800},
]

HOTELS = [
    {"name": "Pink City Residency", "rating": 4.6, "per_night": 11500},
    {"name": "Amer View Hotel", "rating": 4.3, "per_night": 6500},
    {"name": "Hawa Mahal Inn", "rating": 3.4, "per_night": 4800},
]

TRIP = {"people": 4, "nights": 2, "budget": 30000, "min_rating": 4.0}
USER_APPROVES = True


def search_trains():
    return TRAINS


def search_hotels():
    return HOTELS


def ask_user(question):
    print(f"    Agent asks Nisha: {question}")
    answer = "yes" if USER_APPROVES else "no"
    print(f"    Nisha says: {answer}")
    return answer


def book_trip(train, hotel):
    return {"booking_id": "TRIP-7730", "train": train, "hotel": hotel}


TOOLS = {
    "search_trains": search_trains,
    "search_hotels": search_hotels,
    "ask_user": ask_user,
    "book_trip": book_trip,
}


def assistant(request):
    if "train" in request:
        return search_trains()
    if "hotel" in request:
        return search_hotels()
    return "I can help with trains and hotels."


def make_plan(trains, hotels):
    train = min(trains, key=lambda t: t["fare_per_person"])
    train_cost = train["fare_per_person"] * TRIP["people"] * 2
    good_hotels = sorted((h for h in hotels if h["rating"] >= TRIP["min_rating"]), key=lambda h: -h["rating"])
    for hotel in good_hotels:
        total = train_cost + hotel["per_night"] * TRIP["nights"]
        if total <= TRIP["budget"]:
            return {"train": train["name"], "hotel": hotel["name"], "total": total}
        print(f"    Agent thinks: {hotel['name']} makes the total {total}. That is over {TRIP['budget']}. Trying the next hotel.")
    return None


def decide(memory):
    if "search_trains" not in memory:
        return {"tool": "search_trains", "args": {}}
    if "search_hotels" not in memory:
        return {"tool": "search_hotels", "args": {}}
    if "plan" not in memory:
        memory["plan"] = make_plan(memory["search_trains"], memory["search_hotels"])
    plan = memory["plan"]
    if plan is None:
        return {"finish": "No trip fits the budget. Please raise the budget or change the dates."}
    if "ask_user" not in memory:
        question = f"{plan['train']} and {plan['hotel']} for a total of {plan['total']}. Shall I book?"
        return {"tool": "ask_user", "args": {"question": question}}
    if memory["ask_user"] != "yes":
        return {"finish": "Okay. Nothing was booked."}
    if "book_trip" not in memory:
        return {"tool": "book_trip", "args": {"train": plan["train"], "hotel": plan["hotel"]}}
    return {"finish": f"Booked under {memory['book_trip']['booking_id']}. Total cost {plan['total']}."}


def run_agent(max_steps=8):
    memory = {}
    for step in range(1, max_steps + 1):
        decision = decide(memory)
        if "finish" in decision:
            return decision["finish"]
        name = decision["tool"]
        print(f"  Step {step}: {name}")
        memory[name] = TOOLS[name](**decision["args"])
    return "Stopped: step limit reached."


if __name__ == "__main__":
    print("Assistant mode. Nisha drives every step:")
    print("  Nisha: Show me trains ->", [t["name"] for t in assistant("Show me trains")])
    print("  Nisha: Show me hotels ->", [h["name"] for h in assistant("Show me hotels")])
    print("  Nisha now adds up the costs and books everything herself.")
    print()
    print("Agent mode. Nisha sets the goal and limits:")
    print("Result:", run_agent())
```

### 5.2 What You Will See

Save the file as `trip_agent.py` and run `python trip_agent.py`.

```text
Assistant mode. Nisha drives every step:
  Nisha: Show me trains -> ['Night Mail', 'Day Superfast']
  Nisha: Show me hotels -> ['Pink City Residency', 'Amer View Hotel', 'Hawa Mahal Inn']
  Nisha now adds up the costs and books everything herself.

Agent mode. Nisha sets the goal and limits:
  Step 1: search_trains
  Step 2: search_hotels
    Agent thinks: Pink City Residency makes the total 32600. That is over 30000. Trying the next hotel.
  Step 3: ask_user
    Agent asks Nisha: Night Mail and Amer View Hotel for a total of 22600. Shall I book?
    Nisha says: yes
  Step 4: book_trip
Result: Booked under TRIP-7730. Total cost 22600.
```

### 5.3 How the Code Works

1. **Assistant mode.** `assistant` answers exactly one request and returns. The thinking and the maths and the booking all stay with Nisha.
2. **The plan.** `make_plan` picks the cheapest train and tries hotels from the best rating down. It skips any hotel rated below 4.
3. **Fixing a failed plan.** When a hotel breaks the budget the agent prints its reasoning and tries the next one. This is a tiny version of replanning. The lesson **Replanning After Failures** in the Agent Planning and Task Decomposition module covers it in depth.
4. **The approval point.** `ask_user` stops the loop and waits for Nisha before any money moves. This puts the agent at autonomy level 3.
5. **Safe endings.** When no hotel fits or Nisha says no the agent finishes with a clear message and books nothing.

### 5.4 Try These Changes Yourself

1. Set `USER_APPROVES` to False. The agent should stop and say that nothing was booked.
2. Lower the budget to 20000. No hotel fits now so the agent should ask Nisha to raise the budget.
3. Remove the approval step so the agent books directly. Think about which autonomy level that is and whether you would trust it with your own money.

---

## 6. Where You See Each One

Many products now offer both styles side by side. Spotting which mode you are using tells you how much you need to check its work.

### 6.1 Real Product Examples

| Product Feature | Assistant or Agent | Why |
|---|---|---|
| Code completion that suggests the next lines as you type | Assistant | You accept or reject every suggestion |
| GitHub Copilot coding agent that takes an issue and opens a pull request | Agent | It plans and edits and tests on its own and a human reviews the result |
| Email tool that drafts a reply for you to send | Assistant | You read and send the email yourself |
| Support system that issues small refunds without asking | Agent | It acts alone within a set limit |
| Voice assistant that sets an alarm when asked | Assistant | One command and one action with no planning |

### 6.2 The Same Tool in Two Modes

Notice that GitHub Copilot appears in both styles. Its code completion is an assistant. Its coding agent is an agent. The model behind them can be similar. What changes is who drives the steps and how long the AI works alone.

Be careful with product names too. Companies use the words assistant and agent for marketing and the label does not always match the behaviour. OpenAI called its older tool running API the Assistants API even though it could call tools in a loop like an agent. Many apps sold as agents only draft text for you to send. Always ask the same question from section 1.3. Who chooses the next step?

---

## 7. Common Mistakes

Choosing the wrong mode wastes either the user's time or the user's trust. Here is what usually goes wrong.

### 7.1 Mistakes Teams Make

- Shipping an assistant that makes users click through ten steps for a task an agent could finish.
- Jumping straight to level 5 without approval steps for actions that move money.
- Calling a feature an agent when it only suggests text. Users then expect it to finish tasks.
- Not showing the agent's plan before it acts so the user cannot catch a wrong assumption.
- Asking for approval on every tiny step which makes the agent feel slower than doing it by hand.

> **Golden Rule**
> 
> Ask for approval only where a mistake would really hurt. Too few checkpoints is risky. Too many makes the agent useless.

---

## 8. Interview Questions

This comparison often appears as a warm up question. A crisp answer about control shows that you understand the core idea.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is the difference between an AI assistant and an AI agent? | With an assistant the human chooses every step. With an agent the AI chooses the steps toward a goal. |
| Can an assistant use tools? | Yes. But the human still triggers each action and decides what happens next. |
| What are autonomy levels? | A scale from suggest to draft to act after approval to act within limits to fully autonomous. |
| Where do most production agents sit? | Level 3 or 4. They act alone on routine steps and stop for approval on risky ones. |
| How do you decide how much autonomy to give? | Look at the worst possible mistake and give only as much freedom as that risk allows. |

---

## 9. Quick Revision

Here is the lesson in a few lines. Read them once more before moving on.

### 9.1 Points to Remember

- An assistant helps a human who drives every step.
- An agent takes a goal and drives the steps itself.
- The key question is always about who picks each step.
- Autonomy has five levels from suggest to fully autonomous.
- Most good agents sit at level 3 or 4 with approval points for risky actions.
- Raise autonomy slowly and only after the agent has earned trust.

### 9.2 What Comes Next

Not every LLM system with several steps is an agent either. In the next lesson **AI Agents vs Agentic Workflows** you will learn the difference between a fixed pipeline of LLM steps and a true agent.

