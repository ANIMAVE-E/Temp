# Tool Routing

*AI Engineer › Prompting & APIs › Function Calling & Tool Calling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/tool-routing

The previous lesson covered multi-tool workflows where several tools work together on one task. This lesson covers tool routing: deciding which tool or which small set of tools should handle a request when many are available. Good routing means the right tool is called and wrong or risky tools are never even offered.

![An incoming request considered among several available tools with tool routing deciding which one actually fits resulting in the right tool being selected for the specific request](../images/tool-routing/1785914108538-986715295.png)

*This is exactly what tool routing does: deciding which available tool actually fits a specific incoming request.*

---

## 1. Introduction

### 1.1 What is it?

Tool routing is the decision about which tool handles a request. It can happen in three places. The model can choose from the descriptions you send which is model driven routing. Your code can decide before calling the model using rules a classifier or embedding similarity. Or you can combine the two: code narrows the list and the model picks from what remains. The tool_choice setting in both OpenAI and Anthropic APIs lets your code control how much freedom the model gets.

### 1.2 Why does it exist?

Most real applications have more than one tool and many have dozens. As the list grows the model sees more similar descriptions and makes more wrong choices. Every definition also costs input tokens on every call. Routing keeps choices accurate and the prompt small. It also lets you enforce rules such as never offering refund tools to users who are not logged in.

### 1.3 Why should you learn it?

You saw routing prompts in the Agent Prompting module where a model classifies a request and sends it down one path. Tool routing applies the same idea to tools. It builds on the tool definitions from the first lesson of this module and prepares you for dynamic tool selection later in this module and the router pattern in the AI Agents and Tool Calling part of the course.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A receptionist directing visitors to the right department rather than everyone wandering the building themselves is exactly the role tool routing plays: sending each request to the right place.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A banking assistant had 24 tools and the model often called get_card_details when users asked about their account balance. The team added a cheap first step that classifies each message into cards accounts loans or general. Only the 4 to 6 tools for that category are sent to the model. Wrong tool calls dropped and each request used fewer tokens.
> 
> This is an illustrative scenario that shows the hybrid routing pattern.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Multi-tool workflows assume the model picks sensible tools at each step. Tool routing is how you make that choice reliable: by controlling which tools are offered and how strictly the model must use them.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Tool routing | Deciding which available tool or tools should handle a given request |
| Model driven routing | The model picks a tool by reading the tool descriptions |
| Rule based routing | Fixed logic such as keywords regular expressions or user state decides the tool |
| Semantic routing | Comparing the request with tool descriptions using embeddings and picking the closest |
| Hybrid routing | Code narrows the candidate tools and the model chooses among them |
| tool_choice | API setting that lets the model decide (auto) forces some tool (required in OpenAI or any in Anthropic) forces one named tool or blocks tools (none) |

### 3.2 Fundamental principles

A single tool application has nothing to route. With several tools routing decides which one fits. The core trade off is control versus flexibility. Rules are fast free predictable and easy to test but miss phrasing they did not expect. A model understands any phrasing but can be wrong or confused by similar tools. Semantic routing sits in between. Whatever you choose always have a path for requests that fit no tool.

![Single-tool application only ever having one capability to offer compared with tool routing choosing the right tool among several options](../images/tool-routing/1785914110734-373419107.png)

*This comparison shows exactly why tool routing matters: it only becomes necessary once more than one tool is genuinely available.*

### 3.3 Important components

- A set of tools whose descriptions do not overlap.
- A routing step in code a model or both.
- A fallback for requests that match no tool such as answering directly or asking a clarifying question.
- A labelled test set of real requests so routing accuracy can be measured.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Receive an incoming request from the conversation.
> - Compare the request against every available tool's purpose.
> - Select the tool whose purpose fits the request best.
> - Route the request to that tool for execution.

### 4.2 Internal processing

In model driven routing the provider puts all tool definitions into the prompt and the model chooses based on how well each description matches the request. With tool_choice auto it may also choose no tool. In code driven routing your router runs first and you either call the chosen tool directly or send the model only the tools that survived. OpenAI's Responses API also accepts an allowed_tools tool_choice which keeps the full tool list in the request but lets the model use only the listed ones. That keeps prompt caching intact when the allowed set changes per request.

![Receiving an incoming request comparing it against every available tool purpose selecting the tool whose purpose fits best routing the request to that tool for execution](../images/tool-routing/1785914112364-727800739.png)

*This flow is exactly the practical process behind reliably selecting the right tool for a given request.*

