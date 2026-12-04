# Inpainting

*AI Engineer › Hugging Face Ecosystem › Diffusers* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/inpainting

The previous topic covered image-to-image which redraws a whole picture. This lesson covers inpainting. You give the pipeline an image and a black and white mask and it redraws only the white region from a text prompt while the rest of the picture is kept.

![An image with one specific region needing replacement inpainting regenerating just that masked region leaving the rest untouched resulting in final image with only the masked area changed seamlessly](../images/inpainting/1785945701619-149388010.png)

*This is exactly what inpainting does: precisely regenerating one specific part of an image while leaving everything around it exactly as it was.*

---

## 1. Introduction

### 1.1 What is it?

Inpainting fills or replaces a masked region of an image. The mask is a grayscale image of the same size where white pixels mean repaint and black pixels mean keep. The model sees the surrounding pixels so the new content matches the lighting perspective and style around it. In Diffusers you use AutoPipelineForInpainting with either a dedicated inpainting checkpoint or a normal Stable Diffusion checkpoint.

### 1.2 Why does it exist?

Image-to-image changes everything at once. Most real edits are local. You want to remove a stranger from a holiday photo replace a product on a shelf or fix a hand that came out wrong in a generated image. Inpainting changes only that region so the parts you already like stay as they are.

### 1.3 Why should you learn it?

Inpainting is the core of object removal background replacement and generative fill features in modern photo editors. It also teaches how a mask steers a diffusion model which prepares you for ControlNet in the next topic where an extra image steers the whole generation.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a wall painter in Chennai fixing a damp patch on a living room wall. They tape off the patch so the rest of the wall is protected and repaint only inside the tape. A good painter also matches the shade and texture of the wall around it so nobody can see the repair. The tape is the mask and matching the surroundings is what the model learns.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A marketing team had a great product photo but an unwanted object was visible in the background. Using inpainting they masked just that unwanted object and regenerated only that small region producing a clean final photo without needing to reshoot anything.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Image-to-image covered in the previous lesson transforms an entire image together. Inpainting instead regenerates only a specific masked region nothing else useful whenever precise targeted editing matters more than a broad transformation.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Mask | A grayscale image where white means repaint and black means keep |
| Masked image | The original image with the masked region blanked out which the model uses as context |
| Inpainting checkpoint | A Stable Diffusion model fine-tuned for inpainting whose U-Net takes 9 input channels instead of 4 |
| Mask blur | Softening the mask edge so the new content fades into the old without a hard seam |
| Strength | How much noise is added inside the mask. 1.0 fully replaces the region and lower values keep some of it |
| apply_overlay | A Diffusers helper that pastes the original pixels back outside the mask after generation |

### 3.2 Fundamental principles

Image-to-image noises and redraws the whole latent. Inpainting works on the same latent but only the masked area is free to change. A dedicated inpainting checkpoint receives three inputs at every step. These are the noisy latent with 4 channels the masked image latent with 4 channels and the mask itself with 1 channel. With a normal checkpoint Diffusers instead blends the latents after each step so that outside the mask the latent is reset to a noised copy of the original.

![Image-to-image covered earlier transforming the entire image together compared with inpainting regenerating only a specific masked region nothing else](../images/inpainting/1785945703673-638520380.png)

*This comparison shows exactly what inpainting adds: precise targeted control over exactly which part of an image actually changes.*

### 3.3 Important components

- The original image which is encoded to a latent and also used as context.
- The mask which is resized to 64 x 64 for a 512 x 512 image so it matches the latent grid.
- The prompt describing what should appear inside the mask.
- An inpainting checkpoint such as stable-diffusion-v1-5/stable-diffusion-inpainting or an SDXL inpainting model.
- Post processing with mask blur and apply_overlay so the edit blends and the untouched area keeps its exact pixels.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take an existing image and a mask marking one specific region.
> - Leave everything outside the mask completely untouched.
> - Regenerate only the masked region guided by a text prompt.
> - The final image blends the regenerated region seamlessly with the untouched rest.

### 4.2 Internal processing

The pipeline resizes the mask to the latent size and encodes the image with the VAE. At each denoising step the U-Net predicts noise using the prompt the noisy latent and with an inpainting checkpoint the masked image and mask as extra channels. Because the model sees the surroundings it learns to continue edges lighting and texture into the hole. At the end the VAE decodes the whole latent. The VAE round trip slightly changes pixels everywhere so for a perfectly untouched background you paste the original back with apply_overlay.

