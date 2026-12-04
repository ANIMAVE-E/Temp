# Diffusion Models

*AI Engineer › Deep Learning Fundamentals › Generative Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/diffusion-models

The previous lesson covered GANs that generate data through a competing pair of networks. This lesson covers diffusion models that generate data by learning to reverse a gradual noising process instead.

![Pure noise iteratively denoised step by step into a realistic generated sample](../images/diffusion-models/1785844062794-913116672.png)

*This is exactly what a diffusion model does: it starts from pure noise and gradually denoises it into a realistic sample.*

---

## 1. Introduction

### 1.1 What is it?

A diffusion model learns to turn random noise into data. Training uses a fixed forward process that adds a little Gaussian noise to a clean sample over many steps until only noise is left. A neural network learns the reverse: given a noisy sample and the step number it predicts the noise that was added. Generation starts from pure noise and removes the predicted noise step by step.

### 1.2 Why does it exist?

GANs give sharp images but are unstable and often miss parts of the data (mode collapse). VAEs are stable but blurry. Denoising diffusion probabilistic models (DDPM by Ho Jain and Abbeel in 2020) showed that a simple regression loss (predict the noise) trains stably covers the data well and gives very high quality samples. By 2021 diffusion models beat GANs on ImageNet image quality.

### 1.3 Why should you learn it?

Diffusion models and their close relative flow matching power most modern image and video generators such as Stable Diffusion FLUX Imagen and DALL-E 3. As an AI engineer you will mostly use them through libraries and APIs but you need to understand steps schedulers guidance scale and latent space to tune quality speed and cost.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a photo restorer cleaning a badly faded photograph. They do not fix everything in one stroke. Each pass removes a little damage and reveals a bit more detail and each pass is easier because the picture is clearer. A diffusion model is trained on millions of photos that were damaged on purpose by known amounts of noise so it learns exactly how to undo one small step of damage. Starting from pure noise and repeating this many times produces a brand new image.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants extremely high-quality generated images sharper and more detailed than earlier generative techniques typically produce. Diffusion models address this directly since their gradual generation process tends to produce very high-quality results.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without diffusion models achieving the current level of image generation quality seen in many modern AI systems would be much harder to reach.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Forward process | Fixed procedure that adds Gaussian noise to data over T steps until it is pure noise |
| Reverse process | Learned procedure that removes noise step by step to generate data |
| Noise schedule β_t | How much noise is added at each step; ᾱ_t is the running product of (1 − β_t) |
| Noise predictor ε_θ(x_t t) | The network (usually a U-Net or transformer) that predicts the added noise |
| Sampler or scheduler | The update rule used at generation time such as DDPM DDIM or DPM-Solver |
| Latent diffusion | Running diffusion on a compressed autoencoder latent instead of raw pixels |
| Classifier free guidance | Mixing conditional and unconditional predictions to follow the text prompt more strongly |

### 3.2 Fundamental principles

A clean image gets a little Gaussian noise added at each of T steps (T = 1000 in DDPM). After enough steps it becomes pure random noise. Because the noise is Gaussian you can jump straight to any step t with one formula: x_t = √ᾱ_t × x_0 + √(1 − ᾱ_t) × ε where ε is standard normal noise. This makes training cheap since you never have to loop through the steps.

![A clean image having a little noise added repeatedly until it becomes pure random noise](../images/diffusion-models/1785774797777-459872564.png)

*This forward noising process is simple to define and gives the model exactly the data it needs to learn the reverse process.*

### 3.3 Important components

- A forward process with a noise schedule such as linear (DDPM) or cosine.
- A noise prediction network that takes the noisy sample and the timestep (as a sinusoidal embedding) and outputs the predicted noise.
- A sampler that runs the reverse process from noise to data.
- For text to image a text encoder whose output conditions the network through cross attention plus classifier free guidance.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick a random training sample x_0 a random step t and random noise ε.
> - Make the noisy sample x_t = √ᾱ_t × x_0 + √(1 − ᾱ_t) × ε.
> - Train the network to predict ε from x_t and t using mean squared error.
> - To generate start from x_T drawn from N(0 I).
> - At each step use the predicted noise to compute a slightly cleaner x_(t−1) and add a little fresh noise (DDPM) or none (DDIM).
> - After the last step x_0 is the generated sample.

