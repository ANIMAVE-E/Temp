# Citation Generation

*AI Engineer › AI Agent Development › Agentic RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-citation-generation

An answer is more useful when a reader can check it. A citation points from a sentence to the exact place it came from. Good citations let a customer or a lawyer or an auditor open the rule and read it for themselves. Models happily invent citations that look real. **Citation generation** gives every passage an ID and asks the model to use those IDs. Code then checks that each ID exists and that the quoted words really appear there. Only then are the citations turned into clean references with the rule and page.

![Citation generation. Passages with IDs go to a model that writes each sentence with an ID and a quote. A check asks whether the ID exists and the quote is exact. If so the references are numbered with rule and page and go into the letter. If not the sentence is dropped](../images/aad-citation-generation/overview.png)

*The model cites IDs and not free text. Code checks each one before it becomes a reference.*

This lesson shows how source details travel through the pipeline and how to ask a model to cite. You will also see how to check citations in code. A Python example then builds a loan letter with numbered references and rejects an invented one.

---

## 1. Understanding Citations

These words describe citations in a RAG system.

- **Citation:** A pointer from part of an answer to the source it came from.
- **Passage ID:** A short label such as c1 given to each retrieved passage.
- **Inline marker:** A small number in the sentence such as [1].
- **Reference list:** The full source details for each marker such as rule and page.
- **Quote:** The exact words from the passage that back the sentence.
- **Granularity:** How exact a citation is. A document or a page or a sentence.
- **Fabricated citation:** A reference that looks real but points to nothing.

> 💡 **Think of It Like This**
> 
> Think of a student at a college in Haldwani writing a project report. Every claim has a footnote with the book and the page number. The examiner can pick any footnote and open that book.
> 
> If a footnote points to a page that does not exist the whole report loses trust. One made up reference makes the examiner doubt all the others.
> 
> **The footnote number is the inline marker. The list at the end is the reference list. A made up reference is a fabricated citation.**

---

## 2. A Real Story: Rule 9.4 Did Not Exist

Haldwani is the commercial gateway to the Kumaon hills. Cooperative banks there give gold loans to traders and farmers from across the region.

### 2.1 The Setup

A cooperative bank in Haldwani used an assistant to help loan officers draft letters to customers. Every letter had to quote the rule behind each decision. Branch manager Deepak Joshi asked for this so that customers could see the basis of any charge. Developer Kavita Pant passed the top manual passages to the model and asked it to quote the rule.

### 2.2 What Went Wrong

A letter to a customer said that renewal needed the branch manager's approval as per Rule 9.4. The customer's lawyer asked for a copy of that rule. There was no Rule 9.4 in the manual. The model had written a number that looked right. The bank had to withdraw the letter and apologise.

Auditors then found the same pattern in other letters. Some quoted rule numbers from the right chapter but the wrong line. Nobody could trace a sentence back to the passage it came from.

![Two rows. Unchecked as per Rule 9.4 led to no such rule existing. Checked Rule 4.2 page 18 lets anyone open the exact page](../images/aad-citation-generation/bad-good.png)

*A citation is only worth something if it leads to a real page.*

### 2.3 Making Citations Checkable

Kavita changed how passages reached the model and what came back.

> 💡 **Step by Step**
> 
> - Every passage now carries a short ID and its rule number and page.
> - The model sees only the IDs and is told to end each sentence with one ID and the exact words it used.
> - Code checks that the ID exists and that the quoted words appear in that passage.
> - A sentence that fails either check is dropped from the letter.
> - The passing IDs are turned into numbered references with the rule and page.

---

## 3. Keeping Source Details Through the Pipeline

A citation is only possible if the source details survive every step from indexing to the answer.

- **At indexing:** Store the document name and section and page and version with every chunk.
- **At retrieval:** Return those details with the text.
- **At compression:** Kept sentences must keep the ID of the chunk they came from.
- **In the prompt:** Show short IDs and not long names. The model copies c1 far more safely than a long rule title.
- **In the answer:** Turn IDs back into full details in code and not in the model.

> **Golden Rule**
> 
> Let the model cite only short IDs and let code expand them into rule and page. A model that writes the rule number itself can invent one.

---

## 4. Asking the Model to Cite

