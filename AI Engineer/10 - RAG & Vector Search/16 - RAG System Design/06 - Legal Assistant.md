# Legal Assistant

*AI Engineer › RAG & Vector Search › RAG System Design* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/legal-assistant

The previous lesson covered research assistants designing a system for deep investigative questions. This lesson covers legal assistants applying similar research patterns to the specialized high-stakes domain of legal research and analysis.

![Legal documents and case law with RAG retrieving relevant precedent and text assisting legal research](../images/legal-assistant/1785845556025-555031239.png)

*This is exactly what a legal assistant does: it uses RAG over legal documents and case law to support legal research.*

---

## 1. Introduction

### 1.1 What is it?

A legal assistant is a RAG system that helps lawyers and paralegals research statutes case law and contracts. It retrieves the exact provisions that bear on a question and drafts an answer where every sentence points to a section or judgment that the reader can open and verify. For example a founder in Pune asks how long she has to sue a vendor who broke a supply contract. A good assistant retrieves Article 55 of the Schedule to the Limitation Act 1963 and answers three years from the date of breach with that citation attached.

### 1.2 Why does it exist?

A legal assistant exists because legal research is time-consuming and detail-critical and a well-designed RAG system can accelerate finding relevant precedent and provisions.

### 1.3 Why should you learn it?

A legal assistant represents a high-stakes domain where the faithfulness hallucination detection and citation techniques covered throughout this course become absolutely critical.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A paralegal researching case precedent must trace every claim back to an exact verifiable source since a legal argument built on an unverified fact could fail. A legal assistant needs this exact same rigor built into its design.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Legal professionals spend significant time manually researching statutes and case law a slow process that a well-designed rigorously grounded RAG tool could meaningfully accelerate. A legal assistant solves this while maintaining the strict accuracy the domain demands.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without extremely rigorous grounding a legal assistant could produce a confident but fabricated citation a mistake with potentially serious real-world consequences in a legal context.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Legal assistant | A RAG system for legal research with strict grounding and citation requirements |
| Statute | A written law passed by a legislature such as the Indian Contract Act 1872 |
| Case law | Precedent established through prior court decisions |
| Citation | A precise pointer to a source such as a section number or a reported judgment that the reader can look up |
| Faithfulness | The share of claims in an answer that are actually supported by the retrieved sources |
| Point-in-time version | The text of a provision as it stood on a given date since laws are amended and replaced |
| Human-in-the-loop review | Requiring a qualified professional to review AI-assisted output before use |

### 3.2 Fundamental principles

A legal question first retrieves matching passages from statutes cases and contracts. The draft answer then goes through the faithfulness check you met in the evaluation module. If every claim is supported the user gets a cited answer. Otherwise the draft is flagged for human review.

![A legal question retrieving from statutes cases and contracts strict faithfulness check covered in earlier module producing cited answer or human review flag](../images/legal-assistant/1785798950840-81681784.png)

*This strict faithfulness check is exactly what needs to be tightened significantly beyond typical RAG applications given the serious consequences of a legal mistake.*

### 3.3 Important components

- A knowledge base built from statutes case law and contracts.
- Strict faithfulness and hallucination detection both covered in earlier modules applied with a tighter threshold.
- A human review mechanism ensuring qualified professionals verify important outputs.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Build a knowledge base from statutes case law and contract documents.
> - Retrieve relevant legal content for a research question.
> - Apply a strict faithfulness check far more conservative than typical RAG applications.
> - Produce a cited answer only if confidence is very high flagging uncertain cases for human review.

### 4.2 Internal processing

Legal content types typically include statutes and regulations case law and precedent and contracts and agreements.

![Legal content types including statutes and regulations case law and precedent and contracts and agreements](../images/legal-assistant/1785798952411-364702148.png)

*Handling these distinct content types appropriately is exactly what a well-designed legal assistant needs to account for in its retrieval and citation strategy.*

### 4.3 Data flow

A casual domain mistake causes minor inconvenience. A legal domain mistake causes potentially serious real-world consequences.

![A casual domain mistake causing minor inconvenience and a legal domain mistake causing potentially serious real-world consequences](../images/legal-assistant/1785798953984-618362170.png)

*This much higher cost of error is exactly why legal assistants need significantly stricter faithfulness and verification standards than most other RAG applications.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Having every answer reviewed by a qualified professional means the AI assists but does not replace legal judgment. This is the central design principle for the domain.

![Every answer reviewed by a qualified professional meaning AI assists but does not replace legal judgment](../images/legal-assistant/1785798955960-608323735.png)

*This human-in-the-loop principle is exactly the responsible design choice for a high-stakes domain like legal research treating the assistant as a research accelerator not a final authority.*

### 5.2 Component interaction

