# Multi-Modal RAG

*AI Engineer › RAG & Vector Search › Advanced RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/multi-modal-rag

The previous lesson covered knowledge graph RAG where a model writes graph queries for exact answers. This final lesson of the advanced RAG module covers multi-modal RAG. Real documents are full of diagrams and charts and screenshots and photos. Multi-modal RAG makes that visual content searchable and lets a vision capable model read it while answering.

![Text images and other media all part of retrieval and generation across modalities as in multi-modal RAG](../images/multi-modal-rag/1785845227367-455641158.png)

*This is exactly what multi-modal RAG does: it extends retrieval and generation beyond text to images and other media.*

---

## 1. Introduction

### 1.1 What is it?

Multi-modal RAG is retrieval augmented generation where the knowledge base and sometimes the question include more than text. Usually that means images such as figures and scanned pages and product photos. Tables and audio and video are handled the same way once they are turned into something searchable.

There are three common ways to build it. First you can turn every image into text with a vision language model and index that text with normal text RAG. Second you can use a shared embedding model such as CLIP that puts text and images in one vector space so a text question can find an image directly. Third you can embed whole page screenshots with a document retrieval model such as ColPali and send the matching page images to a vision model. All three end the same way. The retrieved text and images go to a model that can read both.

### 1.2 Why does it exist?

Text only RAG throws away everything that is not text. When a PDF is parsed into text the flowchart on page 3 becomes nothing and the chart on page 8 becomes a few axis labels. Questions like what comes after the quality check in the refund flow or which port is the WAN port can only be answered from the picture.

### 1.3 Why should you learn it?

Most enterprise documents in India are mixed. Insurance policy PDFs have tables. Telecom and appliance manuals have labelled diagrams. Retail catalogues are mostly photos. Knowing how to make these searchable is now a routine part of building RAG systems and vision capable models such as GPT-5 and Gemini and Claude make the generation side easy.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think about assembling a flat pack bookshelf. The text says attach panel B to panel C with screw 4. You only understand it by looking at the drawing that shows where panel B is. A good helper reads the instructions and looks at the drawing together. Multi-modal RAG gives the model both the paragraph and the drawing.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A broadband company has a 60 page router manual. Half of the useful facts sit in labelled photos and wiring diagrams. Its support bot is built on text RAG. When customers ask which port the fibre cable goes into the bot quotes a paragraph about ports in general and gets it wrong. Indexing the figures and passing the right one to a vision model lets the bot answer from the labelled photo.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Charts and diagrams and photos often hold the one fact a user needs. A text parser cannot see them and a text embedding cannot match them. Without multi-modal RAG that knowledge is invisible to retrieval even though it is sitting in the documents.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Modality | A type of data such as text or image or audio |
| Multi-modal RAG | RAG whose knowledge base or question includes more than one modality |
| Shared embedding space | A vector space where text and images are embedded by one model (such as CLIP) so their vectors can be compared directly |
| Vision language model (VLM) | A model that takes images and text as input and writes text. Used to describe images at index time and to answer at query time |
| Image captioning route | Turning each image into a detailed text description and indexing that text |
| Page screenshot retrieval | Embedding whole document pages as images (ColPali style) so layout and figures and tables are kept |

### 3.2 Fundamental principles

The key idea is to make every piece of content findable by the same question. With a shared embedding model a text question and a matching image land close together in one vector space. With the captioning route the image is first rewritten as text so ordinary text search can find it. Either way the image itself is kept and handed to the vision model at answer time.

![Text content and image content both mapping into a shared multi-modal embedding space producing comparable vectors across modalities](../images/multi-modal-rag/1785794982538-397058355.png)

*This shared embedding space is exactly what makes it possible to compare and retrieve across text and images together unlike the text-only embeddings covered throughout earlier modules.*

### 3.3 Important components

