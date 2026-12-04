# Top-K Selection

*AI Engineer › RAG & Vector Search › Re-Ranking* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/top-k-selection

The previous lesson covered late interaction models the broader family ColBERT belongs to. This lesson covers top-K selection which decides how many results you keep at each stage of retrieval and how many finally reach the language model.

![Ranked results with the best K selected and passed to the generator](../images/top-k-selection/1785845043122-888366793.png)

*This is exactly what top-k selection does: it picks the best few results to actually pass along for generation.*

---

## 1. Introduction

### 1.1 What is it?

Top-K selection means keeping only the K highest scoring results from a ranked list and dropping the rest. In a RAG pipeline it usually happens twice. The first stage retriever keeps a large candidate K such as 50 or 100 for the re-ranker. The re-ranker then keeps a small final K such as 3 to 10 for the prompt. Many APIs call the final value top_n.

### 1.2 Why does it exist?

Top-K selection exists because every result passed forward costs something. Extra candidates make the re-ranker slower. Extra passages in the prompt cost input tokens and add latency. Irrelevant passages can also distract the model. Too few results on the other hand can drop the one passage that holds the answer.

### 1.3 Why should you learn it?

K is one of the cheapest settings to change and one of the most powerful. Moving K from 20 to 5 can cut prompt cost by roughly 4 times while moving it from 3 to 5 can fix answers that were missing a second needed passage. You should be able to pick both K values from data rather than copying a default.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Handing someone the three most relevant reports out of fifty available ones lets them focus and actually read what matters rather than being overwhelmed by all fifty. Top-K selection does this same filtering for a language model's input.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A RAG system passes too many retrieved documents to a language model diluting the truly relevant ones with noise and increasing cost unnecessarily. Top-K selection solves this by keeping only a carefully chosen number of the best results.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without deliberate top-K selection a RAG system either misses context by keeping too few results or wastes money and confuses the model by keeping too many. Library defaults are also very different. LangChain retrievers return 4 documents by default while LlamaIndex retrievers return 2 so the same pipeline can behave very differently depending on the framework.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Top-K selection | Keeping only the K highest scoring results from a ranked list |
| Candidate K | How many results the first stage retriever passes to the re-ranker. Often 20 to 100 |
| Final K (top_n) | How many re-ranked results go into the prompt. Often 3 to 10 |
| Score threshold | A minimum relevance score below which results are dropped even if they are inside the top K |
| Recall@K | The share of truly relevant documents that appear in the top K results |
| Context window | The maximum number of tokens a language model can read in one request |

### 3.2 Fundamental principles

Ranked results 1 through 50 go through a top-K cutoff keeping the top 5 while discarding ranks 6 through 50.

![Ranked results 1 through 50 going through a top-K cutoff keeping the top 5 and discarding ranks 6 through 50](../images/top-k-selection/1785792491186-432071935.png)

*This simple cutoff step is exactly what top-K selection accomplishes turning a long ranked list into a manageable final set.*

### 3.3 Important components

- The ranked list produced by the first stage retriever and then by the re-ranker covered throughout this module.
- Two K values: a larger candidate K before re-ranking and a smaller final K after it.
- An optional score threshold so weak results are dropped when fewer than K good results exist.
- A token budget that caps how much text the selected results may use in the prompt.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Retrieve a candidate K (for example 50) from BM25 a vector index or both.
> - Re-rank the candidates with a cross encoder or late interaction model.
> - Keep at most the final K results and drop any below the score threshold.
> - Add the survivors to the prompt in rank order until the token budget is used up.

### 4.2 Internal processing

A small K keeps results focused but may miss useful context. A large K provides more coverage but risks adding noise and increasing cost.

![Choosing K with small K being focused but possibly missing useful context and large K giving more coverage but risking noise and cost](../images/top-k-selection/1785792493632-95735534.png)

*This trade-off is exactly what needs to be balanced carefully when choosing an appropriate value of K for a given application.*

### 4.3 Data flow

Modern models accept 128K tokens or more so the context window is rarely the first limit you hit. Cost latency and answer quality usually push K down long before the window is full. The window still matters for smaller self hosted models with 8K or 32K windows and for long documents such as contracts.

![The language model context window having a limited size and top-K needing to fit within this limit](../images/top-k-selection/1785792495104-716096253.png)

