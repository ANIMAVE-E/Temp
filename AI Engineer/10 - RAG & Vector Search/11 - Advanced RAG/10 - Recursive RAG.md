# Recursive RAG

*AI Engineer › RAG & Vector Search › Advanced RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/recursive-rag

The previous lesson covered agentic RAG where an agent chooses tools step by step. This lesson covers recursive RAG. It applies the same retrieve then check routine to a question and then again to the smaller follow up questions that come out of it until every part is covered.

![A complex question broken into sub-questions each retrieved separately combined into one final response as in recursive RAG](../images/recursive-rag/1785845221971-854797960.png)

*This is exactly what recursive RAG does: it breaks a hard question into smaller pieces and retrieves for each one.*

---

## 1. Introduction

### 1.1 What is it?

Recursive RAG retrieves for a question and checks whether the results fully cover it. If they do not the question is refined or split into follow up questions and the same function is called on each of them. Each call can split again. The recursion stops when the results are good enough or a depth limit is reached. All the facts gathered across the tree are then used for the final answer.

The term is used in a few related ways. The RAG survey by Gao and others in 2023 uses recursive retrieval for refining queries and splitting problems based on earlier results. LlamaIndex uses recursive retrieval for following links from summary nodes down to detailed chunks. RAPTOR from Stanford builds a tree of recursive summaries over the documents. This lesson focuses on the first meaning and briefly covers the other two.

### 1.2 Why does it exist?

Broad questions such as compare our earned leave and sick leave rules match no single chunk well. One retrieval returns a little of each topic and misses the rest. Breaking the question into narrower questions makes each retrieval precise. Doing it recursively means a sub question that is still too broad gets broken down again.

### 1.3 Why should you learn it?

Question decomposition with a depth limit is a core building block of research assistants and report generators. It also explains why many open ended questions need several retrieval rounds and how to keep those rounds under control.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student writing a report on Indian monsoons starts with the broad topic. The first book is too general so she splits it into causes and impact. Impact is still too wide so she splits it again into agriculture and floods. She stops splitting a branch as soon as she finds a source that covers it well. Recursive RAG explores a question in the same tree shape.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An HR bot gets the question compare earned leave and sick leave rules. A single search returns one sick leave chunk and the answer misses the carry forward cap and the medical certificate rule. Recursive RAG splits the question into earned leave rules and sick leave rules and splits each of those again until four precise chunks are found.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A fixed number of retrieval passes is either too many for simple questions or too few for broad ones. Recursion with a coverage check spends retrieval only on the parts of the question that are still uncovered.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Recursive RAG | RAG that retrieves and checks coverage and then calls itself on refined or narrower sub questions |
| Coverage check | A test of whether the retrieved facts fully answer the current question |
| Decomposition | Splitting a question into narrower follow up questions |
| Recursion depth | How many levels of splitting have happened. A limit keeps the tree small |
| Recursive retriever | In LlamaIndex a retriever that follows links from one node to another retriever or chunk |
| RAPTOR | A 2024 method that recursively clusters and summarises chunks into a tree for retrieval |

### 3.2 Fundamental principles

Retrieve then check. If the check passes return the facts. If it fails and depth remains split the question and recurse on each part. Return the merged facts.

![Initial retrieval being evaluated for completeness refining query and retrieving again if incomplete looping back to evaluation and producing final answer if complete](../images/recursive-rag/1785794722036-585983990.png)

*This evaluate-and-refine loop is exactly what defines recursive RAG continuing until the system itself judges enough has been gathered.*

### 3.3 Important components

- A retriever used at every node of the tree.
- A coverage check. This can be a score threshold or an LLM asked whether the facts answer the question.
- A decomposer that writes follow up questions. Usually an LLM.
- A depth limit and a seen set so the same follow up question is never searched twice.
- A merge step that removes duplicate facts before generation.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Retrieve for the current question.
> - Check whether the results cover it.
> - If covered or at the depth limit return the results.
> - Otherwise write narrower follow up questions and call the same function on each one with depth plus one.
> - Merge and deduplicate the facts from all branches.
> - Generate the final answer from the merged facts and the original question.

