# Entity Extraction

*AI Engineer › RAG & Vector Search › Graph RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/entity-extraction

The previous lesson covered knowledge graphs structuring information as entities and relationships. This lesson covers entity extraction the first practical step of identifying the specific things mentioned in raw text.

![Raw text with named entities identified such as people places and things](../images/entity-extraction/1785845335286-471232549.png)

*This is exactly what entity extraction does: it identifies the named entities that matter within raw text.*

---

## 1. Introduction

### 1.1 What is it?

Entity extraction finds the specific things a text talks about and labels each one with a type. A person becomes Person. A company becomes Organization. A city becomes Location. The output is a list of typed spans. Each span records the exact text and where it starts and ends in the source. That position matters later because every node in the graph should point back to the sentence it came from.

### 1.2 Why does it exist?

A knowledge graph needs nodes and raw text has none. Somebody has to decide which words in a paragraph name a real thing worth storing. Doing that by hand works for ten documents and fails for ten thousand. Entity extraction automates that decision so the graph can be built from a whole corpus.

### 1.3 Why should you learn it?

Every Graph RAG pipeline in this module starts here. If entity extraction misses a company the graph has no node for it. Then no traversal or Cypher query can ever find it. Most quality problems in a knowledge graph trace back to this first step. Learning it well saves a lot of debugging later.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Highlighting all the names dates and places in a news article before summarizing it helps identify exactly what the article is about. Entity extraction performs this same highlighting task automatically.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to build a knowledge graph from thousands of documents but has no automated way to identify which specific things in the text should become graph nodes. Entity extraction solves this by automatically identifying and labeling these entities.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without entity extraction building a knowledge graph from a large volume of text would require impractically slow manual identification of every entity.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Entity extraction | Finding and labeling the specific things mentioned in text |
| Named entity recognition (NER) | The classic NLP task that tags spans as Person or Organization or Location and similar types |
| Entity type | A category label such as Person or Organization assigned to an extracted entity |
| Span | The exact piece of text for one entity along with its start and end character offsets |
| BIO tagging | A labeling scheme where each token is marked B (beginning) or I (inside) or O (outside) an entity so a model can learn span boundaries |
| Coreference | Working out that he or the company later in a text refers to an entity named earlier |
| Entity linking | Mapping a mention such as Infy to one canonical record such as Infosys |

### 3.2 Fundamental principles

A text like Jane Smith founded AlgoCorp in 2015 gets its entity spans identified extracting Jane Smith as a Person AlgoCorp as an Organization and 2015 as a Date.

![A text Jane Smith founded AlgoCorp in 2015 having entity spans identified extracting Jane Smith as Person AlgoCorp as Organization and 2015 as Date](../images/entity-extraction/1785795870606-851351391.png)

*This span identification and labeling is exactly what entity extraction accomplishes turning raw text into a list of specific typed entities.*

### 3.3 Important components

- The raw text containing entities that need to be identified.
- An entity type schema defining which categories of entities matter for the specific domain.
- An extraction model either rule-based or learned performing the actual identification.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define the entity types relevant to the specific domain such as Person Organization or Product.
> - Process the raw text using an entity extraction method either rule-based or model-based.
> - Identify text spans matching these entity types.
> - Output the extracted entities each labeled with its identified type.

### 4.2 Internal processing

Common entity types include Person and Organization and Location and Date or Number. These cover many general domains. Real projects add their own types. A legal team needs Statute and Court. A pharma team needs Drug and Dosage. An e-commerce team needs Product and Brand and Model Number.

![Common entity types including Person Organization Location and Date or Number](../images/entity-extraction/1785795872089-877693706.png)

*This standard set of entity types covers a wide range of practical use cases though specific domains often need additional custom types as well.*

Under the hood a classic NER model reads the text token by token and assigns a BIO tag to each token. For the sentence Jane Smith founded AlgoCorp the tags are B-Person I-Person O B-Organization. The spans are then rebuilt from consecutive B and I tags. An LLM based extractor skips the tagging and directly writes the entity list as structured output. That is easier to set up but the model may paraphrase a name. So the extracted name must always be checked against the source text.