*This context window constraint is one of the most practical hard limits that directly bounds how large K can reasonably be.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Too few results risk missing the answer entirely. Too many results risk diluting relevant context with noise. A well-tuned K balances coverage and focus.

![Too few results risking missing the answer entirely too many results risking diluting relevant context with noise and well-tuned K balancing coverage and focus](../images/top-k-selection/1785792496567-485618451.png)

*This balance is exactly the goal when tuning K for a specific RAG application.*

### 5.2 Component interaction

- Top-K selection works on the output of re-ranking covered earlier in this module using cross encoders bi-encoders or late interaction models.
- The selected results become the raw material for token budgeting and prompt construction in the Context Management module.
- The next lesson covers the lost in the middle problem which explains why a long list of passages can still hurt answers even when it fits in the context window.

### 5.3 Scalability considerations

The re-ranker cost grows with candidate K because it scores every candidate. Prompt cost and latency grow with final K. A cross encoder re-ranking 100 candidates on a CPU can take hundreds of milliseconds so many teams pick a candidate K of 20 to 50 and run the re-ranker on a GPU.

### 5.4 Where it fits in production

Top-K selection fits into every production RAG system as the final step before passing retrieved context to a language model.

---

## 6. Examples

### 6.1 Beginner example

The function below keeps at most K results drops anything under a score threshold and respects a token budget counted with tiktoken. Note how k=5 still returns only three results because the last two are below the 0.3 threshold.

```python
import tiktoken

enc = tiktoken.get_encoding("o200k_base")


def count_tokens(text):
    return len(enc.encode(text))


def select_top_k(reranked, k=5, min_score=0.3, max_tokens=120):
    ranked = sorted(reranked, key=lambda r: r["score"], reverse=True)
    selected, used = [], 0
    for r in ranked[:k]:
        if r["score"] < min_score:
            break
        cost = count_tokens(r["text"])
        if used + cost > max_tokens:
            continue
        selected.append(r)
        used += cost
    return selected, used


reranked = [
    {"id": "faq-12", "score": 0.91, "text": "Refunds for damaged items are credited to the original payment method within 7 working days."},
    {"id": "policy-3", "score": 0.84, "text": "To claim a refund for a damaged item upload a photo of the product and the packaging within 48 hours of delivery."},
    {"id": "faq-40", "score": 0.62, "text": "Cash on delivery orders are refunded to your bank account after you add your IFSC code and account number in the app."},
    {"id": "blog-7", "score": 0.22, "text": "Our Diwali sale has the best deals on kitchen appliances."},
    {"id": "faq-2", "score": 0.18, "text": "Store hours are 9 AM to 9 PM on all days."},
]

for k in (2, 5):
    chosen, tokens = select_top_k(reranked, k=k)
    print(f"k={k}: {[r['id'] for r in chosen]} using {tokens} tokens")

chosen, tokens = select_top_k(reranked, k=5, max_tokens=50)
print(f"k=5 with a 50 token budget: {[r['id'] for r in chosen]} using {tokens} tokens")
```

Output:

```text
k=2: ['faq-12', 'policy-3'] using 42 tokens
k=5: ['faq-12', 'policy-3', 'faq-40'] using 66 tokens
k=5 with a 50 token budget: ['faq-12', 'policy-3'] using 42 tokens
```

### 6.2 Intermediate example

To choose K from data label a few questions with their relevant documents and compute recall@K for several values. Pick the smallest K after which recall stops improving.

```python
ranked_ids = {
    "How do I get a refund for a broken mixer?": ["faq-12", "policy-3", "faq-40", "blog-7", "faq-2", "faq-9"],
    "Can I change my delivery address?": ["faq-31", "faq-7", "faq-30", "faq-2", "blog-1", "faq-8"],
    "Is COD available in Indore?": ["faq-55", "faq-40", "faq-56", "blog-4", "faq-57", "faq-21"],
}
relevant_ids = {
    "How do I get a refund for a broken mixer?": {"faq-12", "policy-3"},
    "Can I change my delivery address?": {"faq-30"},
    "Is COD available in Indore?": {"faq-56", "faq-21"},
}

for k in (1, 3, 5):
    recalls = []
    for question, ids in ranked_ids.items():
        found = len(set(ids[:k]) & relevant_ids[question])
        recalls.append(found / len(relevant_ids[question]))
    print(f"recall@{k} = {sum(recalls) / len(recalls):.2f}")
```

