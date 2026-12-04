# Gemini

*AI Engineer › LangGraph › LLM Integration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/gemini

Gemini is Google's model family. LangChain connects to it through ChatGoogleGenerativeAI which follows the same interface you used with ChatOpenAI and ChatAnthropic in the previous two topics.

Most current chat models accept images. Gemini goes further and accepts images and PDFs and audio and video in the same request as text. That makes it a natural fit when a node has to understand more than plain text.

![ChatGoogleGenerativeAI wrapping Google's Gemini API sharing the same standard LangChain interface](../images/gemini/1786084186012-669232917.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team built a support tool that reads a user's screenshot and voice note together with the written complaint. Gemini accepted the image and the audio clip and the text in one ChatGoogleGenerativeAI call so the team did not need a separate speech-to-text step or a separate image model.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A use case genuinely involving images documents or other non-text input alongside text needs a model provider with strong native multimodal support not just plain text capability.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> ChatGoogleGenerativeAI brings Gemini's strong multimodal capability into LangGraph through the same familiar consistent interface as any other provider.

---

## 2. Core Concepts

### 2.1 Installing and authenticating

ChatGoogleGenerativeAI comes from the langchain-google-genai package (pip install langchain-google-genai and import from langchain_google_genai). It reads an API key from the GOOGLE_API_KEY environment variable. You can create a free key in Google AI Studio.

### 2.2 Choosing a Gemini model

The model parameter picks the Gemini model. Flash models such as gemini-3.5-flash are fast and cheap. Pro models are slower and stronger at hard reasoning. Lite variants are the cheapest. Older ids such as gemini-1.5-flash have been shut down and now return an error so always check Google's current Gemini models page.

### 2.3 Strong multimodal support

Text and images and PDFs and audio and video can all go into one HumanMessage as a list of content blocks. Section 5.2 shows an image example. Google also recommends leaving temperature at its default for Gemini 3 models because lower values can make them repeat themselves or reason worse. So the code in this lesson does not set temperature.

### 2.4 The same familiar interface

invoke and ainvoke and bind_tools work as with every other provider in this module. One small difference: Gemini replies can come back as a list of content blocks instead of a plain string. Read the answer with response.text which always gives the text.

| Aspect | Gemini |
|---|---|
| Input types | Text and images and PDFs and audio and video in one request |
| Interface | Same invoke and ainvoke and bind_tools as ChatOpenAI and ChatAnthropic |
| temperature | Keep the default on Gemini 3 models |
| Reading the reply | Use response.text |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using ChatGoogleGenerativeAI**
> 
> - Install langchain-google-genai and set GOOGLE_API_KEY.
> - Import ChatGoogleGenerativeAI and create it with a current model id.
> - Use it inside any node like ChatOpenAI or ChatAnthropic and read replies with response.text.
> - For images or other media put content blocks in the HumanMessage next to the text.

![GOOGLE_API_KEY authenticating every request to the Gemini API](../images/gemini/1786084189652-313054724.png)

---

## 4. Architecture & System Design

### 4.1 Where Gemini stands out

Gemini's strong multimodal input handling is a genuine differentiator worth weighing specifically for any use case involving images or other non-text content alongside text.

![Gemini's strength strong multimodal input handling](../images/gemini/1786084187989-649736889.png)

---

## 5. Examples

### 5.1 A simple example

First check the setup outside any graph.

```python
from langchain_google_genai import ChatGoogleGenerativeAI

model = ChatGoogleGenerativeAI(model="gemini-3.5-flash")
response = model.invoke("Explain what an embedding is in one sentence.")

print(response.text)
print(response.usage_metadata)
```

A reply and a usage dict mean the key and package work. A permission or API key error means GOOGLE_API_KEY is missing or the key is not enabled for the Gemini API.

### 5.2 A slightly bigger example

This is where Gemini is most useful. The HumanMessage holds a text block and an image block. Put any PNG named bug_screenshot.png next to the script to try it.

```python
import base64
from langchain_core.messages import HumanMessage
from langchain_google_genai import ChatGoogleGenerativeAI

model = ChatGoogleGenerativeAI(model="gemini-3.5-flash")

with open("bug_screenshot.png", "rb") as f:
    image_data = base64.b64encode(f.read()).decode("utf-8")

message = HumanMessage(content=[
    {"type": "text", "text": "The user says the Pay button does nothing. What does this screenshot show?"},
    {"type": "image", "base64": image_data, "mime_type": "image/png"},
])

response = model.invoke([message])
print(response.text)
```

The image block uses LangChain's standard format: type image with base64 data and a mime_type. The same message shape works with other multimodal providers which keeps node code portable.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A product feedback tool used Gemini to analyze screenshots submitted alongside written bug reports letting a single model call understand both the image and the accompanying text description together without needing a separate image analysis step.

---

## 6. Code Implementation

A LangGraph node using ChatGoogleGenerativeAI. Only the import and the model line differ from the earlier providers and the node reads response.text.

```python
from typing import TypedDict
from langchain_google_genai import ChatGoogleGenerativeAI
from langgraph.graph import StateGraph, START, END

model = ChatGoogleGenerativeAI(model="gemini-3.5-flash")

class State(TypedDict):
    question: str
    answer: str

def answer_node(state: State) -> dict:
    response = model.invoke(state["question"])
    return {"answer": response.text}

builder = StateGraph(State)
builder.add_node("answer_node", answer_node)
builder.add_edge(START, "answer_node")
builder.add_edge("answer_node", END)

graph = builder.compile()
result = graph.invoke({"question": "What is LangGraph in one sentence?", "answer": ""})
print(result["answer"])
```

---

## 7. Libraries & Ecosystem

- langchain-google-genai the package providing ChatGoogleGenerativeAI.
- The GOOGLE_API_KEY environment variable with a key from Google AI Studio.
- langchain.chat_models.init_chat_model with a google_genai:model-id string as a provider neutral option.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Native input for images and PDFs and audio and video in one request.
- Very large context windows which help with long documents and long videos.
- Cheap and fast Flash and Lite models for high volume nodes.
- Same LangChain interface so it is easy to compare with other providers.

### 8.2 Limitations

- Also a paid API requiring the same cost monitoring discipline as any other provider.
- Tool-calling support and exact behavior details can differ slightly worth testing directly for a given use case.

### 8.3 Alternatives to consider

Groq the next topic in this module offers a genuinely different value proposition extremely fast inference worth considering for a latency-sensitive use case.

---

## 9. Best Practices

- Consider Gemini specifically when a use case genuinely involves images or other multimodal input.
- Test tool-calling behavior directly if the graph depends heavily on that pattern confirming it meets expectations for your use case.
- Store the GOOGLE_API_KEY securely exactly like any other provider's credentials.

---

## 10. Real Company Usage

Google offers a free tier with rate limits in Google AI Studio which many students and small teams use to prototype before moving to paid usage.

Because the interface is shared teams often run the same graph on Gemini and on another provider and compare quality and cost by changing only the model line.

Gemini is also available through Google Cloud's Vertex AI for companies that need cloud billing and access controls. The LangChain Google integration docs describe how to point at Vertex AI instead of the AI Studio key.

---

## 11. Hands-on Project

Here is a working tool-calling agent using ChatGoogleGenerativeAI. It matches the OpenAI and Anthropic versions apart from the import and the model line.

```python
from typing import TypedDict, Annotated
from langchain_core.tools import tool
from langchain_google_genai import ChatGoogleGenerativeAI
from langgraph.prebuilt import ToolNode, tools_condition
from langgraph.graph import StateGraph, START, END
from langgraph.graph.message import add_messages

@tool
def convert_to_celsius(fahrenheit: float) -> str:
    """Convert a Fahrenheit temperature to Celsius."""
    celsius = (fahrenheit - 32) * 5 / 9
    return f"{fahrenheit}F is {round(celsius, 1)}C"

tools = [convert_to_celsius]
model = ChatGoogleGenerativeAI(model="gemini-3.5-flash").bind_tools(tools)
tool_node = ToolNode(tools)

class State(TypedDict):
    messages: Annotated[list, add_messages]

def call_model(state: State) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

builder = StateGraph(State)
builder.add_node("call_model", call_model)
builder.add_node("tools", tool_node)
builder.add_edge(START, "call_model")
builder.add_conditional_edges("call_model", tools_condition)
builder.add_edge("tools", "call_model")

graph = builder.compile()
result = graph.invoke({"messages": [("human", "What is 98.6 fahrenheit in celsius?")]})
print(result["messages"][-1].text)
```

Run this script and compare it with the OpenAI and Anthropic versions. The graph and routing did not change. The model should call convert_to_celsius and answer that 98.6F is 37.0C.

---

## 12. Production Tips & Debugging

- Test multimodal input handling directly for your specific use case before committing to it in production.
- Benchmark tool-calling reliability against your actual tool set since exact behavior can vary between providers.
- Monitor Gemini API usage and costs with the same discipline applied to any other paid provider.

> **Common mistake**
> 
> Choosing a provider based purely on general reputation rather than testing it directly against the specific use case and tool set a graph actually needs missing provider-specific quirks that only surface with real testing.

---

## 13. Summary

ChatGoogleGenerativeAI brings Gemini's strong multimodal capability into LangGraph through the same standard LangChain interface.

- invoke ainvoke and bind_tools work identically to any other provider covered in this module.
- Consider it specifically for use cases genuinely involving images or other multimodal input.
- The next topic Groq covers a provider known specifically for extremely fast inference speed.

