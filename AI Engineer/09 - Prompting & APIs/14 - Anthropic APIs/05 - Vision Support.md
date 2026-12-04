# Vision Support

*AI Engineer › Prompting & APIs › Anthropic APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/vision-support

The previous lesson covered system prompts setting overall instructions for Claude. This lesson covers vision support extending Claude beyond text so it can also understand an included image.

![An image included in a message to Claude analyzed alongside the text message resulting in a reply grounded in what the image actually shows](../images/vision-support/1785912416049-269088538.png)

*This is exactly what vision support provides: letting Claude analyze an included image alongside text and reply grounded in what it actually shows.*

---

## 1. Introduction

### 1.1 What is it?

Vision support lets you put one or more images inside a message to Claude next to your text. Claude reads the image and the text together and answers questions about what it sees. It can describe a photo and read text in a screenshot and pull numbers out of a chart or a scanned bill. Claude only reads images. It does not create or edit them.

### 1.2 Why does it exist?

Vision support exists because many real questions involve an image like a photo chart or screenshot that text alone cannot fully describe. Including the image directly lets Claude reason about it accurately.

### 1.3 Why should you learn it?

Many real tasks start with an image. A customer sends a photo of a broken product. An accountant has a scanned invoice. A developer has a screenshot of an error. In the OpenAI APIs module you saw how GPT models take images. This lesson shows the exact image block shape that the Anthropic Messages API expects and the size and cost rules that matter when you send images to Claude.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Showing a colleague a photo instead of describing it in words gets a faster more accurate response. Vision support lets Claude respond the same way directly from the image.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needed to let customers upload a photo of a damaged product for support review. Sending the image directly to Claude through vision support let it assess the damage accurately without a lengthy text description.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> System prompts covered in the previous lesson shape Claude's overall behavior. Vision support instead extends what kind of input Claude can actually understand adding images alongside text.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Multimodal input | A message containing more than one type of content such as text and an image |
| Image content block | A block with type image and a source that holds the picture |
| base64 source | Image bytes encoded as text with a media_type of image/jpeg or image/png or image/gif or image/webp |
| url source | A public https link to the image that Anthropic fetches for you |
| file source | A file_id from the Files API so the same image can be reused without sending the bytes again |
| Grounded reply | A response based on what an image actually shows and not a guess |

### 3.2 Fundamental principles

A text-only message has Claude reason only about written words. Vision support instead lets Claude also reason about an included image.

![Text-only message having Claude reason only about written words compared with vision support letting Claude also reason about an included image](../images/vision-support/1785912418697-683546419.png)

*This comparison shows exactly what vision support adds: genuine understanding of an image not just text.*

### 3.3 Important components

- An image content block included in the content list of a user message.
- A text block with the question. Anthropic's guidance is to place images before the question for best results.
- The Messages API covered earlier in this module which carries both blocks in the same request.
- Claude's vision capability which turns the image into tokens the model can reason over.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Include an image alongside text in a message.
> - Send the combined message to the Messages endpoint.
> - Claude analyzes both the image and the text together.
> - Claude returns a reply grounded in the image content.

### 4.2 Internal processing

When the request arrives the image is decoded and if needed scaled down. It is then turned into image tokens that sit in the context next to your text tokens. For most current Claude models an image whose long edge is above about 1568 pixels is resized down first. A rough guide from Anthropic's documentation is that an image costs about width times height divided by 750 tokens after that resize. A 1092 by 1092 image is therefore about 1600 tokens.

Because images become tokens they count toward the context window and the bill exactly like text. One request can carry many images. Very large images do not give better answers once they pass the resize limit. They only make the upload slower.

![Including an image alongside text in a message sending the combined message to the Messages endpoint Claude analyzing both image and text together Claude returning a reply grounded in the image content](../images/vision-support/1785912420568-217873677.png)

*This flow is exactly the practical process behind getting a genuinely image-aware reply from Claude.*

### 4.3 Data flow

Common vision support use cases include describing or explaining an image answering a question about a specific image and comparing several images in one message. For a comparison label each image with a short text block such as Image 1 and Image 2 placed before it so Claude can refer to them clearly.

![Common vision support use cases including describing or explaining an image content answering a question about a specific image and comparing or analyzing multiple images together](../images/vision-support/1785912422197-924320276.png)

*Recognizing these use cases together is exactly what a developer needs to see how broadly vision support applies.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application needing Claude to understand visual content includes an image alongside text in a message to Claude. Claude analyzes the image and text together and the application uses Claude's grounded reply in its feature.

![An application needing Claude to understand visual content image included alongside text in a message to Claude Claude analyzing the image and text together application using Claude grounded reply in its feature](../images/vision-support/1785912424083-292133757.png)

*This end-to-end view is exactly how vision support fits into a real application needing image understanding.*

### 5.2 Component interaction

