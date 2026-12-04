# CLIP

*AI Engineer › Deep Learning Fundamentals › Multimodal Deep Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/clip

The previous lesson introduced vision-language models and their three main designs. This lesson goes deep into CLIP the dual encoder design. CLIP learns a shared embedding space for images and text from image caption pairs and that one idea powers image search zero-shot classification and the vision encoders inside many generative VLMs.

![An image encoder and a text encoder trained so matching pairs align in a shared embedding space as in CLIP](../images/clip/1785844232661-326897308.png)

*This is exactly what CLIP does: it trains image and text encoders together so that matching pairs end up close in the same space.*

---

## 1. Introduction

### 1.1 What is it?

CLIP stands for Contrastive Language-Image Pre-training. It was released by OpenAI in 2021 in the paper "Learning Transferable Visual Models From Natural Language Supervision" by Radford and colleagues. CLIP has two separate networks. An image encoder which is a ResNet or a Vision Transformer and a text encoder which is a transformer. Both output a vector of the same size and CLIP is trained so that an image and its caption land close together while unrelated pairs land far apart.

### 1.2 Why does it exist?

Classic image classifiers learn a fixed list of labels such as the 1,000 ImageNet classes. Adding a new class means new labelled data and retraining. CLIP instead learns from about 400 million image and text pairs collected from the internet. Because the labels are free text the model can later recognise any concept you can describe in words. The paper showed CLIP reaching 76.2 percent zero-shot accuracy on ImageNet matching the original fully supervised ResNet-50 without using any of its 1.28 million labelled training images.

### 1.3 Why should you learn it?

CLIP is everywhere in multimodal AI. Its text encoder guides Stable Diffusion v1. Its image encoder is the vision side of LLaVA and similar VLMs. Its embeddings drive text to image search in many products. Understanding the contrastive loss and the shared space also prepares you for contrastive learning more broadly in the Advanced Topics module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Flipping through a photo album with captions helps someone naturally learn which words describe which kinds of images without ever being explicitly taught rules for each one. CLIP learns the same way from huge amounts of naturally paired images and captions.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to search images using natural text descriptions without training a separate classifier for every possible category. CLIP solves this directly matching any text description against any image using its shared understanding.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a model like CLIP matching arbitrary text descriptions to images would require training a separate task-specific classifier for every new category an impractical approach.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| CLIP | Contrastive Language-Image Pre-training. A dual encoder that maps images and text into one embedding space |
| Dual encoder | Two separate encoders one per modality whose outputs are compared with a dot product |
| Contrastive training | Pulling matching pairs together and pushing mismatched pairs apart in embedding space |
| InfoNCE loss | The cross entropy loss over a batch similarity matrix used by CLIP. Correct pairs sit on the diagonal |
| Temperature | A scale on the similarities before softmax. CLIP learns it and starts at 0.07 |
| Zero-shot classification | Classifying images into classes never trained on by comparing them with text such as "a photo of a {label}" |
| Prompt template | The sentence pattern wrapped around a class name. It noticeably changes zero-shot accuracy |

### 3.2 Fundamental principles

Take a batch of N image and caption pairs. Encode all N images and all N captions and normalise every vector to length 1. Compute the N by N matrix of cosine similarities and divide by the temperature. Row i should have its largest value at column i because image i belongs with caption i. CLIP applies cross entropy across each row and across each column and averages the two. Every other caption in the batch acts as a negative example so bigger batches give harder training. OpenAI used a batch size of 32,768.

![Matching image and caption pairs being trained to score higher than mismatched ones with the model learning which images and text truly match](../images/clip/1785776645694-622184580.png)

*This contrastive training approach is exactly what gives CLIP its flexible general-purpose understanding of images and text together.*

### 3.3 Important components

- An image encoder. A ResNet from the CNN modules or a Vision Transformer that splits the image into patches.
- A text encoder. A transformer that reads up to 77 tokens and outputs one vector for the caption.
- Two linear projections that map both outputs into the same embedding size such as 512.
- A learned temperature and the symmetric contrastive loss over each batch.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect a large set of image and caption pairs.
> - For each batch encode every image and every caption and normalise the vectors.
> - Build the similarity matrix divide by the temperature and apply cross entropy with the diagonal as the target in both directions.
> - Backpropagate into both encoders.
> - At inference encode a new image and a set of text prompts and pick the closest text or store image vectors for search.

