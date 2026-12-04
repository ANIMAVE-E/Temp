# Relation Extraction

*AI Engineer › RAG & Vector Search › Graph RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/relation-extraction

The previous lesson covered entity extraction identifying the specific things mentioned in text. This lesson covers relation extraction identifying exactly how the extracted entities connect to each other.

![Entity A and entity B with the relationship between them identified](../images/relation-extraction/1785845336776-824071056.png)

*This is exactly what relation extraction does: it identifies how two extracted entities actually relate to each other.*

---

## 1. Introduction

### 1.1 What is it?

Relation extraction finds how two already extracted entities are connected and writes that connection as a fact. Jane Smith and AlgoCorp are two entities. Jane Smith founded AlgoCorp is a relation between them. Each relation has a type such as FOUNDED or WORKS_AT and a direction from subject to object.

### 1.2 Why does it exist?

Relation extraction exists because entities alone are not enough to build a knowledge graph. The connections between them need to be identified too.

### 1.3 Why should you learn it?

Relation extraction produces the edges that turn a simple list of entities into an actual connected knowledge graph covered throughout this module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Knowing the names of two people is not the same as knowing they are married or that one is the other's manager. Relation extraction identifies exactly this kind of specific connection between entities.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Entity extraction has identified a person and a company mentioned in text but the system does not yet know how they relate founder employee or customer. Relation extraction solves this by identifying the specific relationship connecting them.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without relation extraction a knowledge graph would have only isolated entities with no edges connecting them making it no more useful than a plain list.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Relation extraction | Identifying the relationships connecting entities already extracted from text |
| Relationship triple | A structured fact written as subject and predicate and object |
| Predicate | The relationship type connecting two entities such as FOUNDED or LOCATED_IN |
| Direction | Which entity is the subject and which is the object. Jane Smith FOUNDED AlgoCorp is not the same as AlgoCorp FOUNDED Jane Smith |
| Closed relation extraction | Extraction limited to a fixed list of predicates defined in a schema |
| Open information extraction | Extraction that keeps any verb phrase as the predicate with no fixed list |
| Evidence | The sentence that states the relation. It is stored so every edge can be traced back to its source |

### 3.2 Fundamental principles

Given the entities Jane Smith and AlgoCorp relation extraction looks at the sentence that mentions both and decides how they connect. The correct triple is Jane Smith FOUNDED AlgoCorp. If you prefer a passive predicate you write AlgoCorp founded_by Jane Smith instead.

![Entities Jane Smith and AlgoCorp having relationship identified between them finding founded_by producing Jane Smith founded_by AlgoCorp](../images/relation-extraction/1785795952570-772994070.png)

*The founded_by edge must point from AlgoCorp to Jane Smith. Writing the subject and object the other way round states a false fact.*

Look closely at the last box in the diagram. It reads Jane Smith founded_by AlgoCorp which says the company founded the person. That is the most common relation extraction bug. The predicate is right but the direction is flipped. Pick one direction convention per predicate and check every triple against it.

### 3.3 Important components

- The entities already identified by entity extraction covered in the previous lesson.
- A relationship type schema defining which relationship categories matter for the domain.
- An extraction model identifying the specific relationship connecting each pair of entities.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take the entities already identified through entity extraction covered in the previous lesson.
> - Analyze the text surrounding these entities to identify how they relate.
> - Produce a relationship triple for each identified connection structured as subject predicate object.
> - Output these triples ready to become edges in the knowledge graph.

### 4.2 Internal processing

A relationship triple structures a fact as a Subject such as Jane Smith a Predicate such as founded and an Object such as AlgoCorp.

![A relationship triple with Subject Jane Smith Predicate founded and Object AlgoCorp](../images/relation-extraction/1785795954147-293834178.png)

*This subject-predicate-object structure is exactly the standard format used to represent extracted relationships before they become graph edges.*

### 4.3 Data flow

