# LangChain

*AI Engineer › Orchestration Frameworks › Popular Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/langchain

The previous topic Enterprise AI Applications looked at how organizations wire LLM calls into real products with logging retries and cost controls. Now we start Module 21 Frameworks and Tools where we look at the libraries developers actually reach for to build those products. We begin with LangChain the most widely adopted framework for chaining prompts models and data sources together.

![LangChain chains a prompt template an LLM call a vector store and an output parser into one pipeline](../images/langchain/1785914908926-884451588.png)

*LangChain composes prompts models retrieval and parsing into a single pipeline*

---

## 1. Introduction

### 1.1 What is it?

LangChain is an open source framework for building applications powered by large language models. It gives you standard building blocks such as chat models prompt templates output parsers retrievers vector stores and tools. You connect them into pipelines called chains. Since version 1.0 it also includes a create_agent function for tool calling agents that runs on top of LangGraph.

### 1.2 Why does it exist?

Early LLM projects were full of repeated glue code: format a prompt call an API parse the text response retry on failure stuff in some retrieved documents. Every team was writing the same plumbing. LangChain was created to standardize that plumbing so developers could focus on the actual application logic instead of rebuilding the same wrappers over and over.

### 1.3 Why should you learn it?

LangChain is the most common entry point into serious LLM application development. Job postings open source projects and production systems reference it constantly. Even if you eventually outgrow it and write custom orchestration understanding its chain retriever and agent abstractions gives you a mental model that transfers to every other framework in this module.

---

## 2. Real-World Story and Problem It Solves

### 2.1 Real-life example

> 💡 **A support bot that needed memory**
> 
> A team built a customer support chatbot with raw API calls. Each reply looked fine in isolation but the bot forgot what the user said two messages ago and could not look up order details. They wrote custom code to keep the message history fetch help articles and parse the reply into buttons for the frontend. Then they did the same work again for the next feature. LangChain provides standard pieces for message history retrievers and output parsers so each new feature reuses them instead of rebuilding them.

### 2.2 Business problem

> 💡 **Time to market for LLM features**
> 
> Companies wanted to ship LLM features quickly but every team was reinventing prompt formatting retry logic and document retrieval from scratch. That duplicated effort slowed down shipping and introduced inconsistent quality across projects. A shared framework meant new features could reuse tested components instead of custom one-off code.

### 2.3 Why this concept is needed

> 💡 **Composability over one-off scripts**
> 
> A single LLM call rarely solves a real business problem. Real applications need retrieval formatting calling a model parsing the result and sometimes calling a second model. Without a composition layer this turns into deeply nested hard to test code. LangChain gives you a chain abstraction so each step is a small testable swappable unit.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Runnable | The common interface every LangChain component implements with invoke batch and stream methods |
| Chain | Runnables joined in sequence such as prompt then model then parser |
| LCEL | LangChain Expression Language. Joining runnables with the pipe operator to build a chain |
| Chat model | A wrapper such as ChatOpenAI or ChatAnthropic that gives every provider the same interface |
| Prompt template | A reusable prompt with variables filled in at runtime |
| Output parser | Turns model output into a string JSON or a Python object |
| Retriever | A component that returns relevant documents for a query |
| Agent | A model in a loop that picks tools to call. In LangChain 1.x it is built with create_agent |

### 3.2 Fundamental principles

LangChain is built around one idea: every step in an LLM workflow should be a small interchangeable component with the same basic interface something that takes an input and produces an output. Prompt templates models retrievers and parsers all implement this shared interface called a Runnable. Because they share an interface you can swap a local model for a hosted one or a keyword retriever for a vector retriever without rewriting the rest of the pipeline. This is fundamentally different from writing a single monolithic function that calls an API directly and hopes for the best.

![LangChain composable chains compared with manual API glue code](../images/langchain/1785914911099-590537322.png)

*Manual API calls versus a LangChain pipeline*

### 3.3 Important components