- A parser that pulls text and images and tables out of documents and records the page and figure number for each.
- An index step that either embeds images with a multi-modal embedding model or describes them with a VLM and embeds the description.
- A vector database that stores text and image entries together with a kind field and a link to the original file.
- A vision language model that reads the retrieved text and images and writes the answer.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Parse each document into text chunks and images and keep the page number and source for each.
> - Index images either by embedding them with a model such as CLIP or by asking a VLM to describe them and embedding the description.
> - Store all entries in one vector database with a field that says whether it is text or image.
> - For a question retrieve the top text chunks and the top images.
> - Send the question with the text and the actual image files to a vision language model.
> - Ask the model to answer only from what it was given and to cite the figure it used.

### 4.2 Internal processing

Queries can cross modalities in several directions. A text question can find an image (show me the wiring diagram). An image can find text (a customer uploads a photo of an error light and you retrieve the troubleshooting page). A text question can return both a paragraph and a figure. Shared embedding models support all these directions. The captioning route supports image queries only if you also caption the uploaded image.

![Multi-modal query types including text query image result image query text result and text query text and image results](../images/multi-modal-rag/1785794984009-991282199.png)

*This flexibility to mix query and result types across modalities is exactly what makes multi-modal RAG so powerful for visually rich content.*

### 4.3 Data flow

At index time content flows from documents to a parser and then to an embedding model or a captioning VLM and then into the vector store. At query time the question flows to the same embedding model then to the vector store and then the retrieved text and image files flow to the VLM. A text only pipeline drops the images at the parser stage so nothing visual can ever reach the model.

![Text-only RAG missing visual information entirely and multi-modal RAG capturing both text and visual information](../images/multi-modal-rag/1785794985540-726105944.png)

*This coverage gap is exactly what multi-modal RAG closes extending every retrieval technique covered throughout this course beyond text alone.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The answer model receives three things. The question and the retrieved text chunks and the retrieved images themselves. Passing the real image matters. A caption may miss the one label the user asked about but the VLM can still read it from the picture.

![Retrieved text and image context feeding into a multi-modal model generating an answer grounded in both modalities](../images/multi-modal-rag/1785794987173-891358450.png)

*This joint reasoning over both modalities is exactly what a multi-modal language model adds beyond the text-only generation covered throughout earlier lessons.*

### 5.2 Component interaction

- Multi-modal RAG reuses the vector databases and similarity search from earlier modules. Only the embedding model and the final model change.
- It combines with hybrid search and re-ranking from this module. Caption text can go into a BM25 index and a re-ranker can score image captions.
- This lesson closes the advanced RAG module. The next module covers agentic RAG where an agent plans its retrieval and reflects on results and keeps memory.

### 5.3 Scalability considerations

Images cost more at both ends. Captioning every figure means one VLM call per image at index time. Each image sent at answer time adds hundreds or thousands of input tokens depending on its size. Shared embeddings are cheaper to index but still need a GPU for large collections. Resize images before sending them and send only the top one or two.

### 5.4 Where it fits in production

Multi-modal RAG fits product catalogues and technical manuals and insurance and banking documents with tables and charts and any support flow where users upload photos. If your documents are plain text policies it adds cost without benefit.

---

## 6. Examples

### 6.1 Beginner example

Start with the captioning route because it is the simplest. Each image is stored with a text description and a link to where it came from. Text and image entries share one index so one search can return either. The descriptions here are written by hand to keep the example runnable. In a real system a VLM writes them as in 6.2.

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

index = [
    {"kind": "text", "source": "manual.pdf page 2", "content": "To claim a refund raise a ticket within 7 days of delivery."},
    {"kind": "image", "source": "manual.pdf page 3 figure 1", "content": "Flowchart of the refund process: ticket raised, pickup scheduled, quality check, refund to UPI or card."},
    {"kind": "image", "source": "manual.pdf page 5 figure 2", "content": "Photo of the rear panel of the router showing the WAN port, four LAN ports and the reset button."},
    {"kind": "text", "source": "manual.pdf page 5", "content": "Press the reset button for 10 seconds to restore factory settings."},
]

vectorizer = TfidfVectorizer(stop_words="english")
matrix = vectorizer.fit_transform([item["content"] for item in index])


