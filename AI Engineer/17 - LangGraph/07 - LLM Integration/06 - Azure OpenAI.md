# Azure OpenAI

*AI Engineer › LangGraph › LLM Integration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/azure-openai

Azure OpenAI is a different way to reach the same OpenAI models covered in the first topic of this module. Instead of calling OpenAI's own API you call a copy of the model that Microsoft hosts inside your Azure subscription. AzureChatOpenAI is the LangChain class that connects to such a deployment and it comes from the same langchain_openai package as ChatOpenAI.

The reason it exists is practical. Many companies already run on Azure with existing contracts and security reviews and compliance approvals. Azure OpenAI lets them use familiar OpenAI models without sending data outside the cloud setup their security team has already approved. Requests stay in the Azure region you choose and they are billed through the same Azure account as everything else.

![AzureChatOpenAI the same OpenAI models hosted on Microsoft's cloud infrastructure](../images/azure-openai/1786084352987-887368126.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A private bank in Mumbai ran all its systems on Azure. Its compliance team would not approve calls to an outside AI provider because customer data had to stay inside an Azure region the bank had already approved. The developers created a model deployment in that region and used AzureChatOpenAI in their LangGraph agent. The agent code barely changed. Only the model setup line was different.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A company with strict rules on where data may go cannot always call an external provider's API directly even when that provider's models are exactly what it needs. Getting a new vendor approved can take months.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> AzureChatOpenAI gives you the same OpenAI models inside Microsoft's cloud. It fits into the company's existing Azure network and access control and billing. For a LangGraph developer it means the graph stays the same and only the model object changes.

---

## 2. Core Concepts

### 2.1 Same models different hosting

Azure OpenAI serves the same underlying OpenAI models. The difference is where they run and how you reach them. With OpenAI directly you send requests to api.openai.com with an OpenAI key. With Azure you send them to your own resource URL such as https://my-bank-ai.openai.azure.com with an Azure key or an Azure identity.

### 2.2 Azure specific configuration

On Azure you do not call a model by its public name. You first create a deployment inside your Azure OpenAI resource. A deployment is a named instance of one model version with its own quota. You choose the name yourself (for example chat-prod) and your code calls that name. AzureChatOpenAI therefore needs three things beyond credentials: the resource endpoint URL and the deployment name and the API version.

| Setting | Environment variable | Purpose |
|---|---|---|
| azure_endpoint | AZURE_OPENAI_ENDPOINT | The URL of your Azure OpenAI resource |
| azure_deployment | none (pass it in code) | The deployment name you created in that resource |
| api_version | OPENAI_API_VERSION | The Azure OpenAI API version your requests target |
| api_key | AZURE_OPENAI_API_KEY | The resource key (one of two ways to authenticate) |
| azure_ad_token_provider | none | Microsoft Entra ID sign in instead of a key |

### 2.3 Enterprise fit

This path suits an organisation that has already invested in Azure. It can use private networking so traffic never crosses the public internet. It can use Entra ID roles so no API key sits in a config file. Usage shows up on the same Azure bill and the same monitoring dashboards as every other service.

### 2.4 The same familiar interface

Once configured AzureChatOpenAI supports invoke and ainvoke and stream and bind_tools exactly like every other chat model covered in this module. Your nodes and edges and tool code do not need to know which provider sits behind the model object.

### 2.5 Content filtering and the v1 endpoint

Two Azure specific behaviours are worth knowing early. First Azure runs content filters on prompts and responses by default. A prompt that trips a filter comes back as an HTTP 400 error with the code content_filter and a filtered response ends with finish_reason content_filter. Your graph should handle both. Second newer Azure OpenAI resources also offer a v1 endpoint (your resource URL followed by /openai/v1/) that works with the standard OpenAI client and does not need an api_version. Check which style your organisation's resource uses before you write the setup code.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using AzureChatOpenAI**
> 
> - Create an Azure OpenAI resource in your subscription and pick the region your compliance team approved.
> - Deploy a model inside that resource and give the deployment a name.
> - Install langchain-openai and collect the endpoint URL and the deployment name and either the key or Entra ID access.
> - Put the endpoint and key and API version in environment variables.
> - Construct AzureChatOpenAI with the deployment name and use it inside any node exactly like any other provider.

![Azure-specific settings deployment name and endpoint URL needed alongside the model choice](../images/azure-openai/1786084356789-386632448.png)

---

## 4. Architecture & System Design

### 4.1 When Azure OpenAI is the right fit

Choose Azure OpenAI when compliance rules or data residency needs or an existing Azure contract drive the decision. If none of these apply calling OpenAI directly is usually simpler because there is no deployment or quota to manage.

![Enterprise requirements compliance data residency and existing Azure contracts driving the choice](../images/azure-openai/1786084355182-551250190.png)

---

## 5. Examples

### 5.1 A simple example

A minimal AzureChatOpenAI instance called directly to confirm the deployment works. Set AZURE_OPENAI_ENDPOINT and AZURE_OPENAI_API_KEY before running it. If this prints a reply the endpoint and deployment and key are all correct.

```python
import os

from langchain_openai import AzureChatOpenAI

model = AzureChatOpenAI(
    azure_endpoint=os.environ["AZURE_OPENAI_ENDPOINT"],
    azure_deployment="chat-prod",
    api_version=os.environ.get("OPENAI_API_VERSION", "2024-10-21"),
    temperature=0,
)

reply = model.invoke("Reply with the single word: connected")
print(reply.content)
print(reply.response_metadata.get("model_name"))
```

The second print shows the actual model behind the deployment. That is a quick way to confirm that chat-prod points to the model version you expect.

### 5.2 A slightly bigger example

Many companies do not allow API keys at all. The same model can sign in with Microsoft Entra ID through the azure-identity package (pip install azure-identity). DefaultAzureCredential picks up your az login session on a laptop and the managed identity on an Azure server so no secret is stored anywhere.

```python
import os

from azure.identity import DefaultAzureCredential, get_bearer_token_provider
from langchain_openai import AzureChatOpenAI

token_provider = get_bearer_token_provider(
    DefaultAzureCredential(), "https://cognitiveservices.azure.com/.default"
)

model = AzureChatOpenAI(
    azure_endpoint=os.environ["AZURE_OPENAI_ENDPOINT"],
    azure_deployment="chat-prod",
    api_version=os.environ.get("OPENAI_API_VERSION", "2024-10-21"),
    azure_ad_token_provider=token_provider,
)
```

The identity needs the Cognitive Services OpenAI User role on the resource. Everything else in the graph stays the same.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A financial services company had to keep all data processing inside specific approved cloud regions. It deployed its document analysis LangGraph agent entirely on Azure OpenAI in one of those regions. It used Entra ID instead of keys and a private endpoint instead of the public internet. That setup satisfied its compliance team's data residency review.

---

## 6. Code Implementation

A LangGraph node using AzureChatOpenAI with all Azure settings read from environment variables.

```python
import os
from typing import TypedDict

from langchain_openai import AzureChatOpenAI
from langgraph.graph import StateGraph, START, END

model = AzureChatOpenAI(
    azure_endpoint=os.environ["AZURE_OPENAI_ENDPOINT"],
    azure_deployment=os.environ.get("AZURE_OPENAI_DEPLOYMENT", "chat-prod"),
    api_version=os.environ.get("OPENAI_API_VERSION", "2024-10-21"),
    temperature=0.3,
)

class State(TypedDict):
    question: str
    answer: str

def answer_node(state: State) -> dict:
    response = model.invoke(state["question"])
    return {"answer": response.content}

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

- langchain-openai: the same package provides both ChatOpenAI and AzureChatOpenAI.
- An Azure subscription with an Azure OpenAI resource and at least one model deployment.
- AZURE_OPENAI_ENDPOINT and AZURE_OPENAI_API_KEY and OPENAI_API_VERSION environment variables (AzureChatOpenAI reads them automatically).
- azure-identity: optional package for keyless sign in with Microsoft Entra ID.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Fits naturally into an existing Azure environment and its security and compliance setup.
- Gives access to the same OpenAI models already familiar from the first topic in this module.
- Lets you choose the Azure region where requests are processed which helps with data residency rules.
- Supports keyless Entra ID sign in and private networking.

### 8.2 Limitations

- Needs extra Azure setup: a resource and a deployment and quota before you can send a single request.
- A new model can reach Azure later than OpenAI's own API and not every model is offered in every region.
- Default content filters can block requests that would pass on OpenAI's API so you must handle content_filter errors.

### 8.3 Alternatives to consider

If you want an open weight model family instead DeepSeek (the next topic in this module) is another option worth evaluating for specific use cases.

---

## 9. Best Practices

- Choose Azure OpenAI when compliance or data residency or an existing Azure investment really drives the decision.
- Read the endpoint and key and API version from environment variables or a secret store and never hard code them.
- Prefer Entra ID sign in over API keys in production.
- Check that the model version your graph depends on is available in your chosen region before you build on it.
- Document the deployment name and the model version behind it so the team knows what chat-prod actually is.

---

## 10. Real Company Usage

Large enterprises that already run on Microsoft infrastructure commonly choose Azure OpenAI to keep AI workloads inside their existing cloud environment and compliance boundary.

Regulated sectors such as banking and insurance and healthcare often need the regional deployment and private networking options that Azure OpenAI offers.

Teams that run Azure OpenAI usually work closely with their cloud platform team because creating deployments and raising quota is managed in Azure and not through a simple API key signup.

---

## 11. Hands-on Project

Here is a working tool calling agent using AzureChatOpenAI. Its structure is identical to the earlier provider examples. Only the model setup reflects the Azure deployment.

```python
import operator
import os
from typing import Annotated, TypedDict

from langchain_core.tools import tool
from langchain_openai import AzureChatOpenAI
from langgraph.prebuilt import ToolNode, tools_condition
from langgraph.graph import StateGraph, START, END

@tool
def convert_to_celsius(fahrenheit: float) -> str:
    """Convert a Fahrenheit temperature to Celsius."""
    celsius = (fahrenheit - 32) * 5 / 9
    return f"{fahrenheit}F is {round(celsius, 1)}C"

tools = [convert_to_celsius]
model = AzureChatOpenAI(
    azure_endpoint=os.environ["AZURE_OPENAI_ENDPOINT"],
    azure_deployment=os.environ.get("AZURE_OPENAI_DEPLOYMENT", "chat-prod"),
    api_version=os.environ.get("OPENAI_API_VERSION", "2024-10-21"),
    temperature=0,
).bind_tools(tools)
tool_node = ToolNode(tools)

class State(TypedDict):
    messages: Annotated[list, operator.add]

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
print(result["messages"][-1].content)
```

Set the environment variables and run the script with a real deployment. The graph calls the tool and then answers with the converted temperature. If you get an error that the deployment was not found check the deployment name before anything else.

---

## 12. Production Tips & Debugging

- Agree the deployment name and API version with whoever manages your organisation's Azure OpenAI resource.
- Watch the tokens per minute quota on each deployment. A 429 error means you hit it and the fix is retries with backoff or a quota increase.
- Catch content filter errors (HTTP 400 with code content_filter) and return a clear message instead of crashing the graph.
- Keep endpoint and key and API version in environment variables or a secret store exactly like any other provider's credentials.

> **Common mistake**
> 
> Passing an OpenAI model name such as "gpt-4o-mini" where Azure expects your deployment name. The two are often different strings even when they point at the same underlying model. A wrong name returns a DeploymentNotFound style error.

---

## 13. Summary

AzureChatOpenAI gives you the same OpenAI models through Microsoft's cloud. It fits into an enterprise's existing Azure environment and compliance rules.

- It needs an endpoint and a deployment name and an API version in addition to a key or Entra ID sign in.
- Once configured it shares the standard LangChain chat model interface with every other provider.
- Handle Azure specific quota (429) and content filter errors in production.
- The next topic DeepSeek covers another model provider worth evaluating for specific use cases.