- Chat models that give a common interface to OpenAI Anthropic Google Ollama and other providers
- Prompt templates that separate the wording of a prompt from the variables that fill it
- Output parsers and with_structured_output that turn model replies into strings JSON or Pydantic objects
- Document loaders text splitters embeddings and vector stores for retrieval
- Retrievers that connect chains to vector stores and other data sources
- Tools and create_agent for agents that choose which tool to call
- Message history helpers for multi turn conversations. The older Memory classes now live in the langchain_classic package

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **How a LangChain call actually runs**
> 
> - The application sends input variables into a prompt template.
> - The template fills in the variables and produces a final prompt string.
> - The prompt is passed to a model wrapper that calls the underlying LLM API.
> - If the chain includes a retriever relevant documents are fetched and inserted into the prompt before the model call.
> - The raw model output is passed to an output parser.
> - The parser converts the text into the format the application expects such as JSON.
> - The final structured result is returned to the caller.

### 4.2 Internal processing

Internally LangChain represents each component as a Runnable with an invoke method. When you connect components with the pipe operator LangChain builds a RunnableSequence that calls each Runnable in order passing the output of one as the input to the next. Streaming batching and async execution are all handled by that same shared interface so you get them for free once your components implement it.

![Input flows through a prompt template an LLM call an optional retrieval step and an output parser](../images/langchain/1785914912874-208703190.png)

*Step by step flow through a LangChain chain*

### 4.3 Data flow

Data in LangChain flows through three broad layers. Models wrap the actual LLM providers and give them a consistent call signature. Prompts define what gets sent to those models and how variables are inserted. Chains tie prompts and models together sometimes with retrieval or memory in between into a single callable pipeline.

![LangChain core splits into models prompts and chains that share one interface](../images/langchain/1785914914454-694381604.png)

*The three core building blocks of LangChain*

---

## 5. Architecture and System Design

### 5.1 Architecture diagram

In a production system a client application calls your API for example a FastAPI service. The service runs LangChain chains or agents. These render prompt templates query a vector store for retrieval call the LLM provider and call external tools using the function calling pattern you learned in the Function Calling and Tool Calling module. Conversation history is saved in a database such as Redis or Postgres so the next turn has context. Tracing tools such as LangSmith record every step.

![A client app talks to a LangChain runtime that coordinates prompts chains retrieval tools and an LLM provider](../images/langchain/1785914916295-948047216.png)

*End to end architecture of a LangChain powered application*

### 5.2 Component interaction

- The next lesson LangGraph builds on LangChain by adding explicit state branching and loops for multi step agent workflows
- The retrieval step uses the same idea as the RAG Systems lesson in the previous module. The RAG and Vector Search track goes much deeper later
- LangChain agents use the tool calling pattern from the Function Calling and Tool Calling module. The AI Agents and Tool Calling track covers agent patterns in depth later

### 5.3 Scalability considerations

Chains are stateless so many requests can run them in parallel. Scaling a LangChain application usually means scaling the LLM calls and the vector store behind your retriever. Use the async methods ainvoke and astream inside async web servers. Use batch with a max_concurrency setting for bulk jobs. Reuse model objects across requests and cache identical LLM calls where answers do not change.

### 5.4 Where it fits in production

LangChain typically sits in the application layer between your API endpoints and the raw LLM provider SDKs. Teams use it to standardize prompt management retrieval and tool calling across multiple features so a change to how you call the model provider does not require touching every feature individually.

---

## 6. Examples

### 6.1 Beginner example

A simple chain: a prompt template a chat model and a string parser joined with the pipe operator. The same chain object supports invoke for one input batch for many inputs and stream for token by token output. It needs an OPENAI_API_KEY and the langchain and langchain-openai packages.

```python
from langchain.chat_models import init_chat_model
from langchain_core.output_parsers import StrOutputParser
from langchain_core.prompts import ChatPromptTemplate

model = init_chat_model("gpt-5-mini", model_provider="openai")

prompt = ChatPromptTemplate.from_messages([
    ("system", "You explain technical topics to beginners in three short sentences."),
    ("human", "Explain {topic}."),
])

chain = prompt | model | StrOutputParser()

print(chain.invoke({"topic": "what an API rate limit is"}))

for answer in chain.batch([{"topic": "embeddings"}, {"topic": "tokenization"}]):
    print(answer)

for chunk in chain.stream({"topic": "streaming responses"}):
    print(chunk, end="", flush=True)
```