### 4.3 Data flow

Rule-based pattern matching methods are fast but rigid. Model-based methods using named entity recognition or a language model are more flexible and handle nuance better.

![Rule-based pattern matching being fast but rigid and model-based NER or LLM being flexible and handling nuance better](../images/entity-extraction/1785795873594-568086106.png)

*This trade-off between speed and flexibility is exactly what needs to be weighed when choosing an entity extraction method for a specific application.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Extracted entities become nodes in the knowledge graph directly feeding the graph structure covered in the previous lesson.

![Extracted entities becoming nodes in the knowledge graph](../images/entity-extraction/1785795875445-317070619.png)

*This direct feed from extraction to graph structure is exactly why entity extraction serves as the essential first step in knowledge graph construction.*

### 5.2 Component interaction

- Entity extraction produces the entities or nodes needed by the knowledge graph structure covered in the previous lesson.
- It often uses language models similar to the ones used throughout this course for other tasks like query rewriting.
- Relation extraction covered in the next lesson builds directly on these extracted entities to identify how they connect.

### 5.3 Scalability considerations

Entity extraction runs over every chunk in the corpus so its cost grows with corpus size. A spaCy or transformer NER model on a CPU can process many thousands of short documents per minute. An LLM extractor costs one API call per chunk. For one lakh chunks that means one lakh calls. So teams often run cheap rules and a small NER model first and send only hard or ambiguous chunks to an LLM. Caching results by a hash of the chunk text avoids paying twice for unchanged content.

### 5.4 Where it fits in production

Entity extraction fits into the knowledge graph construction pipeline of any production system building a graph from raw text content.

---

## 6. Examples

### 6.1 Beginner example

Take the sentence Jane Smith founded AlgoCorp in Bengaluru in 2015. Mark the entities by hand before using any tool. You should get four spans.

| Span | Type | Characters |
|---|---|---|
| Jane Smith | Person | 0 to 10 |
| AlgoCorp | Organization | 19 to 27 |
| Bengaluru | Location | 31 to 40 |
| 2015 | Date | 44 to 48 |

Now run the code in section 7 on the same sentence and compare. Any span the tool misses or labels differently is exactly what your evaluation set should catch.

### 6.2 Intermediate example

General NER models do not know your domain types. A hardware retailer needs product model numbers such as RTX 4090 or Ryzen 7 7800X. A short pattern catches these reliably because they follow a fixed shape.

```python
import re

MODEL_PATTERN = r"\b(?:RTX|GTX|RX)\s?\d{4}\b|\bRyzen\s[3579]\s\d{4}X?\b"

text = "The RTX 4090 pairs well with a Ryzen 7 7800X for gaming builds."
print(re.findall(MODEL_PATTERN, text))
```

The output is ['RTX 4090', 'Ryzen 7 7800X']. Patterns like this sit next to a learned model. Rules handle fixed formats and the model handles names that have no fixed shape.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Microsoft's open source GraphRAG project builds its graph by asking an LLM to extract entities and relationships from every text chunk. It uses a configurable list of entity types such as organization and person and geo and event. It then merges entities with the same name across chunks. Teams that need lower cost often run spaCy or a fine tuned transformer first and keep the LLM for the remaining hard cases.

---

## 7. Code Implementation

### 7.1 Complete implementation

The first version needs no API key. It combines a gazetteer (a list of known names) with regular expressions for dates and money. It keeps character offsets and drops overlapping matches so Sequoia Capital is not also tagged as something shorter.