- A legal assistant applies faithfulness and hallucination detection both covered in earlier modules with significantly stricter thresholds.
- It can draw on the deep research patterns covered in the previous lesson applied to legal research specifically.
- Healthcare assistants covered in the next lesson face similarly high-stakes design considerations in a different specialized domain.

### 5.3 Scalability considerations

A legal knowledge base needs careful versioning because laws are amended and replaced. Indian criminal law is a clear example. The Bharatiya Nyaya Sanhita 2023 replaced the Indian Penal Code for offences committed on or after 1 July 2024 while older cases are still decided under the IPC. Store a valid from date and a valid to date with every provision and filter on the date that matters to the question. Otherwise the assistant will cite a section that did not apply on the relevant date.

### 5.4 Where it fits in production

Legal assistants fit well as a research acceleration tool for legal professionals always paired with mandatory human review before any output gets relied upon.

---

## 6. Examples

### 6.1 Beginner example

Start with plain retrieval. The snippet below indexes four simplified statute sections with BM25 keyword search and returns the best matching section IDs for a question. Keyword search works well for legal text because users often type the exact terms that appear in the provision.

```python
import re
from rank_bm25 import BM25Okapi

SECTIONS = [
    {"id": "ICA-2h", "text": "Indian Contract Act 1872 Section 2(h): An agreement enforceable by law is a contract."},
    {"id": "ICA-10", "text": "Indian Contract Act 1872 Section 10: All agreements are contracts if they are made by the free consent of parties competent to contract, for a lawful consideration and with a lawful object."},
    {"id": "ICA-73", "text": "Indian Contract Act 1872 Section 73: When a contract has been broken, the party who suffers by such breach is entitled to receive compensation for any loss or damage caused to him by the breach."},
    {"id": "LA-Art55", "text": "Limitation Act 1963 Schedule Article 55: The period of limitation for a suit for compensation for the breach of any contract is three years from when the contract is broken."},
]

def tokenize(text):
    return re.findall(r"[a-z0-9]+", text.lower())

bm25 = BM25Okapi([tokenize(s["text"]) for s in SECTIONS])

def search(question, k=2):
    scores = bm25.get_scores(tokenize(question))
    ranked = sorted(zip(scores, SECTIONS), key=lambda pair: pair[0], reverse=True)
    return [(s["id"], round(float(score), 2)) for score, s in ranked[:k] if score > 0]

print(search("How long do I have to file a suit for breach of contract compensation?"))
print(search("What makes an agreement a valid contract?"))
```

```text
[('LA-Art55', 1.25), ('ICA-10', 0.39)]
[('ICA-2h', 2.46), ('ICA-10', 0.29)]
```

### 6.2 Intermediate example

Next add a citation validator that runs before any answer reaches the user. It flags sentences with no citation and citations to sources that were never retrieved. It also checks that any quoted text appears word for word in the cited source.

```python
import re

retrieved = {
    "ICA-73": "When a contract has been broken, the party who suffers by such breach is entitled to receive compensation for any loss or damage caused to him by the breach.",
    "LA-Art55": "The period of limitation for a suit for compensation for the breach of any contract is three years from when the contract is broken.",
}

def check_citations(answer, sources):
    problems = []
    for sentence in re.split(r"(?<=\.)\s+", answer.strip()):
        cited = re.findall(r"\[([A-Za-z0-9-]+)\]", sentence)
        if not cited:
            problems.append(f"no citation: {sentence}")
        for source_id in cited:
            if source_id not in sources:
                problems.append(f"unknown source {source_id}")
        for quote in re.findall(r'"([^"]+)"', sentence):
            if not any(quote in sources.get(s, "") for s in cited):
                problems.append(f"quote not found verbatim: {quote}")
    return problems

good = 'A suit for breach must be filed within "three years from when the contract is broken" [LA-Art55].'
bad = 'The injured party gets compensation [ICA-73]. Courts always award double damages [SC-2019-441]. Punitive damages are common.'
print(check_citations(good, retrieved))
for problem in check_citations(bad, retrieved):
    print(problem)
```

```text
[]
unknown source SC-2019-441
no citation: Punitive damages are common.
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Legal technology products such as Thomson Reuters CoCounsel and Lexis+ AI link every answer to the cases and statutes it relied on and are sold as research accelerators that a lawyer must check. None of them claim to replace professional legal judgment.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable legal assistant pipeline. It retrieves with BM25 and scores faithfulness sentence by sentence. Any draft below a strict threshold goes to human review. The two model functions stand in for a real LLM call so you can see both paths without an API key.

```python
import re
from rank_bm25 import BM25Okapi