### 4.2 Internal processing

The training loss is just L = mean of (ε − ε_θ(x_t t))². It is a regression problem so there is no adversarial game and training is stable. The DDPM sampling update is x_(t−1) = (x_t − β_t / √(1 − ᾱ_t) × ε_θ) / √α_t + √β_t × z with fresh noise z. Predicting the noise is equivalent to estimating the score (the direction towards more likely data) which links diffusion to score based models by Song and Ermon.

```text
x_t      = sqrt(alpha_bar_t) * x_0 + sqrt(1 - alpha_bar_t) * eps
loss     = mean((eps - eps_theta(x_t, t))**2)
x_{t-1}  = (x_t - beta_t / sqrt(1 - alpha_bar_t) * eps_theta(x_t, t)) / sqrt(alpha_t) + sqrt(beta_t) * z
```

Modern text to image systems add three ideas on top. Latent diffusion runs the whole process in an autoencoder's compressed latent space. Cross attention injects the text prompt embedding into the network. Classifier free guidance runs the network with and without the prompt and pushes the prediction further towards the prompt: ε = ε_uncond + w × (ε_cond − ε_uncond) where w is the guidance scale. Newer models such as Stable Diffusion 3 and FLUX use flow matching which learns a straighter path from noise to data but keeps the same overall idea.

### 4.3 Data flow

During training clean data flows through the forward noising process. During generation pure noise flows backward through the learned reverse process to produce a final result.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

To generate new data start from pure random noise. The same network is applied at every step with a different timestep value. In latent diffusion an autoencoder decoder turns the final latent into pixels. For text to image the prompt is encoded by a text encoder and fed to the network at every step.

![Pure random noise having a little noise removed step by step by the model gradually revealing a clean generated image](../images/diffusion-models/1785774799093-639301718.png)

*This reverse process is exactly how diffusion models transform random noise into realistic high-quality generated results.*

### 5.2 Component interaction

- Diffusion models offer a stable generative approach compared to the VAEs and GANs covered earlier in this module.
- Latent diffusion uses an autoencoder like those in the first two lessons of this module to compress images first.
- Autoregressive models covered in the next lesson generate data one token at a time instead.
- The noise predictor is usually a U-Net with attention layers or a Diffusion Transformer (DiT) built from the transformer blocks covered in earlier modules.

### 5.3 Scalability considerations

Sampling is the expensive part. DDPM uses one network call per step so 1000 steps means 1000 forward passes for one image. Faster samplers (DDIM DPM-Solver) need 20 to 50 steps and distilled models such as latent consistency models and SDXL Turbo need 1 to 4 steps. Latent diffusion cuts cost further: Stable Diffusion works on a 64 × 64 × 4 latent instead of a 512 × 512 × 3 image which is 48 times fewer values.

### 5.4 Where it fits in production

Production image and video generators use latent diffusion or flow matching models with fast samplers and classifier free guidance served on GPUs. Typical knobs exposed to users are the prompt the number of steps the guidance scale the seed and the image size.

---

## 6. Examples

### 6.1 Beginner example

Applying the correct DDPM forward process to an image at different timesteps. The image is scaled to −1 to 1 as diffusion models expect.

```python
import torch

T = 1000
betas = torch.linspace(1e-4, 0.02, T)
alpha_bars = torch.cumprod(1.0 - betas, dim=0)

def add_noise(x0, t):
    eps = torch.randn_like(x0)
    ab = alpha_bars[t]
    x_t = ab.sqrt() * x0 + (1 - ab).sqrt() * eps
    return x_t, eps

torch.manual_seed(0)
clean_image = torch.rand(1, 3, 32, 32) * 2 - 1

for t in [0, 100, 250, 500, 999]:
    noisy, eps = add_noise(clean_image, t)
    corr = torch.corrcoef(torch.stack([noisy.flatten(), clean_image.flatten()]))[0, 1]
    print(f"t={t:>3}  signal weight {alpha_bars[t].sqrt():.3f}  noise weight {(1 - alpha_bars[t]).sqrt():.3f}  "
          f"correlation with clean image {corr:.3f}")
```

