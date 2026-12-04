# Chunking

*AI Engineer › LangGraph › RAG Integration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/chunking

Document Loading produced whole documents and Embeddings showed how text becomes a vector. Chunking is the step between them. It splits each document into smaller pieces before they are embedded. A whole document is usually the wrong unit for retrieval. One vector cannot represent ten different topics well and a whole document wastes the model's context on text the question did not need.

Chunk size and overlap are design decisions and not defaults to copy. They decide whether retrieval returns the one paragraph that answers a question or a blurry mix of several sections.

![One large document split into smaller pieces each chunk embedded and indexed separately](../images/chunking/1786089960526-353056343.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> An HR team in Bengaluru indexed each 30 page policy PDF as a single vector. When an employee asked about maternity leave the search returned the full leave policy. The model then had to find two relevant lines inside 12,000 words. It often quoted the wrong section. After the team split the policies into chunks of about one paragraph each the search returned the maternity leave paragraph itself and answers became short and correct.

### 1.2 The business problem

> 💡 **The business problem**
> 
> An embedding of a long document averages many topics into one vector. So it matches no single question strongly. Large retrieved texts also raise token cost and latency on every request and give the model more room to pick the wrong detail.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Chunking turns documents into focused pieces that each say one thing. Retrieval can then return the exact passage a question needs and the model gets a short and relevant context.

---

## 2. Core Concepts

### 2.1 The size tradeoff

Chunks that are too small lose the context needed to understand them. A chunk that says "This applies only after 6 months" is useless without the sentence before it. Chunks that are too large blend topics and waste tokens. Common starting points are about 200 to 500 tokens or about 800 to 2000 characters for prose. Shorter chunks suit FAQ style content and longer chunks suit dense technical text. Also check your embedding model's input limit. Many open models accept only 512 tokens and silently cut off anything longer.

### 2.2 Splitting on natural boundaries

RecursiveCharacterTextSplitter from the langchain_text_splitters package tries a list of separators in order. The default list is a blank line then a newline then a space and finally single characters. It splits on the first separator and only moves to the next one when a piece is still larger than chunk_size. So paragraphs stay whole when they fit. Note that chunk_size counts characters by default and not tokens. Use RecursiveCharacterTextSplitter.from_tiktoken_encoder to measure in tokens instead. Adding ". " to the separators list keeps sentences whole when a paragraph is too long.

### 2.3 Overlap between chunks

chunk_overlap repeats some text from the end of one chunk at the start of the next. A fact that falls on a boundary then appears whole in at least one chunk. About 10 to 20 percent of chunk_size is a common choice. The splitter builds overlap from whole pieces so the actual overlap can be smaller than you set or even zero when the last piece is longer than chunk_overlap. Overlap also adds storage and embedding cost because some text is embedded twice.

### 2.4 Preserving metadata through chunking

split_documents copies each document's metadata such as source and page onto every chunk. Citation Generation later in this module depends on it. Setting add_start_index=True also records where each chunk starts in the original text as start_index. Structure aware splitters add more. MarkdownHeaderTextSplitter puts the section headings into each chunk's metadata.

| Setting | What It Controls | Typical Starting Point |
|---|---|---|
| chunk_size | Maximum chunk length in characters by default | 800 to 2000 characters for prose |
| chunk_overlap | Text repeated between neighbouring chunks | 10 to 20 percent of chunk_size |
| separators | Boundaries tried in order before cutting | Blank line then newline then sentence end then space |
| add_start_index | Records each chunk's position in the source | True when you need precise citations |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load documents as in the Document Loading topic.
> - Split by structure first when the content has headings such as Markdown or HTML.
> - Split by size with RecursiveCharacterTextSplitter and choose chunk_size and chunk_overlap.
> - Print a sample of chunks and read them. Check that sentences are whole and metadata is present.
> - Embed and index the chunks and test retrieval with real questions.

![Chunks too small losing surrounding context versus chunks too large diluting relevance and wasting tokens](../images/chunking/1786089962587-312347758.png)

---

## 4. Architecture & System Design

### 4.1 Overlap protecting boundary content

Chunking runs in the offline indexing pipeline before Embeddings. It is cheap to run but expensive to change later because every new chunking choice means re-embedding the whole collection. So keep the splitter settings in one config and store them with the index just like the embedding model name.

Overlap protects ideas that sit on a boundary. The figure below shows a sentence that would be cut in half without overlap. With overlap it appears whole in the second chunk. For structured content combine two splitters. First split by headings so each section stays together and carries its heading in metadata. Then split long sections by size.

![Overlapping chunks a sentence at a boundary staying intact somewhere](../images/chunking/1786089964271-964752303.png)

---

## 5. Examples

### 5.1 A simple example

Splitting a short policy with a small chunk_size and the default separators. There are no blank lines or newlines so the splitter falls back to spaces and cuts sentences in the middle.

```python
from langchain_text_splitters import RecursiveCharacterTextSplitter
from langchain_core.documents import Document

document = Document(
    page_content=(
        "Our return policy allows items to be returned within 30 days of purchase. "
        "Items must be in original condition with tags attached. "
        "Refunds are processed within 5 to 7 business days after we receive the item. "
        "Shipping costs for returns are the customer's responsibility unless the item was defective."
    ),
    metadata={"source": "policy.pdf"},
)

splitter = RecursiveCharacterTextSplitter(chunk_size=100, chunk_overlap=20)
chunks = splitter.split_documents([document])

for i, chunk in enumerate(chunks):
    print(f"Chunk {i}: {chunk.page_content}")
    print(f"Metadata: {chunk.metadata}\n")
```

Output:

```text
Chunk 0: Our return policy allows items to be returned within 30 days of purchase. Items must be in original
Metadata: {'source': 'policy.pdf'}

Chunk 1: must be in original condition with tags attached. Refunds are processed within 5 to 7 business days
Metadata: {'source': 'policy.pdf'}

Chunk 2: to 7 business days after we receive the item. Shipping costs for returns are the customer's
Metadata: {'source': 'policy.pdf'}

Chunk 3: are the customer's responsibility unless the item was defective.
Metadata: {'source': 'policy.pdf'}
```

The 20 character overlap repeats a few words such as "must be in original" at the start of the next chunk. But every chunk starts or ends mid sentence. A chunk that begins "to 7 business days" embeds poorly and reads poorly in a prompt.

### 5.2 A slightly bigger example

The same text with a sentence separator and a larger size. keep_separator="end" keeps the full stop with its sentence and add_start_index records positions.

```python
from langchain_core.documents import Document
from langchain_text_splitters import RecursiveCharacterTextSplitter

document = Document(
    page_content=(
        "Our return policy allows items to be returned within 30 days of purchase. "
        "Items must be in original condition with tags attached. "
        "Refunds are processed within 5 to 7 business days after we receive the item. "
        "Shipping costs for returns are the customer's responsibility unless the item was defective."
    ),
    metadata={"source": "policy.pdf", "page": 2},
)

splitter = RecursiveCharacterTextSplitter(
    chunk_size=160,
    chunk_overlap=60,
    separators=["\n\n", "\n", ". ", " ", ""],
    keep_separator="end",
    add_start_index=True,
)
for chunk in splitter.split_documents([document]):
    print(chunk.metadata, "|", chunk.page_content)
```

Output:

```text
{'source': 'policy.pdf', 'page': 2, 'start_index': 0} | Our return policy allows items to be returned within 30 days of purchase. Items must be in original condition with tags attached.
{'source': 'policy.pdf', 'page': 2, 'start_index': 74} | Items must be in original condition with tags attached. Refunds are processed within 5 to 7 business days after we receive the item.
{'source': 'policy.pdf', 'page': 2, 'start_index': 207} | Shipping costs for returns are the customer's responsibility unless the item was defective.
```

Every chunk is now made of whole sentences and keeps the source and page metadata. The second chunk repeats the sentence about original condition as overlap. The third chunk has no overlap because the sentence before it is longer than 60 characters. Overlap is built from whole pieces only.

For content with headings split by structure first. MarkdownHeaderTextSplitter turns each section into a Document with its headings in metadata. A size splitter then handles any long section.

```python
from langchain_text_splitters import MarkdownHeaderTextSplitter, RecursiveCharacterTextSplitter

handbook = """# Leave Policy
## Vacation
Employees receive 20 days of paid vacation each year. Unused days can be carried forward up to 10 days.
## Sick Leave
Employees get 12 days of sick leave each year. A doctor's note is needed for more than 2 days in a row.
# Remote Work
Employees may work remotely up to 3 days per week with manager approval in the HR portal.
"""

header_splitter = MarkdownHeaderTextSplitter(headers_to_split_on=[("#", "section"), ("##", "subsection")])
sections = header_splitter.split_text(handbook)

size_splitter = RecursiveCharacterTextSplitter(chunk_size=300, chunk_overlap=30)
chunks = size_splitter.split_documents(sections)

for chunk in chunks:
    print(chunk.metadata, "->", chunk.page_content[:45])
```

Output:

```text
{'section': 'Leave Policy', 'subsection': 'Vacation'} -> Employees receive 20 days of paid vacation ea
{'section': 'Leave Policy', 'subsection': 'Sick Leave'} -> Employees get 12 days of sick leave each year
{'section': 'Remote Work'} -> Employees may work remotely up to 3 days per
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A payments company split its API reference by endpoint heading so each chunk described one endpoint with its parameters and errors. The endpoint path was stored in metadata. A question about refund webhooks then retrieved that one endpoint section instead of a page covering dozens of unrelated endpoints. The team sized chunks in tokens to stay well inside their embedding model's input limit.

---

## 6. Code Implementation

A token based splitter for a handbook with headed sections. Sizes are measured with the same tokenizer family used by OpenAI models so the numbers match what the model will see.

```python
import tiktoken
from langchain_core.documents import Document
from langchain_text_splitters import RecursiveCharacterTextSplitter

handbook = Document(
    page_content=(
        "Vacation Policy\n"
        "Employees receive 20 days of paid vacation each year. Days are credited monthly from the joining date. "
        "Up to 10 unused days can be carried forward to the next year.\n\n"
        "Health Benefits\n"
        "Health insurance starts on the first day of employment. The company pays 80 percent of the premium. "
        "Parents can be added to the policy during the yearly enrolment window.\n\n"
        "Remote Work\n"
        "Employees may work remotely up to 3 days per week. Requests need manager approval in the HR portal."
    ),
    metadata={"source": "employee_handbook.pdf"},
)

splitter = RecursiveCharacterTextSplitter.from_tiktoken_encoder(
    encoding_name="cl100k_base",
    chunk_size=45,
    chunk_overlap=10,
    separators=["\n\n", "\n", ". ", " ", ""],
    keep_separator="end",
    add_start_index=True,
)
chunks = splitter.split_documents([handbook])

encoding = tiktoken.get_encoding("cl100k_base")
for chunk in chunks:
    tokens = len(encoding.encode(chunk.page_content))
    print(f"[{tokens} tokens, start {chunk.metadata['start_index']}] {chunk.page_content!r}")
```

Output:

```text
[39 tokens, start 0] 'Vacation Policy\nEmployees receive 20 days of paid vacation each year. Days are credited monthly from the joining date. Up to 10 unused days can be carried forward to the next year.'
[37 tokens, start 182] 'Health Benefits\nHealth insurance starts on the first day of employment. The company pays 80 percent of the premium. Parents can be added to the policy during the yearly enrolment window.'
[24 tokens, start 370] 'Remote Work\nEmployees may work remotely up to 3 days per week. Requests need manager approval in the HR portal.'
```

Each section fits under 45 tokens so the splitter keeps each one whole at the blank line separator. No overlap was needed because no section was cut. The heading stays inside its chunk which helps both the embedding and the reader.

---

## 7. Libraries & Ecosystem

- langchain_text_splitters.RecursiveCharacterTextSplitter for general prose with from_tiktoken_encoder for token based sizes.
- MarkdownHeaderTextSplitter and HTMLHeaderTextSplitter for splitting by headings with headings kept in metadata.
- RecursiveCharacterTextSplitter.from_language for source code which splits on functions and classes first.
- SemanticChunker in the langchain_experimental package which places boundaries where embedding similarity between sentences drops.
- tiktoken for counting tokens so chunk sizes match your model's limits.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Retrieval returns the specific passage a question needs and not a whole document.
- Prompts stay short which lowers cost and latency and reduces distraction.
- Overlap and sentence aware separators protect facts that sit on boundaries.

### 8.2 Limitations

- No chunk size suits every collection so you must test with real questions.
- A chunk can lose meaning that depended on text far away such as a pronoun or a heading on a previous page.
- Overlap increases the number of vectors and the embedding cost.
- Tables and code are easy to break with plain character splitting and need structure aware splitters.

### 8.3 Alternatives to consider

Semantic chunking chooses boundaries by meaning instead of size. Parent document retrieval searches small chunks but returns their larger parent section to the model. Once you have good chunks the next topic Context Injection covers how to place the retrieved chunks into the model's prompt.

---

## 9. Best Practices

- Split by structure first and by size second.
- Size chunks in tokens when you need to respect an embedding model's input limit.
- Keep headings inside chunks or in metadata so a chunk makes sense on its own.
- Start with an overlap of about 10 to 20 percent and read sample chunks before indexing.
- Store chunk settings with the index and re-embed everything when they change.

---

## 10. Real Company Usage

LangChain's RAG tutorials split loaded web pages with RecursiveCharacterTextSplitter using chunk_size 1000 and chunk_overlap 200 with add_start_index set to True. Many teams start from those values and then tune them.

LlamaIndex uses a SentenceSplitter by default for its node parsing which also keeps sentences whole while targeting a token size. Both frameworks steer users toward boundary aware splitting rather than fixed character cuts.

Teams indexing structured content such as API references or contracts commonly split along headings or clause numbers first. They store the heading path in metadata and use it for filtering and for citations.

---

## 11. Hands-on Project

Here is a small chunk size experiment. It indexes the same handbook with three chunk sizes and checks whether the top retrieved chunk contains the expected answer for four test questions. It also prints how much text each chunk carries.

```python
from langchain_core.documents import Document
from langchain_core.vectorstores import InMemoryVectorStore
from langchain_openai import OpenAIEmbeddings
from langchain_text_splitters import RecursiveCharacterTextSplitter

handbook = Document(
    page_content=(
        "Vacation Policy\n"
        "Employees receive 20 days of paid vacation each year. Days are credited monthly from the joining date. "
        "Up to 10 unused days can be carried forward to the next year.\n\n"
        "Health Benefits\n"
        "Health insurance starts on the first day of employment. The company pays 80 percent of the premium. "
        "Parents can be added to the policy during the yearly enrolment window.\n\n"
        "Remote Work\n"
        "Employees may work remotely up to 3 days per week. Requests need manager approval in the HR portal.\n\n"
        "Laptop Policy\n"
        "Every employee gets a company laptop on day one. Lost laptops must be reported to IT within 24 hours."
    ),
    metadata={"source": "employee_handbook.pdf"},
)

test_questions = {
    "How many vacation days can I carry forward?": "10 unused days",
    "Who pays for health insurance?": "80 percent",
    "How many days a week can I work from home?": "3 days per week",
    "What should I do if I lose my laptop?": "within 24 hours",
}

embeddings = OpenAIEmbeddings(model="text-embedding-3-small")

for chunk_size in [60, 200, 2000]:
    splitter = RecursiveCharacterTextSplitter(
        chunk_size=chunk_size, chunk_overlap=chunk_size // 5, separators=["\n\n", "\n", ". ", " ", ""], keep_separator="end"
    )
    chunks = splitter.split_documents([handbook])
    store = InMemoryVectorStore.from_documents(chunks, embeddings)
    hits = 0
    for question, answer in test_questions.items():
        top = store.similarity_search(question, k=1)[0]
        hits += answer in top.page_content
    avg_len = sum(len(c.page_content) for c in chunks) // len(chunks)
    print(f"chunk_size={chunk_size:>4}: {len(chunks)} chunks, avg {avg_len} chars, answer found {hits}/{len(test_questions)}")
```

Run this with an OPENAI_API_KEY set. Look at both numbers on each line. At 60 characters the handbook breaks into 16 tiny chunks and the section headings become chunks of their own. Some sentences are cut so expect misses. At 2000 characters the whole handbook is one chunk. It always contains the answer but every question would send all 598 characters to the model. The middle size gives one focused section per question and should find all or nearly all answers. This is how you tune chunking on your own data. Measure answer hits and chunk length together.

---

## 12. Production Tips & Debugging

- Print and read 20 random chunks before indexing. Broken sentences and orphan headings are easy to spot by eye.
- Check the distribution of chunk lengths. Many very short chunks usually mean a separator is splitting too eagerly.
- Confirm every chunk has source metadata before embedding.
- When answers are incomplete check whether the needed fact was split across two chunks and raise overlap or chunk size.
- Remember that chunk_size is in characters unless you used a token based constructor.

> **Common mistake**
> 
> Embedding whole long documents as single units or copying a chunk size without checking it. Whole documents give blurry vectors that match no question well. Copied sizes may cut every sentence in half or exceed the embedding model's input limit so that the end of each chunk is silently ignored.

---

## 13. Summary

Chunking splits documents into focused pieces so retrieval can return exactly the passage a question needs.

- RecursiveCharacterTextSplitter keeps paragraphs and sentences whole when you give it the right separators.
- chunk_size counts characters by default and from_tiktoken_encoder switches to tokens.
- Overlap protects boundary facts and metadata carries through split_documents for later citations.
- Tune chunk size by measuring retrieval on real questions.
- The next topic Context Injection covers placing retrieved chunks into the model's prompt.

