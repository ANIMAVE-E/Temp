# Lost-in-the-Middle Problem

*AI Engineer › RAG & Vector Search › Re-Ranking* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/lost-in-the-middle-problem

The previous lesson covered top-K selection which decides how many re-ranked results reach the language model. This final lesson of the Re-Ranking module covers the lost in the middle problem a well documented weakness in how language models use long context. It explains why the order of those K results matters as much as which ones you pick.

![Information at the start and end well attended while information in the middle is often overlooked](../images/lost-in-the-middle-problem/1785845046161-576617438.png)

*This is exactly the lost in the middle problem: models tend to pay less attention to information placed in the middle of a long context.*

---

## 1. Introduction

### 1.1 What is it?

The lost in the middle problem is the finding that language models use information at the start or end of a long input much better than information placed in the middle. The name comes from the 2023 paper Lost in the Middle: How Language Models Use Long Contexts by Nelson Liu and colleagues from Stanford and UC Berkeley.

### 1.2 Why does it exist?

The exact causes are still being studied. Likely factors include how models are trained (instructions and answers often sit near the start or end of training examples) and how attention and positional encodings such as RoPE behave over long distances. The practical point is that a model can have the right passage in its context and still fail to use it.

### 1.3 Why should you learn it?

In RAG you control the order of passages in the prompt. Knowing about this effect turns ordering from an afterthought into a cheap and measurable lever for answer quality.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a long WhatsApp forward with fifteen points. Most people remember the first point and the last one but the seventh point is often forgotten. Language models show a strikingly similar primacy and recency pattern on long inputs.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A RAG system retrieves the correct answer but it happens to land in the middle of a long context passed to the language model and the model fails to use it. The lost in the middle problem explains exactly why this happens.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without understanding this problem teams might blame retrieval or re-ranking for failures that are actually caused by simple context placement within an otherwise correct set of results.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Lost in the middle | The tendency of language models to underuse information placed in the middle of a long context |
| Positional bias | A model's tendency to weigh some positions in its input more heavily than others |
| Primacy and recency | Better use of information at the very start (primacy) and very end (recency) of the input |
| Needle in a haystack test | A test that hides one fact at different depths of a long filler text and asks the model to find it |
| Context reordering | Rearranging retrieved results so the most relevant ones sit at the start and end |

### 3.2 Fundamental principles

Plotting accuracy against the position of the relevant document gives a U-shaped curve. Accuracy is highest when the document is first or last and lowest when it sits in the middle.

![Position in context with start receiving high attention middle receiving low attention and end receiving high attention](../images/lost-in-the-middle-problem/1785792669329-29005015.png)

*This U-shaped attention pattern is exactly the well-documented behavior that gives the lost in the middle problem its name.*

### 3.3 Important components

- The retrieved context assembled from top-K results covered earlier in this module.
- The position of key information within this assembled context.
- The language model's underlying attention behavior that is not evenly distributed across its input.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Assemble retrieved context from the top-K results after re-ranking.
> - Recognize that content placed in the middle of this assembled context is at higher risk of being underused by the model.
> - Reorder results placing the most important content near the start or end of the context.
> - Pass this reordered context to the language model for a better chance of using key information correctly.

### 4.2 Internal processing

In the original paper GPT-3.5-Turbo answered questions using 20 retrieved Wikipedia documents of which exactly one held the answer. When that document was in the middle accuracy dropped by more than 20 percentage points compared with putting it first. In that setting it was even lower than answering with no documents at all.

![A key fact placed in the middle often being missed by the model and a key fact placed at the start or end usually being caught](../images/lost-in-the-middle-problem/1785792670910-374557068.png)

*This placement effect is exactly why simply reordering already-retrieved results can meaningfully improve answer accuracy.*

### 4.3 Data flow

Ranked results get reordered so rank 1 goes first rank 2 goes last rank 3 goes second and so on. The weakest results end up in the middle where the model pays the least attention.

![Ranked results by relevance being reordered so most relevant content is at start and end producing reordered context less likely to be missed](../images/lost-in-the-middle-problem/1785792672432-589720941.png)

*This simple reordering strategy is one of the most practical low-cost mitigations for the lost in the middle problem.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The effect is mild with short contexts and grows with longer ones. This is one more reason to keep the final K small as covered in the previous lesson and to remove duplicates and irrelevant text as covered in the next module.

![Short context having the problem be less severe and long context having the problem be more severe](../images/lost-in-the-middle-problem/1785792673935-642730526.png)

*This scaling relationship connects directly back to why keeping context concise through top-K selection and compression matters beyond just cost savings.*

### 5.2 Component interaction

