# Corrective Retrieval Strategies

*AI Engineer › AI Agent Development › Agentic RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-corrective-retrieval-strategies

Every search sometimes returns the wrong thing. A question about papers for the United Kingdom can match a note about packing cartons because both mention mangoes. A plain pipeline passes that note to the model and the model answers with confidence. **Corrective retrieval** adds a check and a plan for what to do when the check fails. The agent grades what came back. If it is wrong it climbs a ladder of fixes. It can rewrite the query or try another source. When nothing works it says it does not know.

![A correction ladder. Step 1 searches the notes. A right result goes to the answer and a wrong one moves to step 2 which rewrites and searches again. Another wrong result moves to step 3 which switches to another source. If that is wrong too step 4 says you do not know](../images/aad-corrective-retrieval-strategies/overview.png)

*Each step costs a little more than the one before. The agent only climbs when the step below failed.*

This lesson covers how to grade retrieved text and the fixes to try in order. You will also see how to clean results that are only partly useful. A Python example then answers four mango export questions. Each one stops at a different step of the ladder.

---

## 1. Understanding Corrective Retrieval

These words describe the parts of a corrective loop.

- **Retrieval grader:** A check that judges whether a retrieved document answers the question.
- **Right or partly or wrong:** The three common verdicts. Partly means some useful sentences mixed with unrelated ones. The CRAG research paper calls them Correct and Ambiguous and Incorrect.
- **Corrective action:** What the agent does after a wrong verdict such as rewriting or switching source.
- **Knowledge refinement:** Keeping only the useful sentences from a partly useful document.
- **Fallback source:** A second place to search when the main one has nothing such as official circulars.
- **Abstaining:** Saying the answer was not found instead of guessing.

> 💡 **Think of It Like This**
> 
> Think of a chemist in Junagadh filling a prescription. He picks a strip from the shelf and checks the name and the strength against the slip. When it is wrong he looks on the next shelf.
> 
> If it is not in the shop he checks the godown at the back. Failing that he tells the customer and suggests another shop. He never hands over a medicine with a similar name just to close the sale.
> 
> **Checking the strip is the grader. The next shelf is the rewritten search. The godown is the fallback source. Telling the customer is abstaining.**

---

## 2. A Real Story: The Consignment Held at the Port

Junagadh district is famous for Gir Kesar mangoes. Exporters there ship them to many countries each summer and every market has its own paperwork.

### 2.1 The Setup

A mango exporters association in Junagadh kept notes for its members on packing and seasons and market rules. Secretary Hitesh Vaghasiya had an assistant built so that members could ask questions at any hour. Developer Krupa Joshi used one search and passed the top note to the model.

### 2.2 What Went Wrong

A first time exporter asked what papers he needed to ship mangoes to the UK. The notes said United Kingdom and never used the short form UK. So the search matched the packing note because it shared the word mangoes. Its reply explained how to pack Kesar mangoes in 3 kg cartons.

The exporter assumed no special papers were needed. His consignment reached the UK without a plant health certificate and was held at the port. Some of the fruit spoiled before the papers arrived. Other members found the assistant gave wrong answers for markets the notes did not cover at all.

![Two rows. Plain RAG matched papers for the UK to the packing note and the consignment was held at the UK port. Corrective RAG graded the packing note wrong and rewrote the query and found the UK rules note with the certificate named](../images/aad-corrective-retrieval-strategies/uk-story.png)

*The right note existed. A grade and a rewrite were enough to reach it.*

### 2.3 Adding a Grade and a Ladder

Krupa added a grading step and a fixed order of fixes.

> 💡 **Step by Step**
> 
> - Every retrieved note is graded. A question about one country fails on a note that never mentions that country.
> - On a wrong grade the query is rewritten. UK becomes United Kingdom with words like consignment and certificate.
> - If the rewrite still fails the agent searches the government circulars the association keeps.
> - If every source fails the agent says it could not find the answer and gives the export desk number.
> - Every grade and every fix is logged so Krupa can see which questions climb the ladder.

---

## 3. Grading What Came Back

The grader is the heart of corrective retrieval. It must be cheap enough to run on every search and strict enough to catch wrong matches.

![A retrieval grader. Retrieved text is checked for being about the same country or product as the question and for enough shared words and for being current and not outdated. The checks lead to a verdict of right or partly with useful sentences kept or wrong which must be corrected](../images/aad-corrective-retrieval-strategies/grader.png)