- The previous lesson covered system prompts. A system prompt can tell Claude what to look for in every uploaded image such as damage or a missing seal.
- This connects directly to the vision API covered in the OpenAI APIs module. The idea is the same but the block shape is different.
- It also connects to the Messages API covered earlier in this module since images are included in the same content list as text.
- The next lesson covers structured outputs which get Claude's reply in a defined format. Extracting fields from an image into JSON is a common way to combine the two.

### 5.3 Scalability considerations

Image tokens add up fast. A support app that receives thousands of phone photos a day should resize them on the server before calling Claude. For images that are reused across many requests such as a product catalogue photo use the Files API or prompt caching instead of sending the same bytes again.

### 5.4 Where it fits in production

Production applications use vision support for tasks like reviewing uploaded photos reading charts or screenshots and answering questions grounded in visual content.

---

## 6. Examples

### 6.1 Beginner example

Send a local photo as base64 and ask about it. This needs an ANTHROPIC_API_KEY and a file named damaged_package.jpg so the reply depends on your image.

```python
import base64
from pathlib import Path

import anthropic

client = anthropic.Anthropic()

image_data = base64.standard_b64encode(Path("damaged_package.jpg").read_bytes()).decode("utf-8")

response = client.messages.create(
    model="claude-sonnet-4-5",
    max_tokens=500,
    messages=[
        {
            "role": "user",
            "content": [
                {
                    "type": "image",
                    "source": {"type": "base64", "media_type": "image/jpeg", "data": image_data},
                },
                {"type": "text", "text": "What kind of damage is visible on this package? Answer in two lines."},
            ],
        }
    ],
)

print(response.content[0].text)
print("Input tokens:", response.usage.input_tokens)

```

### 6.2 Intermediate example

If the image is already on a public https link you can pass the link instead of the bytes. Anthropic fetches the image for you.

```python
import anthropic

client = anthropic.Anthropic()

image_url = "https://upload.wikimedia.org/wikipedia/commons/a/a7/Camponotus_flavomarginatus_ant.jpg"

response = client.messages.create(
    model="claude-sonnet-4-5",
    max_tokens=300,
    messages=[
        {
            "role": "user",
            "content": [
                {"type": "image", "source": {"type": "url", "url": image_url}},
                {"type": "text", "text": "Describe this image in one sentence."},
            ],
        }
    ],
)

print(response.content[0].text)

```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support platform lets customers upload a photo of a damaged item. Claude analyzes the photo directly assessing the damage and drafting a grounded response for the support agent.

---

## 7. Code Implementation

### 7.1 Complete implementation

This version runs offline. It resizes a large phone photo before sending and builds the correct image block. It also estimates the image tokens so you can predict cost. It uses Pillow which comes with matplotlib.

```python
import base64
import io

from PIL import Image

MAX_EDGE = 1568


def prepare_image(img: Image.Image) -> tuple[dict, int]:
    if max(img.size) > MAX_EDGE:
        img = img.copy()
        img.thumbnail((MAX_EDGE, MAX_EDGE))
    buffer = io.BytesIO()
    img.convert("RGB").save(buffer, format="JPEG", quality=85)
    block = {
        "type": "image",
        "source": {
            "type": "base64",
            "media_type": "image/jpeg",
            "data": base64.standard_b64encode(buffer.getvalue()).decode("utf-8"),
        },
    }
    approx_tokens = round(img.size[0] * img.size[1] / 750)
    return block, approx_tokens


phone_photo = Image.new("RGB", (4000, 3000), color=(200, 180, 150))
block, tokens = prepare_image(phone_photo)

message = {
    "role": "user",
    "content": [
        block,
        {"type": "text", "text": "What kind of damage is visible on this package?"},
    ],
}

print("Original size:", phone_photo.size)
print("Approx image tokens after resize:", tokens)
print("Content block types:", [part["type"] for part in message["content"]])
print("Source keys:", sorted(block["source"].keys()))

```

### 7.2 Code explanation

Running it prints:

```text
Original size: (4000, 3000)
Approx image tokens after resize: 2459
Content block types: ['image', 'text']
Source keys: ['data', 'media_type', 'type']
```

- prepare_image shrinks any image whose long edge is above 1568 pixels. A 4000 by 3000 phone photo becomes 1568 by 1176.
- The photo is saved as JPEG and base64 encoded. The source dictionary has type and media_type and data. A plain file name as the source is not valid.
- The token estimate uses the width times height divided by 750 rule. 1568 times 1176 divided by 750 is about 2459 tokens.
- The message content puts the image block first and the question second.

### 7.3 Best coding practices

- Keep the accompanying question specific so Claude knows exactly what to look for in the image.
- Resize large images before sending them. Past the resize limit extra pixels only add upload time.
- Make sure media_type matches the real format of the bytes. Sending PNG bytes labelled as image/jpeg causes an error.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official anthropic SDK which accepts image blocks with base64 or url or file sources in messages.create.
- Pillow for resizing and converting images before sending them.
- pdf2image or PyMuPDF for turning PDF pages into images when you want page by page control. Claude can also take PDFs directly as document blocks.