The same text may hold several relations and each one is extracted separately. The sentence Jane Smith founded AlgoCorp in Bengaluru in 2015 gives Jane Smith FOUNDED AlgoCorp and AlgoCorp HEADQUARTERED_IN Bengaluru. The year 2015 is best stored as a property on the FOUNDED edge (founded_year 2015) rather than as a separate node.

![The same text possibly having multiple relations extracting each separately](../images/relation-extraction/1785795955768-465246555.png)

*This need to extract multiple relations from a single passage is exactly why relation extraction can be more complex than a simple single-fact lookup.*

Relations also cross sentence boundaries. In Jane Smith founded AlgoCorp. She later joined Infosys. the word She must first be resolved to Jane Smith through coreference. Otherwise the WORKS_AT relation is lost or attached to the wrong person.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Extracted relations become edges in the knowledge graph directly completing the graph structure alongside the entities covered in the previous lesson.

![Extracted relations becoming edges in the knowledge graph](../images/relation-extraction/1785795957197-381593629.png)

*This direct feed from extraction to graph edges is exactly how relation extraction completes the knowledge graph construction pipeline started with entity extraction.*

### 5.2 Component interaction

- Relation extraction works directly on the entities produced by entity extraction covered in the previous lesson.
- Together entities and relations produce the nodes and edges needed for the knowledge graph structure covered two lessons ago.
- Graph construction covered in the next lesson assembles these extracted entities and relations into the final complete graph.

### 5.3 Scalability considerations

If a chunk has n entities there are n times n minus 1 ordered pairs to consider. Twenty entities in a chunk already means 380 pairs. Classic pipelines limit pairs to entities in the same sentence or a small window. LLM extractors avoid pair by pair calls by asking for all triples in a chunk at once. That one call per chunk is what keeps the cost manageable.

### 5.4 Where it fits in production

Relation extraction fits into the knowledge graph construction pipeline immediately following entity extraction covered in the previous lesson.

---

## 6. Examples

### 6.1 Beginner example

Read this short text and write the triples by hand. Rahul Verma joined AlgoCorp in 2022. AlgoCorp is based in Bengaluru.

| Subject | Predicate | Object | Edge property |
|---|---|---|---|
| Rahul Verma | WORKS_AT | AlgoCorp | since 2022 |
| AlgoCorp | HEADQUARTERED_IN | Bengaluru | none |

Then run the code in section 7 and check that it produces the same two facts in the same direction.

### 6.2 Intermediate example

A single annual report can hold many relation types at once such as ACQUIRED and SUBSIDIARY_OF and CEO_OF. Define all of them in one schema with the allowed subject and object types for each. Then a single extraction call per chunk returns every triple and the validator in section 7 rejects anything that breaks the schema.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> LinkedIn published a 2024 paper on customer service question answering where past support tickets were turned into a knowledge graph. Relations inside each ticket and links between related tickets became edges. The paper reports that retrieval over this graph beat plain text retrieval and reduced issue resolution time in production.

---

## 7. Code Implementation

### 7.1 Complete implementation

The first version is rule based and runs as is. It matches simple patterns sentence by sentence. Then it validates each triple against a schema that lists the allowed subject and object types for every predicate.