*A few cheap checks catch most wrong matches before they reach the answer.*

- **Key entity match:** If the question names a country or product or plot the text must mention it.
- **Coverage:** The text must share enough meaningful words with the question.
- **Freshness:** Old circulars and notices fail for questions about current rules.
- **Model grading:** A small model can give a yes or no on whether the text answers the question. Use it when simple checks are not enough.

> **Golden Rule**
> 
> Grade every retrieved document before the model sees it. A wrong document that reaches the prompt usually ends up in the answer.

---

## 4. The Correction Ladder

Fixes should be tried from cheapest to most expensive. Each one runs only if the one before failed.

| Step | Action | When It Helps | Cost |
|---|---|---|---|
| 1 | Search the main index | Most questions | Low |
| 2 | Rewrite and search again | Short forms and different words | One more search and maybe a model call |
| 3 | Search another source | The main index does not cover the topic | A slower or costlier source |
| 4 | Say you do not know | Nothing anywhere fits | No cost but a less happy user |

This ladder is a practical form of an idea from research. The **Corrective RAG (CRAG)** paper by Yan and others in 2024 adds a small evaluator model that scores each retrieved document. When it is confident the results are Correct it keeps them and trims each one down to its useful strips. When it is confident they are Incorrect it throws them away and searches the web instead. When it is unsure it calls the result Ambiguous and uses both. The LangGraph project has published a corrective RAG example built on the same loop. The ladder in this lesson adds a query rewrite and an honest last step that the paper does not spell out.

Some systems add web search as the fallback source as CRAG does. That brings fresh information and also less trusted information. Results from outside sources need the same grading and should be marked as such in the answer.

---

## 5. Cleaning Partly Useful Results

Many documents are partly useful. A long circular may have one relevant paragraph and five that are not.

- **Keep only useful sentences:** Split the document and keep the sentences that match the question.
- **Combine partial results:** Two partly useful documents can together answer a question neither answers alone.
- **Mark the gap:** If the useful part covers only half the question the answer should say what is missing.

Cutting text down to what matters is covered fully in **Context Compression** later in this module.

---

## 6. Climb the Ladder in Python

This example answers four exporter questions. The first is answered at once. A rewrite fixes the second and the circulars answer the third. For the fourth nothing is found and the agent says so. The rewrite is a scripted stand in for an LLM.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import re

STOP = {"the", "a", "is", "for", "of", "to", "do", "i", "what", "how", "should", "be", "need", "needs", "any", "in", "and", "from", "every", "each", "with", "must"}

NOTES = {
    "eu-residue": "For the European Union every lot needs a residue test report from an approved lab before shipping.",
    "uk-rules": "For the United Kingdom each consignment needs a plant health certificate and a residue report.",
    "packing": "Pack Kesar mangoes in single layer cartons of 3 kg with air holes.",
    "season": "Kesar harvest in Junagadh runs from late April to June.",
}
CIRCULARS = {
    "usa-treatment": "Mangoes for the USA must be irradiated at an approved facility before export.",
}
COUNTRIES = {"uk": "United Kingdom", "united kingdom": "United Kingdom", "eu": "European Union",
             "european union": "European Union", "usa": "USA", "japan": "Japan"}

QUESTIONS = [
    "How should Kesar mangoes be packed?",
    "What papers do I need to ship mangoes to the UK?",
    "Do mangoes for the USA need any treatment?",
    "What is the import duty on mangoes in Japan?",
]


def words(text):
    return {w for w in re.findall(r"[a-z0-9]+", text.lower()) if w not in STOP}


def country_in(text):
    low = text.lower()
    for key in sorted(COUNTRIES, key=len, reverse=True):
        if re.search(rf"\b{key}\b", low):
            return COUNTRIES[key]
    return None


def search(query, source):
    scored = {d: len(words(query) & words(t)) for d, t in source.items()}
    best = max(scored, key=scored.get)
    return best, scored[best]


def grade(question, doc_text, score):
    want = country_in(question)
    if want and want not in doc_text:
        return "wrong", f"question is about {want} but the text is not"
    if score < 2:
        return "wrong", "too few shared words"
    return "right", "matches the question"


def llm_rewrite(question):
    want = country_in(question)
    return f"{question} {want} consignment certificate" if want else question