### 4.2 Internal processing

Two controls keep recursion safe. The depth limit caps how deep the tree can grow. The coverage check stops branches early once they are answered. Together they put a hard cap on the number of retrievals. With two follow ups per node and a depth limit of 2 the tree has at most 1 + 2 + 4 = 7 nodes and so at most 7 retrievals.

![Recursion control including max depth limit preventing infinite loop and completeness check deciding when to stop](../images/recursive-rag/1785794723457-46296744.png)

*Both of these controls together are exactly what keep recursive RAG safe and bounded rather than running indefinitely.*

### 4.3 Data flow

Multi hop retrieval follows a chain where each hop depends on the previous answer. Recursive RAG grows a tree where a broad question fans out into narrower ones. The two often combine. One branch of the tree can itself be a multi hop chain. Multi-hop RAG in the next lesson focuses on the chain shape.

![Multi-hop retrieval covered earlier using fixed number of planned hops and recursive RAG being open-ended continuing until complete](../images/recursive-rag/1785794724867-663114930.png)

*This distinction is exactly what separates recursive RAG from the more structured multi-hop retrieval pattern covered in an earlier module and revisited in the next lesson.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Each level of recursion deals with narrower questions so retrieval becomes more precise. Facts flow back up the tree and are merged at the root.

![Each recursive pass refining and deepening understanding further](../images/recursive-rag/1785794726274-957986991.png)

*This progressive deepening is exactly the value recursive RAG adds for genuinely open-ended research questions.*

### 5.2 Component interaction

- Recursive RAG is one strategy an agent from the previous lesson can follow. The agent decides to split and search again.
- Decomposition reuses the query transformation ideas from the Retrieval module.
- Parent child and hierarchical chunking from the Chunking module are the data side of the LlamaIndex style recursive retrieval where summaries link down to detailed chunks.
- Multi-hop RAG in the next lesson handles questions where each step needs the answer to the previous step.

### 5.3 Scalability considerations

With two follow ups per node and a depth limit of 3 a single question can trigger up to 15 retrievals and as many LLM checks. Keep the branching factor at two or three and the depth at two or three. Run sibling branches in parallel.

### 5.4 Where it fits in production

Recursive RAG fits report writing and comparison questions and research assistants where questions are broad. It is wasteful for direct factual questions that one retrieval answers.

---

## 6. Examples

### 6.1 Beginner example

Start with the stopping rule. A branch stops when the score is high enough or the depth limit is reached. Otherwise it splits.

```python
def next_move(score, depth, max_depth=2, threshold=0.75):
    if score >= threshold:
        return "answer"
    if depth == max_depth:
        return "stop at limit"
    return "split"

print(next_move(0.9, 0), next_move(0.4, 2), next_move(0.4, 1))
```

Output:

```text
answer stop at limit split
```

### 6.2 Intermediate example

With an LLM the coverage check and the follow up questions come from one structured call. The seen set stops the model from sending the recursion round in circles. It needs an API key so run it in your own project. search must return a list of strings.

```python
from openai import OpenAI
from pydantic import BaseModel

client = OpenAI()
MODEL = "gpt-5-mini"


class Coverage(BaseModel):
    complete: bool
    follow_up_questions: list[str]


def check_coverage(question: str, facts: list[str]) -> Coverage:
    response = client.responses.parse(
        model=MODEL,
        instructions=(
            "Decide if the facts fully answer the question. "
            "If not, list up to 3 short follow up questions that would find the missing facts."
        ),
        input=f"Question: {question}\n\nFacts:\n" + "\n".join(facts),
        text_format=Coverage,
    )
    return response.output_parsed


def recursive_rag_llm(question, search, depth=0, max_depth=2, seen=None):
    seen = seen if seen is not None else set()
    seen.add(question.lower())
    facts = search(question)
    coverage = check_coverage(question, facts)
    if coverage is None or coverage.complete or depth == max_depth:
        return facts
    for follow_up in coverage.follow_up_questions[:3]:
        if follow_up.lower() not in seen:
            facts += recursive_rag_llm(follow_up, search, depth + 1, max_depth, seen)
    return list(dict.fromkeys(facts))
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Research assistants that write long reports commonly break a topic into sections and then into narrower questions per section before searching. The open source STORM project from Stanford follows this idea. It generates questions from several perspectives and researches each one before writing a Wikipedia style article.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable recursive RAG retriever. A word overlap score acts as the coverage check and a small dictionary stands in for the LLM decomposer so the example runs offline. The printed tree shows each question with its score and where it split.

```python
DOCS = [
    "Employees get 24 days of earned leave per calendar year.",
    "Unused earned leave can be carried forward up to a maximum of 30 days.",
    "Sick leave of 12 days per year cannot be carried forward.",
    "Sick leave of more than 2 days needs a medical certificate.",
]