A clear instruction and a fixed output shape make citations reliable.

- **Allow only given IDs:** Tell the model to use only the listed passages.
- **Cite per sentence:** Each sentence gets its own ID so a wrong one is easy to find.
- **Ask for the exact words:** A short quote from the passage makes checking simple.
- **Allow no answer:** Tell the model to say it has no source when none fits.
- **Use structured output:** JSON with sentence and ID and quote is easier to check than free text.

Some model APIs now do part of this work for you. Anthropic's Messages API has a citations option for documents that returns the exact cited text and its location with each part of the answer. OpenAI's file search tool attaches file citation annotations to the reply. These remove most invented quotes. Keep your own ID check and quote check anyway because your letter must point to your rule and page and an API feature cannot know which rules your bank treats as current.

Citations can point at different levels. More exact ones cost more to build and are worth far more to the reader.

![Three levels of citation. Document level names the Loan Manual. Section and page names Rule 4.2 page 18. Exact quote gives limited to 75 percent of the gold value](../images/aad-citation-generation/levels.png)

*More exact citations take more work to build. They also let a reader check an answer in seconds.*

---

## 5. Checking and Showing Citations

Citation checks are simple code and catch the most damaging errors.

| Check | Catches | On Failure |
|---|---|---|
| ID exists | Invented sources such as Rule 9.4 | Drop the sentence |
| Quote is word for word | Misread or made up details | Drop the sentence or ask again |
| Numbers match the quote | A wrong figure beside a right source | Drop the sentence |
| Every sentence has a citation | Claims with no support | Remove or mark as not sourced |

This is different from **Source Verification**. That lesson asks whether a trusted source supports the claim. This lesson makes sure the pointer itself is real and exact. Good systems do both.

When showing citations number them in the order they first appear. Link each one to the page if you can. A reader should reach the source in one click.

---

## 6. Build a Cited Letter in Python

This example builds the prompt with passage IDs and takes a scripted model answer with four sentences. Two sentences are fine. One has a quote that is not in its passage and one cites a passage that does not exist. Code drops those two and numbers the references.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
CHUNKS = {
    "c1": {"source": "Loan Manual Rule 4.2", "page": 18, "text": "Gold loans are limited to 75 percent of the gold value."},
    "c2": {"source": "Loan Manual Rule 4.3", "page": 18, "text": "The period of a gold loan is 12 months and it can be renewed once."},
    "c3": {"source": "Loan Manual Rule 7.1", "page": 31, "text": "A penalty of 2 percent a year applies on overdue amounts."},
    "c4": {"source": "Circular 2026-08", "page": 2, "text": "From 1 August 2026 the penalty on gold loans is reduced to 1 percent a year."},
}

QUESTION = "What is the limit on a gold loan and what is the penalty if it is overdue?"


def build_prompt(question):
    lines = [f"[{cid}] {c['text']}" for cid, c in CHUNKS.items()]
    return "Answer using only these passages. After each sentence give the passage ID and the exact words you used.\n" + \
           "\n".join(lines) + f"\nQuestion: {question}"


def llm_answer(prompt):
    return [
        {"text": "A gold loan is limited to 75 percent of the gold value.", "cite": "c1", "quote": "limited to 75 percent of the gold value"},
        {"text": "The overdue penalty is 1 percent a year since August 2026.", "cite": "c4", "quote": "reduced to 1 percent a year"},
        {"text": "Gold loans run for 18 months.", "cite": "c2", "quote": "period of a gold loan is 18 months"},
        {"text": "Renewal needs the approval of the branch manager.", "cite": "c9", "quote": "approval of the branch manager"},
    ]


def check(sentence):
    chunk = CHUNKS.get(sentence["cite"])
    if chunk is None:
        return f"passage {sentence['cite']} does not exist"
    if sentence["quote"].lower() not in chunk["text"].lower():
        return f"quote is not in {sentence['cite']}"
    return None


print("Prompt given to the model")
print(build_prompt(QUESTION))
print()
print("Checking each sentence")
good = []
for s in llm_answer(build_prompt(QUESTION)):
    problem = check(s)
    print(f"  {'DROP' if problem else 'KEEP'}  {s['text']}  [{s['cite']}]")
    if problem:
        print(f"        {problem}")
    else:
        good.append(s)