```python
import re
from dataclasses import dataclass


@dataclass
class Entity:
    text: str
    type: str
    start: int
    end: int


GAZETTEER = {
    "Person": ["Jane Smith", "Rahul Verma"],
    "Organization": ["AlgoCorp", "Infosys", "Sequoia Capital"],
    "Location": ["Bengaluru", "Pune"],
}

PATTERNS = {
    "Date": r"\b(?:19|20)\d{2}\b",
    "Money": r"(?:Rs|INR|₹)\s?\d+(?:\.\d+)?\s?(?:crore|lakh)?",
}


def extract_entities(text):
    found = []
    for ent_type, names in GAZETTEER.items():
        for name in names:
            for m in re.finditer(re.escape(name), text):
                found.append(Entity(m.group(), ent_type, m.start(), m.end()))
    for ent_type, pattern in PATTERNS.items():
        for m in re.finditer(pattern, text):
            found.append(Entity(m.group(), ent_type, m.start(), m.end()))
    found.sort(key=lambda e: (e.start, -(e.end - e.start)))
    result, last_end = [], -1
    for e in found:
        if e.start >= last_end:
            result.append(e)
            last_end = e.end
    return result


text = ("Jane Smith founded AlgoCorp in Bengaluru in 2015. "
        "In 2021 AlgoCorp raised Rs 40 crore from Sequoia Capital "
        "and hired Rahul Verma from Infosys.")

for e in extract_entities(text):
    print(f"{e.type:<13} {e.text:<16} [{e.start}:{e.end}]")
```

Running it prints:

```text
Person        Jane Smith       [0:10]
Organization  AlgoCorp         [19:27]
Location      Bengaluru        [31:40]
Date          2015             [44:48]
Date          2021             [53:57]
Organization  AlgoCorp         [58:66]
Money         Rs 40 crore      [74:85]
Organization  Sequoia Capital  [91:106]
Person        Rahul Verma      [117:128]
Organization  Infosys          [134:141]
```

The second version uses an LLM with structured output so it can find names that are not in any list. It needs the openai and pydantic packages and an OPENAI_API_KEY. The pydantic model fixes the allowed types so the model cannot invent a new one.

```python
from typing import Literal

from openai import OpenAI
from pydantic import BaseModel


class ExtractedEntity(BaseModel):
    name: str
    type: Literal["Person", "Organization", "Location", "Date", "Money"]


class ExtractionResult(BaseModel):
    entities: list[ExtractedEntity]


client = OpenAI()

INSTRUCTIONS = (
    "Extract every named entity from the user's text. "
    "Copy each name exactly as it appears in the text. "
    "Use only these types: Person, Organization, Location, Date, Money."
)


def llm_extract(text):
    response = client.responses.parse(
        model="gpt-5-mini",
        instructions=INSTRUCTIONS,
        input=text,
        text_format=ExtractionResult,
    )
    result = response.output_parsed
    return [e for e in result.entities if e.name in text]


text = "Jane Smith founded AlgoCorp in Bengaluru in 2015."
for e in llm_extract(text):
    print(e.type, e.name)
```

### 7.2 Code explanation

- GAZETTEER holds names you already trust. Real systems load this from a product catalogue or a company master table.
- PATTERNS catch entities with a fixed shape. Dates and money amounts are good fits for rules.
- The overlap filter sorts by start position and prefers the longer match. That keeps one clean span per position.
- In the LLM version client.responses.parse with text_format returns a validated ExtractionResult object instead of raw JSON text.
- The final filter keeps only names that literally appear in the text. This drops any entity the model paraphrased or invented.

### 7.3 Best coding practices

- Define a clear domain-appropriate entity type schema before running extraction at scale.
- Validate extracted entities against expected types before using them to build the graph.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- spaCy ships pretrained NER pipelines and an EntityRuler component for adding your own patterns.
- Hugging Face transformers offers a token-classification pipeline for BERT style NER models.
- GLiNER is an open model that extracts any entity types you name at run time without retraining.
- LangChain's LLMGraphTransformer and LlamaIndex's PropertyGraphIndex extractors use an LLM to pull entities and relations straight into a graph.

### 8.2 Frameworks

Graph RAG frameworks such as Microsoft GraphRAG and the neo4j-graphrag Python package treat extraction as the first pipeline stage. You pass them an entity schema and they handle chunking and calling the extractor and writing nodes.

### 8.3 Tools

Annotation tools such as Label Studio and Prodigy let you hand label a test set of spans. That labeled set is how you measure precision and recall of your extractor before trusting it at scale.

### 8.4 When to use each