SECTIONS = [
    {"id": "ICA-73", "text": "When a contract has been broken, the party who suffers by such breach is entitled to receive compensation for any loss or damage caused to him by the breach."},
    {"id": "ICA-74", "text": "When a contract has been broken and a sum is named in the contract as the amount to be paid in case of such breach, the party complaining of the breach is entitled to receive reasonable compensation not exceeding the amount so named."},
    {"id": "LA-Art55", "text": "The period of limitation for a suit for compensation for the breach of any contract is three years from when the contract is broken."},
]
STOPWORDS = {"a", "an", "the", "of", "for", "is", "to", "in", "by", "any", "and", "such", "when", "has", "been", "be", "must", "within", "can", "you", "i", "how", "what", "do", "have", "so", "not"}

def tokens(text):
    return [t for t in re.findall(r"[a-z0-9]+", text.lower()) if t not in STOPWORDS]

index = BM25Okapi([tokens(s["text"]) for s in SECTIONS])

def retrieve(question, k=2):
    scores = index.get_scores(tokens(question))
    ranked = sorted(zip(scores, SECTIONS), key=lambda pair: pair[0], reverse=True)
    return {s["id"]: s["text"] for score, s in ranked[:k] if score > 0}

def sentence_support(sentence, sources):
    cited = re.findall(r"\[([A-Za-z0-9-]+)\]", sentence)
    claim = set(tokens(re.sub(r"\[[^\]]+\]", "", sentence)))
    if not cited or not claim or any(c not in sources for c in cited):
        return 0.0
    evidence = set(tokens(" ".join(sources[c] for c in cited)))
    return len(claim & evidence) / len(claim)

def faithfulness(answer, sources, min_support=0.8):
    sentences = [s for s in re.split(r"(?<=\.)\s+", answer.strip()) if s]
    supported = [s for s in sentences if sentence_support(s, sources) >= min_support]
    return len(supported) / len(sentences)

def legal_research_query(question, generate, strict_threshold=0.95):
    sources = retrieve(question)
    if not sources:
        return {"status": "requires_human_review", "reason": "no matching provision"}
    answer = generate(question, sources)
    score = faithfulness(answer, sources)
    if score < strict_threshold:
        return {"status": "requires_human_review", "draft": answer, "faithfulness": round(score, 2)}
    return {"status": "answered", "answer": answer, "cited": sorted(set(re.findall(r"\[([A-Za-z0-9-]+)\]", answer))), "faithfulness": round(score, 2)}

def careful_model(question, sources):
    return "A suit for compensation for breach of contract has a limitation period of three years from when the contract is broken [LA-Art55]."

def careless_model(question, sources):
    return ("A suit for compensation for breach of contract has a limitation period of three years from when the contract is broken [LA-Art55]. "
            "Courts usually extend this period by two more years for small businesses [LA-Art55].")

