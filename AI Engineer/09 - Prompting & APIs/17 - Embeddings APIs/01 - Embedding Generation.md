# Embedding Generation

*AI Engineer › Prompting & APIs › Embeddings APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/embedding-generation

This module goes deep into embeddings APIs. It builds on the Embeddings API lesson in the OpenAI APIs module and on sentence embeddings from Deep Learning Fundamentals. We start with embedding generation: turning one piece of text into a fixed length list of numbers that captures its meaning.

![A single piece of text converted by embedding generation into a numeric vector ready to store or compare for meaning](../images/embedding-generation/1785913184537-309116594.png)

*This is exactly what embedding generation does: converting one piece of text into a numeric vector representing its meaning.*

---

## 1. Introduction

### 1.1 What is it?

Embedding generation is the process of passing text through an embedding model to get a vector. A vector here is simply a list of floating point numbers such as 384 or 1536 values. Texts with similar meaning get vectors that point in similar directions. So "Where is my parcel?" and "Track my order" end up close together even though they share no words.

### 1.2 Why does it exist?

Computers compare strings character by character. That fails as soon as people use different words for the same idea. Embeddings turn meaning into geometry. Once text is a vector you can measure how close two texts are with simple maths and use that for search, recommendations, clustering, duplicate detection and retrieval for RAG.

### 1.3 Why should you learn it?

Every semantic search box, support bot and RAG system starts with this step. If the embeddings are poor nothing later in the pipeline can fix it. This lesson shows what really happens inside an embedding model and the choices that control quality: the model, the input length, normalisation and query versus document formatting.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a PIN code. Two houses in the same area of Bengaluru get similar PIN codes even though their street names are different. An embedding is a PIN code for meaning. Sentences about refunds land in one neighbourhood and sentences about passwords land in another so you can find neighbours by looking nearby.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An online pharmacy's search box matched only exact words. A user typing "fever medicine for kids" got nothing because the products were listed as "paracetamol paediatric syrup". Generating an embedding for every product description and every search query let the site match by meaning and the zero result searches dropped sharply.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The Embeddings API lesson in the OpenAI APIs module showed one API call. This lesson opens the box: tokens, the transformer, pooling and normalisation. It also covers the practical choices that decide whether your vectors are useful.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Embedding | A fixed length vector of floats that represents the meaning of a text |
| Embedding model | A neural network trained so that related texts get nearby vectors. Examples are all-MiniLM-L6-v2, BGE, E5 and OpenAI text-embedding-3-small |
| Dimension | The number of values in the vector such as 384 for all-MiniLM-L6-v2 or 1536 for text-embedding-3-small |
| Token | A word piece produced by the tokenizer. Models read tokens, not characters |
| Max input length | The most tokens a model reads. Extra tokens are cut off (truncated) or the API returns an error |
| Pooling | Combining one vector per token into one vector for the whole text, usually by averaging (mean pooling) |
| Normalisation | Scaling a vector to length 1 so that a dot product equals cosine similarity |

### 3.2 Fundamental principles

An embedding model is trained with pairs of texts. It is pushed to place matching pairs (a question and its answer, a title and its article) close together and unrelated texts far apart. After training the position of a vector carries meaning. The individual numbers do not mean anything on their own. Only distances and directions between vectors matter, and only between vectors from the same model.

![Manual tagging having a person label text by topic or category compared with embedding generation having a model automatically produce a numeric meaning vector](../images/embedding-generation/1785913186415-858669300.png)

*This comparison shows exactly what embedding generation automates: turning meaning into a numeric vector without manual labeling.*

### 3.3 Important components

- The tokenizer that splits text into word pieces and adds special tokens such as [CLS] and [SEP].
- The transformer encoder that turns every token into a context aware vector.
- The pooling step that averages token vectors (or takes the first token) into one sentence vector.
- Optional normalisation to unit length so similarity is a simple dot product.
- The output vector which you store with its text and the model name that created it.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose an embedding model and note its dimension and max input length.
> - Clean the text and add any prefix the model expects, such as query: for E5 models.
> - Tokenise the text and run it through the model.
> - Pool the token vectors into one vector and normalise it.
> - Store the vector with its text and model name or compare it with other vectors.

### 4.2 Internal processing

Inside the model the text is first tokenised. The example in section 6 turns "UPI payment failed but money was debited" into 12 tokens including [CLS] and [SEP]. The transformer then produces one 384 number vector for each token, each one shaped by the words around it. Mean pooling averages these token vectors using the attention mask so padding is ignored. Finally the vector is divided by its length so it has length 1. Hosted APIs such as OpenAI's do all of this on their servers and return only the final vector.