init_chat_model creates a chat model from a model name and provider. Changing the provider to anthropic and the model name is the only change needed to switch providers because every chat model implements the same interface.

### 6.2 Intermediate example

A retrieval chain with structured output. The retriever fetches the two closest passages from an in memory vector store and the model must reply in the Answer schema with the passage numbers it used.

```python
from typing import List

from langchain.chat_models import init_chat_model
from langchain_core.prompts import ChatPromptTemplate
from langchain_core.runnables import RunnablePassthrough
from langchain_core.vectorstores import InMemoryVectorStore
from langchain_openai import OpenAIEmbeddings
from pydantic import BaseModel, Field


class Answer(BaseModel):
    answer: str = Field(description="Answer using only the context")
    sources: List[int] = Field(description="Numbers of the context passages used")


store = InMemoryVectorStore.from_texts(
    [
        "Refunds are processed within 5 to 7 working days.",
        "Orders above Rs 499 get free delivery.",
        "You can cancel an order before it is shipped.",
    ],
    embedding=OpenAIEmbeddings(model="text-embedding-3-small"),
)
retriever = store.as_retriever(search_kwargs={"k": 2})


def format_docs(docs):
    return "\n".join(f"[{i}] {doc.page_content}" for i, doc in enumerate(docs, start=1))


prompt = ChatPromptTemplate.from_messages([
    ("system", "Answer from the numbered context only. If it is not there say you do not know.\n{context}"),
    ("human", "{question}"),
])
model = init_chat_model("gpt-5-mini", model_provider="openai").with_structured_output(Answer)

rag_chain = {"context": retriever | format_docs, "question": RunnablePassthrough()} | prompt | model

result = rag_chain.invoke("Can I cancel after shipping?")
print(result.answer, result.sources)
```

The dictionary at the start of rag_chain runs both branches on the same question. One branch retrieves and formats the context and the other passes the question through unchanged. with_structured_output returns a validated Pydantic object instead of free text so the frontend can show the answer and its sources.

### 6.3 Real-world production example

> 💡 **Customer support assistant with history and retrieval**
> 
> A production support assistant combines saved conversation history a retriever that pulls relevant help articles and structured output that the frontend renders as buttons and links. Each piece sits behind the Runnable interface. So the team could move from one vector store to another or from one model provider to another by changing a single line while the history and parsing code stayed the same.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete retrieval chain built with real LangChain 1.x classes. FakeListChatModel returns fixed replies so the code runs without an API key. Swap it for ChatOpenAI or init_chat_model in real use.

```python
from langchain_core.language_models.fake_chat_models import FakeListChatModel
from langchain_core.output_parsers import StrOutputParser
from langchain_core.prompts import ChatPromptTemplate
from langchain_core.runnables import RunnableLambda, RunnablePassthrough

DOCS = [
    "Refunds are processed within 5 to 7 working days.",
    "Orders above Rs 499 get free delivery.",
    "You can cancel an order before it is shipped.",
]


def retrieve(question):
    words = set(question.lower().replace("?", "").split())
    scored = [(len(words & set(doc.lower().rstrip(".").split())), doc) for doc in DOCS]
    best = [doc for score, doc in sorted(scored, reverse=True) if score > 0][:2]
    return "\n".join(best)


prompt = ChatPromptTemplate.from_messages([
    ("system", "Answer only from this context:\n{context}"),
    ("human", "{question}"),
])

model = FakeListChatModel(responses=[
    "Refunds take 5 to 7 working days.",
    "Delivery is free on orders above Rs 499.",
])

chain = (
    {"context": RunnableLambda(retrieve), "question": RunnablePassthrough()}
    | prompt
    | model
    | StrOutputParser()
)

if __name__ == "__main__":
    question = "How many days do refunds take?"
    rendered = prompt.invoke({"context": retrieve(question), "question": question})
    for message in rendered.messages:
        print(f"[{message.type}] {message.content}")
    print("answer:", chain.invoke(question))
    print("answer:", chain.invoke("Is delivery free?"))
    print("chain type:", type(chain).__name__)
```

Running it prints:

```text
[system] Answer only from this context:
Refunds are processed within 5 to 7 working days.
[human] How many days do refunds take?
answer: Refunds take 5 to 7 working days.
answer: Delivery is free on orders above Rs 499.
chain type: RunnableSequence
```

### 7.2 Code explanation

- retrieve is a plain Python function that scores documents by shared words. RunnableLambda turns it into a runnable so it can sit inside a chain.
- ChatPromptTemplate.from_messages builds a system and human message pair. The first lines of output show the exact messages the model receives.
- The dictionary at the start of the chain runs retrieval for the context key and RunnablePassthrough passes the question through unchanged.
- FakeListChatModel returns its responses in order. It is useful in unit tests because results are predictable.
- StrOutputParser turns the model's message into a plain string. The pipe operator builds a RunnableSequence as the last line shows.

### 7.3 Best coding practices

- Keep prompt templates in separate files or constants so they are easy to review and version
- Give each chain a single clear responsibility rather than one giant chain that does everything
- Prefer with_structured_output over parsing free text when you need structured data
- Use with_retry and with_fallbacks on model runnables since network and provider errors are common
- Unit test chains with fake chat models so tests are fast and need no API key
- Pin langchain and provider package versions and read the release notes before upgrading

---

## 8. Libraries and Ecosystem

### 8.1 Popular libraries

- langchain-core: the Runnable interface prompts messages output parsers and LCEL
- langchain: create_agent init_chat_model and other high level helpers
- langchain-openai langchain-anthropic and other partner packages for each provider
- langchain-community: community maintained integrations
- langchain-classic: older chains and memory classes kept for existing code

### 8.2 Frameworks

- LangGraph: a framework for stateful multi step agent workflows and the runtime under create_agent. Covered next
- FastAPI: the usual way to expose chains as HTTP endpoints. The older LangServe package is no longer recommended for new projects

### 8.3 Tools

- LangSmith for tracing debugging and evaluating chains in production
- Vector store integrations such as Pinecone Chroma FAISS pgvector and Elasticsearch for retrieval

### 8.4 When to use each

Use plain LangChain chains for pipelines with a fixed sequence of steps. Use create_agent when the model should decide which tools to call. Use LangGraph directly when you need custom branching loops human approval steps or durable state across many steps. Use LangSmith whenever you need to see what a chain actually did in production.

---

## 9. Advantages and Limitations

### 9.1 Benefits

- Standardized interface across many LLM providers and vector stores
- Large ecosystem of prebuilt integrations that save development time
- Composable chains make testing and swapping components straightforward
- Active community and extensive documentation for common patterns

### 9.2 Drawbacks

- Abstractions can add overhead and make debugging harder than a plain API call
- The API has changed a lot over time. Older tutorials use classes such as LLMChain and ConversationBufferMemory that moved to langchain_classic in version 1.0
- Learning the framework's own vocabulary takes time on top of learning the underlying LLM APIs

### 9.3 Trade-offs

LangChain trades a bit of raw simplicity for reusability and consistency across a codebase. For a single quick script calling the LLM API directly is often simpler. For a growing application with many similar LLM powered features the shared abstractions pay off quickly.

### 9.4 Common mistakes

- Building an overly deep chain instead of breaking logic into smaller composable pieces
- Ignoring output parser failures and letting malformed model output crash the application
- Not pinning the LangChain version leading to unexpected breakage after an upgrade
- Copying old tutorial code with LLMChain or initialize_agent into a new project instead of using LCEL and create_agent
- Keeping conversation history only in memory so it is lost when the server restarts

---

## 10. Best Practices

### 10.1 Industry standards

Teams typically keep prompt templates under version control log every chain invocation for observability and write automated tests against fixed model outputs to catch regressions in parsing logic.

### 10.2 Optimization techniques

- Cache repeated prompt renders and retrieval results where inputs do not change often
- Batch multiple independent chain calls instead of looping one at a time
- Use streaming responses for user facing chat interfaces to reduce perceived latency

### 10.3 Performance recommendations

- Keep retrieved context short because oversized prompts are slower and cost more
- Reuse model objects instead of creating a new one per request
- Trace chains with LangSmith or another tracing tool before assuming the bottleneck is the LLM call itself

