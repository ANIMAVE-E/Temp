# Context Compression

*AI Engineer › RAG & Vector Search › Context Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/context-compression

The previous lesson covered query rewriting which improves what the retriever finds. This lesson covers context compression. It shrinks the retrieved content itself so that only the useful parts reach the model and more relevant information fits within a limited token budget.

![Retrieved chunks compressed or summarized to fit the budget preserving key information](../images/context-compression/1785845044648-838383628.png)

*This is exactly what context compression does: it shrinks retrieved content to fit available space while keeping what matters.*

---

## 1. Introduction

### 1.1 What is it?

Context compression shrinks retrieved content down to its most relevant parts removing unnecessary text before it gets passed to a language model.

### 1.2 Why does it exist?

Context compression exists because retrieved documents often contain irrelevant sections alongside the genuinely useful parts wasting valuable context window space.

### 1.3 Why should you learn it?

Context compression lets a RAG system fit more truly useful information within a limited context window directly improving both answer quality and cost efficiency.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Highlighting only the relevant paragraphs in a long report before handing it to a busy colleague saves them time and helps them focus on what matters. Context compression does this same highlighting and trimming automatically.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A retrieved document contains one relevant paragraph buried among several unrelated ones wasting context window space on content that does not help answer the question. Context compression solves this by keeping only the relevant portion.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without context compression a RAG system wastes context window space and money on irrelevant text. The useful sentence can also get lost among unrelated ones. Context window optimization in the previous module showed why every token counts. Compression applies that idea to retrieved documents.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Context compression | Shrinking retrieved content to its most relevant useful parts |
| Token budget | The maximum number of tokens you allow for retrieved context in one prompt |
| Extractive compression | Keeping only the most relevant original sentences or passages word for word |
| Abstractive compression | Summarising content into new shorter text rather than extracting original sentences |
| Filtering | Dropping whole chunks that score below a relevance threshold |
| Compression ratio | Original tokens divided by compressed tokens. 100 to 36 is about 2.8 times |

### 3.2 Fundamental principles

A long retrieved document gets its relevant sentences extracted producing a compressed focused context rather than the entire original document.

![A long retrieved document extracting only relevant sentences producing compressed focused context](../images/context-compression/1785792578687-432871435.png)

*This extraction of only the relevant parts is exactly what makes context compression such an efficient way to use limited context window space.*

### 3.3 Important components

- The original retrieved document often longer than what is truly needed to answer a question.
- A compression method such as extraction summarization or filtering.
- The compressed context passed forward to the language model instead of the original full document.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take a retrieved document that may contain both relevant and irrelevant content.
> - Apply a compression method to identify and keep only the relevant parts.
> - Produce a shorter focused version of the document.
> - Pass this compressed version forward instead of the full original document.

### 4.2 Internal processing

Common compression methods include extractive compression keeping only relevant sentences and abstractive compression summarising content into new text. Filtering removes clearly irrelevant passages. Extractive methods keep the original wording so quotes and citations stay valid. Abstractive methods compress more but can introduce errors because the model writes new text. Scoring can be cheap (TF IDF or embedding similarity per sentence) or expensive (an LLM reading every chunk). There are also token level compressors such as Microsoft's LLMLingua which use a small language model to drop low information tokens.

![Compression methods including extractive keeping only relevant sentences abstractive summarizing content into new text and filtering removing clearly irrelevant passages](../images/context-compression/1785792580147-808922440.png)

*Each of these methods offers a different way to shrink content and the right choice depends on the specific application's needs.*

### 4.3 Data flow

Uncompressed context means fewer documents fit within the token budget. Compressed context means more documents can fit within that same budget.

![Uncompressed context resulting in fewer documents fitting in token budget and compressed context resulting in more documents fitting in the same budget](../images/context-compression/1785792581706-186963505.png)

*This budget efficiency is exactly the practical benefit that makes context compression worth the added processing step.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Aggressive compression risks losing important details. Careful compression preserves key details while still saving meaningful space.

![Aggressive compression risking losing important details and careful compression preserving key details while saving space](../images/context-compression/1785792583220-309397422.png)

*This balance is exactly what needs careful tuning when applying context compression in a real system.*

### 5.2 Component interaction

- Context compression runs after retrieval and before the answer prompt so it benefits from the better retrieval that query rewriting gives.
- Extractive compression keeps original sentences so citation prompting and grounding checks from earlier in this module still work.
- The next lesson covers multi document prompting which arranges several compressed sources in one prompt.

### 5.3 Scalability considerations