### 4.3 Data flow

A request first meets cheap checks such as user permissions and exact phrases. If those do not decide the route a classifier or embedding similarity ranks the tools. The top few go to the model with tool_choice set to auto or required. The model's choice then goes to tool execution. Log the router's decision and the model's choice separately so you know which stage made a mistake.

![Tool routing approaches including model-driven the model itself picks the right tool rule-based fixed logic decides which tool applies and hybrid rules narrow the options and the model picks among them](../images/tool-routing/1785914113966-208845713.png)

*Recognizing these approaches together is exactly what a developer needs to design reliable tool routing.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application offering several distinct capabilities compares an incoming request against every available tool. The best-fitting tool is selected through routing logic and the request is executed by the correctly selected tool.

![An application offering several distinct capabilities incoming request compared against every available tool best-fitting tool selected through routing logic request executed by the correctly selected tool](../images/tool-routing/1785914115639-82660866.png)

*This end-to-end view is exactly how tool routing fits into a real application offering several distinct capabilities.*

### 5.2 Component interaction

- The next lesson covers retry strategies for when a chosen tool or the model's call fails.
- Dynamic tool selection later in this module goes further by loading tools per request from a large catalogue.
- This connects to routing prompts from the Agent Prompting module and leads into the router pattern in the AI Agents and Tool Calling part of the course.
- It builds on tool definition from the start of this module since clear descriptions make every routing method work better.

### 5.3 Scalability considerations

Model driven routing works well up to a modest number of clearly different tools. Beyond that accuracy tends to drop and token cost grows with every definition. At larger scale narrow first by category user role or embedding similarity and send the model only the top few tools.

### 5.4 Where it fits in production

Production applications rely on tool routing whenever more than one tool is defined ensuring each request reaches the capability that actually fits it.

---

## 6. Examples

### 6.1 Beginner example

Start with a keyword router and measure it on a small labelled test set. This code runs as is.

```python
TEST_SET = [
    ("What is the weather in Pune today", "get_weather"),
    ("Is it going to pour in Mumbai this evening", "get_weather"),
    ("Calculate 18 percent GST on 4500", "calculator"),
    ("What is 1299 times 3", "calculator"),
    ("Where is my order OD1001", "get_order_status"),
    ("My parcel has not arrived yet", "get_order_status"),
    ("Tell me a joke", None),
]

KEYWORDS = {
    "get_weather": ["weather", "forecast", "rain"],
    "calculator": ["calculate", "sum", "multiply", "times"],
    "get_order_status": ["order", "delivery", "track"],
}


def keyword_route(text):
    text = text.lower()
    for tool, words in KEYWORDS.items():
        if any(word in text for word in words):
            return tool
    return None


correct = 0
for text, expected in TEST_SET:
    chosen = keyword_route(text)
    correct += chosen == expected
    mark = "ok  " if chosen == expected else "MISS"
    print(f"{mark} {text!r:<48} -> {chosen}")
print(f"accuracy {correct}/{len(TEST_SET)}")

```

Output:

```text
ok   'What is the weather in Pune today'              -> get_weather
MISS 'Is it going to pour in Mumbai this evening'     -> None
ok   'Calculate 18 percent GST on 4500'               -> calculator
ok   'What is 1299 times 3'                           -> calculator
ok   'Where is my order OD1001'                       -> get_order_status
MISS 'My parcel has not arrived yet'                  -> None
ok   'Tell me a joke'                                 -> None
accuracy 5/7

```

Rules are instant and free but they miss phrasing the author did not think of. pour and parcel never appear in the keyword lists so those requests fall through. Measuring on a test set is what reveals this.

### 6.2 Intermediate example

Let the model route but control its freedom with tool_choice. auto lets the model decide a named function forces that tool and allowed_tools limits the model to a subset. This code needs an API key so it is shown for reading. All three should call get_weather for this question but only the forced version guarantees it.

```python
from openai import OpenAI

client = OpenAI()
tools = [
    {"type": "function", "name": "get_weather", "description": "Current weather for one city.",
     "parameters": {"type": "object", "properties": {"city": {"type": "string"}},
                    "required": ["city"], "additionalProperties": False}, "strict": True},
    {"type": "function", "name": "get_order_status", "description": "Delivery status of one order by order id.",
     "parameters": {"type": "object", "properties": {"order_id": {"type": "string"}},
                    "required": ["order_id"], "additionalProperties": False}, "strict": True},
]
question = "Is it going to rain in Mumbai tonight?"

auto = client.responses.create(model="gpt-5-mini", input=question, tools=tools, tool_choice="auto")
forced = client.responses.create(
    model="gpt-5-mini", input=question, tools=tools,
    tool_choice={"type": "function", "name": "get_weather"},
)
limited = client.responses.create(
    model="gpt-5-mini", input=question, tools=tools,
    tool_choice={"type": "allowed_tools", "mode": "auto",
                 "tools": [{"type": "function", "name": "get_weather"}]},
)
for label, response in [("auto", auto), ("forced", forced), ("limited", limited)]:
    calls = [item.name for item in response.output if item.type == "function_call"]
    print(label, calls or response.output_text)

```