def corrective(question):
    steps = []
    for label, query, source, name in [("search notes", question, NOTES, "notes"),
                                       ("rewrite and search notes", llm_rewrite(question), NOTES, "notes"),
                                       ("switch to circulars", llm_rewrite(question), CIRCULARS, "circulars")]:
        doc, score = search(query, source)
        verdict, why = grade(question, source[doc], score)
        steps.append(f"{label:<25} -> {name}/{doc}  {verdict}: {why}")
        if verdict == "right":
            return source[doc], steps
    steps.append("no right document anywhere so the agent says it does not know")
    return "I could not find this in our notes or circulars. Please call the export desk.", steps


for q in QUESTIONS:
    answer, steps = corrective(q)
    print(f"Q: {q}")
    for s in steps:
        print(f"  {s}")
    print(f"  ANSWER {answer}")
    print()
```

### 6.2 What You Will See

Save the file as `mango_corrective.py` and run `python mango_corrective.py`.

```text
Q: How should Kesar mangoes be packed?
  search notes              -> notes/packing  right: matches the question
  ANSWER Pack Kesar mangoes in single layer cartons of 3 kg with air holes.

Q: What papers do I need to ship mangoes to the UK?
  search notes              -> notes/packing  wrong: question is about United Kingdom but the text is not
  rewrite and search notes  -> notes/uk-rules  right: matches the question
  ANSWER For the United Kingdom each consignment needs a plant health certificate and a residue report.

Q: Do mangoes for the USA need any treatment?
  search notes              -> notes/packing  wrong: question is about USA but the text is not
  rewrite and search notes  -> notes/uk-rules  wrong: question is about USA but the text is not
  switch to circulars       -> circulars/usa-treatment  right: matches the question
  ANSWER Mangoes for the USA must be irradiated at an approved facility before export.

Q: What is the import duty on mangoes in Japan?
  search notes              -> notes/packing  wrong: question is about Japan but the text is not
  rewrite and search notes  -> notes/uk-rules  wrong: question is about Japan but the text is not
  switch to circulars       -> circulars/usa-treatment  wrong: question is about Japan but the text is not
  no right document anywhere so the agent says it does not know
  ANSWER I could not find this in our notes or circulars. Please call the export desk.
```

### 6.3 How the Code Works

1. **NOTES and CIRCULARS.** The main source and the fallback source.
2. **country_in.** Finds a country in the text and turns short forms like UK into the full name.
3. **grade.** Fails a document that does not mention the country the question is about or that shares too few words.
4. **llm_rewrite.** Adds the full country name and words like consignment and certificate.
5. **corrective.** Tries search then rewrite then the circulars. It stops at the first right grade or abstains.

Look at the UK question. The first search returned the packing note and a plain pipeline would have answered from it. The grade caught it and the rewrite found the UK rules.

### 6.4 Try These Changes Yourself

1. Add a note about Japan and check that the fourth question is answered at step one or two.
2. Remove the country check from `grade` and see which wrong answers come back.
3. Add a step that keeps only the sentences sharing at least two words with the question.

---

## 7. Common Mistakes

Corrective loops are easy to describe and easy to weaken.

### 7.1 Mistakes Teams Make

- Passing the top result to the model without any grade.
- Grading only by similarity score and ignoring key names like countries.
- Retrying the same query instead of rewriting it.
- Jumping to an expensive source before trying a cheap fix.
- Mixing outside results into answers without marking them.
- Answering anyway when every step has failed.

> **Golden Rule**
> 
> Always end the ladder with an honest step. When every source fails the agent must say so instead of answering from the closest wrong match.

---

## 8. Interview Questions

These questions check whether you can design corrective retrieval.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is corrective retrieval? | Grading retrieved results and fixing the search when they are wrong. |
| What does a retrieval grader check? | Key names and enough overlap and freshness. Sometimes a model judges too. |
| What fixes come first? | Cheap ones like rewriting before switching to slower sources. |
| What is knowledge refinement? | Keeping only the useful sentences of a partly useful document. |
| Why mark results from outside sources? | They are less trusted and the reader should know. |
| What is the last step of the ladder? | Saying the answer was not found. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Grade every retrieved document before it reaches the model.
- Check key names such as a country and not just similarity.
- Climb from cheap fixes to costly ones in a fixed order.
- Keep only useful sentences from partly useful documents.
- End with an honest answer when every source fails.

### 9.2 What Comes Next

You cannot improve retrieval you do not measure. The next lesson **Retrieval Quality Evaluation** shows how to measure it.

