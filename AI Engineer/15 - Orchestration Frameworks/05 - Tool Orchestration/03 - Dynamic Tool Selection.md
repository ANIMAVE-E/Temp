# Dynamic Tool Selection

*AI Engineer › Orchestration Frameworks › Tool Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/dynamic-tool-selection

The previous lesson covered retry strategies sensibly retrying a temporarily failed tool call. This lesson covers dynamic tool selection closing out the module: choosing which tools are actually offered to a model based on the current context rather than always offering every defined tool.

![The full set of defined tools across an application narrowed by dynamic tool selection to what actually fits the context resulting in only the relevant tools offered for this specific request](../images/dynamic-tool-selection/1785914304153-616376668.png)

*This is exactly what dynamic tool selection does: narrowing a large tool set down to only what is genuinely relevant for the current request.*

---

## 1. Introduction

### 1.1 What is it?

Dynamic tool selection narrows which tools are actually offered to a model for a given request based on the current context rather than always offering every defined tool. The narrowing happens in your own code before the API call. The model never sees the tools you leave out so it cannot pick them by mistake.

### 1.2 Why does it exist?

Dynamic tool selection exists because offering every tool for every request hurts selection accuracy once an application has many tools. Every tool schema is also sent as input tokens on every call. Twenty or thirty detailed schemas can add a few thousand tokens before the user has typed a word. Similar sounding tools such as get_order and get_order_history also confuse the model more when they sit in one long list.

### 1.3 Why should you learn it?

This builds directly on tool routing covered earlier in this module and takes the same idea one step further by narrowing the tool set before the model even sees it. Once you connect an assistant to a few MCP servers or internal APIs you can easily cross fifty tools. At that point dynamic selection stops being an optimisation and becomes a requirement.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant menu that only shows lunch items during lunch hours rather than the entire day's full menu at all times is easier to choose from. Dynamic tool selection narrows a model's choices the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech support assistant offered all fifty of its defined tools on every request. It often called get_payment_history when the user wanted get_refund_status because both descriptions mentioned payments. Narrowing the list to the five or six tools relevant to the current conversation cut these wrong picks and also reduced input tokens on every call.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Tool routing covered earlier in this module picks the right tool from what is offered. The previous lesson on retry strategies handled what to do when a chosen tool fails. Dynamic tool selection works a step earlier and decides what gets offered in the first place.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Tool set narrowing | Reducing the full list of tools down to a relevant subset |
| Context-based selection | Choosing which tools to offer based on the current request or conversation |
| Tool visibility | Whether a specific tool is currently offered to the model at all |
| Always-on tools | A small core set such as help search that is offered on every request |
| Tool retrieval | Ranking tools by how similar their descriptions are to the user message and keeping the top few |
| Fallback set | A broader default list used when narrowing finds nothing confident |

### 3.2 Fundamental principles

A static tool set always offers every tool regardless of context. Dynamic tool selection instead offers only relevant tools for each request. There are three common ways to decide what is relevant. Rules use known facts such as the user's role or the current step of a flow. Keyword or category matching compares the message with tags on each tool. Retrieval embeds each tool description once and picks the closest tools to the user message. Real systems often combine them by applying permission rules first and ranking what remains.

![Static tool set always offering every tool regardless of context compared with dynamic tool selection offering only relevant tools for each request](../images/dynamic-tool-selection/1785914306348-912544023.png)

*This comparison shows exactly what makes dynamic tool selection valuable: a focused context-appropriate tool set instead of everything at once.*

### 3.3 Important components

- The full set of defined tools available across the whole application.
- A selection step narrowing that set based on the current context.
- The narrowed tool set actually sent to the model for a specific request.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Look at the current request and what you already know about the session such as user role and conversation stage.
> - Remove tools the user is not allowed to use.
> - Rank the remaining tools by relevance and keep the top few plus any always-on tools.
> - If nothing scored well fall back to a broader default set.
> - Send only that narrowed set to the model and log which tools were offered.

### 4.2 Internal processing

Selection is ordinary code that runs before the API call. It reads the user message and session data such as role and conversation stage. It filters by permission and scores each remaining tool. It then builds the tools array for the request from the winners. The model only receives the schemas you pass in that array. Selection should be cheap and fast. Keyword rules take microseconds. Embedding based retrieval needs one small embedding call or a local model and a quick similarity search over tool vectors that you computed once at startup.

![Looking at the current request or conversation context determining which defined tools are actually relevant offering only that narrowed set to the model model choosing among a smaller more relevant tool set](../images/dynamic-tool-selection/1785914308164-266812228.png)

*This flow is exactly the practical process behind narrowing a tool set to what genuinely fits the current context.*

### 4.3 Data flow

