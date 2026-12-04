# Types of RAG

*AI Engineer › RAG & Vector Search › RAG Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/types-of-rag

The previous lesson covered the RAG workflow step by step. This lesson covers types of RAG. These are the different variations teams build on top of that same basic workflow depending on their needs.

![RAG branching into naive advanced and agentic types](../images/types-of-rag/1785844562087-877300779.png)

*These are exactly a few of the major categories RAG systems fall into each with a different level of sophistication.*

---

## 1. Introduction

### 1.1 What is it?

Types of RAG describes the main variations of the retrieval augmented generation pattern. A widely cited 2023 survey by Gao and others grouped them as Naive RAG and Advanced RAG and Modular RAG. Since then two more families have become common. Agentic RAG lets the model control retrieval. Graph RAG retrieves from a knowledge graph instead of plain text chunks.

### 1.2 Why does it exist?

These variations exist because different applications need different trade-offs between simplicity and accuracy and cost and flexibility. A support bot answering one line questions does not need the same machinery as a research assistant that must combine facts from five documents.

### 1.3 Why should you learn it?

Knowing these types helps you pick the right starting point for a project. You avoid both an overly simple system that fails on real questions and an overly complex one that is slow and costly to run. Later modules in this track (Advanced RAG and Agentic RAG and Graph RAG) build on the map you get here.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> When you ask a friend for a shop's phone number they look it up once and tell you. When you ask them to plan a Goa trip within a budget they search several times. They check flights and then hotels near the beach and then adjust. RAG offers the same range from one quick lookup up to planned retrieval in several steps.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team builds a simple RAG system for an electric vehicle company. Simple questions like "What is the scooter's range?" work well. But questions like "Which city has the head office of the company that makes the Kestrel scooter?" keep failing. The answer needs two facts from two different documents. Knowing the types of RAG shows them that this multi-hop question needs an agentic or multi-step approach.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without knowing these variations exist teams might either overbuild a simple application or get stuck using too basic an approach for a genuinely complex task.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Naive RAG | The simplest form: retrieve the top chunks once and generate with no extra steps |
| Advanced RAG | RAG with extra steps before or after retrieval such as query rewriting and hybrid search and re-ranking |
| Modular RAG | RAG built from swappable modules such as routing and memory and multiple retrievers arranged in custom flows |
| Agentic RAG | RAG where the model plans and decides when and what to retrieve and can search several times |
| Graph RAG | RAG that retrieves from a knowledge graph of entities and relations instead of only text chunks |
| Multi-hop question | A question whose answer needs facts from two or more separate documents |

### 3.2 Fundamental principles

Naive RAG simply retrieves and generates. Advanced RAG adds steps such as re-ranking and query rewriting. Agentic RAG lets the model plan and decide when to retrieve. Modular RAG is less a single design and more a way of thinking. It treats each of these steps as a module you can mix and match.

![Naive RAG doing simple retrieve and generate Advanced RAG adding re-ranking and query rewriting and Agentic RAG having the model plan and decide when to retrieve](../images/types-of-rag/1785785141734-596246861.png)

*These three variations covered in much more depth later in this category represent increasing levels of sophistication built on the same underlying idea.*

### 3.3 Important components

- Naive RAG which provides the simplest and fastest baseline.
- Advanced RAG which adds accuracy boosting steps. It is covered in the Advanced RAG module along with variants such as Corrective RAG and Self-RAG.
- Agentic RAG which gives the model control over the retrieval process itself. It has its own module later in this track.
- Graph RAG which changes the knowledge source to a graph of connected entities. It also has its own module.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with naive RAG for a simple direct baseline.
> - Add advanced techniques like re-ranking if answer accuracy is not yet good enough.
> - Move to agentic RAG if the task genuinely needs multi-step reasoning or dynamic decisions about what to retrieve.
> - Choose graph RAG specifically when the underlying data is naturally structured as connected entities.

### 4.2 Internal processing

These types sit along a scale of complexity. Naive RAG is the simplest and least flexible. Advanced RAG is more accurate but has more moving parts. Agentic RAG is the most flexible but also the most complex.

![Naive RAG being simplest and least flexible Advanced RAG being more accurate with more moving parts and Agentic RAG being most flexible and most complex](../images/types-of-rag/1785785143400-139274434.png)

*This scale helps explain why teams often start simple and add sophistication only when a real need for it appears.*

### 4.3 Data flow

In every type a question still flows through some form of retrieval before generation. More advanced types insert extra decision or refinement steps along the way. Examples are rewriting the query before search or re-ranking results after search or looping back to search again.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Standard RAG searches plain text chunks from documents. Graph RAG instead searches a knowledge graph of connected entities and relations. That is a fundamentally different kind of knowledge source. It shines on questions about relationships such as "which suppliers are linked to this delayed shipment".

![Standard RAG searching plain documents as text chunks and Graph RAG searching a knowledge graph of connected entities and relations](../images/types-of-rag/1785785144829-262222525.png)