With Anthropic the same options are tool_choice type auto any tool with a name or none.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> OpenAI and Anthropic both document tool_choice for controlling routing and OpenAI added allowed_tools to limit which tools a model may use in a request. Open source projects such as Semantic Router from Aurelio AI route requests by comparing their embeddings with example phrases. LangGraph lets you write router functions that send a request to different nodes and tool sets.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a hybrid router: an exact rule first then similarity between the request and each tool's description with a threshold for requests that fit nothing. TF-IDF on character n-grams stands in for an embedding model so the code runs without downloads. With a real embedding model you would not need to list words like pour and parcel because the model knows they are related to rain and delivery.

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

TEST_SET = [
    ("What is the weather in Pune today", "get_weather"),
    ("Is it going to pour in Mumbai this evening", "get_weather"),
    ("Calculate 18 percent GST on 4500", "calculator"),
    ("What is 1299 times 3", "calculator"),
    ("Where is my order OD1001", "get_order_status"),
    ("My parcel has not arrived yet", "get_order_status"),
    ("Tell me a joke", None),
]

TOOLS = {
    "get_weather": "weather forecast rain pour sunny hot cold temperature humidity city today evening",
    "calculator": "calculate arithmetic add subtract multiply times divide percent gst tax total number",
    "get_order_status": "order parcel package delivery shipped arrived courier track where is my",
}
RULES = {"track order": "get_order_status"}

vectorizer = TfidfVectorizer(analyzer="char_wb", ngram_range=(3, 5))
tool_names = list(TOOLS)
tool_matrix = vectorizer.fit_transform(TOOLS.values())


def route(text, threshold=0.12):
    for phrase, tool in RULES.items():
        if phrase in text.lower():
            return tool, 1.0
    scores = cosine_similarity(vectorizer.transform([text.lower()]), tool_matrix)[0]
    best = scores.argmax()
    if scores[best] < threshold:
        return None, round(float(scores[best]), 2)
    return tool_names[best], round(float(scores[best]), 2)


correct = 0
for text, expected in TEST_SET:
    chosen, score = route(text)
    correct += chosen == expected
    mark = "ok  " if chosen == expected else "MISS"
    print(f"{mark} {text!r:<48} -> {chosen} ({score})")
print(f"accuracy {correct}/{len(TEST_SET)}")

```

Output:

```text
ok   'What is the weather in Pune today'              -> get_weather (0.38)
ok   'Is it going to pour in Mumbai this evening'     -> get_weather (0.35)
ok   'Calculate 18 percent GST on 4500'               -> calculator (0.51)
ok   'What is 1299 times 3'                           -> calculator (0.22)
ok   'Where is my order OD1001'                       -> get_order_status (0.44)
ok   'My parcel has not arrived yet'                  -> get_order_status (0.51)
ok   'Tell me a joke'                                 -> None (0.08)
accuracy 7/7