![Choosing an embedding model sending text to the embedding generation endpoint model converting text into a numeric vector application storing or comparing the generated vector](../images/embedding-generation/1785913188066-702577728.png)

*This flow is exactly the practical process behind generating a usable embedding for a piece of text.*

### 4.3 Data flow

Data flows as text in and floats out. Your application sends a string or a list of strings plus a model name. A hosted API returns a JSON list of embeddings with an index for each input and a usage count of tokens billed. A local library returns a NumPy array. Quality depends on three things along this path. The model must fit your domain since a general model may miss legal or medical terms. The text must fit the max input length since anything past it is silently cut. And the text should be focused because one vector for a long mixed document blurs its separate topics.

![Factors affecting embedding quality including model choice different models capture meaning differently text length very long text can dilute a single vector and domain fit a general model may miss specialized terms](../images/embedding-generation/1785913189674-914247454.png)

*Recognizing these factors together is exactly what a developer needs to generate embeddings that genuinely capture meaning well.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a real system embedding generation sits in two places. At ingestion time each document or chunk is embedded once and the vector is stored. At query time each user query is embedded with the same model and compared with the stored vectors. Both paths must use the same model, the same normalisation and the same prefixes or the vectors will not be comparable.

![An application needing text converted into comparable vectors text sent to an embedding generation endpoint model returning a numeric vector representing meaning application storing the vector for later search or comparison](../images/embedding-generation/1785913191185-126260218.png)

*This end-to-end view is exactly how embedding generation fits into a real application needing comparable meaning-based vectors.*

### 5.2 Component interaction

- It builds on the Embeddings API lesson in the OpenAI APIs module and on cosine similarity from Statistics and Probability.
- The next lesson covers batch embeddings, generating vectors for many texts efficiently.
- Later in this module you will search, store, optimise and evaluate these vectors. The RAG and Vector Search course that follows uses them as its foundation.

### 5.3 Scalability considerations

Embedding one text per call wastes time on network round trips and leaves the GPU underused. Generating vectors for a million documents this way could take days. Batch embeddings, covered in the next lesson, fix this by sending many texts per request.

### 5.4 Where it fits in production

Production applications generate embeddings when content is created or updated and store them in a vector database. They also generate a query embedding for every search request in real time so query embedding latency directly affects search speed.

---

## 6. Examples

### 6.1 Beginner example

Generate embeddings locally with the open source sentence-transformers library and the small all-MiniLM-L6-v2 model. It needs no API key and runs on a laptop CPU. The model is downloaded once (about 90 MB).

```python
from sentence_transformers import SentenceTransformer
import numpy as np

model = SentenceTransformer("sentence-transformers/all-MiniLM-L6-v2")

def generate_embedding(text):
    return model.encode(text, normalize_embeddings=True)

if __name__ == "__main__":
    short = generate_embedding("The order shipped yesterday.")
    long = generate_embedding("Your parcel left our Pune warehouse yesterday evening. " * 10)
    print("Dimension:", short.shape[0], "and", long.shape[0])
    print("Data type:", short.dtype)
    print("First 5 values:", np.round(short[:5], 4))
    print("Length (norm):", round(float(np.linalg.norm(short)), 4))

    query = generate_embedding("Where is my package?")
    other = generate_embedding("How do I reset my password?")
    print("Similarity to shipping text:", round(float(query @ short), 3))
    print("Similarity to password text:", round(float(query @ other), 3))
```

Output:

```text
Dimension: 384 and 384
Data type: float32
First 5 values: [-0.0457  0.048  -0.0011  0.0332 -0.0368]
Length (norm): 1.0
Similarity to shipping text: 0.516
Similarity to password text: 0.117
```

A short sentence and a long paragraph both give 384 values. Because the vectors are normalised the dot product is the cosine similarity. The shipping question is much closer to the shipping text than to the password text even though "package" and "parcel" are different words.

### 6.2 Intermediate example

This example opens the box and builds the same embedding by hand with the transformers library. It shows tokens, per token vectors, mean pooling and normalisation. It also shows truncation: the model reads at most 256 tokens so the rest of a long text is ignored.

```python
import torch
import torch.nn.functional as F
from transformers import AutoModel, AutoTokenizer

name = "sentence-transformers/all-MiniLM-L6-v2"
tokenizer = AutoTokenizer.from_pretrained(name)
model = AutoModel.from_pretrained(name)
model.eval()

text = "UPI payment failed but money was debited"
batch = tokenizer(text, return_tensors="pt", truncation=True, max_length=256)
print("Tokens:", tokenizer.convert_ids_to_tokens(batch["input_ids"][0]))

with torch.no_grad():
    token_vectors = model(**batch).last_hidden_state
print("Token vectors shape:", tuple(token_vectors.shape))

mask = batch["attention_mask"].unsqueeze(-1).float()
sentence_vector = (token_vectors * mask).sum(dim=1) / mask.sum(dim=1)
sentence_vector = F.normalize(sentence_vector, dim=1)
print("Sentence vector shape:", tuple(sentence_vector.shape))

long_text = "refund " * 600
ids = tokenizer(long_text, truncation=True, max_length=256)["input_ids"]
print("Long text words:", len(long_text.split()), "tokens kept:", len(ids))
```