![Taking an existing image and a mask marking one specific region leaving everything outside the mask completely untouched regenerating only the masked region guided by a text prompt final image blends the regenerated region seamlessly with the untouched rest](../images/inpainting/1785945705343-544985897.png)

*This flow is exactly the practical process behind precisely regenerating just one region of an image with inpainting.*

### 4.3 Data flow

The image and mask flow into the pipeline at 512 x 512. Both become 64 x 64 tensors in latent space so one latent cell covers an 8 x 8 pixel block. Masks therefore cannot be sharper than 8 pixels in latent space. The prompt flows through the text encoder as usual. The output image is decoded and then optionally combined with the original using the full resolution mask.

![Why inpainting matters for precise targeted image editing including changing only the specific region that genuinely needs to change keeping everything else in the image perfectly untouched and enabling removing or replacing a specific object cleanly](../images/inpainting/1785945707021-887823438.png)

*Recognizing these benefits together is exactly what a developer needs to see why inpainting is essential for genuinely precise targeted image editing.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An image needing one specific region replaced without affecting the rest has a mask define exactly which region gets regenerated guided by a prompt. Only the masked region regenerates everything else stays unchanged producing a seamless final image with precise targeted editing.

![An image needing one specific region replaced without affecting the rest mask defining exactly which region gets regenerated guided by a prompt only the masked region regenerates everything else stays unchanged seamless final image produced with precise targeted editing](../images/inpainting/1785945708646-556898344.png)

*This end-to-end view is exactly how inpainting fits into a real task needing precise targeted editing of a specific image region.*

### 5.2 Component interaction

- The next lesson covers ControlNet guiding generation precisely with an extra structural input.
- This builds directly on image-to-image covered in the previous lesson.
- It also connects to Stable Diffusion covered earlier in this module since inpainting builds on that same underlying diffusion process applied to a specific masked region.

### 5.3 Scalability considerations

Cost is about the same as generating a full image of the same size because the U-Net still processes the whole latent. For a small edit on a large photo crop a region around the mask run inpainting on that crop and paste it back. Diffusers supports this with the padding_mask_crop argument.

### 5.4 Where it fits in production

Photo editors use inpainting for object removal and generative fill. E-commerce teams use it to replace backgrounds behind products. Image generation apps use it to fix faces hands or text in an otherwise good generated image.

---

## 6. Examples

### 6.1 Beginner example

Build a mask with Pillow and see how it maps onto the latent grid and how latent blending keeps the unmasked area. This runs without any model.

```python
import numpy as np
from PIL import Image, ImageDraw

mask = Image.new("L", (512, 512), 0)
ImageDraw.Draw(mask).rectangle([192, 256, 351, 447], fill=255)
mask.save("mask.png")

pixels = np.array(mask)
print("Pixels to repaint:", int((pixels == 255).sum()), "of", pixels.size)

latent_mask = np.array(mask.resize((64, 64), Image.NEAREST)) / 255.0
print("Latent mask shape:", latent_mask.shape, "| latent cells to repaint:", int(latent_mask.sum()))

rng = np.random.default_rng(0)
original_latent = rng.normal(size=(64, 64))
generated_latent = rng.normal(size=(64, 64))
blended = (1 - latent_mask) * original_latent + latent_mask * generated_latent

keep = latent_mask == 0
print("Outside the mask equals original:", np.allclose(blended[keep], original_latent[keep]))
print("Inside the mask equals new content:", np.allclose(blended[~keep], generated_latent[~keep]))
```

Output:

```text
Pixels to repaint: 30720 of 262144
Latent mask shape: (64, 64) | latent cells to repaint: 480
Outside the mask equals original: True
Inside the mask equals new content: True
```

The 160 x 192 pixel rectangle becomes a 20 x 24 block of latent cells because each cell covers 8 x 8 pixels. The blending line is the same idea Diffusers uses with a normal checkpoint. Outside the mask the original latent is kept and inside it the newly generated latent is used.

### 6.2 Intermediate example

Remove an unwanted object. Mask the object with a little margin around it and prompt for what should be behind it.

```python
result = pipe(
    prompt="empty wooden floor, natural light, photo",
    negative_prompt="person, chair, object, text",
    image=image,
    mask_image=pipe.mask_processor.blur(mask, blur_factor=16),
    num_inference_steps=40,
).images[0]
```