Data flows from the user message and session data into the selector. The selector produces a short list of tool names. That list is turned into tool schemas and sent with the messages. Reasons to use dynamic tool selection include better selection accuracy from fewer choices. A smaller tool set also reduces context size and cost. Sensitive tools stay hidden until they are genuinely relevant and permitted.

![Reasons to use dynamic tool selection including fewer tools to choose from improving selection accuracy smaller tool set reducing context size and cost and sensitive tools being hidden until genuinely relevant](../images/dynamic-tool-selection/1785914310096-51152304.png)

*Recognizing these benefits together is exactly what a developer needs to see why dynamic tool selection matters at scale.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application with a large varied set of defined tools uses the current context to narrow the relevant tool set. Only the narrowed relevant tools are sent to the model and the model selects accurately from a smaller more focused set.

![An application with a large varied set of defined tools current context used to narrow the relevant tool set only the narrowed relevant tools sent to the model model selecting accurately from a smaller more focused set](../images/dynamic-tool-selection/1785914311972-456835895.png)

*This end-to-end view is exactly how dynamic tool selection fits into a real application with a large varied set of tools.*

### 5.2 Component interaction

- This builds directly on tool routing covered earlier in this module. Routing chooses among offered tools while selection decides the offer.
- It pairs with tool definition from the start of this module since clear names and descriptions are what make keyword and retrieval based selection work.
- The MCP section has a related lesson on dynamic tool routing where the tool list comes from MCP servers and can change while the app is running.
- This completes the Function Calling & Tool Calling module. The next module covers API Production Concepts for running APIs reliably in production.

### 5.3 Scalability considerations

Dynamic tool selection becomes more valuable as the number of defined tools grows. A fixed always-offered set eventually overwhelms selection accuracy and context size. Keep the selector itself cheap. Precompute tool embeddings at startup and keep them in memory or a small vector index. Cap the number of offered tools at a fixed number such as eight so request size stays predictable.

### 5.4 Where it fits in production

Production applications with many tools use dynamic tool selection to keep each request focused and accurate. Note one real trade-off. Providers cache the start of a prompt and tool schemas sit at the very start. Changing the tool list on every request can break prompt caching. Some APIs therefore let you send the full stable tool list and restrict which tools may be called per request instead.

---

## 6. Examples

### 6.1 Beginner example

Offering only a calculator tool when a request clearly involves a math question. A simple rule such as checking for digits and operators like plus or percent is enough here.

### 6.2 Intermediate example

Narrowing a support assistant's tool set to billing tools only when the conversation is clearly about a billing question. The selection in section 7 does exactly this with tags and roles. When tool descriptions are richer you can rank tools by text similarity instead of exact tags. The snippet below uses TF-IDF from scikit-learn as a stand in for an embedding model so it runs offline.

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

TOOL_DESCRIPTIONS = {
    "get_invoice": "fetch a GST invoice or bill for an order",
    "refund_payment": "refund money for a failed or duplicate payment",
    "track_order": "track delivery status of a shipped order",
    "reset_password": "reset password or resend login OTP",
    "update_address": "change the delivery address on an order",
    "cancel_subscription": "cancel a monthly subscription plan",
}

names = list(TOOL_DESCRIPTIONS)
vectorizer = TfidfVectorizer()
tool_vectors = vectorizer.fit_transform(TOOL_DESCRIPTIONS.values())


def top_k_tools(message, k=2, min_score=0.1):
    scores = cosine_similarity(vectorizer.transform([message]), tool_vectors)[0]
    ranked = sorted(zip(names, scores), key=lambda pair: pair[1], reverse=True)
    return [(name, round(float(score), 2)) for name, score in ranked[:k] if score >= min_score]


print(top_k_tools("my payment failed please refund the money"))
print(top_k_tools("where is my order delivery"))

```

Running it prints [('refund_payment', 0.72), ('update_address', 0.19)] and then [('track_order', 0.47), ('update_address', 0.44)]. In the second case a score threshold or a cap of two keeps the list short while still covering the right tool.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A large internal assistant with over a hundred tools first filters by the employee's department and permissions. It then ranks the rest with embeddings and offers the top eight plus help search. Anthropic's API supports a similar pattern natively where tools are marked defer_loading and the model searches for the tools it needs with a tool search tool.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable selector. It filters by role then scores tools by tag overlap with the message. It always keeps a help search tool and falls back to a default list when nothing matches. Save it as dynamic_tools.py.

```python
TOOLS = [
    {"name": "get_invoice", "description": "Fetch an invoice by its number", "tags": {"invoice", "bill", "gst"}, "roles": {"customer", "agent"}},
    {"name": "refund_payment", "description": "Refund a captured payment", "tags": {"refund", "payment", "money"}, "roles": {"agent"}},
    {"name": "track_order", "description": "Get the delivery status of an order", "tags": {"order", "delivery", "tracking", "shipped"}, "roles": {"customer", "agent"}},
    {"name": "reset_password", "description": "Send a password reset link", "tags": {"password", "login", "otp"}, "roles": {"customer", "agent"}},
    {"name": "search_help_articles", "description": "Search the help centre", "tags": set(), "roles": {"customer", "agent"}},
]