```

### 7.2 Code explanation

- RULES handles exact phrases with full confidence and runs before anything else.
- TOOLS holds descriptive text for each tool and the vectorizer turns it into vectors once at startup.
- route compares the request with every tool and returns the best one with its score.
- If the best score is below the threshold the router returns None so the app can ask a clarifying question instead of forcing a wrong tool.
- The same test set now scores 7 of 7. In practice tune the threshold on a larger labelled set.

### 7.3 Best coding practices

- Keep a labelled set of real requests and measure routing accuracy after every change.
- Always handle the no matching tool case.
- Apply permission rules in code before the model ever sees a tool.
- Use tool_choice required or a named tool when your flow must call a tool.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The openai and anthropic SDKs for model driven routing with tool_choice.
- sentence-transformers or a provider embeddings API for semantic routing.
- scikit-learn for simple text classifiers that route by category.
- Semantic Router an open source library for embedding based routing.

### 8.2 Frameworks

LangGraph conditional edges and router functions send a request to different nodes and tool sets based on state or an LLM decision. LangChain and LlamaIndex also offer router components that pick among tools or query engines.

### 8.3 Tools

Tracing tools such as LangSmith and Langfuse record which tool was chosen for each request. Filtering traces by tool name quickly shows misrouted requests.

### 8.4 When to use each

Use model driven routing with a handful of distinct tools. Use rules for strict business logic and permissions. Use semantic or classifier routing to narrow dozens of tools. Combine them as the hybrid approach once tool count or accuracy demands it.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Tool routing lets an application confidently offer many different capabilities without confusing selection.
- Rule-based routing can add predictable testable structure to tool selection where needed.

### 9.2 Drawbacks

- Ambiguous or overlapping tool descriptions can reduce routing accuracy.
- Rule-based routing can be rigid missing cases the rules didn't anticipate.

### 9.3 Trade-offs

Tool routing trades some added routing logic complexity for reliable correct tool selection at scale.

### 9.4 Common mistakes

- Defining tools with overlapping purposes making routing decisions ambiguous.
- Not handling the case where no available tool actually fits a request.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice keeps tool purposes clear and distinct and monitors routing accuracy as the number of available tools grows.

### 10.2 Optimization techniques

Use rule-based narrowing to reduce the number of candidate tools before relying on model-driven selection among them.

### 10.3 Performance recommendations

Test routing accuracy against a range of realistic requests especially as new tools are added to the available set.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's API lets the model choose among tools and offers tool_choice values auto required none a named function and allowed_tools.

### 11.2 Anthropic

Anthropic's API offers tool_choice values auto any tool and none so the client can let Claude choose force some tool or force one specific tool.

### 11.3 Google

The Gemini API has function calling modes AUTO ANY and NONE and an allowed function names list to restrict which functions may be called.

### 11.4 Semantic Router

Aurelio AI's open source Semantic Router library routes requests using embedding similarity to example utterances instead of an LLM call.

### 11.5 LangGraph

LangGraph uses conditional edges so a router function can send each request to a different node or set of tools.

### 11.6 LlamaIndex

LlamaIndex provides a RouterQueryEngine that uses an LLM selector to choose among several query engines or tools.

### 11.7 Production architecture

A typical production architecture defines clear distinct tools routes requests through a combination of rules and model judgment and monitors routing accuracy continuously.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a hybrid router for a shopping assistant with five tools and measure its accuracy on 30 labelled requests.

### 12.2 Step-by-step implementation

1. Write five tools with clear distinct descriptions such as order status refund status product search store hours and calculator.
2. Write 30 realistic requests including Hinglish and typos and label the correct tool or None.
3. Measure a keyword router then a similarity router like section 7.1.
4. Tune the threshold so unrelated requests return None.
5. If you have an API key send only the top 2 tools to a model and compare accuracy and token use.

### 12.3 Production-ready approach

A production-ready approach keeps tool descriptions distinct monitors routing accuracy and handles the no-matching-tool case gracefully.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is two tools with overlapping descriptions such as search_orders and get_order_status so the model picks either one at random. Another is a router with no fallback that forces every request into some tool even when none fits.

### 13.2 Debugging techniques

When routing seems wrong review the descriptions of the tools involved for overlap or ambiguity.

### 13.3 Monitoring

Monitor routing accuracy over time especially after adding a new tool to the available set.

### 13.4 Logging

Log every routing decision and the request it was based on supporting debugging of misrouted requests.

### 13.5 Security

Never rely on the model to respect permissions. If a user may not issue refunds do not send the refund tool at all and check permissions again inside the tool. Prompt injection in user text or retrieved documents can push a model toward any tool it can see.

### 13.6 Cost optimization

Use rule-based narrowing where possible to reduce the number of tools the model needs to consider lowering context size and cost.

---

## 14. Summary

### 14.1 Key takeaways

- Tool routing decides which tool or set of tools handles a request.
- Routing can be model driven rule based semantic or a hybrid of these.
- tool_choice controls whether the model may choose must call a tool or must call one named tool.
- Measure routing accuracy on labelled requests and always handle the no match case.

### 14.2 Important points to remember

- Keep tool descriptions clear and non overlapping.
- Narrow large tool sets before the model sees them and enforce permissions in code.
- The next lesson covers retry strategies for when tool calls fail.

### 14.3 Quick revision

Tool routing decides which tool handles a request using the model rules similarity or a mix and tool_choice controls how much freedom the model has. The next lesson covers retry strategies: what to do when a tool call or the model's arguments fail.