*Graph RAG covered in its own dedicated module later in this category represents a genuinely different way of organizing and searching knowledge.*

### 5.2 Component interaction

- Every type of RAG still follows the core architecture and workflow covered in the previous two lessons.
- Advanced RAG and Agentic RAG and Graph RAG each get their own module later in this track.
- The next lesson compares traditional search with RAG and closes this module by comparing RAG as a whole with an older alternative.

### 5.3 Scalability considerations

More advanced types need more compute per question. A re-ranker adds a model call over 20 to 100 candidate chunks. An agentic loop may call the language model and the retriever three or four times for one answer. That can multiply both latency and cost.

### 5.4 Where it fits in production

Production systems usually start with naive RAG. They adopt advanced or agentic approaches only for the questions or domains that need them. Often a router sends simple questions down the cheap path.

---

## 6. Examples

### 6.1 Beginner example

Build a naive RAG system that answers simple factual questions such as "What is the return window?" from a small set of policy documents.

### 6.2 Intermediate example

Upgrade that same system with a re-ranking step which is an Advanced RAG technique. Retrieve the top 20 chunks then let a cross encoder pick the best 3. Measure how often the right chunk now lands in the top 3.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Research assistant products such as Gemini Deep Research and the deep research mode in ChatGPT work in an agentic way. The model plans a series of searches and reads the results and decides what to search next before writing a long cited report.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example that contrasts naive RAG with a simple agentic loop on a multi-hop question. A tiny keyword retriever stands in for vector search. In a real agentic system a language model would decide the next query. Here a simple rule plays that role so the example runs without an API key.

```python
import re

documents = [
    "The Kestrel electric scooter is made by Vayu Motors.",
    "Vayu Motors is headquartered in Pune.",
    "The Kestrel scooter has a range of 120 km on one charge.",
    "Spare parts for scooters ship within 3 days.",
]
STOP = {"the", "is", "by", "of", "a", "on", "its", "has", "in", "which", "what", "for", "that", "city"}


def words(text):
    return set(re.findall(r"[a-z0-9]+", text.lower())) - STOP


def retrieve(query, k=1, exclude=()):
    scored = [(len(words(query) & words(doc)), doc) for doc in documents if doc not in exclude]
    scored.sort(key=lambda pair: pair[0], reverse=True)
    return [doc for score, doc in scored[:k] if score > 0]


def naive_rag(question):
    return retrieve(question, k=2)


def agentic_rag(question, max_steps=3):
    context, query = [], question
    for step in range(1, max_steps + 1):
        found = retrieve(query, k=1, exclude=context)
        if not found:
            break
        context += found
        print(f"  step {step}: searched {query!r}")
        if "headquartered in" in found[0]:
            break
        maker = re.search(r"made by (\w+ \w+)", found[0])
        if maker:
            query = f"Where is {maker.group(1)} headquartered"
    return context


question = "Which city has the head office of the company that makes the Kestrel scooter?"
print("Naive RAG context:", naive_rag(question))
print("Agentic RAG:")
print("  context:", agentic_rag(question))

```

Output:

```text
Naive RAG context: ['The Kestrel electric scooter is made by Vayu Motors.', 'The Kestrel scooter has a range of 120 km on one charge.']
Agentic RAG:
  step 1: searched 'Which city has the head office of the company that makes the Kestrel scooter?'
  step 2: searched 'Where is Vayu Motors headquartered'
  context: ['The Kestrel electric scooter is made by Vayu Motors.', 'Vayu Motors is headquartered in Pune.']
```

### 7.2 Code explanation

- naive_rag retrieves once (top 2 chunks). Both chunks mention the Kestrel scooter but neither mentions Pune so the model could not answer.
- agentic_rag retrieves and then looks at what it found. It learns the maker is Vayu Motors and writes a new query about that company. The second search finds the Pune chunk.
- max_steps caps the loop. Every agentic loop needs a hard limit so a confused model cannot keep searching forever and run up cost.
- exclude stops the loop from fetching the same chunk twice.

### 7.3 Best coding practices

- Start with naive RAG and add complexity only when tests show it is needed.
- Measure accuracy gains on a fixed question set before committing to a more complex and costlier RAG type.
- Always cap the number of steps in an agentic loop and log every step.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain and LlamaIndex which support naive and advanced and agentic RAG patterns.
- LangGraph which is often used to build agentic RAG loops as explicit graphs of steps.
- Neo4j and Microsoft's open source GraphRAG library for graph RAG which is covered later in this track.

### 8.2 Frameworks

Most RAG frameworks provide a simple starting point that can be extended step by step towards advanced or agentic patterns without rewriting everything.

### 8.3 Tools

Evaluation tools such as Ragas help measure whether a more advanced RAG type improves results enough to justify its extra cost and complexity.

### 8.4 When to use each

