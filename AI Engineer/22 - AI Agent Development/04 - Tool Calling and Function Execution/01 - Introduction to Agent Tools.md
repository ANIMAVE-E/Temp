# Introduction to Agent Tools

*AI Engineer › AI Agent Development › Tool Calling and Function Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-introduction-to-agent-tools

A language model on its own can only read text and write text. It cannot check today's price or add numbers with perfect accuracy or book anything. Tools change that. A tool is a function the agent can ask the runtime to run. With the right tools a model can look up fresh facts and do exact maths and take real actions for the user.

![A model that reads and writes text connected to four kinds of tools. Read tools for fresh facts and compute tools for exact maths and write tools that change the world shown in red and send tools that reach people](../images/aad-introduction-to-agent-tools/overview.png)

*Four kinds of tools. Write tools are red because they change things in the real world.*

This lesson opens a full module on tools. You will learn what tools are and why agents need them and how to sort them by the risk they carry.

---

## 1. Understanding Agent Tools

Tools are what turn a chatty model into an agent that gets work done.

### 1.1 What Is a Tool?

A tool is a normal function in your code with three extra things. A name such as get_mandi_price. A short description that tells the model when to use it. A schema that lists its inputs and their types. The model reads the name and description and schema and decides when to ask for the tool.

Here is what the model actually sees for the mandi price tool. It never sees your Python code. It only sees this definition.

```json
{
  "name": "get_mandi_price",
  "description": "Get today's price per kg for a crop at a mandi. Use it whenever the farmer asks about the current rate.",
  "parameters": {
    "type": "object",
    "properties": {
      "market": {
        "type": "string",
        "description": "Mandi name such as Kalamna"
      },
      "crop": {
        "type": "string",
        "description": "Crop name such as orange"
      }
    },
    "required": [
      "market",
      "crop"
    ]
  }
}
```

The inputs are described with JSON Schema. OpenAI calls this field `parameters` and Anthropic calls it `input_schema` but the idea is the same. Tools can also come from an outside server through the Model Context Protocol which has its own module later in this course.

### 1.2 The Model Never Runs the Tool

This point surprises many beginners. The model only writes a request that says which tool to call with which inputs. Your runtime checks that request and runs the function and sends the result back. The model never touches your database or your APIs directly.

![The model asks for get_mandi_price. The runtime checks and runs it. The Python function reads the mandi feed. The result of 42 rupees per kg goes back to the model which writes the reply](../images/aad-introduction-to-agent-tools/who-runs.png)

*The model asks and the runtime acts. Control always stays with your code.*

> 💡 **Think of It Like This**
> 
> Think of a wise retired teacher in a village near Nagpur. He knows a great deal about farming. But sitting at home he cannot tell you today's orange rate at the mandi and he cannot book a truck.
> 
> Now give him a phone with the mandi price app and a calculator and the transporter's number. He still uses his own judgement. But now his answers rest on today's facts and he can actually arrange the truck.
> 
> **The teacher is the model. The price app and the calculator and the transporter's number are tools. His judgement decides which one to use and when.**

---

## 2. A Real Story: The Orange Growers' Helper

Farmers need exact numbers. A friendly guess can cost them real money.

### 2.1 The Setup

Pranav builds a WhatsApp helper for an orange growers' cooperative near Nagpur. Farmers ask about the day's rate at Kalamna mandi and how much a load will fetch. They also want a truck to carry their crates to the market.

### 2.2 What Went Wrong

The first version was a model with a good prompt and no tools. It answered every question with confidence. It quoted a rate of about ₹30 per kg that came from nowhere. It worked out the earnings from that guess and even got that sum wrong. 40 crates of 20 kg at ₹30 is ₹24,000 and not the ₹20,000 it said. It also said the truck was booked although it had no way to book anything.

### 2.3 Adding Three Tools

Pranav added three tools. One reads the day's mandi rate. One calculates exactly. One books a truck with the cooperative's transporter. The model now gives the real rate and the exact amount and a real booking number.

![Comparison of a model without tools that guessed a rate and claimed a booking against a model with read and compute and write tools that gave the real rate and exact earnings and a real truck booking](../images/aad-introduction-to-agent-tools/tools-compare.png)

*Same model. Tools gave it facts and maths and actions.*

