# Context Compression

*AI Engineer › AI Agent Development › Agentic RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-context-compression

Retrieved documents run to many pages. A land record has a paragraph of office wording before the one line that matters. A court order has pages of names and dates around a single sentence about a stay. Sending everything makes the prompt costly and slow. Worse the model can miss a key line buried in the middle. **Context compression** shrinks the selected documents to the parts that matter for the question before they reach the model. Done well it cuts words and keeps every fact the answer needs. Done badly it cuts the one sentence that changes the answer.

![Context compression. Selected documents are split into sentences. Sentences that match the question or carry conditions are kept while office wording and unrelated lines are dropped. A short context with source names goes to the model](../images/aad-context-compression/overview.png)

*Only sentences that answer the question or limit the answer survive. Each keeps the name of its source.*

This lesson compares the ways to compress and shows which content to protect. You will also learn how to check that compression did not change the answer. A Python example then compresses three property documents three ways and counts which key facts survive.

---

## 1. Understanding Context Compression

These words describe the methods and the risks.

- **Context compression:** Making retrieved text shorter before it goes into the prompt.
- **Extractive compression:** Keeping some sentences as they are and dropping the rest.
- **Abstractive compression:** Writing a shorter version in new words such as a summary.
- **Question aware:** Choosing what to keep based on the question being asked.
- **Boilerplate:** Standard wording that appears in every document and answers nothing.
- **Lost in the middle:** The tendency of models to use text in the middle of a long prompt less reliably than text at the start or end. It was shown in the 2023 paper Lost in the Middle by Liu and others.
- **Protected content:** Numbers and dates and conditions that must survive any compression.

> 💡 **Think of It Like This**
> 
> Think of a junior clerk at a lawyer's chamber near the Mathura courts. A forty page order arrives the evening before a hearing. The senior lawyer has no time to read it all.
> 
> The clerk does not write a general summary of what the order is about. He marks the lines about the stay and the next date and the conditions on both parties. He notes the page number next to each line.
> 
> **Marking lines is extractive and question aware compression. The page numbers are source names. A general summary is the risky way that can leave out the stay.**

---

## 2. A Real Story: The Advance That Got Stuck

Plots near Mathura and Vrindavan draw buyers from Delhi and Noida. Land records and court orders decide whether a plot can be sold.

### 2.1 The Setup

A property consultancy in Mathura answered buyers' questions from revenue records and circle rate lists and court orders. Consultant Anil Chaturvedi asked developer Priya Agarwal for an assistant. At first Priya sent the full text of every retrieved document to the model.

### 2.2 What Went Wrong

Full documents made prompts long and replies slow. The monthly model bill climbed fast. To cut costs Priya added a step that summarised each document in one line before the model saw it.

A buyer from Noida asked whether the plot on Khasra 214 could be sold now and what the circle rate was. The summary of the court order said a hearing was held on 3 March. It said nothing about the stay on any sale until 22 May. The summary of the rate list said rates are revised every year. So the assistant said the plot looked clear and that the rate was in the yearly list. On that basis the buyer paid a token advance of Rs 2 lakh. A week later the stay came to light and the advance was stuck for months.

![Three methods compared. No compression used 136 words and kept every fact but was slow and costly. A generic summary used 38 words and lost the stay and the rate. Question aware compression used 56 words and kept all 3 key facts](../images/aad-context-compression/three-methods.png)

*Fewer words is not the goal. Keeping every needed fact in fewer words is.*

### 2.3 Compressing Around the Question

Priya replaced the summary with compression that looks at the question.

> 💡 **Step by Step**
> 
> - Each selected document is split into sentences.
> - A sentence is kept when it shares at least two important words with the question.
> - A sentence with a condition word such as only or until or stayed is kept when it shares even one word.
> - Office wording that appears in every record is dropped.
> - Each kept sentence carries the name of its document so the answer can cite it.

---

## 3. Ways to Compress

Each method trades length against the risk of losing something.

| Method | How It Works | Risk |
|---|---|---|
| Drop boilerplate | Remove standard wording found in every document | Low |
| Question aware extraction | Keep sentences that match the question or carry conditions | Low if conditions are protected |
| Question focused summary | A model rewrites each document around the question | Medium because rewriting can drop or change facts |
| Generic summary | A short summary of each document with no question in mind | High because the needed line may not be the main point |

