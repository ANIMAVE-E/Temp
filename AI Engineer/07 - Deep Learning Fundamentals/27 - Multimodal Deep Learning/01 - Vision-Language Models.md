# Vision-Language Models

*AI Engineer › Deep Learning Fundamentals › Multimodal Deep Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/vision-language-models

The previous module covered fine-tuning LLMs from LoRA through SFT RLHF and DPO. This module covers multimodal deep learning where models handle more than just text. This lesson introduces vision-language models or VLMs which take images and text together and either match them or answer in text about the image.

![An image and text processed jointly with the model relating the two modalities together](../images/vision-language-models/1785844230770-484803116.png)

*This is exactly what vision language models do: they process image and text together to understand how the two relate.*

---

## 1. Introduction

### 1.1 What is it?

A vision-language model is a neural network that takes an image and text as input and relates the two. Some VLMs score how well an image matches a caption which powers image search. Others read an image plus a question and generate a text answer which powers visual assistants. GPT-4o Gemini Claude Qwen2.5-VL and Llama 3.2 Vision are all VLMs of the second kind.

### 1.2 Why does it exist?

Many real tasks need both sight and language. Reading a bill photo and extracting the total. Answering "Is this rash serious?" about a picture. Finding product photos that match "red kurta with white embroidery". A text only LLM cannot see and a plain image classifier can only output fixed labels. A VLM connects the two so the model can reason about what it sees in open ended language.

### 1.3 Why should you learn it?

Multimodal APIs are now standard in AI products and many open VLMs can be run and fine-tuned on a single GPU. Knowing how a VLM turns an image into tokens explains its costs its limits such as small text in images and how to fine-tune it for tasks such as document understanding.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Looking at a photo while reading its caption helps a person understand both together far better than either alone. A vision-language model learns to connect images and text in this same combined way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants a system that can answer questions about the content of an image not just process text. Vision-language models solve this directly understanding both the visual content and the text of the question together.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without vision-language models a system would need entirely separate disconnected tools for understanding images and text missing the ability to reason about them together.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Vision-language model | A model that takes images and text together and relates them |
| Multimodal | Involving more than one type of data such as images text audio or video |
| Vision encoder | The network that turns an image into feature vectors. Usually a Vision Transformer and sometimes a CNN |
| Vision Transformer (ViT) | A transformer that cuts an image into fixed size patches such as 14 x 14 pixels and treats each patch like a token |
| Projector | A small linear layer or MLP that maps vision features into the LLM's embedding size |
| Shared embedding space | A vector space where image and text embeddings can be compared directly as in CLIP |
| Visual question answering (VQA) | Answering a text question about an image |

### 3.2 Fundamental principles

Every VLM has to turn pixels into vectors that a language model can use. There are three main designs. Dual encoders such as CLIP encode the image and the text separately into one shared embedding space and compare them with cosine similarity. Cross-attention models such as DeepMind's Flamingo insert layers inside the language model that attend to image features. Projector models such as LLaVA turn image patch features into a sequence of image tokens and place them in front of the text tokens of an ordinary decoder LLM. Most open chat VLMs today use the projector design.

![An image input and text input both going into a shared model that understands both together producing a response grounded in both](../images/vision-language-models/1785776566751-238058138.png)

*This combined understanding image and text together is exactly what defines a vision-language model.*

### 3.3 Important components

- A vision encoder such as a ViT or a CNN from the earlier CNN modules that turns the image into patch features.
- A connector that brings image features to the language side. This is a projector a cross-attention layer or a shared embedding space.
- A language model or text encoder. Generative VLMs use a decoder LLM like the ones from the LLM module.
- Paired training data of images with captions questions and answers or documents.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Resize and normalise the image then cut it into patches. A 224 x 224 image with 14 x 14 patches gives 16 x 16 = 256 patches.
> - The vision encoder turns each patch into a feature vector.
> - The projector maps those vectors to the LLM's embedding size so each becomes an image token.
> - Image tokens are placed in the sequence with the text tokens of the prompt.
> - The LLM attends over both and generates the answer one token at a time.

### 4.2 Internal processing

Inside a projector style VLM the LLM sees image tokens just like word tokens. Attention lets every text token look at every image patch so a question about the top left corner can focus on those patches. Training usually happens in two stages. First only the projector is trained on image caption pairs so image tokens land in a space the frozen LLM understands. Then the projector and LLM are fine-tuned on visual instruction data such as questions and answers about images.

![An image encoder producing visual features and a text encoder producing language features both mapping into a shared space](../images/vision-language-models/1785776568144-138293394.png)

*This shared space is exactly what allows the model to relate visual content to language meaningfully.*

### 4.3 Data flow

Image bytes flow through preprocessing into the vision encoder then the projector and become a block of image tokens. Text flows through the tokenizer into embeddings. Both are joined into one sequence that flows through the LLM which outputs text. In a dual encoder like CLIP the flow ends earlier with two vectors and a similarity score.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covered models that understand images and text together. The next lesson covers CLIP a specific widely used vision-language model.