def search(query, k=2):
    scores = cosine_similarity(vectorizer.transform([query]), matrix)[0]
    best = scores.argsort()[::-1][:k]
    return [(round(float(scores[i]), 2), index[i]["kind"], index[i]["source"]) for i in best]


for query in ["where is the reset button on the router", "steps in the refund process"]:
    print(query)
    for hit in search(query):
        print("  ", hit)
```

Output:

```text
where is the reset button on the router
   (0.47, 'image', 'manual.pdf page 5 figure 2')
   (0.31, 'text', 'manual.pdf page 5')
steps in the refund process
   (0.51, 'image', 'manual.pdf page 3 figure 1')
   (0.21, 'text', 'manual.pdf page 2')
```

For both questions the best match is a figure. A text only index would have returned only the two paragraphs and missed the figures entirely.

### 6.2 Intermediate example

This function asks a vision language model to describe each figure in detail so the description can be indexed. It uses the OpenAI Responses API with an image passed as a base64 data URL. It needs an API key and your own figure files so run it in your own project.

```python
import base64
from pathlib import Path

from openai import OpenAI

client = OpenAI()
MODEL = "gpt-5-mini"


def image_part(path):
    data = base64.b64encode(Path(path).read_bytes()).decode()
    return {"type": "input_image", "image_url": f"data:image/png;base64,{data}"}


def describe_image(path):
    response = client.responses.create(
        model=MODEL,
        input=[{
            "role": "user",
            "content": [
                {"type": "input_text", "text": "Describe this figure for a search index. Name every label, number, arrow and step you can read."},
                image_part(path),
            ],
        }],
    )
    return response.output_text


figures = ["figures/refund_flow.png", "figures/router_rear.png"]
index_entries = [{"kind": "image", "source": path, "content": describe_image(path)} for path in figures]
for entry in index_entries:
    print(entry["source"], "->", entry["content"][:80])
```

Ask the model to name every visible label and number. A short caption such as a router photo is useless for search because the user will ask about the WAN port or the reset button.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The ColPali paper (Faysse and colleagues 2024) showed that embedding page screenshots directly with a vision language model beat text extraction pipelines on visually rich document retrieval. It introduced the ViDoRe benchmark for this task. Byaldi and Vespa and Qdrant now offer ways to run ColPali style retrieval so teams can search PDFs full of charts and tables without a separate parsing step.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete multi-modal RAG pipeline that uses CLIP for a shared text and image space and a vision language model for the answer. CLIP downloads about 600 MB of weights and the answer step needs an API key so run it in your own project with your own figure files.

```python
import base64
from pathlib import Path

from openai import OpenAI
from PIL import Image
from sentence_transformers import SentenceTransformer, util

clip = SentenceTransformer("clip-ViT-B-32")
client = OpenAI()
MODEL = "gpt-5-mini"

image_paths = ["figures/refund_flow.png", "figures/router_rear.png", "figures/box_contents.png"]
image_vectors = clip.encode(
    [Image.open(path).convert("RGB") for path in image_paths],
    normalize_embeddings=True,
    convert_to_tensor=True,
)


def retrieve_images(question, k=2):
    query_vector = clip.encode([question], normalize_embeddings=True, convert_to_tensor=True)
    hits = util.semantic_search(query_vector, image_vectors, top_k=k)[0]
    return [(image_paths[hit["corpus_id"]], round(hit["score"], 3)) for hit in hits]


def image_part(path):
    data = base64.b64encode(Path(path).read_bytes()).decode()
    return {"type": "input_image", "image_url": f"data:image/png;base64,{data}"}


def multimodal_rag(question, text_context=""):
    images = retrieve_images(question)
    content = [{"type": "input_text", "text": f"Question: {question}\nText context: {text_context}\nAnswer only from the text and images given. Say which image you used."}]
    content += [image_part(path) for path, _ in images]
    response = client.responses.create(model=MODEL, input=[{"role": "user", "content": content}])
    return response.output_text, images