- The lost in the middle problem is a strong reason for the top-K selection covered in the previous lesson because a shorter context gives the middle less room to hide facts.
- Re-ranking quality matters here too. A good re-ranker makes sure the passages placed at the start and end really are the most relevant.
- This lesson closes the Re-Ranking module. The next module covers context management starting with token budgeting and later context ordering in more depth.

### 5.3 Scalability considerations

Newer models trained on long contexts do much better on simple needle in a haystack tests than the 2023 models did. Harder benchmarks such as RULER and Chroma's 2025 Context Rot report still show accuracy falling as input length grows especially when the task needs reasoning over several facts. Do not assume a 1 million token window means every token is used equally well.

### 5.4 Where it fits in production

Every production RAG system should decide its context order on purpose. The usual pattern is re-rank then keep the top K then reorder so the strongest passages sit at both ends then put the question after the context.

---

## 6. Examples

### 6.1 Beginner example

The script below builds the classic position test. It hides one key fact among 40 filler documents at the start the middle or the end and prints where the fact sits in tokens.

```python
import tiktoken

enc = tiktoken.get_encoding("o200k_base")

fillers = [f"Branch {i} of Sharma Bank is open from 10 AM to 4 PM on weekdays." for i in range(1, 41)]
key_fact = "The locker rent at the Jayanagar branch is 2,400 rupees per year."
question = "What is the yearly locker rent at the Jayanagar branch?"


def build_context(position):
    docs = list(fillers)
    index = {"start": 0, "middle": len(docs) // 2, "end": len(docs)}[position]
    docs.insert(index, key_fact)
    return "\n".join(docs), index


for position in ("start", "middle", "end"):
    context, index = build_context(position)
    tokens_before = len(enc.encode(context.split(key_fact)[0]))
    total = len(enc.encode(context))
    print(f"{position:6s} fact is document {index + 1} of 41 and starts at token {tokens_before} of {total}")
```

Output:

```text
start  fact is document 1 of 41 and starts at token 0 of 779
middle fact is document 21 of 41 and starts at token 380 of 779
end    fact is document 41 of 41 and starts at token 760 of 779
```

To test a real model add the loop below after the code above. It needs the openai package and an OPENAI_API_KEY and it calls a paid model so results will vary by model. Run each position several times and with longer filler for a clearer signal.

```python
from openai import OpenAI

client = OpenAI()

for position in ("start", "middle", "end"):
    context, _ = build_context(position)
    response = client.responses.create(
        model="gpt-5-mini",
        input=f"Answer using only these documents.\n\n{context}\n\nQuestion: {question}",
    )
    print(position, "2,400" in response.output_text)
```

### 6.2 Intermediate example

Take 50 real questions from your logs. For each one put the re-ranked top 10 into the prompt in plain rank order and then in reordered form. Score both versions with the same grader and compare accuracy. If the difference is small for your model keep the simpler order.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> LangChain ships a LongContextReorder document transformer and LlamaIndex ships a LongContextReorder node postprocessor. Both implement the reordering shown in this lesson and were added because of the lost in the middle paper.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the reordering itself. Results at even positions in the ranked list fill the front in order. Results at odd positions fill the back in reverse. So the two best results end up first and last.

```python
def reorder_for_attention(ranked_results):
    front, back = [], []
    for i, result in enumerate(ranked_results):
        if i % 2 == 0:
            front.append(result)
        else:
            back.insert(0, result)
    return front + back


ranked = ["rank 1", "rank 2", "rank 3", "rank 4", "rank 5", "rank 6", "rank 7"]
print(reorder_for_attention(ranked))
```

Output:

```text
['rank 1', 'rank 3', 'rank 5', 'rank 7', 'rank 6', 'rank 4', 'rank 2']
```

Rank 1 is first rank 2 is last and the weakest result rank 7 sits exactly in the middle. The same result with LangChain uses LongContextReorder. Note that langchain-community is being wound down so check whether a newer package hosts this class before you depend on it.

```python
from langchain_community.document_transformers import LongContextReorder
from langchain_core.documents import Document

ranked = [Document(page_content=f"rank {i}") for i in range(1, 8)]
reordered = LongContextReorder().transform_documents(ranked)
print([d.page_content for d in reordered])
```

### 7.2 Code explanation

- The input must already be sorted from most to least relevant. Re-rank first and reorder second.
- Even positions (rank 1 3 5 7) go to the front in order and odd positions (rank 2 4 6) go to the back in reverse.
- The best result is first and the second best is last which are the two positions models use most reliably.
- A simpler alternative many teams use is plain rank order with the best result first and the question placed after all the context.

### 7.3 Best coding practices