```python
import re

entities = {
    "Jane Smith": "Person",
    "Rahul Verma": "Person",
    "AlgoCorp": "Organization",
    "Infosys": "Organization",
    "Bengaluru": "Location",
}

SCHEMA = {
    "FOUNDED": ("Person", "Organization"),
    "WORKS_AT": ("Person", "Organization"),
    "HEADQUARTERED_IN": ("Organization", "Location"),
}

RULES = [
    (r"(?P<s>[\w ]+?) founded (?P<o>\w+)", "FOUNDED"),
    (r"(?P<s>[\w ]+?) (?:works at|joined) (?P<o>\w+)", "WORKS_AT"),
    (r"(?P<s>\w+) is (?:based|headquartered) in (?P<o>\w+)", "HEADQUARTERED_IN"),
]


def extract_relations(text):
    triples = []
    for sentence in re.split(r"(?<=\.)\s+", text):
        for pattern, predicate in RULES:
            for m in re.finditer(pattern, sentence):
                triples.append((m["s"].strip(), predicate, m["o"].strip(), sentence))
    return triples


def validate(triple):
    subject, predicate, obj, _ = triple
    if subject not in entities or obj not in entities:
        return "unknown entity"
    if (entities[subject], entities[obj]) != SCHEMA[predicate]:
        return "type mismatch"
    return "ok"


text = ("Jane Smith founded AlgoCorp. AlgoCorp is based in Bengaluru. "
        "Rahul Verma joined AlgoCorp. Priya founded AlgoCorp. Bengaluru founded AlgoCorp.")

for t in extract_relations(text):
    print(f"{t[0]} -[{t[1]}]-> {t[2]}  {validate(t)}")
```

Running it prints:

```text
Jane Smith -[FOUNDED]-> AlgoCorp  ok
AlgoCorp -[HEADQUARTERED_IN]-> Bengaluru  ok
Rahul Verma -[WORKS_AT]-> AlgoCorp  ok
Priya -[FOUNDED]-> AlgoCorp  unknown entity
Bengaluru -[FOUNDED]-> AlgoCorp  type mismatch
```

The last two lines show why validation matters. Priya was never extracted as an entity. Bengaluru is a Location and cannot found an Organization. Both triples are rejected before they reach the graph.

The second version asks an LLM for all triples in one call with a fixed list of predicates and a required evidence sentence. It needs an OPENAI_API_KEY.

```python
from typing import Literal

from openai import OpenAI
from pydantic import BaseModel


class Triple(BaseModel):
    subject: str
    predicate: Literal["FOUNDED", "WORKS_AT", "HEADQUARTERED_IN", "ACQUIRED"]
    object: str
    evidence: str


class Relations(BaseModel):
    triples: list[Triple]


client = OpenAI()


def llm_relations(text, entity_names):
    instructions = (
        "Extract relationships between the given entities only. "
        "Direction matters: subject does the action to object. "
        "Quote the sentence that states each relationship as evidence. "
        "Skip anything the text does not state explicitly."
    )
    response = client.responses.parse(
        model="gpt-5-mini",
        instructions=instructions,
        input=f"Entities: {entity_names}\n\nText: {text}",
        text_format=Relations,
    )
    known = set(entity_names)
    return [
        t for t in response.output_parsed.triples
        if t.subject in known and t.object in known and t.evidence in text
    ]


text = "Jane Smith founded AlgoCorp. In 2023 AlgoCorp acquired DataLeaf."
for t in llm_relations(text, ["Jane Smith", "AlgoCorp", "DataLeaf"]):
    print(t.subject, t.predicate, t.object)
```

### 7.2 Code explanation

- SCHEMA lists each predicate with its allowed subject type and object type. This is how closed relation extraction stays consistent.
- The rule based extractor works sentence by sentence so it never links entities from unrelated sentences.
- validate rejects triples whose subject or object is not a known entity and triples whose types do not fit the predicate.
- In the LLM version the Literal type restricts predicates to the schema and the evidence field must be an exact quote from the text.
- Keeping the evidence sentence lets you show users where every graph edge came from.

### 7.3 Best coding practices

- Feed relation extraction the entities from entity extraction directly rather than re-identifying them from scratch.
- Validate extracted triples confirming both subject and object are actually known entities.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- spaCy provides dependency parses that rule based relation extractors build on.
- REBEL is an open seq2seq model that outputs relation triples directly from text.
- LangChain's LLMGraphTransformer accepts allowed_nodes and allowed_relationships to keep LLM extraction inside a schema.
- LlamaIndex's SchemaLLMPathExtractor does the same for its PropertyGraphIndex.

### 8.2 Frameworks

Most knowledge graph construction frameworks pair relation extraction directly with entity extraction as a combined pipeline stage.

### 8.3 Tools