SPLITS = {
    "compare earned leave and sick leave rules": ["earned leave rules", "sick leave rules"],
    "earned leave rules": ["earned leave days per year", "earned leave carried forward"],
    "sick leave rules": ["sick leave days per year", "sick leave medical certificate"],
}


def words(text):
    return set(text.lower().rstrip(".").split())


def search(query):
    q = words(query)
    doc = max(DOCS, key=lambda d: len(q & words(d)))
    return doc, len(q & words(doc)) / len(q)


def recursive_rag(question, depth=0, max_depth=2, threshold=0.75):
    doc, score = search(question)
    pad = "  " * depth
    if score >= threshold or depth == max_depth or question not in SPLITS:
        print(f"{pad}{question} [{score:.2f}] -> {doc}")
        return [doc]
    print(f"{pad}{question} [{score:.2f}] -> not enough, splitting")
    facts = []
    for sub_question in SPLITS[question]:
        facts += recursive_rag(sub_question, depth + 1, max_depth, threshold)
    return list(dict.fromkeys(facts))


facts = recursive_rag("compare earned leave and sick leave rules")
print()
print(len(facts), "facts gathered for the final answer")
```

Output:

```text
compare earned leave and sick leave rules [0.33] -> not enough, splitting
  earned leave rules [0.67] -> not enough, splitting
    earned leave days per year [1.00] -> Employees get 24 days of earned leave per calendar year.
    earned leave carried forward [1.00] -> Unused earned leave can be carried forward up to a maximum of 30 days.
  sick leave rules [0.67] -> not enough, splitting
    sick leave days per year [1.00] -> Sick leave of 12 days per year cannot be carried forward.
    sick leave medical certificate [1.00] -> Sick leave of more than 2 days needs a medical certificate.