Extraction keeps the original words so facts cannot be misquoted. Summaries save more space but can turn until 22 May into a hearing was held. Many teams extract first and summarise only very long documents.

Ready made compressors exist and are worth testing against your own key fact checks. LangChain has a `ContextualCompressionRetriever` that wraps any retriever with a compressor such as `LLMChainExtractor` which asks a model to pull out the relevant lines or `EmbeddingsFilter` which drops chunks whose embedding is far from the question. In LangChain 1.x these classes live in the `langchain_classic` package. Microsoft's LLMLingua family works at a finer level and drops low value tokens instead of whole sentences. Whatever you pick the rule from section 4 still applies. Conditions and numbers must survive.

---

## 4. What Must Never Be Dropped

Some kinds of text change the answer even when they look small. Compression must protect them.

![Five kinds of content never to compress away. Numbers and amounts. Dates. Conditions like only and until. Negations like not and never. Names and IDs](../images/aad-context-compression/protect.png)

*Small words like only and not can flip an answer. Protect them on purpose.*

- **Numbers and amounts:** Rs 18,000 per square metre is the answer to a rate question.
- **Dates:** 22 May decides whether a sale is possible now.
- **Conditions:** Allowed only after the stay is lifted is the opposite of allowed.
- **Negations:** Not allowed and never allowed must keep their not and never.
- **Names and IDs:** Khasra 214 must not become a plot.

> **Golden Rule**
> 
> Protect conditions and negations in every compression step. A sentence with only or until or not is often the most important line in the document.

---

## 5. Checking Compression

Compression is a change to what the model sees. Test it like any other change.

- **Key fact checks:** For a test set of questions list the facts each answer needs. Check that they survive compression.
- **Keep source names:** Every kept sentence names its document so answers can cite it and reviewers can check it.
- **Fall back when unsure:** If too little survives send the full document for that question.
- **Measure answers and not only words:** Fewer words is useful only if answer quality holds.

---

## 6. Compress Property Documents in Python

This example compresses three documents for one buyer's question in three ways. First no compression and then a generic one line summary. Last comes question aware extraction that protects condition words. It reports the words kept and which key facts survived.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import re

STOP = {"the", "a", "is", "can", "be", "on", "in", "of", "and", "what", "now", "for", "to", "this", "any", "are", "was", "by", "at", "or"}
CONDITIONS = {"only", "until", "unless", "except", "stayed", "stay"}

DOCS = {
    "revenue-record": ("This record is issued by the tehsil office for information only. Khasra 214 measures 0.4 hectare in "
                       "village Jait. The owner is Mohan Lal. The land is recorded as residential. Sale is allowed only after "
                       "the stay order dated 3 March 2026 is lifted. Copies of this record can be obtained on payment of the fee."),
    "circle-rates": ("Circle rates are revised every year by the district office. For residential land in village Jait the "
                     "circle rate is Rs 18,000 per square metre. Commercial land rates are higher. Rates for farm land are "
                     "listed in a separate table."),
    "court-order": ("The hearing on Khasra 214 was held on 3 March 2026 in the civil court at Mathura. The court stayed any "
                    "sale of the plot until the next hearing on 22 May 2026. Both parties were present through their lawyers."),
}
QUESTION = "Can the plot on Khasra 214 in Jait be sold now and what is the circle rate?"
KEY_FACTS = {"stay on sale": "stay", "circle rate": "Rs 18,000", "next hearing": "22 May"}


def words(text):
    return {w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP}


def sentences(text):
    return re.split(r"(?<=\.)\s+", text)


def no_compression(question):
    return [(name, t) for name, t in DOCS.items()]


def generic_summary(question):
    return [(name, sentences(t)[0]) for name, t in DOCS.items()]


def query_aware(question):
    q = words(question)
    kept = []
    for name, t in DOCS.items():
        for s in sentences(t):
            overlap = len(q & words(s))
            has_condition = bool(CONDITIONS & words(s))
            if overlap >= 2 or (overlap >= 1 and has_condition):
                kept.append((name, s))
    return kept