question = "How long do I have to file a suit for compensation after breach of contract?"
print(legal_research_query(question, careful_model))
print(legal_research_query(question, careless_model))
```

```text
{'status': 'answered', 'answer': 'A suit for compensation for breach of contract has a limitation period of three years from when the contract is broken [LA-Art55].', 'cited': ['LA-Art55'], 'faithfulness': 1.0}
{'status': 'requires_human_review', 'draft': 'A suit for compensation for breach of contract has a limitation period of three years from when the contract is broken [LA-Art55]. Courts usually extend this period by two more years for small businesses [LA-Art55].', 'faithfulness': 0.5}
```

### 7.2 Code explanation

- retrieve returns only sections with a positive BM25 score so an unrelated question goes straight to review instead of to the model.
- sentence_support gives zero to any sentence that has no citation or cites a source that was never retrieved. This catches invented case names.
- For cited sentences it measures how many content words of the claim appear in the cited text. This is a cheap lexical check. In production you would add an LLM judge or an NLI model as covered in the evaluation module.
- The threshold of 0.95 means a single unsupported sentence in a short answer is enough to send it for review. The careless model added a made up extension rule and dropped to 0.5.

### 7.3 Best coding practices

- Set faithfulness and confidence thresholds much stricter than typical applications given the domain's stakes.
- Always require citation to exact verifiable sources for every legal claim made.
- Let the model cite only IDs from the retrieved set and reject any ID it invents.
- Store the version date of every provision and pass the relevant date into retrieval.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- rank_bm25 or a hybrid of BM25 and dense search since exact legal terms and section numbers matter a lot.
- RAGAS and TruLens both covered in the evaluation module for measuring faithfulness.
- Legal databases such as Indian Kanoon which offers a paid API and SCC Online or Manupatra for reported Indian judgments.

### 8.2 Frameworks

Legal technology platforms increasingly build on RAG techniques always paired with mandatory professional review workflows.

### 8.3 Tools

Citator tools such as Shepard's on Lexis and KeyCite on Westlaw tell a lawyer whether a cited case is still good law or has been overruled. A production assistant should run a similar check so it never relies on a judgment that a higher court has reversed.

### 8.4 When to use each

Build a legal assistant only with rigorous grounding strict thresholds and mandatory human review as core non-negotiable design principles.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Significantly accelerates legal research finding relevant statutes and precedent faster.
- Rigorous grounding requirements make outputs more trustworthy as a starting point for professional review.

### 9.2 Drawbacks

- A grounding failure in this domain carries serious potential real-world consequences.
- Strict thresholds mean more cases get flagged for human review limiting full automation.

### 9.3 Trade-offs

A legal assistant trades some automation coverage for the strict reliability the domain genuinely demands.

### 9.4 Common mistakes

- Using typical less strict faithfulness thresholds inappropriate for a high-stakes legal context.
- Positioning the tool as a replacement for professional legal judgment rather than a research accelerator.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice always requires mandatory human review by a qualified professional before any legal assistant output gets relied upon.

### 10.2 Optimization techniques

Use versioning covered in an earlier module rigorously since outdated legal provisions could seriously mislead users.

### 10.3 Performance recommendations

Set faithfulness thresholds significantly stricter than typical applications accepting more human review in exchange for reliability.

---

## 11. Real Company Usage

### 11.1 Thomson Reuters CoCounsel

Thomson Reuters acquired Casetext in 2023 and sells its CoCounsel assistant for legal research and document review. It drafts and summarises with links to sources and the lawyer checks the result.

### 11.2 LexisNexis Lexis+ AI

LexisNexis offers Lexis+ AI which answers research questions in plain language and shows the cases and statutes behind each answer.

### 11.3 Harvey

Harvey is a legal AI company built on OpenAI models. Large law firms such as Allen and Overy which is now A&O Shearman adopted it in 2023 for drafting and research with lawyers reviewing every output.

### 11.4 Stanford hallucination study

A 2024 study by Stanford RegLab and HAI tested leading legal research tools. Even the RAG based products from LexisNexis and Thomson Reuters gave wrong or misgrounded answers on roughly 17 to 33 percent of test queries. RAG reduces hallucination in legal work but does not remove it.

### 11.5 Mata v. Avianca

In Mata v. Avianca in 2023 a US federal judge fined two lawyers who filed a brief citing court decisions that ChatGPT had invented. It is now the standard warning for why every legal citation must be checked against a real source.

### 11.6 Supreme Court of India SUPACE

The Supreme Court of India launched SUPACE in 2021 as an AI tool that helps judges read case files and pull out relevant facts and precedents. The decision itself always stays with the judge.

### 11.7 Production architecture

A typical production legal assistant applies strict faithfulness thresholds comprehensive citation and mandatory professional review before any output gets used.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a legal research assistant with strict faithfulness checking and mandatory review flagging.

### 12.2 Step-by-step implementation

1. Build a small knowledge base from sample statutes or case summaries.
2. Implement retrieval and answer generation with mandatory citation.
3. Add a strict faithfulness check significantly stricter than a typical application.
4. Test with questions of varying difficulty and confirm uncertain cases get correctly flagged for review.

### 12.3 Production-ready approach

A production-ready approach maintains rigorous versioning of legal content applies strict thresholds and always requires professional review before use.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is using default typical faithfulness thresholds inappropriate for the strict reliability legal research demands.

### 13.2 Debugging techniques

If a generated citation looks questionable open the cited section and compare it with the sentence that cites it. Check the retrieval log first. If the right section was never retrieved fix the index or the query. If it was retrieved but the model misread it tighten the prompt and the support check.

### 13.3 Monitoring

Monitor faithfulness scores and human review rates closely treating any concerning pattern as a serious urgent issue.

### 13.4 Logging

Log every legal research query answer and citation comprehensively providing a thorough audit trail for professional review.

### 13.5 Security

Legal documents often contain privileged client communication and personal data. Communication between a client and an advocate is protected under Section 132 of the Bharatiya Sakshya Adhiniyam 2023 and personal data falls under the Digital Personal Data Protection Act 2023. Apply the document level access control covered in an earlier module so each user retrieves only the matters they are allowed to see.

### 13.6 Cost optimization

Accept the higher cost of stricter checking and more frequent human review as a necessary trade-off for this high-stakes domain.

---

## 14. Summary

### 14.1 Key takeaways

- A legal assistant applies RAG to legal research with strict grounding and citation requirements.
- It requires significantly stricter faithfulness thresholds than typical RAG applications.
- Mandatory human review by a qualified professional is a core non-negotiable design principle.

### 14.2 Important points to remember

- Set faithfulness thresholds much stricter than typical applications.
- Always require professional review before output gets relied upon.
- The next lesson covers healthcare assistants designing a system for medical information support.

### 14.3 Quick revision

A legal assistant applies RAG to legal research with strict grounding comprehensive citation and mandatory human review given the serious consequences of a mistake in this domain. The next lesson covers healthcare assistants exploring similarly high-stakes design considerations for medical information support.