![This lesson covering models that understand images and text together and the next lesson covering CLIP as a specific widely used vision-language model](../images/vision-language-models/1785776569574-936541908.png)

*CLIP covered next is one of the most influential concrete examples of the vision-language model concept introduced in this lesson.*

### 5.2 Component interaction

- The vision encoder builds on the CNN modules and on the transformer idea applied to image patches.
- The language side reuses the decoder LLMs and fine-tuning methods from the previous modules including LoRA and SFT.
- CLIP in the next lesson is the classic dual encoder and its image encoder is also used inside many generative VLMs such as LLaVA.

### 5.3 Scalability considerations

Image tokens are expensive. One 336 x 336 image with 14 x 14 patches becomes 576 tokens in LLaVA-1.5 and high resolution documents can turn into thousands of tokens. This drives both latency and API cost. Many models reduce tokens by pooling patches or by tiling only the parts of an image that need detail. Training needs large paired datasets such as LAION style image caption sets and curated visual instruction data.

### 5.4 Where it fits in production

In production VLMs power document and receipt extraction visual search product tagging accessibility captions screen understanding for agents and visual chat assistants. Teams usually call a hosted multimodal API or serve an open VLM and fine-tune it with LoRA on their own images.

---

## 6. Examples

### 6.1 Beginner example

Give a VLM a photo of two cats on a sofa and ask "How many cats are there?" A VQA model replies with a short answer. A chat VLM can also explain where they are and what they are doing. Section 7.1 runs this with BLIP.

### 6.2 Intermediate example

The code below shows the shapes inside a projector style VLM using random weights. It turns one image into patch features then image tokens and joins them with 12 text token embeddings. It runs on any laptop because nothing is downloaded.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
image = torch.rand(1, 3, 224, 224)
patch_size = 14
vision_dim = 1024
llm_dim = 2048

patchify = nn.Conv2d(3, vision_dim, kernel_size=patch_size, stride=patch_size)
patch_features = patchify(image).flatten(2).transpose(1, 2)
print("patch features:", tuple(patch_features.shape))

projector = nn.Sequential(nn.Linear(vision_dim, llm_dim), nn.GELU(), nn.Linear(llm_dim, llm_dim))
image_tokens = projector(patch_features)
print("image tokens for the LLM:", tuple(image_tokens.shape))

text_embeddings = torch.rand(1, 12, llm_dim)
llm_input = torch.cat([image_tokens, text_embeddings], dim=1)
print("sequence fed to the LLM:", tuple(llm_input.shape))
```

Output:

```text
patch features: (1, 256, 1024)
image tokens for the LLM: (1, 256, 2048)
sequence fed to the LLM: (1, 268, 2048)
```

The image alone becomes 256 tokens which is far more than the 12 text tokens. That is why images dominate the cost of many multimodal requests.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An expense app lets employees upload photos of restaurant bills. A VLM reads each photo and returns the merchant date GST amount and total as JSON. Validation rules check that the numbers add up and unclear photos go to a human. This replaced a separate OCR step plus hand written parsing rules.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that answers a question about an image with Salesforce BLIP. It downloads the model and a sample COCO photo the first time it runs.

```python
import requests
from PIL import Image
from transformers import BlipForQuestionAnswering, BlipProcessor

processor = BlipProcessor.from_pretrained("Salesforce/blip-vqa-base")
model = BlipForQuestionAnswering.from_pretrained("Salesforce/blip-vqa-base")

url = "http://images.cocodataset.org/val2017/000000039769.jpg"
image = Image.open(requests.get(url, stream=True).raw).convert("RGB")
question = "How many cats are there?"

inputs = processor(images=image, text=question, return_tensors="pt")
output = model.generate(**inputs)