---

## 11. Real Company Usage

### 11.1 Elastic

Elastic maintains the langchain-elasticsearch integration so Elasticsearch can be used as a vector store and retriever in LangChain applications.

### 11.2 Klarna

LangChain has published a customer story on Klarna's AI assistant for customer support which was built with LangGraph and monitored with LangSmith.

### 11.3 Amazon Web Services

The langchain-aws package provides LangChain integrations for Amazon Bedrock models and other AWS services so teams can build chains on AWS hosted models.

### 11.4 MongoDB

MongoDB maintains the langchain-mongodb package which lets LangChain use MongoDB Atlas Vector Search for retrieval and MongoDB for chat history.

### 11.5 Databricks

Databricks supports LangChain in its platform and MLflow can log and serve LangChain chains as models.

### 11.6 Replit

Replit has publicly described building Replit Agent with LangGraph and using LangSmith to trace and debug its agent runs.

### 11.7 Production architecture

Across these examples the common pattern is the same. Partner packages connect LangChain to each company's database or model platform. Chains or agents retrieve context format a prompt call a model and parse the result. Tracing with LangSmith gives visibility into every step.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small documentation question answering assistant. It should take a user question retrieve relevant chunks from a set of documents pass them to an LLM along with the question and return a structured answer with the source chunks referenced.

### 12.2 Step-by-step implementation

1. Split your documentation into small text chunks and store them with simple embeddings
2. Write a retriever function that returns the top matching chunks for a given question
3. Build a prompt template that includes the retrieved chunks and the user question
4. Wrap the model call and output parser into a single chain function
5. Return both the answer and the source chunks so users can verify the response
6. Add basic logging so you can see what was retrieved and what the model returned

### 12.3 Production-ready approach

For production add caching on repeated questions rate limiting on the LLM calls structured logging of every chain run and a fallback response for when retrieval returns nothing relevant. Track latency and cost per request so you can catch regressions early.

---

## 13. Production Tips and Debugging

### 13.1 Common bugs

- Prompt template variables that do not match the keys passed at call time which raises a KeyError style error
- Output parsers that assume a strict format the model does not always follow
- Conversation history growing without limit until it passes the model's context window
- Import errors after an upgrade because a class moved to langchain_classic or a partner package

### 13.2 Debugging techniques

- Print the rendered prompt with prompt.invoke before it is sent to the model as the complete example in section 7 does
- Use LangSmith tracing to inspect inputs and outputs of every step in a chain run
- Test parsers against a range of real model outputs not just the happy path

### 13.3 Monitoring

Track chain latency token usage and error rate per chain in your observability stack. A sudden spike in parser failures usually means the model output format changed after a provider update.

### 13.4 Logging

Log inputs the rendered prompt the raw model output and the parsed result for every chain call with sensitive data redacted so you can replay and debug failures after the fact.

### 13.5 Security

Never interpolate untrusted user input directly into prompts that also contain system instructions without clear separation since that opens the door to prompt injection. Validate and sanitize any data retrieved from external sources before it reaches the model.

### 13.6 Cost optimization

Cache retrieval results and identical prompt renders trim unnecessary context before it reaches the model and pick the smallest model that still meets your quality bar for each specific chain.

---

## 14. Summary

### 14.1 Key takeaways

- LangChain standardizes prompts models retrieval memory and parsing behind a shared interface
- Chains compose small reusable steps instead of one large function calling an LLM directly
- The framework shines in applications with many similar LLM powered features

### 14.2 Important points to remember

- Keep chains small and testable and avoid one giant chain doing everything
- Use with_structured_output and validate results before trusting them downstream
- Next up is LangGraph which adds explicit state branching and loops for complex agent workflows

### 14.3 Quick revision

LangChain gives LLM applications a common vocabulary: prompts models retrievers memory and chains that compose them together. It solves the repeated glue code problem teams hit when building LLM features from scratch at the cost of learning its own abstractions. Next we move to LangGraph that builds on these same building blocks to handle workflows with branching and state.

![This lesson was LangChain the next lesson is LangGraph](../images/langchain/1785914917961-251328231.png)

*Continue to the next lesson LangGraph*