Relationship annotation tools help validate and correct extracted triples during pipeline development.

### 8.4 When to use each

Use patterns for a few predicates with stable wording such as contract clauses. Use a trained model like REBEL when you have many documents and standard predicates. Use an LLM with a schema when wording varies and you need custom predicates.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Turns isolated entities into a genuinely connected useful knowledge graph.
- Model-based extraction handles the nuanced varied ways relationships get expressed in natural text.

### 9.2 Drawbacks

- Can occasionally miss relationships or misidentify the specific predicate connecting two entities.
- Adds compute cost on top of entity extraction covered in the previous lesson.

### 9.3 Trade-offs

Relation extraction adds meaningful compute cost but is essential for producing a genuinely useful connected knowledge graph.

### 9.4 Common mistakes

- Not validating extracted triples against the actual entity list producing edges referencing entities that were never extracted.
- Missing multiple relationships that exist within the same passage of text.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice validates every extracted triple against the known entity list before adding it to the knowledge graph.

### 10.2 Optimization techniques

Extract entities and relations in the same LLM call when both come from one chunk. The model already reads the text once so asking for both saves a second call. Keep a separate validation step afterwards because joint extraction makes type mismatches more likely.

### 10.3 Performance recommendations

Batch relation extraction requests where possible improving throughput when processing large document volumes.

---

## 11. Real Company Usage

### 11.1 Google

Google's Knowledge Graph stores facts as entities connected by typed relations. Google has written publicly about building it from sources such as Freebase and Wikipedia.

### 11.2 Wikidata

Wikidata stores every fact as a statement with a subject and a property and a value. Property P112 is founded by. It is a good public example of a fixed predicate schema with direction built in.

### 11.3 LinkedIn

LinkedIn's 2024 customer service paper built a graph from support tickets using LLM extraction and reported faster issue resolution in production.

### 11.4 Microsoft

Microsoft's open source GraphRAG extracts relationships along with a short description of each one from every chunk and uses them as graph edges.

### 11.5 Production architecture

A typical pipeline extracts entities and relations together per chunk then validates triples against the schema then stores each edge with its evidence sentence and source document id before graph construction.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a combined entity and relation extraction pipeline and use it to produce triples ready for a knowledge graph.

### 12.2 Step-by-step implementation

1. Extract entities from a set of test documents using the method covered in the previous lesson.
2. Extract relationships between these entities using a language model.
3. Validate that every extracted triple references entities that were actually extracted.
4. Output the final list of validated relationship triples.

### 12.3 Production-ready approach

A production-ready approach validates every triple rigorously and monitors relation extraction accuracy continuously as new content gets processed.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is not validating extracted triples against the known entity list allowing broken or dangling edges into the knowledge graph.

### 13.2 Debugging techniques

If the knowledge graph has unexpected or missing connections check whether relation extraction correctly identified all the relationships present in the source text.

### 13.3 Monitoring

Monitor relation extraction accuracy over time especially as new document types get added to the pipeline.

### 13.4 Logging

Log extracted triples alongside their source text making it easier to audit and debug relation extraction quality.

### 13.5 Security

Ensure relation extraction does not create edges connecting entities across different sensitive access control boundaries improperly.

### 13.6 Cost optimization

Combine entity and relation extraction into a single model call where possible reducing redundant processing cost.

---

## 14. Summary

### 14.1 Key takeaways

- Relation extraction identifies relationships connecting entities already extracted from text.
- It produces relationship triples structured as subject predicate and object.
- It completes the entities-and-relations foundation needed to build a knowledge graph.

### 14.2 Important points to remember

- Validate extracted triples against the known entity list.
- Watch for multiple relationships within the same passage of text.
- The next lesson covers graph construction assembling entities and relations into a full graph.

### 14.3 Quick revision

Relation extraction identifies relationships connecting entities already extracted from text producing subject-predicate-object triples that become knowledge graph edges. The next lesson covers graph construction exploring how to assemble these extracted entities and relations into a complete working graph.