print(processor.decode(output[0], skip_special_tokens=True))
```

It prints a short answer such as 2. BLIP VQA is trained to give one word or short phrase answers. For full sentence answers use a chat VLM such as Qwen2.5-VL through AutoProcessor and AutoModelForImageTextToText.

### 7.2 Code explanation

- BlipProcessor resizes and normalises the image and tokenises the question in the format BLIP was trained with.
- BlipForQuestionAnswering contains the vision encoder a text encoder that attends to image features and a decoder that writes the answer.
- convert("RGB") avoids errors with greyscale or transparent images.
- generate produces answer tokens and decode turns them into text.

### 7.3 Best coding practices

- Always use the processor that matches the model rather than resizing images yourself.
- Pick the model type for the task. Dual encoders for search and matching. Generative VLMs for questions and extraction.
- Watch image resolution. Small text needs higher resolution and higher resolution costs more tokens.
- Run on GPU in half precision for larger VLMs.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers with AutoModelForImageTextToText for chat VLMs and dedicated classes for BLIP CLIP and others.
- OpenCLIP for open CLIP style dual encoders.
- Pillow and OpenCV for loading and preprocessing images.
- vLLM which can serve many open VLMs efficiently.

### 8.2 Frameworks

Hosted multimodal APIs from OpenAI Google Anthropic and others accept images alongside text. Open model families such as Qwen2.5-VL Llama 3.2 Vision Gemma 3 and LLaVA can be run locally or fine-tuned with PEFT.

### 8.3 Tools

Benchmarks such as VQAv2 for general questions DocVQA for documents and MMMU for multi subject reasoning help compare models. Labelling tools such as Label Studio support image question and answer annotation.

### 8.4 When to use each

Use a dual encoder such as CLIP for image search deduplication and zero-shot tagging. Use a generative VLM for questions captions and structured extraction. Use plain OCR when you only need the text from clean printed documents.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Handles open ended questions about images instead of fixed labels.
- One model covers captioning VQA document reading and visual chat.
- Reuses strong pretrained vision encoders and LLMs so fine-tuning needs little data.

### 9.2 Drawbacks

- Images cost many tokens which raises latency and price.
- VLMs can hallucinate objects that are not in the image.
- Counting fine spatial reasoning and very small text remain weak spots.
- Training needs large amounts of paired image and text data.

### 9.3 Trade-offs

Larger image resolution and more image tokens improve detail but raise cost. Projector models are simple and reuse any LLM while cross-attention designs keep the LLM sequence shorter. Hosted APIs are easiest while open models give control and lower cost at scale.

### 9.4 Common mistakes

- Using a generative VLM for image search where a CLIP style embedding is faster and cheaper.
- Sending huge images without resizing and paying for thousands of image tokens.
- Trusting counts or numbers read from images without validation.
- Fine-tuning without the model's own chat template and image placeholder tokens.

---

## 10. Best Practices

### 10.1 Industry standards

Most teams start with a strong pretrained VLM test it on their own images and fine-tune with LoRA only if accuracy falls short. Outputs that drive decisions such as amounts or medical hints are validated by rules or people.

### 10.2 Optimization techniques

Resize images to the resolution the model expects crop to the region of interest when possible and ask for structured output such as JSON to make results easy to check.

### 10.3 Performance recommendations

Evaluate on a test set of your own images rather than public benchmarks alone. Include hard cases such as blurry photos handwriting and Indian language text.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI released CLIP in 2021 and its GPT-4o model accepts images and text in one request.

### 11.2 Google DeepMind

DeepMind's Flamingo introduced cross-attention VLMs in 2022 and Google's Gemini models are natively multimodal. Google also released the open PaliGemma and Gemma 3 vision models.

### 11.3 Meta

Meta released Llama 3.2 Vision models in 11B and 90B sizes which add image understanding to Llama through adapter layers.

### 11.4 Alibaba

Alibaba's Qwen team released the open Qwen2-VL and Qwen2.5-VL families which are widely used for document and chart understanding.

### 11.5 Salesforce and the LLaVA team

Salesforce released BLIP and BLIP-2 used in section 7.1. LLaVA from researchers at the University of Wisconsin-Madison and Microsoft Research popularised the simple projector design.

### 11.6 Production architecture

A typical system accepts an upload checks size and type resizes it sends it with a prompt to a hosted or self served VLM validates the structured output and logs the request for review.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a receipt reader that turns photos of Indian shop bills into JSON.

### 12.2 Step-by-step implementation

1. Collect 30 to 50 receipt photos and write the correct merchant date and total for each.
2. Send each photo to a VLM with a prompt asking for JSON with those three fields.
3. Validate the JSON parse dates and check totals against your answers.
4. Report accuracy per field and list the photos that failed with reasons such as blur or handwriting.

### 12.3 Production-ready approach

For production add image quality checks before calling the model retry with a higher resolution crop when fields are missing and route low confidence results to a person.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are passing a BGR OpenCV array where RGB is expected forgetting convert("RGB") for PNG files with transparency and building chat prompts without the image placeholder token the model expects.

### 13.2 Debugging techniques

If answers ignore the image check that pixel values reach the model by printing the processor output shapes. Ask a simple question such as the main colour to confirm the image is being seen.

### 13.3 Monitoring

Track latency image token counts and the rate of invalid or empty outputs. Sample real requests for human review to catch hallucinated content.

### 13.4 Logging

Log the model version image size after resizing prompt version and token counts for each request. Avoid storing raw user images unless you need them and have consent.

### 13.5 Security

Check file type and size before decoding. Text written inside an image can carry prompt injection instructions so never let a VLM's output trigger actions without checks.

### 13.6 Cost optimization

Resize and crop images cache results for repeated images use a smaller VLM for simple tasks and use CLIP embeddings instead of a generative model for search.

---

## 14. Summary

### 14.1 Key takeaways

- A VLM takes images and text together and relates them.
- Three designs: dual encoders like CLIP cross-attention models like Flamingo and projector models like LLaVA.
- Images become many tokens which drives cost and latency.

### 14.2 Important points to remember

- Use dual encoders for search and generative VLMs for questions and extraction.
- Validate numbers and counts read from images.
- The next lesson covers CLIP the dual encoder behind many VLMs.

### 14.3 Quick revision

A vision-language model turns an image into vectors with a vision encoder and connects them to language through a shared embedding space cross-attention or a projector into an LLM. This powers search VQA and document reading. The next lesson covers CLIP the contrastive dual encoder that many of these systems build on.