### 4.2 Internal processing

The two encoders never look at each other. All interaction happens in one dot product at the end. This is why CLIP is so fast for search. Image vectors can be computed once and stored in a vector index and a text query only needs one pass through the text encoder. The trade-off is that CLIP cannot do detailed reasoning such as counting objects or reading the relation between them because the image and text never attend to each other.

### 4.3 Data flow

During training batches of pairs flow through both encoders into the similarity matrix and the loss. At inference images flow through the image encoder into stored vectors and queries or class prompts flow through the text encoder. A cosine similarity ranks the matches.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Given a new image never seen during training CLIP compares it against several text descriptions. It picks the description that matches best.

![A new image never seen during training being compared against several text descriptions and the description that matches best being picked](../images/clip/1785776647029-907430448.png)

*This ability to handle entirely new categories without specific training is exactly what makes CLIP's zero-shot classification so powerful.*

### 5.2 Component interaction

- CLIP is the dual encoder design from the previous lesson made concrete.
- Its image encoder is reused inside projector style VLMs such as LLaVA.
- Its text encoder conditions diffusion models such as Stable Diffusion v1 from the Generative Models module.
- The same contrastive idea returns in the contrastive learning lesson of the Advanced Topics module.

### 5.3 Scalability considerations

CLIP quality grows with data and batch size. Open efforts such as LAION-5B and OpenCLIP reproduced CLIP style training on billions of public pairs. Google's SigLIP replaced the softmax loss with a pairwise sigmoid loss which removes the need for a huge global batch. At serving time search scales well because image embeddings are computed once and stored.

### 5.4 Where it fits in production

In production CLIP style embeddings drive text to image search near duplicate detection zero-shot tagging of product catalogues filtering of unsafe images and dataset cleaning. Teams often store CLIP vectors in a vector database next to the image ids.

---

## 6. Examples

### 6.1 Beginner example

Zero-shot classification of a photo. Write one prompt per class such as "a photo of a cat" "a photo of a dog" and "a photo of a car". CLIP scores the photo against each prompt and the highest score wins. To add a new class you only add a new prompt. No retraining is needed. Section 7.1 runs exactly this.

### 6.2 Intermediate example

The code below builds the CLIP contrastive loss by hand on a toy batch of four image and text embeddings. It runs instantly because it uses random vectors instead of real encoders.

```python
import torch
import torch.nn.functional as F

torch.manual_seed(0)
batch_size, dim = 4, 8
image_emb = F.normalize(torch.randn(batch_size, dim), dim=-1)
text_emb = F.normalize(image_emb + 0.3 * torch.randn(batch_size, dim), dim=-1)

temperature = 0.07
logits = image_emb @ text_emb.T / temperature
targets = torch.arange(batch_size)

loss_image_to_text = F.cross_entropy(logits, targets)
loss_text_to_image = F.cross_entropy(logits.T, targets)
loss = (loss_image_to_text + loss_text_to_image) / 2

print("cosine similarity matrix:")
print((image_emb @ text_emb.T).round(decimals=2))
print("correct text picked for each image:", (logits.argmax(dim=1) == targets).tolist())
print(f"contrastive loss {loss.item():.4f}")
```

Output:

```text
cosine similarity matrix:
tensor([[ 0.9400,  0.5700, -0.1600,  0.0500],
        [ 0.3500,  0.7400, -0.1500,  0.5600],
        [-0.0200, -0.4700,  0.8800, -0.1200],
        [ 0.5000,  0.8100, -0.4700,  0.4700]])
correct text picked for each image: [True, True, True, False]
contrastive loss 1.0058
```

The diagonal holds the similarities of the true pairs. Image 3 is closer to text 1 than to its own text 3 so it is picked wrongly. Training lowers the loss by raising the diagonal and lowering the rest. Dividing by a temperature of 0.07 turns small cosine gaps into large logit gaps which makes the softmax sharp.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An Indian fashion marketplace lets shoppers type "yellow saree with red border" and see matching photos. Every catalogue image is embedded once with a CLIP style model and stored in a vector index. Each query is embedded with the text encoder and the nearest images are returned in milliseconds. The same vectors also flag near duplicate listings.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete zero-shot classification example with OpenAI's CLIP ViT-B/32. It downloads the model and a sample COCO photo of two cats the first time it runs.