Use rules and gazetteers for fixed formats and known names. Use a pretrained NER model for standard types on large volumes. Use GLiNER or an LLM when you need custom types or the phrasing varies a lot.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Automates the otherwise impractically slow task of manually identifying entities in large text volumes.
- Model-based approaches handle nuanced varied phrasing well.

### 9.2 Drawbacks

- Extraction can occasionally miss entities or misclassify their type.
- Model-based extraction adds compute cost compared to simple rule-based matching.

### 9.3 Trade-offs

Rule-based extraction is fast and cheap but rigid. Model-based extraction is more flexible and accurate but costs more compute.

### 9.4 Common mistakes

- Not defining a clear entity type schema before running extraction producing inconsistent results.
- Not validating extracted entities before using them to build a knowledge graph.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice defines a clear domain-specific entity type schema before running extraction at scale.

### 10.2 Optimization techniques

Combine rule-based extraction for simple predictable patterns with model-based extraction for nuanced cases.

### 10.3 Performance recommendations

Send several chunks per LLM call where the context allows. Run a small NER model with batching on GPU for bulk work. Measure precision and recall on a labeled sample after any change to the schema or model.

---

## 11. Real Company Usage

### 11.1 Google

Google's Cloud Natural Language API has an analyzeEntities method that returns entities with types and salience scores. Google also describes its Knowledge Graph as built around things not strings. Recognising which thing a query names is the first step there.

### 11.2 Amazon

Amazon Comprehend offers a DetectEntities API for standard types. It also supports custom entity recognition where you train your own types from labeled examples.

### 11.3 Microsoft

Microsoft's Azure AI Language service includes a named entity recognition feature. Microsoft Research also open sourced GraphRAG which uses LLM based entity extraction to build a graph from documents.

### 11.4 Explosion (spaCy)

spaCy from Explosion is one of the most widely used open source NER libraries. Many production pipelines use it as the fast first pass before any LLM step.

### 11.5 Production architecture

A typical pipeline runs chunking then rules and a fast NER model then an LLM for leftover chunks then validation against the schema. Validated entities go to graph construction along with their source chunk ids.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an entity extraction pipeline for a specific domain and validate its accuracy against manually labeled text.

### 12.2 Step-by-step implementation

1. Define an entity type schema for a specific domain such as company news articles.
2. Implement extraction using a language model with this schema.
3. Manually label a small test set of text with the correct entities.
4. Compare the automated extraction results against your manual labels to measure accuracy.

### 12.3 Production-ready approach

A production pipeline validates every entity against the schema and checks that the span text exists in the source. It tracks precision and recall on a fixed labeled set and reruns that check before shipping any prompt or model change.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is not validating extracted entity types against the expected schema allowing malformed entities into the knowledge graph.

### 13.2 Debugging techniques

If knowledge graph queries return odd results check whether entity extraction produced inconsistent or incorrectly typed entities.

### 13.3 Monitoring

Monitor extraction accuracy over time especially as new document types or domains get added to the pipeline.

### 13.4 Logging

Log extracted entities alongside their source text making it easier to audit and debug extraction quality.

### 13.5 Security

Entity extraction is often where personal data first gets pulled out of documents. Names and phone numbers and Aadhaar or PAN numbers can end up as graph nodes. Decide which types are allowed in the graph and mask or drop the rest before graph construction.

### 13.6 Cost optimization

Batch extraction requests and cache results for unchanged content avoiding redundant extraction cost.

---

## 14. Summary

### 14.1 Key takeaways

- Entity extraction identifies and labels specific things mentioned in text.
- It produces the entities that become nodes in a knowledge graph.
- Model-based extraction handles nuanced text better than rigid rule-based matching.

### 14.2 Important points to remember

- Define a clear entity type schema before extracting at scale.
- Validate extracted entities before using them to build a graph.
- The next lesson covers relation extraction identifying how extracted entities connect.

### 14.3 Quick revision

Entity extraction identifies and labels specific things mentioned in text producing the entities that become nodes in a knowledge graph. The next lesson covers relation extraction exploring how to identify the relationships that connect these extracted entities together.