> 💡 **Step by Step**
> 
> - A farmer asks for the Kalamna rate and the earnings for 40 crates and a truck for tomorrow.
> - The model asks for `get_mandi_price` and learns the rate is ₹42 per kg today.
> - It asks `calculate` to work out 40 crates times 20 kg times ₹42 and gets ₹33,600.
> - It asks `book_truck` for Katol village tomorrow and gets booking TR-5521.
> - Each request is checked and run by the runtime and each result goes back to the model.
> - The model replies with the real rate and the exact amount and the booking number.

---

## 3. Why Agents Need Tools

Tools fill four gaps that a model cannot fill on its own.

- **Fresh facts:** A model only knows what was in its training data. Prices and stock and schedules change every day.
- **Exact maths:** Models are good with words and unreliable with long sums. A calculator never makes a carrying mistake.
- **Private data:** Your orders and customers and records were never in the training data. Only a tool can read them.
- **Real actions:** Booking a truck or sending a message happens in the world. Only a tool can do it.

---

## 4. Kinds of Tools and Their Risk

Sort every tool by what it does. The kind tells you how careful the runtime must be.

| Kind | What It Does | Example | Risk |
|---|---|---|---|
| Read | Fetches information | get_mandi_price | Low |
| Compute | Works something out | calculate | Low |
| Write | Changes data or makes a booking | book_truck | High |
| Send | Messages a person | send_sms | Medium to high |

Read and compute tools can usually run freely. Low risk does not mean no risk though. A read tool over private records can still show one farmer's data to another. Write and send tools need more care. Later lessons in this module cover checking their inputs and protecting retries and limiting who may use them.

> **Golden Rule**
> 
> Mark every tool as read or write before you build it. A write tool needs stronger checks because its mistakes cannot simply be ignored.

---

## 5. Build a Small Tool Set in Python

Here is Pranav's helper with three tools and a catalogue that records the kind of each one. A fixed plan stands in for the model so you can see each tool call and its result.

### 5.1 The Full Code

```python
import ast
import operator

MANDI_PRICES = {("kalamna", "orange"): {"price_per_kg": 42, "date": "2026-10-28"}}
OPS = {ast.Add: operator.add, ast.Sub: operator.sub, ast.Mult: operator.mul, ast.Div: operator.truediv}


def get_mandi_price(market, crop):
    found = MANDI_PRICES.get((market.lower(), crop.lower()))
    return found if found else {"error": f"No price for {crop} at {market} today"}


def calculate(expression):
    def walk(node):
        if isinstance(node, ast.Constant) and type(node.value) in (int, float):
            return node.value
        if isinstance(node, ast.UnaryOp) and isinstance(node.op, ast.USub):
            return -walk(node.operand)
        if isinstance(node, ast.BinOp) and type(node.op) in OPS:
            return OPS[type(node.op)](walk(node.left), walk(node.right))
        raise ValueError("only numbers and + - * / and a leading minus are allowed")
    return {"expression": expression, "result": walk(ast.parse(expression, mode="eval").body)}


def book_truck(village, date, crates):
    return {"booking": "TR-5521", "village": village, "date": date, "crates": crates, "pickup": "6 AM"}


TOOLS = {
    "get_mandi_price": {"func": get_mandi_price, "kind": "read", "changes_world": False},
    "calculate": {"func": calculate, "kind": "compute", "changes_world": False},
    "book_truck": {"func": book_truck, "kind": "write", "changes_world": True},
}


def answer_without_tools(question):
    return ("Orange rates are usually around ₹30 per kg so 40 crates should fetch about ₹20,000. "
            "Your truck is booked for tomorrow.")


def answer_with_tools(question):
    plan = [
        ("get_mandi_price", {"market": "Kalamna", "crop": "orange"}),
        ("calculate", {"expression": "40 * 20 * 42"}),
        ("book_truck", {"village": "Katol", "date": "2026-10-29", "crates": 40}),
    ]
    results = []
    for name, args in plan:
        result = TOOLS[name]["func"](**args)
        print(f"  {TOOLS[name]['kind']:7} {name}({args}) -> {result}")
        results.append(result)
    price, total, truck = results
    return (f"Today's rate at Kalamna is ₹{price['price_per_kg']} per kg. 40 crates of 20 kg will fetch about "
            f"₹{total['result']:,}. Truck {truck['booking']} will pick up from {truck['village']} at {truck['pickup']} tomorrow.")


if __name__ == "__main__":
    question = "What is today's orange rate at Kalamna and what will I get for 40 crates of 20 kg? Book a truck for tomorrow."
    print("Farmer:", question)
    print()
    print("Without tools:")
    print("Agent:", answer_without_tools(question))
    print()
    print("With tools:")
    print("Agent:", answer_with_tools(question))
    print()
    print("Tool catalogue:")
    for name, info in TOOLS.items():
        print(f"  {name:16} kind {info['kind']:8} changes the world: {'yes' if info['changes_world'] else 'no'}")
```