```python
import requests
import torch
from PIL import Image
from transformers import CLIPModel, CLIPProcessor

model = CLIPModel.from_pretrained("openai/clip-vit-base-patch32")
processor = CLIPProcessor.from_pretrained("openai/clip-vit-base-patch32")

url = "http://images.cocodataset.org/val2017/000000039769.jpg"
image = Image.open(requests.get(url, stream=True).raw).convert("RGB")
labels = ["a photo of a cat", "a photo of a dog", "a photo of a car"]

inputs = processor(text=labels, images=image, return_tensors="pt", padding=True)
with torch.no_grad():
    outputs = model(**inputs)
probs = outputs.logits_per_image.softmax(dim=1)

for label, p in zip(labels, probs[0].tolist()):
    print(f"{label}: {p:.3f}")
print("Best match:", labels[probs.argmax().item()])
```

It prints a probability for each label and should end with Best match: a photo of a cat with most of the probability on that label. Note that the probabilities only compare the labels you supplied. If none fits CLIP still picks one.

For search you need image and text embeddings separately. In Transformers 5 get_image_features and get_text_features return an output object and the projected embedding is in pooler_output. Older 4.x versions returned the tensor directly.

```python
import torch
from transformers import CLIPModel, CLIPProcessor

model = CLIPModel.from_pretrained("openai/clip-vit-base-patch32")
processor = CLIPProcessor.from_pretrained("openai/clip-vit-base-patch32")

def embed_images(images):
    inputs = processor(images=images, return_tensors="pt")
    with torch.no_grad():
        emb = model.get_image_features(**inputs).pooler_output
    return emb / emb.norm(dim=-1, keepdim=True)

def embed_text(queries):
    inputs = processor(text=queries, return_tensors="pt", padding=True)
    with torch.no_grad():
        emb = model.get_text_features(**inputs).pooler_output
    return emb / emb.norm(dim=-1, keepdim=True)

def search(query, image_embeddings, top_k=3):
    scores = embed_text([query]) @ image_embeddings.T
    return scores[0].topk(min(top_k, image_embeddings.shape[0]))
```

### 7.2 Code explanation

- CLIPProcessor resizes and normalises the image and tokenises every label.
- logits_per_image holds the scaled cosine similarity between the image and each label and softmax turns them into probabilities across the labels.
- torch.no_grad skips gradient tracking since we only run inference.
- embed_images and embed_text normalise vectors so a dot product equals cosine similarity.
- search ranks stored image vectors for a text query. In production the stored vectors live in a vector index such as FAISS.

### 7.3 Best coding practices

- Wrap class names in a template such as "a photo of a {label}". The CLIP paper found this and averaging several templates improved ImageNet accuracy by several points.
- Precompute and normalise image embeddings once.
- Keep queries short since the text encoder reads at most 77 tokens.
- Use the same model checkpoint for images and queries. Embeddings from different CLIP models cannot be compared.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers with CLIPModel CLIPProcessor and SigLIP models.
- OpenCLIP with open CLIP models trained on LAION and other public datasets.
- OpenAI's original CLIP repository with the first released weights.
- sentence-transformers which can load CLIP models for image and text embeddings.

### 8.2 Frameworks

CLIP is a building block inside larger systems. Diffusion pipelines in Hugging Face Diffusers use CLIP text encoders and VLM codebases such as LLaVA load a CLIP vision tower.

### 8.3 Tools

Vector search libraries and databases such as FAISS Milvus Qdrant and pgvector store CLIP embeddings for fast nearest neighbour search.

### 8.4 When to use each

Use CLIP for search matching deduplication and quick zero-shot tagging. Fine-tune CLIP or train a classifier on its embeddings when you have labelled data for a narrow task. Use a generative VLM when you need answers explanations or counts.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Zero-shot classification of new classes by writing text prompts.
- Fast search because images and text are encoded independently.
- Strong general purpose image embeddings reused by many other models.

### 9.2 Drawbacks

- Weak at counting spatial relations and reading small text.
- Accuracy depends on how prompts are worded.
- Learns social biases present in web data.
- Text input is limited to 77 tokens.

### 9.3 Trade-offs