numbers, refs, parts = {}, [], []
for s in good:
    if s["cite"] not in numbers:
        numbers[s["cite"]] = len(numbers) + 1
        c = CHUNKS[s["cite"]]
        refs.append(f"[{numbers[s['cite']]}] {c['source']}, page {c['page']}")
    parts.append(f"{s['text'][:-1]} [{numbers[s['cite']]}].")
print()
print("Final answer")
print(f"  {' '.join(parts)}")
print("References")
for r in refs:
    print(f"  {r}")
```

### 6.2 What You Will See

Save the file as `cited_letter.py` and run `python cited_letter.py`.

```text
Prompt given to the model
Answer using only these passages. After each sentence give the passage ID and the exact words you used.
[c1] Gold loans are limited to 75 percent of the gold value.
[c2] The period of a gold loan is 12 months and it can be renewed once.
[c3] A penalty of 2 percent a year applies on overdue amounts.
[c4] From 1 August 2026 the penalty on gold loans is reduced to 1 percent a year.
Question: What is the limit on a gold loan and what is the penalty if it is overdue?

Checking each sentence
  KEEP  A gold loan is limited to 75 percent of the gold value.  [c1]
  KEEP  The overdue penalty is 1 percent a year since August 2026.  [c4]
  DROP  Gold loans run for 18 months.  [c2]
        quote is not in c2
  DROP  Renewal needs the approval of the branch manager.  [c9]
        passage c9 does not exist

Final answer
  A gold loan is limited to 75 percent of the gold value [1]. The overdue penalty is 1 percent a year since August 2026 [2].
References
  [1] Loan Manual Rule 4.2, page 18
  [2] Circular 2026-08, page 2
```

### 6.3 How the Code Works

1. **CHUNKS.** Four passages each with a short ID and its source and page.
2. **build_prompt.** Shows only IDs and text to the model and asks for an ID and exact words per sentence.
3. **llm_answer.** The stand in model. It returns sentences with IDs and quotes. Two of them are wrong on purpose.
4. **check.** Fails a sentence whose ID does not exist or whose quote is not in the passage.
5. **The numbering loop.** Gives each cited passage a number in order of first use and builds the references in code.

Look at the sentence about 18 months. Its passage was real but the quote was not. The check caught a wrong detail that a plain ID check would miss.

### 6.4 Try These Changes Yourself

1. Add a passage c9 and see the renewal sentence pass the ID check and fail the quote check.
2. Make the second sentence cite c3 with the quote 2 percent a year and change its text to say 2 percent. It passes every check here. Citation checks cannot tell that circular c4 replaced c3 which is why Source Verification is also needed.
3. Add a check that a sentence's numbers must also appear in the quote.

---

## 7. Common Mistakes

Citation features often look done long before they are safe.

### 7.1 Mistakes Teams Make

- Letting the model write rule numbers or titles by itself.
- Dropping page and section details when chunks are created.
- Showing citations without checking that they exist.
- Accepting a quote that is close to the passage but not exact.
- Citing a whole document when the reader needs a page.
- Losing passage IDs during compression.

> **Golden Rule**
> 
> Treat every citation as untrusted until code has checked it. A believable fake citation does more damage than no citation at all.

---

## 8. Interview Questions

These questions check whether you can generate reliable citations.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why give passages short IDs? | The model copies IDs safely and code expands them into full details. |
| What stops fabricated citations? | Checking that every cited ID exists among the given passages. |
| Why ask for an exact quote? | Code can confirm the words appear in the passage. |
| How must source details be handled? | Stored with each chunk and kept through every pipeline step. |
| How is this different from source verification? | Verification checks support for a claim. Citation checks confirm the pointer is real and exact. |
| How should citations be numbered? | In order of first appearance with a reference list built in code. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Give each passage a short ID and keep its source details.
- Ask for an ID and exact words with every sentence.
- Check that IDs exist and quotes are word for word.
- Build the references in code and not in the model.
- Use page or sentence level citations wherever readers need to check.

### 9.2 What Comes Next

Documents are not the only source an agent can use. The next lesson **Combining RAG with Agent Tools** shows how retrieval works alongside tools like databases and calculators.