- Test reordering on your own model and data because the size of the effect varies between models.
- Keep the final K small so there is less middle for facts to get lost in.
- Put the question or instructions after the context as well as before it when the context is long.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain LongContextReorder in langchain_community.document_transformers.
- LlamaIndex LongContextReorder in llama_index.core.postprocessor.

### 8.2 Frameworks

Both frameworks let you add reordering as one step after the re-ranker so it does not change how retrieval or re-ranking work.

### 8.3 Tools

Needle in a haystack scripts RULER and your own position tests measure how strongly a given model suffers from the effect. RAG evaluation tools covered later in the course measure whether reordering improves real answers.

### 8.4 When to use each

Apply lost in the middle mitigations whenever passing more than a small handful of documents to a language model especially as context length grows.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Understanding this problem directly improves how context gets structured and ordered.
- Simple reordering mitigations are low-cost and easy to implement.

### 9.2 Drawbacks

- The exact severity of the problem can vary between different language models.
- Reordering alone cannot fully compensate for an excessively long or poorly filtered context.

### 9.3 Trade-offs

Mitigating this problem through reordering is nearly free in terms of added cost though it works best combined with keeping context reasonably short in the first place.

### 9.4 Common mistakes

- Assuming retrieval or re-ranking failed when the actual issue was simply context placement.
- Passing an unnecessarily long poorly ordered context without considering this well-documented model limitation.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to put the strongest passage first keep the final context short and place the user question after the retrieved context.

### 10.2 Optimization techniques

Combine reordering with a small final K and with removing duplicate or irrelevant passages. Each one shortens or sharpens the context so the middle matters less.

### 10.3 Performance recommendations

Test different context orderings empirically against real evaluation questions since the ideal strategy can vary by model and task.

---

## 11. Real Company Usage

### 11.1 Stanford and UC Berkeley

The original Lost in the Middle paper by Nelson Liu and colleagues was published in 2023 and later in the TACL journal. It tested multi document question answering and a synthetic key value retrieval task.

### 11.2 LangChain

LangChain added LongContextReorder which reorders documents so the most relevant ones are at the start and end and the least relevant in the middle.

### 11.3 LlamaIndex

LlamaIndex provides a LongContextReorder node postprocessor that applies the same idea inside its query engines.

### 11.4 Anthropic

Anthropic's prompting guidance for long documents recommends putting long documents near the top of the prompt and the query at the end and reports that this improves response quality.

### 11.5 NVIDIA

NVIDIA researchers released RULER a benchmark that goes beyond simple needle tests and shows that many models perform worse than their advertised context length suggests.

### 11.6 Chroma

Chroma's 2025 Context Rot report tested many recent models and found that performance becomes less reliable as input length grows even on simple tasks.

### 11.7 Production architecture

A typical production RAG system accounts for the lost in the middle problem by carefully ordering context placing the most important content near the start or end.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Test how a language model's answer accuracy changes based on where a key fact is placed within a long context.

### 12.2 Step-by-step implementation

1. Create a long context containing one key fact needed to answer a specific question.
2. Test the model's accuracy with the key fact placed at the start middle and end of the context.
3. Compare accuracy across these three positions.
4. Implement a reordering strategy and measure whether it improves accuracy for typical retrieved result sets.

### 12.3 Production-ready approach

A production-ready approach applies context reordering as a standard step combined with keeping overall context length as short as reasonably possible.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is assuming a wrong answer means retrieval failed without checking whether the correct information was simply lost in the middle of a long context.

### 13.2 Debugging techniques

If a RAG system misses information that was clearly retrieved check where that information landed within the final assembled context.

### 13.3 Monitoring

Monitor answer accuracy against context length watching for a pattern where longer contexts correlate with more missed information.

### 13.4 Logging

Log the final context order passed to the language model making it easier to debug cases where key information gets missed.

### 13.5 Security

Ensure context reordering does not interfere with any access control or filtering already applied earlier in the pipeline.

### 13.6 Cost optimization

Keeping context short through top-K selection and through the deduplication and filtering covered in the next module cuts both token cost and the severity of the lost in the middle problem.

---

## 14. Summary

### 14.1 Key takeaways

- Language models tend to pay less attention to content placed in the middle of long context.
- Reordering context placing important content at the start or end helps mitigate this effect.
- This closes out the re-ranking module covering why re-ranking exists through this final context placement effect.

### 14.2 Important points to remember

- Put the strongest passage first and the second strongest last.
- Combine reordering with a small final K and clean deduplicated context.
- The next module covers context management starting with token budgeting.

### 14.3 Quick revision

The lost in the middle problem describes how language models underuse content placed in the middle of a long context. Reordering so the best passages sit at the start and end and keeping the context short are cheap fixes. This completes the Re-Ranking module. The next module covers context management starting with token budgeting.