4 facts gathered for the final answer
```

### 7.2 Code explanation

- search returns the best chunk and the share of question words it covers. That share is the coverage score.
- recursive_rag returns the chunk when the score reaches 0.75 or the depth limit is hit or no split is known.
- The broad question scores 0.33 so it splits into earned leave rules and sick leave rules. Each of those scores 0.67 so each splits again.
- The four leaf questions each score 1.00 and return a precise chunk. dict.fromkeys removes duplicates while keeping order.

### 7.3 Best coding practices

- Always pass depth explicitly and stop at a small max_depth.
- Keep a seen set of questions so loops cannot form.
- Limit follow ups per node to two or three.
- Use the original question in the final generation step so the answer stays on target.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LlamaIndex RecursiveRetriever and SubQuestionQueryEngine for link following and question decomposition.
- LangGraph for building the recursion as a graph with a depth counter in state and parallel branches.
- The RAPTOR reference code from its authors for recursive summary trees.

### 8.2 Frameworks

Many teams write recursion as a plain Python function because the logic is short. A framework helps once you need parallel branches and tracing and checkpointing.

### 8.3 Tools

Tracing tools such as LangSmith or Langfuse show the recursion tree with each node's query and results. Evaluation tools measure whether the extra retrievals actually raise answer completeness.

### 8.4 When to use each

Use query refinement recursion for broad or comparison questions. Use LlamaIndex style recursive retrieval when you have summaries that link to detailed chunks. Use a RAPTOR style tree when users ask both high level and detailed questions about long documents.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Covers broad questions that no single chunk answers.
- Spends retrieval only on parts of the question that are still uncovered.
- Produces a clear tree of sub questions that is easy to inspect.

### 9.2 Drawbacks

- Retrieval and LLM calls grow quickly with depth and branching.
- A weak coverage check stops too early or splits forever until the limit.
- Bad decompositions lead to off topic branches.

### 9.3 Trade-offs

Recursive RAG trades unpredictable cost for completeness on broad questions. A tight depth limit and branching factor turn the unpredictable cost into a known maximum.

### 9.4 Common mistakes

- No depth limit or seen set.
- Generating five or more follow ups per node.
- Answering only from leaf facts and losing the original question's framing.
- Using recursion for simple lookups.

---

## 10. Best Practices

### 10.1 Industry standards

Common settings are a depth limit of two or three and up to three follow ups per node with an LLM coverage check. Sibling branches run in parallel and the full tree is logged.

### 10.2 Optimization techniques

Run sibling branches concurrently. Cache search results for repeated sub questions across users. Skip the coverage check at the last allowed depth since the branch must stop there anyway.

### 10.3 Performance recommendations

Measure answer completeness and retrieval count per question at depth limits of one and two and three. Pick the smallest depth after which completeness stops improving.

---

## 11. Real Company Usage

### 11.1 Where the idea comes from

The 2023 survey Retrieval-Augmented Generation for Large Language Models by Gao and others groups retrieval into iterative and recursive and adaptive styles. RAPTOR by Sarthi and others at Stanford was published at ICLR 2024 and showed that recursive summary trees help on long document question answering.

### 11.2 Open source implementations

LlamaIndex ships a RecursiveRetriever and a SubQuestionQueryEngine. Stanford's open source STORM system researches topics by generating and answering many sub questions before writing.

### 11.3 Production architecture

A typical production design has a decomposer and a retriever and a coverage checker inside a bounded recursive function. Sibling branches run in parallel and a final synthesis step writes the answer from merged facts. Simple questions bypass the recursion through a router.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a recursive RAG assistant that answers comparison questions over a company handbook.

### 12.2 Step-by-step implementation

1. Chunk a handbook and write ten comparison questions such as compare work from home and office attendance rules.
2. Run the code in section 7 with your own retriever and a manual SPLITS dictionary first.
3. Replace the dictionary with the LLM coverage check from section 6.2.
4. Measure how many facts each question needs and how many retrievals the recursion uses at depths one and two.
5. Compare final answers with single retrieval answers.

### 12.3 Production-ready approach

A production ready version runs branches in parallel and enforces depth and branching limits and a total retrieval budget. It logs the full tree and routes simple questions around the recursion.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A classic bug is a follow up question that is the same as its parent with slightly different words. The recursion then repeats the same search until the depth limit. Normalise questions and keep a seen set.

### 13.2 Debugging techniques

Print the recursion tree with scores as the section 7 code does. Wrong answers usually trace back to one branch that stopped too early or split in the wrong direction.

### 13.3 Monitoring

Track the average tree size and the share of branches that hit the depth limit. Many branches at the limit mean the coverage check is too strict or the decomposer writes poor follow ups.

### 13.4 Logging

Log every node with its question and depth and score and retrieved ids so any final answer can be traced to its branches.

### 13.5 Security

Apply the same document permissions on every branch. Generated follow up questions must not widen access beyond what the user can see.

### 13.6 Cost optimization

Cap total retrievals per question. Use a small model for coverage checks and decomposition and keep the strong model for the final answer only.

---

## 14. Summary

### 14.1 Key takeaways

- Recursive RAG retrieves and checks coverage and then calls itself on narrower follow up questions.
- A depth limit and a seen set keep the recursion bounded.
- The term also covers link following retrievers and RAPTOR style summary trees.

### 14.2 Important points to remember

- Keep depth and branching small and run branches in parallel.
- Answer from merged facts using the original question.
- The next lesson covers multi-hop RAG where each retrieval step uses the answer of the previous step.

### 14.3 Quick revision

Recursive RAG grows a tree of narrower questions from a broad one and stops each branch when it is covered or the depth limit is reached. The next lesson covers multi-hop RAG which follows a chain of dependent questions where each hop needs the answer from the hop before it.