Describe the background and not the object you are removing. Putting the object in the negative prompt helps stop the model from drawing it back. Here pipe image and mask are the same as in the full script in section 7.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An online fashion store photographs every kurta on a model in one studio. For festive campaigns they mask the plain grey background and inpaint scenes such as a Diwali courtyard with diyas. The kurta and the model stay pixel exact because the team pastes the original back with apply_overlay. A designer reviews each image before it goes live.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete script that adds a plant to a living room photo. Save a photo as living_room.jpg and a mask as mask.png where the spot for the plant is white. It needs a GPU for reasonable speed and downloads the inpainting model on first run.

```python
import torch
from diffusers import AutoPipelineForInpainting
from diffusers.utils import load_image, make_image_grid

MODEL_ID = "stable-diffusion-v1-5/stable-diffusion-inpainting"

def load_pipeline():
    device = "cuda" if torch.cuda.is_available() else "cpu"
    dtype = torch.float16 if device == "cuda" else torch.float32
    pipe = AutoPipelineForInpainting.from_pretrained(MODEL_ID, torch_dtype=dtype)
    return pipe.to(device), device

def inpaint(pipe, device, image, mask, prompt, seed=42):
    soft_mask = pipe.mask_processor.blur(mask, blur_factor=12)
    generator = torch.Generator(device).manual_seed(seed)
    result = pipe(
        prompt=prompt,
        negative_prompt="blurry, distorted, extra objects",
        image=image,
        mask_image=soft_mask,
        num_inference_steps=40,
        guidance_scale=7.5,
        generator=generator,
    ).images[0]
    return pipe.image_processor.apply_overlay(mask, image, result)

if __name__ == "__main__":
    pipe, device = load_pipeline()
    print("Pipeline:", type(pipe).__name__)

    image = load_image("living_room.jpg").convert("RGB").resize((512, 512))
    mask = load_image("mask.png").convert("L").resize((512, 512))

    final = inpaint(pipe, device, image, mask, "a green potted monstera plant in a clay pot")
    final.save("living_room_plant.png")
    make_image_grid([image, mask.convert("RGB"), final], rows=1, cols=3).save("inpaint_grid.png")
    print("Saved living_room_plant.png and inpaint_grid.png")
```

### 7.2 Code explanation

- AutoPipelineForInpainting loads StableDiffusionInpaintPipeline for this dedicated inpainting checkpoint.
- The mask is loaded in L mode which is single channel grayscale and resized to match the image.
- mask_processor.blur softens the mask edge so the new plant fades into the floor and wall.
- The pipeline redraws the masked region using the prompt and the visible surroundings.
- apply_overlay pastes the original pixels back outside the mask so the rest of the room stays exactly as photographed.
- make_image_grid saves the photo mask and result side by side for review.

### 7.3 Best coding practices

- Make the mask a little larger than the object so no edge of it remains.
- Use a dedicated inpainting checkpoint for big changes and a normal checkpoint with strength below 1.0 for small touch ups.
- Blur the mask edge and paste back the original with apply_overlay.
- Describe the whole intended region in the prompt including lighting and style.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Diffusers which provides AutoPipelineForInpainting and pipelines for SD 1.5 SDXL and newer models.
- Pillow and NumPy which create and edit masks.
- Segment Anything and other segmentation models which create precise object masks automatically from a click or a box.

### 8.2 Frameworks

ComfyUI and AUTOMATIC1111 WebUI offer inpainting with a brush to paint the mask. Commercial editors such as Adobe Photoshop offer similar generative fill features built on their own models.

### 8.3 Tools

Mask painting can be done in any image editor that exports a black and white PNG. For automatic masks a segmentation model such as SAM can produce a mask for an object from one click.

### 8.4 When to use each

Use inpainting when one region must change and the rest must stay. Use image-to-image when the whole image should change style. Use ControlNet when you need the overall structure kept while the content changes everywhere.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Changes only the region you choose.
- Uses the surrounding pixels so the new content matches lighting and style.
- Works for removal replacement and adding new objects.

### 9.2 Drawbacks

- The VAE round trip slightly alters unmasked pixels unless you paste the original back.
- Hard mask edges can leave visible seams.
- Large masks give the model little context and results can look out of place.
- Cost is close to a full generation even for a small mask unless you crop.

### 9.3 Trade-offs

A tight mask protects more of the original but can leave traces of the old object. A larger mask removes everything but gives the model more to invent. A blurred edge hides seams but lets the change bleed slightly outside the mask.