Output:

```text
recall@1 = 0.17
recall@3 = 0.83
recall@5 = 0.83
```

Recall jumps from 0.17 to 0.83 between K=1 and K=3 and then stays flat so K=3 is the sensible choice here. The missing faq-21 sits at rank 6 which tells you that improving the re-ranker would help more than raising K.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In its Contextual Retrieval write up Anthropic retrieved the top 150 chunks re-ranked them and passed the top 20 to the model. They reported that 20 chunks worked better than 10 or 5 on their tests. This is a useful reminder that the best final K depends on chunk size and the task so measure it rather than assuming that smaller is always better.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete two stage example. The first part uses plain Python so it runs anywhere. The second part shows where the same two K values live in LangChain.

```python
import tiktoken

enc = tiktoken.get_encoding("o200k_base")


def count_tokens(text):
    return len(enc.encode(text))


def select_top_k(reranked, k=5, min_score=0.3, max_tokens=120):
    ranked = sorted(reranked, key=lambda r: r["score"], reverse=True)
    selected, used = [], 0
    for r in ranked[:k]:
        if r["score"] < min_score:
            break
        cost = count_tokens(r["text"])
        if used + cost > max_tokens:
            continue
        selected.append(r)
        used += cost
    return selected, used


reranked = [
    {"id": "faq-12", "score": 0.91, "text": "Refunds for damaged items are credited to the original payment method within 7 working days."},
    {"id": "policy-3", "score": 0.84, "text": "To claim a refund for a damaged item upload a photo of the product and the packaging within 48 hours of delivery."},
    {"id": "faq-40", "score": 0.62, "text": "Cash on delivery orders are refunded to your bank account after you add your IFSC code and account number in the app."},
    {"id": "blog-7", "score": 0.22, "text": "Our Diwali sale has the best deals on kitchen appliances."},
    {"id": "faq-2", "score": 0.18, "text": "Store hours are 9 AM to 9 PM on all days."},
]

for k in (2, 5):
    chosen, tokens = select_top_k(reranked, k=k)
    print(f"k={k}: {[r['id'] for r in chosen]} using {tokens} tokens")

chosen, tokens = select_top_k(reranked, k=5, max_tokens=50)
print(f"k=5 with a 50 token budget: {[r['id'] for r in chosen]} using {tokens} tokens")
```

In LangChain the candidate K is set on the retriever and the final K on the re-ranker. Cohere's rerank model needs the langchain-cohere package and an API key.

```python
from langchain_classic.retrievers import ContextualCompressionRetriever
from langchain_cohere import CohereRerank


def build_retriever(vector_store):
    base = vector_store.as_retriever(search_kwargs={"k": 50})
    reranker = CohereRerank(model="rerank-v3.5", top_n=5)
    return ContextualCompressionRetriever(base_compressor=reranker, base_retriever=base)
```

### 7.2 Code explanation

- select_top_k sorts by score keeps at most k results and stops as soon as a score falls below min_score.
- count_tokens uses tiktoken so the budget is measured in real tokens. The old version compared character counts with a token limit which is a common bug.
- When a result does not fit the remaining budget it is skipped and the loop continues so a shorter result further down can still fit.
- In the LangChain version search_kwargs k is the candidate K and top_n is the final K.

### 7.3 Best coding practices

- Tune both K values on labelled evaluation questions rather than keeping a framework default.
- Measure the token budget in tokens not characters.
- Add a score threshold so that weak results are not forced into the prompt just to reach K.
- Pass results to the model in rank order and keep their ids so answers can cite sources.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain retrievers take search_kwargs={"k": ...} and default to 4 results.
- LlamaIndex uses similarity_top_k on retrievers (default 2) and top_n on re-rank postprocessors.
- Cohere Rerank and other re-rank APIs take a top_n parameter. Vector databases such as Qdrant Pinecone and Chroma take a limit or top_k on each query.

### 8.2 Frameworks

Every major RAG framework treats both K values as configuration. Keep them in config files or environment settings so you can change them without redeploying code.

### 8.3 Tools

Evaluation tools such as RAGAS and the RAG Evaluation module later in this course measure context recall and precision at different K values.