Cheap scorers such as TF IDF or embedding similarity add only milliseconds per document. LLM based extraction adds one model call per retrieved chunk which can cost more than it saves. Run those calls in parallel and use a small model or the latency adds up quickly.

### 5.4 Where it fits in production

Context compression fits well into production RAG systems working with longer documents where retrieved passages often contain a mix of relevant and irrelevant content.

---

## 6. Examples

### 6.1 Beginner example

Take one retrieved paragraph and keep only the sentences that mention the question's key terms. Count tokens before and after. Section 7 does exactly this with TF IDF scoring and tiktoken.

### 6.2 Intermediate example

Use a language model as the extractor. It understands meaning so it catches sentences that share no words with the question. The prompt asks for word for word copies so the output stays extractive. The code uses the Responses API from the current OpenAI Python SDK and needs an API key.

```python
from openai import OpenAI

client = OpenAI()

EXTRACT_INSTRUCTIONS = """Copy word for word every sentence from the document that helps answer the question.
Do not rewrite or summarise and do not add anything.
If no sentence helps reply exactly: NO_RELEVANT_TEXT"""


def llm_compress(question, document, model="gpt-4.1-mini"):
    response = client.responses.create(
        model=model,
        instructions=EXTRACT_INSTRUCTIONS,
        input=f"<question>{question}</question>\n<document>\n{document}\n</document>",
        temperature=0,
    )
    text = response.output_text.strip()
    return "" if text == "NO_RELEVANT_TEXT" else text


def compress_all(question, documents):
    kept = [llm_compress(question, doc) for doc in documents]
    return [text for text in kept if text]
```

The NO_RELEVANT_TEXT reply lets the pipeline drop whole chunks that do not help. LangChain's LLMChainExtractor works the same way. Because every chunk needs its own call use a small model and run the calls in parallel.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> RAG systems over long documents such as legal contracts or technical manuals commonly use context compression. They keep only the relevant clauses or steps from each retrieved section. More distinct documents then fit within the token budget and the model is not distracted by boilerplate.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable example of extractive context compression. It scores each sentence against the question with TF IDF and counts tokens with tiktoken. No API key is needed.

```python
import re

import tiktoken
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

encoding = tiktoken.get_encoding("cl100k_base")

DOCUMENT = """Our returns team works from Monday to Saturday.
Items damaged in transit can be returned within 7 days of delivery for a full refund.
Please share photos of the damaged item and the outer box when you raise the request.
We also run a festive sale every October with discounts on electronics.
Gift wrapping is available for Rs 49 per item.
Refunds for damaged items are sent to the original payment method within 5 business days.
Our head office is in Pune and was opened in 2015."""


def tokens(text):
    return len(encoding.encode(text))


def compress(query, document, keep=3, min_score=0.1):
    sentences = [s.strip() for s in re.split(r"(?<=[.!?])\s+", document) if s.strip()]
    vectorizer = TfidfVectorizer(stop_words="english").fit(sentences + [query])
    scores = cosine_similarity(vectorizer.transform([query]), vectorizer.transform(sentences))[0]
    best = sorted(range(len(sentences)), key=lambda i: scores[i], reverse=True)[:keep]
    kept = [sentences[i] for i in sorted(best) if scores[i] >= min_score]
    return " ".join(kept)


if __name__ == "__main__":
    query = "What is the refund policy for damaged items?"
    compressed = compress(query, DOCUMENT)
    print(compressed)
    print(f"\nTokens: {tokens(DOCUMENT)} -> {tokens(compressed)}")
```

Output:

```text
Items damaged in transit can be returned within 7 days of delivery for a full refund. Refunds for damaged items are sent to the original payment method within 5 business days.

Tokens: 100 -> 36
```

### 7.2 Code explanation

- compress splits the document into sentences and scores each one against the question with TF IDF cosine similarity.
- It keeps at most three sentences and drops any below 0.1. Kept sentences stay in their original order so the text still reads naturally.
- The document shrinks from 100 to 36 tokens and keeps both facts needed for the answer: 7 days to return and 5 business days to refund.
- The photos sentence scored 0.09 and was dropped because TF IDF treats item and items as different words. An embedding filter or LLM extractor would probably keep it. This is the main risk of aggressive compression.

### 7.3 Best coding practices