ALWAYS_ON = {"search_help_articles"}
MAX_TOOLS = 4


def to_openai_schema(tool):
    return {
        "type": "function",
        "function": {
            "name": tool["name"],
            "description": tool["description"],
            "parameters": {"type": "object", "properties": {}},
        },
    }


def select_tools(message, role):
    words = set(message.lower().replace("?", " ").replace(".", " ").split())
    allowed = [t for t in TOOLS if role in t["roles"]]
    scored = []
    for tool in allowed:
        score = len(words & tool["tags"])
        if score or tool["name"] in ALWAYS_ON:
            scored.append((score, tool))
    scored.sort(key=lambda pair: pair[0], reverse=True)
    picked = [tool for _, tool in scored[:MAX_TOOLS]]
    if len(picked) <= len(ALWAYS_ON):
        picked = allowed[:MAX_TOOLS]
    return picked


if __name__ == "__main__":
    requests = [
        ("Please share the GST invoice for my last order", "customer"),
        ("Customer wants a refund for a failed payment", "agent"),
        ("Hello there", "customer"),
    ]
    for message, role in requests:
        names = [t["name"] for t in select_tools(message, role)]
        print(f"{role:8} | {message[:40]:40} | {names}")
    print(to_openai_schema(TOOLS[0])["function"]["name"])

```

### 7.2 Sending the narrowed set to the model

The selected tools go into the tools parameter of the request. The second function shows the allowed_tools option of tool_choice in the OpenAI Chat Completions API. It sends the full stable tool list so prompt caching keeps working and only restricts which tools the model may call on this turn. This needs an API key so it is shown without output.

```python
from openai import OpenAI

from dynamic_tools import TOOLS, select_tools, to_openai_schema

client = OpenAI()


def answer(message, role):
    tools = [to_openai_schema(t) for t in select_tools(message, role)]
    response = client.chat.completions.create(
        model="gpt-5-mini",
        messages=[{"role": "user", "content": message}],
        tools=tools,
    )
    return response.choices[0].message


def answer_with_allowed_tools(message, role):
    all_tools = [to_openai_schema(t) for t in TOOLS]
    allowed = [
        {"type": "function", "function": {"name": t["name"]}}
        for t in select_tools(message, role)
    ]
    response = client.chat.completions.create(
        model="gpt-5-mini",
        messages=[{"role": "user", "content": message}],
        tools=all_tools,
        tool_choice={
            "type": "allowed_tools",
            "allowed_tools": {"mode": "auto", "tools": allowed},
        },
    )
    return response.choices[0].message