answer, used = multimodal_rag("Which port on the router connects to the internet line?")
print(used)
print(answer)
```

### 7.2 Code explanation

- clip-ViT-B-32 is a CLIP model loaded through sentence-transformers. The same encode method takes PIL images or strings and returns vectors in one space.
- normalize_embeddings=True makes every vector length 1. The original version of this lesson used a raw dot product on unnormalised vectors which is not cosine similarity and gives misleading scores.
- util.semantic_search returns the top k images with their cosine scores. The scores show how confident retrieval was.
- image_part sends the real image to the model as a base64 data URL. The model reads labels in the picture that CLIP itself cannot read well.
- The prompt tells the model to answer only from the given text and images and to name the image it used so answers can be checked.

### 7.3 Best coding practices

- Normalise embeddings and use cosine similarity. Never compare raw dot products from a model that does not normalise.
- Remember CLIP's text encoder only reads about 77 tokens. Keep queries short or use the captioning route for long questions.
- CLIP is good at photos and weak at reading small text in charts and diagrams. Use captions or page screenshot retrieval for text heavy figures.
- Store the page number and figure number with every image so the answer can cite its source.
- Convert images to RGB and resize large ones before embedding or sending them.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- sentence-transformers with CLIP models and open_clip for open CLIP and SigLIP style models.
- ColPali and ColQwen models with the byaldi library for page screenshot retrieval.
- Hosted multi-modal embedding APIs such as Cohere Embed and Voyage multimodal and Amazon Titan Multimodal Embeddings and Google Vertex AI multimodal embeddings.
- Unstructured and Docling and PyMuPDF for pulling text and images and tables out of PDFs.
- LlamaIndex and LangChain both support sending images to vision models and storing image entries in vector stores.

### 8.2 Frameworks

Vector databases such as Qdrant and Weaviate and Milvus and pgvector store image vectors exactly like text vectors. Qdrant and Vespa also support the multi vector late interaction format used by ColPali.

### 8.3 Tools

ViDoRe measures page level visual document retrieval. Ragas and similar tools can score answer faithfulness when you log the caption or text that each image contributed.

### 8.4 When to use each

Use the captioning route when figures carry text such as labels and numbers and you want to reuse an existing text pipeline. Use a shared embedding model such as CLIP for photo heavy catalogues and image queries. Use page screenshot retrieval for complex PDFs where layout and tables and charts matter.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Answers questions whose facts sit only in diagrams or charts or photos.
- Supports image queries such as a customer photo of a broken part.
- The final model sees the real image so it can read details a caption missed.

### 9.2 Drawbacks

- Indexing costs more because of VLM captioning or GPU embedding.
- Every image sent to the answer model adds many input tokens.
- Shared embedding models are weak at reading small text in figures.
- Evaluation is harder because you need test questions about visual content.

### 9.3 Trade-offs

Captions are cheap to search but lose detail. Shared embeddings keep the image but match text queries less precisely. Page screenshots keep everything but need special models and more storage. Choose based on what your documents look like and what users ask.

### 9.4 Common mistakes

- Using a text only embedding model on image files or on empty image placeholders.
- Writing short generic captions such as diagram of process that match every query.
- Dropping the page and figure numbers so answers cannot cite where they came from.
- Sending ten full resolution images to the answer model when one or two are enough.

---

## 10. Best Practices

### 10.1 Industry standards

A common setup keeps text and image entries in one index with a kind field and a source link. Images are captioned in detail at index time and the original file is passed to a vision model at answer time. Teams test with a set of questions that can only be answered from figures.

### 10.2 Optimization techniques

Use hybrid search over caption text so labels and part numbers match exactly. Re-rank image candidates by caption. Cache captions so re-indexing a document does not caption unchanged images again.

### 10.3 Performance recommendations

Resize images to the smallest size where labels stay readable before sending them. Send the top one or two images not ten. Embed images in batches on a GPU when using CLIP or ColPali.

---

## 11. Real Company Usage

### 11.1 Google

Google Lens lets users search with a photo and Google offers a multimodal embedding model on Vertex AI that embeds text and images and video into one space for retrieval.

### 11.2 OpenAI

OpenAI released CLIP in 2021. It was trained on about 400 million image and text pairs and is still the most common starting point for shared text and image embeddings.

### 11.3 Pinterest

Pinterest has published research on its visual search and its unified visual embeddings that power finding similar pins from a photo. It is a well documented example of image retrieval at very large scale.

### 11.4 Illuin Technology

Researchers at Illuin Technology and CentraleSupelec published ColPali in 2024. Its page screenshot retrieval made visually rich PDFs searchable without fragile text extraction.

### 11.5 Amazon

Amazon offers Titan Multimodal Embeddings on Bedrock for text and image search and Bedrock Knowledge Bases can parse images and tables in documents with a foundation model before indexing.

### 11.6 Cohere

Cohere's Embed models accept images as well as text so the same index can serve both. This lets teams search slides and charts and product photos with plain text questions.

### 11.7 Production architecture

A typical production system parses documents into text chunks and figures. It captions figures with a VLM and also stores an image embedding. It keeps everything in one vector store with page links and sends the question plus the top chunks and one or two images to a vision model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a support assistant for a router manual that answers questions about ports and lights and buttons using the photos and diagrams in the manual.

### 12.2 Step-by-step implementation

1. Take one product manual PDF and extract text chunks and images with PyMuPDF while recording page numbers.
2. Caption every image with a VLM using the prompt from 6.2 and store text and caption entries in one vector store.
3. Also embed the images with CLIP so you can compare the two retrieval routes.
4. Write ten questions that can only be answered from figures and ten that need text.
5. Answer each question with the pipeline from section 7 and note which route found the right figure.
6. Measure answer accuracy with and without passing the real image to the answer model.

### 12.3 Production-ready approach

A production ready version captions and embeds images in a background job and caches the results. It keeps image access rules the same as the document they came from. It logs which images were sent for each answer and tracks accuracy on a fixed set of figure questions.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A frequent bug is a parser that silently skips images or saves them as blank placeholders so they never reach the index. Another is comparing unnormalised CLIP vectors with a raw dot product which ranks large vectors first instead of similar ones.

### 13.2 Debugging techniques

When a figure question fails check whether the figure is in the index at all. Then look at its caption and its similarity score for the question. If the caption lacks the label the user asked about improve the captioning prompt.

### 13.3 Monitoring

Track retrieval quality separately for text questions and figure questions and for text to image and image to text queries. Also watch average images per answer and input tokens per answer because both drive cost.

### 13.4 Logging

Log the question and the ids and scores of retrieved text and images and the captions shown. Store a small thumbnail reference so a reviewer can see exactly what the model saw.

### 13.5 Security

Images follow the same access rules as their source document. Images can also contain hidden instructions written as text inside the picture so treat retrieved images as untrusted input just like retrieved text.

### 13.6 Cost optimization

Caption each image once and cache it. Use a smaller VLM for captioning and keep the stronger one for answers. Resize images and limit how many go into each answer.

---

## 14. Summary

### 14.1 Key takeaways

- Multi-modal RAG makes images and other media searchable and lets a vision model read them while answering.
- The three main routes are captioning images into text and shared embeddings such as CLIP and page screenshot retrieval such as ColPali.
- Always pass the real image to the answer model and cite its page and figure.

### 14.2 Important points to remember

- Normalise embeddings and use cosine similarity.
- Write detailed captions that name every label and number.
- Test with questions that can only be answered from figures.
- The next module covers agentic RAG where an agent plans retrieval and reflects on results and uses memory.

### 14.3 Quick revision

Multi-modal RAG extends retrieval beyond text to diagrams and charts and photos. You can caption images into text or embed text and images in one space with CLIP or embed whole pages with ColPali. Then a vision language model answers from the retrieved text and images. This completes the advanced RAG module. The next module covers agentic RAG where an agent plans its retrieval and reflects on what it found and keeps memory across steps.