Output:

```text
t=  0  signal weight 1.000  noise weight 0.010  correlation with clean image 1.000
t=100  signal weight 0.946  noise weight 0.324  correlation with clean image 0.860
t=250  signal weight 0.722  noise weight 0.692  correlation with clean image 0.498
t=500  signal weight 0.279  noise weight 0.960  correlation with clean image 0.182
t=999  signal weight 0.006  noise weight 1.000  correlation with clean image 0.051
```

The signal weight falls and the noise weight rises with t. Their squares always add to 1 so the overall variance stays the same. By t = 999 almost nothing of the original image is left and the correlation is close to zero.

### 6.2 Intermediate example

Generating images with a small pretrained DDPM from Hugging Face Diffusers and then switching to the DDIM scheduler to use only 50 steps. Install with pip install diffusers. The model is small but 1000 steps on a CPU takes a few minutes.

```python
import torch
from diffusers import DDPMPipeline, DDIMScheduler

pipe = DDPMPipeline.from_pretrained("google/ddpm-cifar10-32")
generator = torch.Generator().manual_seed(0)

slow = pipe(batch_size=4, num_inference_steps=1000, generator=generator).images

pipe.scheduler = DDIMScheduler.from_config(pipe.scheduler.config)
fast = pipe(batch_size=4, num_inference_steps=50, generator=generator).images

for i, image in enumerate(fast):
    image.save(f"sample_{i}.png")
print(len(slow), "images with 1000 steps and", len(fast), "images with 50 DDIM steps")
```

The first call runs all 1000 DDPM steps. After swapping in DDIMScheduler the same trained model makes images in 50 steps. Schedulers change only the sampling rule not the trained weights.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A D2C fashion brand in India needs hundreds of lifestyle images for festive season listings. Their team uses an open latent diffusion model with a ControlNet so the generated model pose and background follow a sketch while the product stays the same. They set 30 sampler steps and a guidance scale around 5 to 7 and review every image before it goes live. Generating each image takes a few seconds on one GPU compared with days for a photo shoot.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete DDPM built from scratch in PyTorch on 2D two moons data so it trains on a CPU in seconds. It uses the closed form forward process a sinusoidal timestep embedding the noise prediction loss and the DDPM sampling loop.

```python
import math
import torch
import torch.nn as nn
from sklearn.datasets import make_moons

torch.manual_seed(0)
data, _ = make_moons(n_samples=4000, noise=0.05, random_state=0)
x0_all = torch.tensor(data, dtype=torch.float32)
mu, sd = x0_all.mean(0), x0_all.std(0)
x0_all = (x0_all - mu) / sd
fresh, _ = make_moons(n_samples=2000, noise=0.05, random_state=1)
fresh = (torch.tensor(fresh, dtype=torch.float32) - mu) / sd

T = 200
betas = torch.linspace(1e-4, 0.02 * 1000 / T, T)
alphas = 1.0 - betas
alpha_bars = torch.cumprod(alphas, dim=0)

def timestep_embedding(t, dim=32):
    half = dim // 2
    freqs = torch.exp(-math.log(10000.0) * torch.arange(half) / half)
    args = t.float().unsqueeze(1) * freqs
    return torch.cat([torch.sin(args), torch.cos(args)], dim=1)

class NoisePredictor(nn.Module):
    def __init__(self):
        super().__init__()
        self.net = nn.Sequential(
            nn.Linear(2 + 32, 256), nn.SiLU(),
            nn.Linear(256, 256), nn.SiLU(),
            nn.Linear(256, 256), nn.SiLU(),
            nn.Linear(256, 2),
        )

    def forward(self, x, t):
        return self.net(torch.cat([x, timestep_embedding(t)], dim=1))

model = NoisePredictor()
opt = torch.optim.Adam(model.parameters(), lr=1e-3)

for step in range(1, 10001):
    x0 = x0_all[torch.randint(0, len(x0_all), (256,))]
    t = torch.randint(0, T, (256,))
    eps = torch.randn_like(x0)
    ab = alpha_bars[t].unsqueeze(1)
    x_t = ab.sqrt() * x0 + (1 - ab).sqrt() * eps
    loss = ((model(x_t, t) - eps) ** 2).mean()
    opt.zero_grad()
    loss.backward()
    opt.step()
    if step % 2500 == 0:
        print(f"step {step} noise prediction MSE {loss.item():.3f}")

@torch.no_grad()
def sample(n):
    x = torch.randn(n, 2)
    for t in reversed(range(T)):
        tt = torch.full((n,), t)
        eps_hat = model(x, tt)
        mean = (x - betas[t] / (1 - alpha_bars[t]).sqrt() * eps_hat) / alphas[t].sqrt()
        x = mean + betas[t].sqrt() * torch.randn_like(x) if t > 0 else mean
    return x

generated = sample(2000)
noise = torch.randn(2000, 2)

def nearest_distance(points):
    return torch.cdist(points, x0_all).min(dim=1).values.mean().item()

print(f"average distance to nearest training point:")
print(f"  pure noise {nearest_distance(noise):.3f}")
print(f"  generated  {nearest_distance(generated):.3f}")
print(f"  fresh real {nearest_distance(fresh):.3f}")
print(f"generated mean {[round(v, 2) for v in generated.mean(0).tolist()]} std {[round(v, 2) for v in generated.std(0).tolist()]}")
```