### 5.2 What You Will See

Save the file as `orange_tools.py` and run `python orange_tools.py`.

```text
Farmer: What is today's orange rate at Kalamna and what will I get for 40 crates of 20 kg? Book a truck for tomorrow.

Without tools:
Agent: Orange rates are usually around ₹30 per kg so 40 crates should fetch about ₹20,000. Your truck is booked for tomorrow.

With tools:
  read    get_mandi_price({'market': 'Kalamna', 'crop': 'orange'}) -> {'price_per_kg': 42, 'date': '2026-10-28'}
  compute calculate({'expression': '40 * 20 * 42'}) -> {'expression': '40 * 20 * 42', 'result': 33600}
  write   book_truck({'village': 'Katol', 'date': '2026-10-29', 'crates': 40}) -> {'booking': 'TR-5521', 'village': 'Katol', 'date': '2026-10-29', 'crates': 40, 'pickup': '6 AM'}
Agent: Today's rate at Kalamna is ₹42 per kg. 40 crates of 20 kg will fetch about ₹33,600. Truck TR-5521 will pick up from Katol at 6 AM tomorrow.

Tool catalogue:
  get_mandi_price  kind read     changes the world: no
  calculate        kind compute  changes the world: no
  book_truck       kind write    changes the world: yes
```

### 5.3 How the Code Works

1. **get_mandi_price.** A read tool. It returns the day's rate or a clear error when no rate exists.
2. **calculate.** A compute tool. It walks the expression tree safely and allows only numbers and the four basic signs and a leading minus. Anything else such as a function call or an import is refused.
3. **book_truck.** A write tool. It returns a booking number for the pickup.
4. **TOOLS.** The catalogue. Each tool records its kind and whether it changes the world.
5. **answer_without_tools.** Shows the kind of confident guess a model makes without tools. Notice that even its own sum is wrong because ₹30 per kg would give ₹24,000.

### 5.4 Try These Changes Yourself

1. Ask for the rate at a market that is not in the data and read the error.
2. Pass a dangerous expression such as an import to `calculate` and see it refused.
3. Add a send tool that texts the booking number to the farmer and mark its kind.

---

## 6. Common Mistakes

Beginners often expect the model to handle jobs that only a tool can handle.

### 6.1 Mistakes Teams Make

- Asking the model for live facts such as prices without a tool to fetch them.
- Trusting the model's arithmetic for money.
- Letting the model claim an action happened when no tool ran.
- Treating write tools with the same light checks as read tools.
- Running Python's built in eval on text that came from the model.

> **Golden Rule**
> 
> Every fact that can change and every action in the world must come from a tool. Never let the model invent either one.

---

## 7. Interview Questions

Tool basics are the first thing interviewers check for agent roles.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a tool in an AI agent? | A function with a name and description and input schema that the model can ask the runtime to run. |
| Does the model run the tool itself? | No. It writes a request and the runtime checks it and runs the function. |
| Why do agents need tools? | For fresh facts and exact maths and private data and real actions. |
| What kinds of tools are there? | Read and compute and write and send. |
| Why do write tools need more care? | They change the real world so their mistakes cost more. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- A tool is a function with a name and description and schema.
- The model asks and the runtime runs the tool.
- Tools give fresh facts and exact maths and private data and actions.
- Sort tools into read and compute and write and send.
- Write and send tools carry more risk.
- Never let the model invent a fact or an action.

### 8.2 What Comes Next

Now that you know what tools are you need to see exactly how the model asks for one. In the next lesson **Function Calling Fundamentals** you will look at the request and response format step by step.