```

### 7.3 Code explanation

- select_tools first drops tools the role is not allowed to use. This is a security filter and not just a relevance filter.
- Each remaining tool is scored by how many of its tags appear in the message. Always-on tools are kept even with a score of zero.
- MAX_TOOLS caps the list so request size stays predictable.
- If only always-on tools survive the selector falls back to the first few allowed tools so the model is never left without options.
- to_openai_schema turns a registry entry into the Chat Completions tool format.
- Running the file prints the output below. The empty greeting matched no tags so the fallback offered the first allowed tools.

```text
customer | Please share the GST invoice for my last | ['get_invoice', 'track_order', 'search_help_articles']
agent    | Customer wants a refund for a failed pay | ['refund_payment', 'search_help_articles']
customer | Hello there                              | ['get_invoice', 'track_order', 'reset_password', 'search_help_articles']
get_invoice
```

### 7.4 Best coding practices

- Fall back to a broader tool set if narrowing produces too few or zero relevant tools so a genuinely needed capability is never missing.
- Apply permission filtering before relevance ranking and never rely on the model to respect a tool it can see but should not use.
- Keep tool tagging or classification logic simple and reviewable since it directly determines what a model can access.
- Write a small test set of messages with the tool each one needs and check the selector includes it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Official provider SDKs: the OpenAI SDK accepts any tools list per request and supports tool_choice with allowed_tools. The Anthropic SDK supports defer_loading on tools together with its tool search tools.
- Embedding libraries such as sentence-transformers and vector indexes such as FAISS for retrieval based selection over many tool descriptions.
- scikit-learn for quick TF-IDF or keyword based ranking when you do not want an embedding model.

### 8.2 Frameworks

In LangChain 1.x agent middleware can change the tools for each model call. A wrap_model_call middleware receives the model request and can pass a filtered tools list with request.override. In LangGraph you can bind different tool sets to different nodes so each step of the graph only sees its own tools.

### 8.3 Tools

MCP servers expose their tools through a tools/list call and can notify clients when that list changes. A client can then decide which of the listed tools to forward to the model for each request. Clear tool names and descriptions in your registry make every one of these approaches more reliable.

### 8.4 When to use each

Use dynamic tool selection once an application has enough tools that offering all of them at once starts to hurt selection accuracy or add unnecessary cost.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Dynamic tool selection improves selection accuracy by narrowing to genuinely relevant tools.
- It reduces context size and cost by not sending every tool on every request.

### 9.2 Drawbacks

- Overly aggressive narrowing can accidentally exclude a tool that was actually needed.
- Building reliable context-based narrowing logic adds development effort.

### 9.3 Trade-offs

Dynamic tool selection trades some added narrowing logic complexity for meaningfully better accuracy and efficiency at scale.

### 9.4 Common mistakes

- Narrowing too aggressively accidentally excluding a genuinely relevant tool.
- Not falling back to a broader tool set when narrowing produces too few relevant options.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice narrows tool sets based on context once the number of defined tools grows large with a sensible fallback when narrowing is uncertain.

### 10.2 Optimization techniques

Tag or categorize tools clearly making context-based narrowing logic simpler and more reliable.

### 10.3 Performance recommendations

Test dynamic tool selection against a range of realistic requests confirming genuinely relevant tools are never accidentally excluded.

---

## 11. Real Company Usage

### 11.1 OpenAI

The OpenAI API lets you send any subset of tools per request. It also offers tool_choice with type allowed_tools which keeps the full tool list in the prompt for caching but limits which tools the model may call.

### 11.2 Anthropic

Anthropic's tool use lets you send a different tool list per request. Its tool search tool goes further. You mark most tools with defer_loading and the model searches the tool catalogue and loads only the definitions it needs.

### 11.3 Model Context Protocol

MCP clients such as IDE assistants receive tool lists from every connected server. Many of them let users or admins switch individual tools or whole servers on and off which is a manual form of dynamic selection.

### 11.4 Agent frameworks

LangChain and LangGraph document patterns for filtering tools per step based on state or user permissions. These are the same ideas as the code in section 7 packaged into the framework.

### 11.5 Production architecture

A typical production architecture keeps a tool registry with names and descriptions and tags and allowed roles. A selector filters by permission and ranks by relevance. It caps the list and falls back to a broader set when narrowing is uncertain. The offered list is logged with every request.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that dynamically narrows a defined tool set based on sample context text.

### 12.2 Step-by-step implementation

1. Write a registry of eight sample tools with names and descriptions and tags and allowed roles.
2. Write a selector that filters by role then ranks by tag overlap or TF-IDF similarity.
3. Add an always-on help tool and a fallback for when nothing scores well.
4. Create ten test messages with the tool each one needs and print how many the selector got right.
5. Add the allowed_tools version of the request and compare it with sending only the narrowed list.

### 12.3 Production-ready approach

A production-ready approach tags tools clearly narrows based on context reliably and falls back to a broader set whenever narrowing is uncertain.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a genuinely needed tool being accidentally excluded because narrowing logic was too aggressive.

### 13.2 Debugging techniques

When a model seems unable to find the right tool check whether dynamic narrowing excluded it before the model even had a chance to see it.

### 13.3 Monitoring

Monitor how often narrowing excludes a tool that later turns out to have been needed refining the narrowing logic over time.

### 13.4 Logging

Log which tools were offered for each request after narrowing supporting debugging of selection issues.

### 13.5 Security

Use dynamic tool selection deliberately to keep sensitive tools hidden from contexts where they should never be offered.

### 13.6 Cost optimization

A smaller well-narrowed tool set reduces the input tokens sent with every request. Weigh that against prompt caching. If your tool list is large and stable then keeping it fixed and using allowed tools or tool search may be cheaper than changing the list on every call.

---

## 14. Summary

### 14.1 Key takeaways

- Dynamic tool selection narrows which tools are offered to a model based on context.
- Filter by permission first then rank by relevance with rules or tags or embeddings.
- It improves selection accuracy and reduces context size and cost.
- A sensible fallback prevents narrowing from accidentally excluding a genuinely needed tool.

### 14.2 Important points to remember

- Tag or categorize tools clearly for reliable narrowing.
- Always have a fallback for when narrowing is uncertain.
- This completes the Function Calling & Tool Calling module. The next module covers API Production Concepts running APIs reliably in production.

### 14.3 Quick revision

Dynamic tool selection narrows which tools are offered to a model based on context improving accuracy and reducing cost. This completes the Function Calling & Tool Calling module. The next module covers API Production Concepts running APIs reliably in production.