CLIP gives broad flexibility and speed but shallow understanding. A fine-tuned classifier beats it on a narrow labelled task and a generative VLM beats it on reasoning. CLIP wins when you need cheap large scale matching across open ended concepts.

### 9.4 Common mistakes

- Using bare class names instead of full prompt sentences.
- Comparing embeddings from two different CLIP checkpoints.
- Forgetting to normalise vectors before using dot products.
- Trusting softmax probabilities as calibrated confidence when none of the labels fits.

---

## 10. Best Practices

### 10.1 Industry standards

Teams usually start with a pretrained CLIP or SigLIP model measure zero-shot results on their own images then train a small linear classifier on top of frozen embeddings if they have labels. Full fine-tuning comes last.

### 10.2 Optimization techniques

Test several prompt templates and average them per class. Use domain words such as "a product photo of" for catalogues. Choose a larger model such as ViT-L/14 only if the accuracy gain justifies the slower encoding.

### 10.3 Performance recommendations

Measure top 1 and top 5 accuracy for classification and recall at k for search on a labelled sample of your own data before launch.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI released CLIP in January 2021 with the paper by Radford and colleagues and open weights for several model sizes. The CLIP image encoder also guided image generation research such as DALL-E 2.

### 11.2 Google

Google published ALIGN in 2021 a similar dual encoder trained on over a billion noisy image and alt text pairs and later SigLIP which uses a sigmoid loss and is used as the vision encoder in PaliGemma.

### 11.3 LAION and OpenCLIP

The non profit LAION released the LAION-5B dataset and the OpenCLIP project trained open CLIP models on it that match or beat the original on many benchmarks.

### 11.4 Stability AI

Stable Diffusion v1 uses the CLIP ViT-L/14 text encoder to turn prompts into the conditioning vectors that guide image generation.

### 11.5 LLaVA

The open LLaVA models use a CLIP ViT-L/14 vision encoder whose patch features are projected into a language model.

### 11.6 Production architecture

A typical search system embeds every image offline with CLIP stores normalised vectors in a vector database embeds each user query online and returns the nearest images optionally reranked by a larger model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a text to image search tool over a folder of your own photos using CLIP and FAISS.

### 12.2 Step-by-step implementation

1. Load CLIP and embed every photo in the folder with embed_images from section 7.1.
2. Store the normalised vectors in a FAISS inner product index along with the file names.
3. Embed a text query with embed_text and return the top five file names.
4. Write ten test queries and check how many have a correct image in the top five.

### 12.3 Production-ready approach

For production embed new images in a background job store vectors with the model name keep thumbnails for fast display and add a filter for unsafe content.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are mixing embeddings from different CLIP checkpoints forgetting normalisation calling .norm on the output object of get_image_features in Transformers 5 instead of on pooler_output and passing greyscale images without convert("RGB").

### 13.2 Debugging techniques

If results look random check that matching text and image pairs from your own data score higher than random pairs. Try several prompt wordings and compare accuracy on a small labelled sample.

### 13.3 Monitoring

Track recall at k on a fixed test set queries with no good result and the distribution of top similarity scores. A drop in typical scores can signal a new kind of image the model handles poorly.

### 13.4 Logging

Log the CLIP model name prompt templates and index version with every search or classification result.

### 13.5 Security

CLIP inherits biases from web data and the CLIP paper itself reported problematic misclassifications involving people. Do not use zero-shot CLIP labels for decisions about people and review outputs in sensitive applications.

### 13.6 Cost optimization

Precompute image embeddings batch the encoding on GPU use ViT-B/32 when speed matters and store vectors in half precision to cut memory.

---

## 14. Summary

### 14.1 Key takeaways

- CLIP is a dual encoder trained with a symmetric contrastive loss on image caption pairs.
- Matching pairs sit on the diagonal of the batch similarity matrix and a learned temperature sharpens the softmax.
- It enables zero-shot classification and fast text to image search.

### 14.2 Important points to remember

- Prompt wording matters so use templates such as "a photo of a {label}".
- CLIP is weak at counting and detailed reasoning. Use a generative VLM for those.
- The next lesson covers video models which extend image understanding across time.

### 14.3 Quick revision

CLIP trains an image encoder and a text encoder together so matching pairs land close in one embedding space. That gives zero-shot classification and fast search and its encoders live on inside diffusion models and VLMs. The next lesson covers video models which add the time dimension to visual understanding.