Use naive RAG for simple direct question answering. Use advanced RAG when retrieval quality is the bottleneck. Use agentic RAG for multi-step or multi-hop questions. Use graph RAG when relationships between entities matter most.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Having multiple types available lets teams match complexity to actual need.
- Starting simple with naive RAG keeps early development fast and easy to debug.

### 9.2 Drawbacks

- Naive RAG can struggle with complex multi-part questions.
- More advanced types add cost latency and engineering complexity.

### 9.3 Trade-offs

Choosing the right type depends on what the task needs. Simple factual lookup fits naive RAG. Higher accuracy needs fit advanced RAG. Multi-step reasoning fits agentic RAG.

![What the task needs mapping to simple factual lookup for naive RAG higher accuracy needed for advanced RAG and multi-step reasoning needed for agentic RAG](../images/types-of-rag/1785785146485-504048572.png)

*This decision map is exactly the kind of thinking that should guide which type of RAG a project actually needs.*

### 9.4 Common mistakes

- Jumping straight to agentic RAG for a task naive RAG could have handled just fine.
- Sticking with naive RAG on a task that clearly needs more sophisticated multi-step retrieval.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice starts with the simplest RAG type that could plausibly work upgrading only when testing reveals a genuine need.

### 10.2 Optimization techniques

Benchmark naive RAG first then measure exactly how much each additional layer of sophistication actually improves results.

### 10.3 Performance recommendations

Match the RAG type to the specific task rather than picking one approach and applying it universally across very different use cases.

---

## 11. Real Company Usage

### 11.1 Google

Gemini Deep Research (launched in December 2024) is an agentic RAG style product. It plans many web searches and reads the results and refines its plan before writing a cited report.

### 11.2 OpenAI

ChatGPT deep research (launched in February 2025) works in a similar agentic way. The OpenAI API also offers a simpler file search tool for naive style retrieval over uploaded files.

### 11.3 Meta

The original 2020 RAG paper from Facebook AI Research (now Meta) is the basis of what is now called naive RAG. It used one retrieval step followed by generation.

### 11.4 Anthropic

In 2024 Anthropic published Contextual Retrieval which is an Advanced RAG technique. Each chunk gets a short explanation of its context before it is embedded. Anthropic reported that this cut failed retrievals by 49 percent and by 67 percent when combined with re-ranking.

### 11.5 Amazon

Amazon Bedrock Knowledge Bases offers advanced options on top of basic retrieval. Examples are re-ranking models and query decomposition that splits a complex question into simpler sub queries.

### 11.6 Microsoft

Microsoft Research introduced GraphRAG in 2024 and released it as open source. It builds a knowledge graph and community summaries from documents to answer broad questions over a whole dataset.

### 11.7 Production architecture

A typical production system uses naive RAG for most questions. A router sends only the more complex ones through advanced or agentic paths.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a naive RAG system then identify a specific weakness it has and describe which advanced type would address it.

### 12.2 Step-by-step implementation

1. Build a simple naive RAG system for a small document set.
2. Test it with a complex multi-part question and observe where it struggles.
3. Identify whether re-ranking query rewriting or agentic planning would address this specific weakness.
4. Describe how you would extend the naive system with this specific improvement.

### 12.3 Production-ready approach

A production-ready approach benchmarks naive RAG first then deliberately and incrementally introduces more advanced types only where testing shows real benefit.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is adopting an unnecessarily complex RAG type before confirming a simpler one could not have handled the task just as well.

### 13.2 Debugging techniques

If a naive RAG system struggles identify exactly which specific weakness is occurring before choosing which advanced type to adopt.

### 13.3 Monitoring

Monitor which types of questions naive RAG handles well versus poorly using this data to guide when upgrades are justified.

### 13.4 Logging

Log which RAG type handled each request helping compare their real-world performance over time.

### 13.5 Security

Agentic RAG needs extra care. A model that chooses its own searches and tools has more room to behave unexpectedly. Text inside retrieved documents can also try to steer it (prompt injection). Limit which tools it can call and cap its steps.

### 13.6 Cost optimization

Route only genuinely complex questions through costlier advanced or agentic RAG types keeping simple questions on cheaper naive RAG.

---

## 14. Summary

### 14.1 Key takeaways

- Types of RAG range from naive through advanced to agentic and graph RAG.
- Each type trades simplicity for accuracy or flexibility differently.
- Choosing the right type depends on the specific demands of the task.

### 14.2 Important points to remember

- Start simple with naive RAG and add sophistication only when genuinely needed.
- Advanced agentic and graph RAG each get their own dedicated module later in this category.
- The next lesson covers traditional search versus RAG a direct comparison to close this module.

### 14.3 Quick revision

Types of RAG range from simple naive retrieval through advanced and modular and agentic and graph approaches. Each one trades simplicity for greater accuracy or flexibility depending on what a task needs. The next lesson compares traditional search with RAG and closes this module with a direct comparison against an older approach.