full_words = sum(len(t.split()) for _, t in no_compression(QUESTION))
print(f"Q: {QUESTION}")
print()
for name, fn in [("no compression", no_compression), ("generic summary", generic_summary), ("query aware", query_aware)]:
    parts = fn(QUESTION)
    text = " ".join(s for _, s in parts)
    n = len(text.split())
    kept = [k for k, fact in KEY_FACTS.items() if fact.lower() in text.lower()]
    lost = [k for k in KEY_FACTS if k not in kept]
    print(f"== {name}: {n} words ({n / full_words:.0%} of the original)")
    print(f"   keeps {', '.join(kept) or 'none'}")
    print(f"   loses {', '.join(lost) or 'none'}")
    if name == "query aware":
        for source, s in parts:
            print(f"     - [{source}] {s}")
    print()
```

### 6.2 What You Will See

Save the file as `plot_compress.py` and run `python plot_compress.py`.

```text
Q: Can the plot on Khasra 214 in Jait be sold now and what is the circle rate?

== no compression: 136 words (100% of the original)
   keeps stay on sale, circle rate, next hearing
   loses none

== generic summary: 38 words (28% of the original)
   keeps none
   loses stay on sale, circle rate, next hearing

== query aware: 56 words (41% of the original)
   keeps stay on sale, circle rate, next hearing
   loses none
     - [revenue-record] Khasra 214 measures 0.4 hectare in village Jait.
     - [circle-rates] For residential land in village Jait the circle rate is Rs 18,000 per square metre.
     - [court-order] The hearing on Khasra 214 was held on 3 March 2026 in the civil court at Mathura.
     - [court-order] The court stayed any sale of the plot until the next hearing on 22 May 2026.
```

### 6.3 How the Code Works

1. **DOCS.** A revenue record and a circle rate list and a court order with office wording around the key lines.
2. **KEY_FACTS.** The three facts a correct answer needs. The stay and the rate and the next hearing.
3. **generic_summary.** Keeps the first sentence of each document. It describes the document but misses the facts.
4. **query_aware.** Keeps sentences with two shared words or one shared word and a condition word. Each kept sentence stays paired with the name of its document.
5. **The report.** Prints words kept as a share of the original and lists facts kept and lost.

Look at the generic summary. It cut the most words and kept none of the facts. Question aware extraction kept all three in less than half the words.

### 6.4 Try These Changes Yourself

1. Remove the condition rule from `query_aware` and see which fact disappears.
2. Add the sentence Sale of Khasra 214 is not allowed. to the court order and check that it is kept. Then shorten it to Sale is not allowed. and see it dropped because it shares no word with the question. Section 4 explains why that is dangerous.
3. Make the rule keep a sentence that shares one word only if it also has a number.

---

## 7. Common Mistakes

Compression saves money and time. These mistakes turn it into a source of wrong answers.

### 7.1 Mistakes Teams Make

- Using generic summaries that ignore the question.
- Letting compression drop conditions and negations.
- Rewriting numbers and dates in new words.
- Losing the source name of each kept sentence.
- Judging compression only by how many words it saves.
- Compressing short documents that were already small enough.

> **Golden Rule**
> 
> Test compression on questions whose answers depend on a condition. If the condition is lost the compression is wrong however many words it saves.

---

## 8. Interview Questions

These questions check whether you can compress context safely.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is context compression? | Shrinking retrieved text before it goes into the prompt. |
| Extractive or abstractive? | Extractive keeps original sentences. Abstractive rewrites in new words. |
| Why be question aware? | The line that matters depends on what was asked. |
| Which content needs protecting? | Numbers and dates and conditions and negations and IDs. |
| What is lost in the middle? | Models attend less to text in the middle of a long prompt. |
| How do you test compression? | Check that key facts for each test question survive and answers stay right. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Compress after selection and before the prompt.
- Prefer question aware extraction over generic summaries.
- Protect numbers and dates and conditions and negations.
- Keep the source name with every kept sentence.
- Test that key facts survive and answers stay right.

### 9.2 What Comes Next

A compressed context still needs to be trusted. The next lesson **Source Verification** shows how to check that sources really support the answer.