- Test compression on real questions and confirm it does not remove information needed for correct answers.
- Prefer extractive compression when exact wording matters such as policies and legal text and when you need citations.
- Measure tokens with the same tokenizer family as your model rather than counting words.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain provides ContextualCompressionRetriever with compressors such as LLMChainExtractor and EmbeddingsFilter. In LangChain 1.x these live in the langchain_classic package.
- LlamaIndex offers node postprocessors such as SimilarityPostprocessor and SentenceEmbeddingOptimizer and an integration for LongLLMLingua.

### 8.2 Frameworks

Microsoft's open source LLMLingua and LongLLMLingua compress prompts at the token level using a small language model. They report large compression ratios with small quality loss on their benchmarks.

### 8.3 Tools

RAG evaluation tools such as Ragas can measure faithfulness and answer correctness with and without compression. Use them to tune the threshold or the number of sentences kept.

### 8.4 When to use each

Use context compression when retrieved documents tend to be long and only partially relevant to typical queries.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Fits more genuinely useful content within a limited context window.
- Can reduce language model cost by shrinking the total amount of text processed.

### 9.2 Drawbacks

- Aggressive compression risks accidentally removing information needed to answer correctly.
- Adds an extra processing step introducing some additional latency.

### 9.3 Trade-offs

More aggressive compression saves more space but risks losing important details. Conservative compression preserves more detail but saves less space.

### 9.4 Common mistakes

- Compressing too aggressively without testing the impact on final answer accuracy.
- Applying compression uniformly even to short documents that do not actually need it.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice tests compression carefully against real evaluation questions before deploying it broadly in production.

### 10.2 Optimization techniques

Apply compression selectively mainly for longer documents where irrelevant content is more likely to waste context window space.

### 10.3 Performance recommendations

Balance compression aggressiveness against answer quality tuning it based on measured evaluation results.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini models offer very long context windows and context caching. Input tokens are still billed and add latency so sending only relevant content keeps cost down even with a large window.

### 11.2 OpenAI

OpenAI's file search tool retrieves and ranks chunks with a configurable maximum number of results so only the best matching text reaches the model.

### 11.3 LangChain

LangChain's contextual compression retriever wraps any retriever and compresses or filters each returned document before it reaches the prompt.

### 11.4 LlamaIndex

LlamaIndex node postprocessors filter retrieved nodes by similarity and can trim sentences inside each node before synthesis.

### 11.5 Amazon

Amazon Bedrock Knowledge Bases lets you set how many retrieved results are passed to the model and supports reranking so less relevant chunks are dropped.

### 11.6 Microsoft

Microsoft Research published LLMLingua and LongLLMLingua as open source prompt compression methods for long contexts and RAG.

### 11.7 Production architecture

A typical production RAG system working with long documents applies context compression to fit more genuinely useful content within the language model's context window.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a context compression pipeline and measure how much it reduces content length while preserving answer accuracy.

### 12.2 Step-by-step implementation

1. Collect a set of longer documents with a mix of relevant and irrelevant content for various test queries.
2. Implement a compression function using a language model to extract relevant sentences.
3. Measure how much shorter the compressed content is compared to the original.
4. Compare answer accuracy using compressed versus uncompressed context.

### 12.3 Production-ready approach

A production-ready approach applies compression selectively based on document length and continuously validates it against real evaluation data.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is compressing too aggressively accidentally removing a key detail needed to answer a question correctly.

### 13.2 Debugging techniques

If answer quality drops after enabling compression compare compressed versus original content for the specific failing cases.

### 13.3 Monitoring

Monitor both content length reduction and answer accuracy together watching for cases where compression hurts quality.

### 13.4 Logging

Log both the original and compressed content for a sample of queries making it easier to audit compression quality.

### 13.5 Security

Compression must run after access control filtering. An LLM based compressor should only see chunks the user is allowed to read so its output cannot leak restricted text.

### 13.6 Cost optimization

Context compression directly reduces the amount of text processed by a language model lowering cost for every query it applies to.

---

## 14. Summary

### 14.1 Key takeaways

- Context compression shrinks retrieved content to its most relevant useful parts.
- Common methods include extractive compression abstractive summarization and filtering.
- It improves context window efficiency but risks losing important details if applied too aggressively.

### 14.2 Important points to remember

- Test compression carefully against real evaluation questions before deploying it broadly.
- Apply compression selectively mainly for longer documents.
- The next lesson covers multi document prompting arranging several sources in one prompt.

### 14.3 Quick revision

Context compression shrinks retrieved content to its most relevant parts. It fits more useful information within a limited token budget but needs careful tuning so important details are not lost. The next lesson covers multi document prompting which shows how to arrange several retrieved sources in one prompt.