Output:

```text
Tokens: ['[CLS]', 'up', '##i', 'payment', 'failed', 'but', 'money', 'was', 'de', '##bit', '##ed', '[SEP]']
Token vectors shape: (1, 12, 384)
Sentence vector shape: (1, 384)
Long text words: 600 tokens kept: 256
```

The hand built vector is identical to what SentenceTransformer.encode returns for this model (their dot product is 1.0). Notice how "UPI" and "debited" are split into pieces. Words the tokenizer has rarely seen are broken up which is one reason general models can be weaker on Indian or domain specific terms.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A document management platform embeds every uploaded file in chunks of a few hundred tokens as soon as it is uploaded and stores each vector with the file ID, chunk text and model name. When a user searches, the query is embedded with the same model and the closest chunks are shown. When the team later upgrades the model they re embed everything because vectors from two models cannot be mixed.

---

## 7. Code Implementation

### 7.1 Complete implementation

Most production systems call a hosted embeddings API. Here is the current OpenAI Python SDK call. text-embedding-3-small returns 1536 numbers by default and accepts up to 8191 input tokens. The optional dimensions parameter returns a shorter vector which saves storage. This code needs an API key so run it only with your own key.

```python
import os
from openai import OpenAI

client = OpenAI(api_key=os.environ["OPENAI_API_KEY"])

response = client.embeddings.create(
    model="text-embedding-3-small",
    input="The order shipped yesterday.",
)
vector = response.data[0].embedding
print("Dimension:", len(vector))
print("Tokens billed:", response.usage.total_tokens)

short = client.embeddings.create(
    model="text-embedding-3-small",
    input="The order shipped yesterday.",
    dimensions=256,
)
print("Shortened dimension:", len(short.data[0].embedding))
```

### 7.2 Code explanation

- client.embeddings.create takes a model name and an input that can be one string or a list of strings.
- response.data[0].embedding is a plain Python list of floats. OpenAI returns these vectors already normalised to length 1.
- response.usage.total_tokens shows how many tokens you are billed for. Embeddings are priced per input token.
- dimensions=256 asks the text-embedding-3 models for a shorter vector. Older models such as text-embedding-ada-002 do not support it.

### 7.3 Best coding practices

- Use the same model, prefixes and normalisation for documents and queries.
- Check the model card for the max input length and split longer texts into chunks before embedding.
- Store the model name and version with every vector so you know when re embedding is needed.
- Follow the model's instructions for prefixes. E5 models expect query: and passage: and some BGE models suggest an instruction for queries.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- sentence-transformers for running open source embedding models locally on CPU or GPU.
- transformers when you want full control over tokenisation and pooling.
- Provider SDKs such as openai, google-genai, cohere and voyageai for hosted embedding models.
- huggingface_hub InferenceClient.feature_extraction for hosted open models, as seen in the Hugging Face Inference API lesson.

### 8.2 Frameworks

LangChain offers embedding classes such as OpenAIEmbeddings and HuggingFaceEmbeddings with embed_query and embed_documents methods. LlamaIndex has a similar embed_model setting. They wrap the same generation step so the choices in this lesson still apply.

### 8.3 Tools

The MTEB leaderboard on Hugging Face compares embedding models across many tasks and languages and is the usual starting point for choosing one. Vector databases such as Chroma, FAISS, pgvector and Pinecone store the generated vectors. You will meet them in the Vector Storage lesson.

### 8.4 When to use each

Use a local sentence-transformers model when data must stay on your servers or you want zero per call cost. Use a hosted API when you want strong quality with no GPU to manage. For Hindi or mixed Hinglish text pick a multilingual model and test it on your own data.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Turns meaning into numbers so texts can be compared without exact word matches.
- Every text gets the same vector size regardless of length which makes storage and search simple.
- One embedding model can serve search, clustering, deduplication and classification.

### 9.2 Drawbacks

- A general model can miss meaning in specialised domains such as law or medicine.
- Text beyond the max input length is cut off and one vector for a long mixed text blurs its topics.
- Vectors from different models live in different spaces and cannot be compared.
- Embeddings are not perfect at negation and exact numbers. "Refund approved" and "refund not approved" can still score as quite similar.

### 9.3 Trade-offs