### 8.2 Frameworks

Document processing frameworks commonly use vision support to extract information from scanned images or screenshots.

### 8.3 Tools

Image upload and storage tools are commonly needed alongside vision support for a complete image-aware application.

### 8.4 When to use each

Use vision support whenever a question genuinely depends on the content of an image rather than something fully describable in text.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Vision support lets Claude answer questions grounded directly in an image without a manual text description.
- It handles visual content like charts screenshots and photos that text alone cannot fully capture.

### 9.2 Drawbacks

- Very small blurry or low quality images reduce accuracy.
- Claude can make mistakes on precise spatial tasks such as reading an analog clock or counting many small objects.
- Claude does not identify real people from their faces.
- Larger images increase request size and token cost.

### 9.3 Trade-offs

Vision support trades some sensitivity to image quality for genuinely useful image-grounded understanding.

### 9.4 Common mistakes

- Sending a low quality or overly compressed image.
- Asking a vague question alongside the image instead of a specific one.
- Passing a file path or a raw bytes object as the source instead of base64 text or a url.
- Using a wrong media_type such as image/jpg instead of image/jpeg.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice sends reasonably sized clear images paired with a specific question guiding what Claude should focus on.

### 10.2 Optimization techniques

Resize images to a reasonable resolution before sending them balancing analysis accuracy against request size.

### 10.3 Performance recommendations

Test vision support accuracy against the real-world image quality your application will actually encounter.

---

## 11. Real Company Usage

### 11.1 Anthropic

The Claude apps let users attach images and screenshots and the same capability is exposed through the Messages API. Anthropic's documentation includes worked examples for charts and documents and handwritten notes.

### 11.2 Customer support

Support teams use vision models to triage photos of damaged deliveries. The model drafts a description and a human agent approves the refund.

### 11.3 Finance and document processing

Invoice and receipt processing tools send scanned pages to a vision model to pull out the vendor and GSTIN and amounts as structured data.

### 11.4 Software teams

Developers paste screenshots of error dialogs or UI bugs into coding assistants. The model reads the text in the image and suggests a fix.

### 11.5 Accessibility

Apps use vision models to write alt text for images so that screen reader users get a useful description.

### 11.6 Production architecture

A typical production architecture accepts an upload and checks its type and size. It resizes it and sends it with a specific question. It stores Claude's structured answer for review.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a receipt reader. It takes a photo of a shop receipt and resizes it. It asks Claude for the shop name and the date and the total and prints the answer.

### 12.2 Step-by-step implementation

1. Write prepare_image to resize and base64 encode the photo.
2. Build a message with the image block first and a question that asks for shop name and date and total as JSON.
3. Call client.messages.create and print the reply and usage.input_tokens.
4. Compare the token count with the width times height divided by 750 estimate.
5. Discuss how you would handle a case where the uploaded image is very low quality.

### 12.3 Production-ready approach

A production-ready approach validates and resizes uploaded images pairs them with a specific question and handles low-quality images gracefully.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is poor analysis caused by a very low resolution or heavily compressed image. Another is an invalid request error because the media_type does not match the bytes or because the base64 string includes a data URL prefix such as data:image/png;base64.

### 13.2 Debugging techniques

When image analysis seems inaccurate check the image quality and resolution and consider whether the accompanying question was specific enough.

### 13.3 Monitoring

Monitor vision request volume and average image size especially as usage grows across an application.

### 13.4 Logging

Log vision requests and their outcomes supporting debugging of unexpected image analysis results.

### 13.5 Security

Uploaded images can contain sensitive information such as Aadhaar numbers or faces. Handle them with the same privacy care as other personal data. Text inside an image can also try to inject instructions so treat image content as untrusted input.

### 13.6 Cost optimization

Resize images before sending them since image tokens grow with pixel count. Crop to the region that matters when you can. A cropped receipt costs far fewer tokens than a full photo of the table.

---

## 14. Summary

### 14.1 Key takeaways

- Vision support lets you include image blocks next to text in a message to Claude.
- An image block has a source of type base64 or url or file.
- Images become tokens. A rough guide is width times height divided by 750 after resizing.
- Image quality and a specific question matter most for accuracy.

### 14.2 Important points to remember

- Use a reasonably sized clear image and match media_type to the real format.
- Pair the image with a specific guiding question placed after the image.
- The next lesson covers structured outputs getting Claude's reply in a defined format.

### 14.3 Quick revision

Vision support lets Claude analyze images sent as base64 or url or file blocks next to your text. Resize large images and ask specific questions. The next lesson covers structured outputs getting Claude's reply in a defined format.