### 8.4 When to use each

Tune K specifically for each application since the ideal value depends on document length question complexity and the language model's context window.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Keeps the amount of context passed to a language model manageable and focused.
- Directly controls both language model cost and latency.

### 9.2 Drawbacks

- Too small a K risks missing important context needed to answer correctly.
- Too large a K risks diluting relevant context with less useful information.

### 9.3 Trade-offs

A larger K improves coverage but increases cost and risks noise. A smaller K reduces cost but risks missing needed context.

### 9.4 Common mistakes

- Using the same default K value across every application without testing whether it actually fits the specific use case.
- Not accounting for the language model's context window limit when choosing K.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to retrieve 20 to 100 candidates and send 3 to 20 re-ranked passages to the model with the exact values chosen from evaluation data. Smaller chunks usually allow a larger final K.

### 10.2 Optimization techniques

Shrink or summarise long passages before they enter the prompt so a larger K fits the same token budget. Remove near duplicates before the final cut so K is not wasted on repeats. Context deduplication is covered later in the Context Management module.

### 10.3 Performance recommendations

Monitor both answer quality and cost together as K changes finding the setting that best balances these two concerns.

---

## 11. Real Company Usage

### 11.1 OpenAI

The file_search tool in the OpenAI API has a max_num_results setting that caps how many chunks are added to the model's context.

### 11.2 Anthropic

Anthropic's Contextual Retrieval post describes retrieving 150 chunks re-ranking them and keeping the top 20 which is a clear published example of choosing candidate K and final K.

### 11.3 Cohere

Cohere's Rerank API takes a list of documents and a top_n parameter which is the final K returned after re-ranking.

### 11.4 Microsoft Azure AI Search

The semantic ranker in Azure AI Search re-ranks the top 50 results of the initial search which is a fixed candidate K chosen by the service.

### 11.5 LangChain

LangChain vector store retrievers default to k=4 and the ContextualCompressionRetriever pattern separates candidate K from the re-ranker's top_n.

### 11.6 LlamaIndex

LlamaIndex retrievers default to similarity_top_k=2 and its node postprocessors such as SentenceTransformerRerank take a top_n for the final cut.

### 11.7 Production architecture

A typical production RAG system carefully tunes K based on evaluation data balancing answer quality against cost and latency.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a RAG pipeline and measure how answer quality and cost change across different values of K.

### 12.2 Step-by-step implementation

1. Set up a RAG pipeline with retrieval re-ranking and a language model for generating answers.
2. Run the same test questions with K set to 3 5 10 and 20.
3. Measure answer accuracy and estimated cost at each K value.
4. Identify which K value provides the best overall balance.

### 12.3 Production-ready approach

A production-ready approach continuously monitors answer quality and cost adjusting K if either metric drifts outside acceptable bounds over time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is measuring the context budget in characters while the model limit is in tokens. Another is setting a large K with long chunks so the prompt silently gets truncated or the request fails with a context length error.

### 13.2 Debugging techniques

If answers seem to miss context check whether K is too small or whether important results are getting truncated due to context window limits.

### 13.3 Monitoring

Monitor how often the context built from top-K results approaches or exceeds the language model's context window.

### 13.4 Logging

Log the K value used alongside the final answer quality making it easier to correlate K settings with observed outcomes.

### 13.5 Security

Ensure top-K selection happens only after access control filtering never accidentally including unauthorized results.

### 13.6 Cost optimization

Tuning K down to the smallest value that still preserves answer quality is one of the most direct ways to reduce language model cost.

---

## 14. Summary

### 14.1 Key takeaways

- Top-K selection chooses how many top-ranked results to keep after re-ranking.
- It directly affects both answer quality and language model cost.
- Choosing the right K requires balancing coverage against focus and cost.

### 14.2 Important points to remember

- Tune K using real evaluation data rather than an arbitrary default.
- Count the budget in tokens and add a score threshold.
- The next lesson covers the lost in the middle problem where models overlook information placed in the middle of a long context.

### 14.3 Quick revision

Top-K selection keeps the best K results at two stages: a larger candidate K for the re-ranker and a small final K for the prompt. Choose both from recall@K and cost measurements and enforce a token budget. The next lesson covers the lost in the middle problem which shows why even a well chosen set of passages needs careful placement in the prompt.