### 9.4 Common mistakes

- Swapping the colours so black marks the region to repaint.
- Using a mask with a different size from the image.
- A mask that hugs the object so its outline or shadow remains.
- Prompting for the object to remove instead of describing the background that should replace it.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is white repaint and black keep masks a small margin around objects a blurred edge and pasting back the original pixels.

### 10.2 Optimization techniques

For small edits on large photos crop around the mask with padding_mask_crop so the model works at its native resolution on the region that matters.

### 10.3 Performance recommendations

Use float16 on GPU and about 30 to 50 steps. Reuse a loaded text-to-image pipeline with AutoPipelineForInpainting.from_pipe when the same model can do both jobs.

---

## 11. Real Company Usage

### 11.1 Runway

Runway released the Stable Diffusion 1.5 inpainting checkpoint in 2022. Its U-Net takes the mask and the masked image as extra inputs and the checkpoint used in this lesson is the maintained copy of those weights.

Netflix uses inpainting-style editing for creative content adjustments.

### 11.2 Adobe

Adobe added Generative Fill to Photoshop in 2023. It lets users select a region and type a prompt which is inpainting powered by Adobe's own Firefly models.

Uber uses inpainting-style editing for internal design content adjustments.

### 11.3 Meta Segment Anything

Meta released the Segment Anything Model in 2023. It produces object masks from a click and is widely paired with diffusion inpainting for one click object removal.

Airbnb uses inpainting-style editing to help hosts clean up listing photos.

### 11.4 Hugging Face Diffusers

Diffusers provides inpainting pipelines for Stable Diffusion SDXL and newer models with helpers such as mask blur and apply_overlay.

Spotify uses inpainting-style editing for cover art adjustments.

Stripe uses inpainting-style editing for internal design content adjustments.

Amazon uses inpainting-style editing for product photo cleanup and adjustment.

### 11.5 Production architecture

A typical production setup has a front end where the user paints or clicks to create a mask. A segmentation model refines the mask and a GPU worker runs the inpainting pipeline. The original pixels are pasted back and the result is moderated before it is shown.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an object removal tool that takes a photo and a mask and returns a clean photo.

### 12.2 Step-by-step implementation

1. Take a photo with one object you want to remove and resize it to 512 x 512.
2. Paint a white mask over the object with a small margin and save it as a PNG.
3. Run the script from section 7 with a prompt describing the background.
4. Compare results with mask blur 0 8 and 16 and with and without apply_overlay.
5. Try a normal Stable Diffusion checkpoint with strength 0.75 and compare it with the dedicated inpainting model.

### 12.3 Production-ready approach

A production-ready approach creates masks with a segmentation model adds a margin and blur pastes back original pixels logs image mask prompt and seed and moderates the output.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are inverted masks where the background gets repainted instead of the object and leftover outlines of the removed object because the mask was too tight. Another is a visible rectangle or colour shift around the edit when the mask edge is hard.

### 13.2 Debugging techniques

Save and look at the mask the pipeline actually received. Check that white covers the object with a margin. If colours shift outside the mask use apply_overlay and if seams show increase the mask blur.

### 13.3 Monitoring

Monitor generation time and resource usage for inpainting similar to monitoring standard image generation.

### 13.4 Logging

Log the original image mask and prompt used for each inpainting operation supporting reproducibility.

### 13.5 Security

Inpainting can remove or add people and objects in real photos which can create misleading images. Moderate inputs and outputs follow local laws on manipulated media and consider adding a visible or invisible mark to edited images.

### 13.6 Cost optimization

Crop around small masks with padding_mask_crop and reuse loaded models with from_pipe to cut GPU time per edit.

---

## 14. Summary

### 14.1 Key takeaways

- Inpainting redraws only the white region of a mask using the prompt and the surrounding pixels.
- Dedicated inpainting checkpoints take the mask and masked image as extra U-Net inputs.
- Blur the mask edge and use apply_overlay to keep the rest of the image exact.
- AutoPipelineForInpainting runs it in Diffusers.

### 14.2 Important points to remember

- White means repaint and black means keep.
- Make the mask slightly larger than the object.
- The next topic covers ControlNet which steers generation with an extra structural input such as edges or a pose.

### 14.3 Quick revision

Inpainting redraws only a masked region from a prompt while using the surroundings for context so edits blend in. A soft mask and apply_overlay keep everything else exact. The next topic covers ControlNet which steers generation with an extra structural input such as edges or a pose.