Output:

```text
step 2500 noise prediction MSE 0.298
step 5000 noise prediction MSE 0.258
step 7500 noise prediction MSE 0.246
step 10000 noise prediction MSE 0.230
average distance to nearest training point:
  pure noise 0.248
  generated  0.028
  fresh real 0.015
generated mean [-0.13, 0.09] std [1.0, 1.02]
```

### 7.2 Code explanation

- betas is a linear schedule and alpha_bars is its running product ᾱ_t. With T = 200 the end of the schedule is scaled up so the data still becomes almost pure noise.
- timestep_embedding gives the network a sinusoidal encoding of t like the positional encodings in the Embeddings module.
- Training picks random t for every sample and regresses the predicted noise onto the true ε.
- sample runs the reverse loop from t = 199 down to 0 adding fresh noise at every step except the last.
- Generated points lie about 0.03 from the nearest training point compared with about 0.25 for random noise and 0.015 for fresh real samples. The model has learned the two moons shape.

### 7.3 Best coding practices

- Scale data to the range the model expects (−1 to 1 for images) and use the same scaling when decoding.
- Use a cosine schedule or the schedule from a proven implementation rather than inventing one.
- Feed the timestep as an embedding not a raw integer.
- Use a fast sampler (DDIM DPM-Solver) at inference and tune the step count against quality.
- Fix the seed when comparing settings so differences come from the settings not the noise.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Diffusers with pipelines schedulers and training scripts for DDPM Stable Diffusion SDXL SD3 and FLUX.
- PyTorch for custom implementations.
- ComfyUI and AUTOMATIC1111 web UIs for running open image models locally.
- Hosted APIs from providers such as OpenAI Google and Stability AI when you do not want to run GPUs.

### 8.2 Frameworks

In Diffusers a pipeline combines a model a scheduler and for latent models a VAE and text encoder. Schedulers can be swapped with one line which is how you trade steps for quality.

### 8.3 Tools

FID and CLIP score measure image quality and prompt alignment. Visualising intermediate x_t images during sampling shows where structure appears (early steps decide layout and late steps add detail).

### 8.4 When to use each

Use a diffusion or flow matching model for high quality diverse image audio or video generation. Use a GAN when you need real time single step output in a narrow domain such as face filters. Use a VAE when you need a fast encoder and decoder.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Very high sample quality and diversity with good coverage of the data.
- Stable training with a simple regression loss.
- Flexible conditioning on text images depth maps or poses (ControlNet) and editing tasks like inpainting.

### 9.2 Drawbacks

- Slow sampling because of many network calls per sample unless distilled.
- Training large text to image models needs huge datasets and GPU budgets.
- Can reproduce near copies of training images in rare cases which raises copyright and privacy concerns.

### 9.3 Trade-offs

Diffusion models give the best quality and diversity among the families in this module but are the slowest to sample from. Fewer steps or distillation recover speed at some cost in quality.