Bigger models with more dimensions usually capture meaning better but cost more to run and store. Smaller models are faster and cheaper. The right choice is the smallest model that meets your quality target on your own test queries.

### 9.4 Common mistakes

- Embedding documents with one model and queries with another.
- Embedding whole long documents and not noticing that everything after the max input length was dropped.
- Forgetting the query and passage prefixes that a model was trained with.
- Not storing the model name so nobody knows which vectors need re embedding after an upgrade.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to pick a model from the MTEB leaderboard, test the top few on a small labelled set of your own queries, chunk documents to fit the model's input length and store vectors with their model name.

### 10.2 Optimization techniques

Split long documents into focused chunks of a few hundred tokens before embedding. Normalise vectors once at generation time so later similarity is a fast dot product. Use the dimensions option or a smaller model when storage is a concern.

### 10.3 Performance recommendations

Measure query embedding latency separately because it sits on the user's request path. A small local model on CPU often embeds a short query in a few milliseconds while a hosted API adds network time.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's text-embedding-3-small and text-embedding-3-large models are widely used hosted embedding models. They return 1536 and 3072 dimensions by default and support shortening with the dimensions parameter.

### 11.2 Google

Google offers text embedding models through the Gemini API and Vertex AI with options to choose the task type such as retrieval query or retrieval document.

### 11.3 Pinecone

Pinecone is a managed vector database that stores embeddings and also hosts some embedding models so you can generate and store vectors in one service.

### 11.4 Sentence Transformers

The open source sentence-transformers library, now maintained by Hugging Face, provides thousands of pretrained embedding models including all-MiniLM-L6-v2 used in this lesson.

### 11.5 Cohere and Voyage AI

Cohere and Voyage AI sell embedding APIs with multilingual and domain specific models and an input type option that separates queries from documents.

### 11.6 BAAI and intfloat

The BGE models from BAAI and the E5 models from intfloat (Microsoft researchers) are popular open source embedding families on Hugging Face that often rank well on MTEB.

### 11.7 Production architecture

A typical production architecture generates embeddings on content ingestion stores them in a vector database and compares new queries against stored vectors for search or recommendation.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small FAQ matcher. Embed 20 frequently asked questions from an Indian e commerce site, then embed a user question and print the closest FAQ with its similarity score.

### 12.2 Step-by-step implementation

1. Write the 20 FAQs in a Python list and embed them with all-MiniLM-L6-v2 and normalize_embeddings=True.
2. Embed a user question with the same model.
3. Compute the dot product with every FAQ vector and print the top three matches with scores.
4. Try paraphrases and a Hinglish question and note where the model fails.
5. Swap in a multilingual model such as paraphrase-multilingual-MiniLM-L12-v2 and compare the results.

### 12.3 Production-ready approach

A production ready version embeds documents once and caches the vectors, stores the model name with them, chunks long texts to fit the max input length and uses the same preprocessing for queries and documents.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are poor relevance because queries and documents used different models or prefixes, silent truncation of long texts, mixing normalised and unnormalised vectors and dimension mismatch errors when a new model's vectors are inserted into an index built for the old size.

### 13.2 Debugging techniques

Print the token count for inputs to spot truncation. Check that every vector has the expected dimension and a norm of 1. Embed a few known similar and dissimilar pairs and confirm the scores make sense before blaming the search code.

### 13.3 Monitoring

Monitor embedding generation volume and latency especially as the amount of content being embedded grows.

### 13.4 Logging

Log the model name, input token count, vector dimension and latency for each embedding call.

### 13.5 Security

Treat embeddings of sensitive text as sensitive data themselves applying the same access controls as the original text.

### 13.6 Cost optimization

Do not re embed unchanged text. Hash the text and model name and reuse the stored vector. Hosted APIs bill per input token so chunking sensibly and removing boilerplate such as headers and footers also cuts cost.

---

## 14. Summary

### 14.1 Key takeaways

- Embedding generation turns text into a fixed length vector where similar meanings land close together.
- Inside the model: tokenise, encode, pool and normalise.
- Model choice, max input length, prefixes and domain fit decide quality.
- Queries and documents must use the same model and preprocessing.

### 14.2 Important points to remember

- Store the model name with every vector.
- Chunk long text before embedding because extra tokens are cut off.
- Normalised vectors let a dot product act as cosine similarity.
- The next lesson covers batch embeddings, generating vectors for many pieces of text efficiently.

### 14.3 Quick revision

Embedding generation converts a piece of text into a numeric vector that represents its meaning. The model tokenises the text, encodes it, pools the token vectors and normalises the result. Use the same model for queries and documents and keep inputs within the max length. The next lesson covers batch embeddings, generating vectors for many pieces of text efficiently.