### 9.4 Common mistakes

- Using a naive blend like x × (1 − a) + noise × a which does not keep the variance at 1 and does not match how models were trained.
- Forgetting to pass the timestep to the network.
- Using too few steps with a sampler not designed for it.
- Setting the guidance scale very high which gives oversaturated unnatural images.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to start from a pretrained latent diffusion or flow matching model fine tune it with LoRA for a specific style or product and run it with a fast scheduler and moderate guidance.

### 10.2 Optimization techniques

Reduce steps with DPM-Solver or DDIM use distilled checkpoints (LCM Turbo) run in float16 or bfloat16 and use attention optimisations such as PyTorch scaled_dot_product_attention.

### 10.3 Performance recommendations

Measure latency per image at your target resolution and step count and pick the smallest step count where quality is still acceptable on a fixed set of prompts and seeds.

---

## 11. Real Company Usage

### 11.1 Google

Google Research built Imagen (2022) a text to image diffusion model that runs diffusion in pixel space with a frozen T5 text encoder and super resolution diffusion stages.

### 11.2 OpenAI

OpenAI's DALL-E 2 used a diffusion decoder conditioned on CLIP image embeddings and its Sora technical report described a diffusion transformer working on video patches.

### 11.3 Stability AI and CompVis

Stable Diffusion released in 2022 made latent diffusion open and runnable on consumer GPUs. Stable Diffusion 3 moved to a rectified flow transformer.

### 11.4 Black Forest Labs

FLUX.1 from Black Forest Labs (founded by original Stable Diffusion researchers) is a rectified flow transformer for text to image generation widely used with open weights.

### 11.5 Meta

Meta published Emu a latent diffusion model for image generation and Movie Gen which uses flow matching for video generation.

### 11.6 Microsoft

Microsoft's Designer and Bing Image Creator use OpenAI's DALL-E 3 a diffusion based image model.

### 11.7 Production architecture

A typical production setup loads the model once per GPU worker batches incoming requests runs a fast scheduler with 20 to 30 steps then runs safety filters before returning images. Seeds and settings are stored with each output so results can be reproduced.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Implement a simplified diffusion process and train a small model to reverse it on a basic image dataset.

### 12.2 Step-by-step implementation

1. Implement the closed form forward process on 2D data or small images.
2. Build a noise predictor with a timestep embedding.
3. Train with the noise prediction MSE loss.
4. Implement the DDPM sampling loop and plot generated samples against real data.
5. Implement DDIM sampling and compare quality at 10 50 and 200 steps.

### 12.3 Production-ready approach

A production-ready approach uses established pretrained diffusion models and sampling acceleration techniques rather than training and running a full process from scratch.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is mismatched schedules: training with one β schedule and sampling with another. Another is wrong data scaling (training on 0 to 1 but decoding as if −1 to 1) which gives washed out or dark images.

### 13.2 Debugging techniques

Visualize intermediate denoising steps during generation to spot where quality issues might be introduced.

### 13.3 Monitoring

Monitor generation time and resource usage closely since diffusion models can be significantly more compute-intensive than other generative approaches.

### 13.4 Logging

Log the number of denoising steps and noise schedule settings used for each generation request for reproducibility.

### 13.5 Security

Consider the risk of diffusion-generated content being used for misleading or deceptive purposes when deploying generation systems publicly.

### 13.6 Cost optimization

Cut cost per image by lowering steps with a better scheduler using a distilled model running at lower precision batching requests and caching text embeddings for repeated prompts.

---

## 14. Summary

### 14.1 Key takeaways

- A diffusion model generates data by learning to reverse a gradual noising process.
- It tends to produce very high-quality results often better than GANs or VAEs.
- Generation requires many repeated denoising steps making it slower than a GAN.

### 14.2 Important points to remember

- Diffusion models train more stably than GANs avoiding many of their common training issues.
- Sampling acceleration techniques help reduce generation time.
- The next lesson covers autoregressive models generating data one piece at a time.

### 14.3 Quick revision

A diffusion model generates data by learning to reverse a gradual noising process starting from pure noise and slowly revealing a realistic result. The next lesson covers autoregressive models that take yet another approach generating data one piece at a time.

