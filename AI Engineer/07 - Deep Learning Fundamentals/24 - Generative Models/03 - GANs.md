# GANs

*AI Engineer › Deep Learning Fundamentals › Generative Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/gans

The previous lesson covered VAEs that generate data by sampling from a learned Gaussian latent space. This lesson covers GANs which learn to generate data through a game between two networks.

![A generator creating fake samples and a discriminator trying to spot real versus fake both improving through competition](../images/gans/1785844061204-406275474.png)

*This is exactly what a GAN does: a generator and a discriminator improve together through direct competition.*

---

## 1. Introduction

### 1.1 What is it?

A GAN short for generative adversarial network was introduced by Ian Goodfellow and colleagues in 2014. It has two networks. The generator G turns random noise z into a fake sample G(z). The discriminator D looks at a sample and outputs the probability that it is real. G is trained to fool D and D is trained to catch G.

### 1.2 Why does it exist?

VAEs optimise a pixel level reconstruction loss which tends to produce blurry averages. A GAN never compares pixels directly. Its only training signal is whether the discriminator can tell real from fake. So the generator is pushed towards anything that looks real which gives much sharper images. The discriminator acts as a learned loss function that keeps getting better.

### 1.3 Why should you learn it?

GANs produced the first photorealistic generated faces (StyleGAN) and still power super resolution face restoration and fast one step image generators. Diffusion models have taken over most text to image work but adversarial losses live on inside them: Stable Diffusion's autoencoder and distilled models like SDXL Turbo use a discriminator. Understanding GAN training and its failure modes is also a common interview topic.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A forger trying to create a convincing fake painting improves with every attempt an art expert catches and the expert gets better at spotting fakes over time too. A GAN works the same way with a generator and discriminator both improving through this ongoing competition.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to generate highly realistic synthetic images or data sharper than what earlier generative techniques could produce. GANs address this directly since their competitive training process pushes the generator toward very convincing results.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a competitive training setup like a GAN generative models could struggle to produce data sharp and realistic enough for many practical applications.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Generator G | The network that maps random noise z to a fake sample |
| Discriminator D | The network that outputs the probability that a sample is real |
| Adversarial training | Training G and D in turns as a two player minimax game |
| Latent vector z | The random noise input to the generator usually drawn from N(0 I) |
| Mode collapse | When the generator produces only a few kinds of output and ignores the rest of the data |
| Non-saturating loss | The practical generator loss −log D(G(z)) that gives strong gradients early in training |

### 3.2 Fundamental principles

A generator creates fake data from noise. A discriminator receives a mix of real training samples and fakes and judges each one. The discriminator's mistakes are the training signal for both networks.

![A generator creating fake data a discriminator judging real versus fake against real training data and feedback improving both networks](../images/gans/1785774723882-395582926.png)

*This constant feedback loop between generator and discriminator is exactly what drives a GAN toward producing realistic data.*

### 3.3 Important components

- A generator network that maps noise z to the data shape (for images usually transposed convolutions).
- A discriminator network that classifies real versus fake (for images usually a convolutional classifier).
- A loss for each player derived from the same minimax objective.
- A training loop that alternates one or more discriminator steps with a generator step.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Sample a batch of real data and a batch of noise vectors z.
> - Generate fakes G(z).
> - Update D to output 1 for real and 0 for fake (binary cross entropy).
> - Sample new fakes and update G so that D outputs 1 for them; D's weights are not changed in this step.
> - Repeat for many iterations while watching sample quality.
> - After training throw away D and keep G to generate new data.

### 4.2 Internal processing

The original objective is min over G max over D of E[log D(x)] + E[log(1 − D(G(z)))]. For a fixed generator the best discriminator is D*(x) = p_data(x) / (p_data(x) + p_g(x)) and with it the generator is minimising the Jensen Shannon divergence between real and generated data. In practice the generator minimises −log D(G(z)) instead of log(1 − D(G(z))). Both have the same goal but early in training when D easily rejects fakes the original loss gives almost no gradient. The non-saturating version gives a strong one.

```text
D loss = -[ log D(x) + log(1 - D(G(z))) ]
G loss (original)       =  log(1 - D(G(z)))
G loss (non-saturating) = -log D(G(z))
```

### 4.3 Data flow

Random input flows into the generator producing fake data. Both fake and real data flow into the discriminator producing a real-or-fake judgment that feeds back into training both networks.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The generator tries to fool the discriminator. The discriminator tries to catch fake data. Neither network sees the other's weights; they only interact through D's outputs on fake samples. In theory the game ends when G matches the real distribution and D outputs 0.5 everywhere.

![The generator trying to fool the discriminator the discriminator trying to catch fake data both improving over many rounds and the generator eventually creating realistic data](../images/gans/1785774725381-594010622.png)

*This back-and-forth improvement over many training rounds is what eventually produces a generator capable of highly realistic output.*

### 5.2 Component interaction

- GANs offer an alternative generative approach to VAEs covered in the previous lesson.
- Diffusion models covered in the next lesson represent yet another distinct generative strategy.
- GAN generators and discriminators are often built from the same kinds of neural network layers covered in earlier modules.

### 5.3 Scalability considerations

GAN training is unstable because two networks chase a moving target. Common fixes are the Adam optimiser with β1 = 0.5 one sided label smoothing spectral normalisation in D the Wasserstein loss with gradient penalty (WGAN-GP) and architectures such as DCGAN and StyleGAN. Once trained sampling is very fast: one forward pass of G per image which is far faster than a diffusion model.

### 5.4 Where it fits in production

In production GANs are used for super resolution and face restoration (ESRGAN Real-ESRGAN GFPGAN) image to image translation synthetic data for training other models and as an extra adversarial loss inside other generators. Usually only the trained generator is deployed.

---

## 6. Examples

### 6.1 Beginner example

A GAN that learns a one dimensional Gaussian with mean 4 and standard deviation 1.25. It uses the non-saturating loss through BCEWithLogitsLoss with target 1 for the generator step.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
real_mean, real_std = 4.0, 1.25

G = nn.Sequential(nn.Linear(1, 16), nn.ReLU(), nn.Linear(16, 1))
D = nn.Sequential(nn.Linear(1, 16), nn.ReLU(), nn.Linear(16, 1))
opt_g = torch.optim.Adam(G.parameters(), lr=1e-3)
opt_d = torch.optim.Adam(D.parameters(), lr=1e-3)
bce = nn.BCEWithLogitsLoss()
ones, zeros = torch.ones(128, 1), torch.zeros(128, 1)

for step in range(3001):
    real = real_mean + real_std * torch.randn(128, 1)
    fake = G(torch.randn(128, 1))

    d_loss = bce(D(real), ones) + bce(D(fake.detach()), zeros)
    opt_d.zero_grad()
    d_loss.backward()
    opt_d.step()

    g_loss = bce(D(fake), ones)
    opt_g.zero_grad()
    g_loss.backward()
    opt_g.step()

    if step % 1000 == 0:
        with torch.no_grad():
            samples = G(torch.randn(5000, 1))
        print(f"step {step}: generated mean {samples.mean():.2f} std {samples.std():.2f}")

print(f"target: mean {real_mean:.2f} std {real_std:.2f}")
```

Output:

```text
step 0: generated mean 0.03 std 0.28
step 1000: generated mean 3.91 std 0.42
step 2000: generated mean 4.11 std 1.23
step 3000: generated mean 4.10 std 0.51
target: mean 4.00 std 1.25
```

The mean is learned quickly but the spread swings between too narrow and about right as G and D chase each other. This back and forth is normal GAN behaviour and a narrow spread is a mild form of mode collapse. It is why you should save several checkpoints and judge them on samples.

### 6.2 Intermediate example

Why practitioners use the non-saturating loss. This computes the gradient of each generator loss with respect to the discriminator's logit for different values of D(G(z)).

```python
import torch

for d_out in [0.001, 0.01, 0.1, 0.5, 0.9]:
    logit = torch.logit(torch.tensor(d_out)).requires_grad_()
    p = torch.sigmoid(logit)
    saturating = torch.log(1 - p)
    saturating.backward()
    g_sat = logit.grad.item()

    logit.grad = None
    p = torch.sigmoid(logit)
    non_saturating = -torch.log(p)
    non_saturating.backward()
    g_ns = logit.grad.item()
    print(f"D(G(z)) = {d_out:<5}  gradient of log(1 - D): {g_sat:8.4f}   gradient of -log D: {g_ns:8.4f}")
```

Output:

```text
D(G(z)) = 0.001  gradient of log(1 - D):  -0.0010   gradient of -log D:  -0.9990
D(G(z)) = 0.01   gradient of log(1 - D):  -0.0100   gradient of -log D:  -0.9900
D(G(z)) = 0.1    gradient of log(1 - D):  -0.1000   gradient of -log D:  -0.9000
D(G(z)) = 0.5    gradient of log(1 - D):  -0.5000   gradient of -log D:  -0.5000
D(G(z)) = 0.9    gradient of log(1 - D):  -0.9000   gradient of -log D:  -0.1000
```

When the discriminator confidently rejects a fake (D(G(z)) = 0.001) the original loss gives a gradient of only 0.001 while the non-saturating loss gives about 1. Early in training this is the difference between a generator that learns and one that is stuck.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Photo restoration apps take an old blurry family photo and return a sharp version. Open source tools such as Real-ESRGAN and GFPGAN (both from Tencent ARC Lab) do this with GAN trained generators. The generator was trained so that a discriminator could not tell its upscaled output from real high resolution photos which is why fine details like hair and skin texture look sharp instead of smoothed out.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete GAN in PyTorch trained on scikit-learn's 8 × 8 digits. Pixels are scaled to −1 to 1 to match the tanh output. After training a classifier trained on real digits labels 500 generated digits so we can check diversity.

```python
import torch
import torch.nn as nn
from collections import Counter
from sklearn.datasets import load_digits
from sklearn.linear_model import LogisticRegression

digits = load_digits()
X = torch.tensor(digits.data / 8.0 - 1.0, dtype=torch.float32)
latent_dim = 16

generator = nn.Sequential(
    nn.Linear(latent_dim, 128), nn.LeakyReLU(0.2),
    nn.Linear(128, 128), nn.LeakyReLU(0.2),
    nn.Linear(128, 64), nn.Tanh(),
)
discriminator = nn.Sequential(
    nn.Linear(64, 128), nn.LeakyReLU(0.2),
    nn.Linear(128, 128), nn.LeakyReLU(0.2),
    nn.Linear(128, 1),
)

torch.manual_seed(0)
for m in list(generator) + list(discriminator):
    if isinstance(m, nn.Linear):
        nn.init.normal_(m.weight, 0, 0.05)
        nn.init.zeros_(m.bias)

opt_g = torch.optim.Adam(generator.parameters(), lr=2e-4, betas=(0.5, 0.999))
opt_d = torch.optim.Adam(discriminator.parameters(), lr=2e-4, betas=(0.5, 0.999))
bce = nn.BCEWithLogitsLoss()

for epoch in range(1, 301):
    perm = torch.randperm(len(X))
    for i in range(0, len(X), 64):
        real = X[perm[i:i + 64]]
        n = len(real)
        fake = generator(torch.randn(n, latent_dim))

        d_loss = bce(discriminator(real), torch.full((n, 1), 0.9)) + bce(discriminator(fake.detach()), torch.zeros(n, 1))
        opt_d.zero_grad()
        d_loss.backward()
        opt_d.step()

        g_loss = bce(discriminator(fake), torch.ones(n, 1))
        opt_g.zero_grad()
        g_loss.backward()
        opt_g.step()
    if epoch % 100 == 0:
        print(f"epoch {epoch}: D loss {d_loss.item():.3f}  G loss {g_loss.item():.3f}")

classifier = LogisticRegression(max_iter=2000).fit(digits.data / 16.0, digits.target)
with torch.no_grad():
    samples = (generator(torch.randn(500, latent_dim)) + 1.0) / 2.0
counts = Counter(classifier.predict(samples.numpy()).tolist())
confidence = classifier.predict_proba(samples.numpy()).max(axis=1).mean()
print("classes of 500 generated digits:", dict(sorted(counts.items())))
print(f"mean classifier confidence: {confidence:.2f}")
```

Output:

```text
epoch 100: D loss 1.276  G loss 1.312
epoch 200: D loss 0.902  G loss 2.043
epoch 300: D loss 1.050  G loss 1.343
classes of 500 generated digits: {1: 73, 2: 63, 3: 117, 5: 21, 6: 7, 7: 15, 8: 123, 9: 81}
mean classifier confidence: 0.70
```

### 7.2 Code explanation

- BCEWithLogitsLoss combines sigmoid and binary cross entropy in a numerically stable way so the discriminator has no final Sigmoid layer.
- fake.detach() stops the discriminator step from updating the generator.
- Real labels are 0.9 instead of 1 (one sided label smoothing) which keeps D from becoming overconfident.
- The generator step uses target 1 for fakes which is the non-saturating loss −log D(G(z)).
- LeakyReLU Adam with β1 = 0.5 and small initial weights follow DCGAN style guidance.
- The class counts show the generator covers 8 of 10 digits: digits 0 and 4 never appear. That is partial mode collapse which this simple GAN does not prevent.

### 7.3 Best coding practices

- Use BCEWithLogitsLoss on raw logits rather than Sigmoid plus BCELoss.
- Always detach fakes when updating the discriminator.
- Check diversity explicitly (class counts FID or precision and recall) not just losses.
- Save generator checkpoints often because quality can get worse later in training.
- Fix random seeds and keep a fixed batch of z to compare samples across epochs.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch and TensorFlow for custom GANs.
- The official StyleGAN2-ADA and StyleGAN3 PyTorch repositories from NVIDIA for high quality image GANs.
- torchmetrics which includes FrechetInceptionDistance for measuring sample quality.
- Real-ESRGAN and GFPGAN for ready to use restoration models.

### 8.2 Frameworks

Standard deep learning frameworks support GANs naturally since a generator and discriminator are both just ordinary neural networks trained together.

### 8.3 Tools

Fréchet Inception Distance (FID) compares statistics of real and generated images and is the standard GAN quality metric. A fixed grid of samples logged every few epochs is the simplest and most useful debugging tool.

### 8.4 When to use each

Use a GAN when you need sharp outputs and very fast sampling in a narrow domain such as faces or upscaling. Use a VAE when you need an encoder and a smooth latent space. Use diffusion models (next lesson) for diverse high quality text to image generation where slower sampling is acceptable.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Can produce very sharp realistic generated data.
- The competitive training setup pushes continuous improvement in generated quality.

### 9.2 Drawbacks

- Training is unstable and can oscillate or diverge.
- Mode collapse: the generator may cover only part of the data as the digits example shows.
- There is no encoder so you cannot directly map a real image to its latent code.
- Losses do not tell you sample quality so you need metrics like FID and visual checks.

### 9.3 Trade-offs

GANs give sharp samples and one pass generation but are harder to train and less diverse than VAEs and diffusion models. Diffusion models trade much slower sampling for stable training and better coverage of the data.

### 9.4 Common mistakes

- Letting D become too strong too quickly so G gets no useful gradient.
- Using log(1 − D(G(z))) as the generator loss and getting stuck early.
- Forgetting to detach fakes in the D step which updates G in the wrong direction.
- Judging progress only from loss values.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to start from a proven architecture (DCGAN for small images StyleGAN for faces) use Adam with β1 = 0.5 add spectral normalisation or gradient penalty for stability and track FID.

### 10.2 Optimization techniques

Try two time scale learning rates (a higher rate for D) spectral normalisation the WGAN-GP loss and data augmentation for D (StyleGAN2-ADA) when data is limited.

### 10.3 Performance recommendations

Track generated sample quality visually throughout training not just numerical loss values since GAN losses can be misleading on their own.

---

## 11. Real Company Usage

### 11.1 Research origins

Goodfellow and colleagues introduced GANs at the Université de Montréal in 2014. DCGAN in 2015 showed how to build stable convolutional GANs.

### 11.2 OpenAI

OpenAI researchers published Improved Techniques for Training GANs in 2016 which introduced feature matching minibatch discrimination and the Inception Score.

### 11.3 NVIDIA

NVIDIA researchers created Progressive GAN and the StyleGAN series which produced photorealistic faces such as those on the website thispersondoesnotexist.com.

### 11.4 Google DeepMind

DeepMind's BigGAN (2018) scaled GANs to class conditional ImageNet generation at high resolution.

### 11.5 Tencent ARC Lab

Real-ESRGAN and GFPGAN from Tencent ARC Lab are GAN based upscaling and face restoration models widely used in open source photo tools.

### 11.6 Stability AI

Stability AI's SDXL Turbo uses adversarial diffusion distillation where a discriminator helps a diffusion model generate images in one to four steps.

### 11.7 Production architecture

A typical production GAN system trains G and D offline tracks FID picks the best generator checkpoint and serves only G behind an API. Because generation is one forward pass it can run in real time even on phones for tasks like filters and upscaling.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple GAN that learns to generate small realistic-looking synthetic images.

### 12.2 Step-by-step implementation

1. Load an image dataset such as scikit-learn digits or Fashion-MNIST.
2. Build a DCGAN style generator and discriminator.
3. Train with BCEWithLogitsLoss Adam β1 = 0.5 and a fixed batch of z for visual checks.
4. Measure diversity with a pretrained classifier or FID.
5. Add spectral normalisation or switch to WGAN-GP and compare stability and diversity.

### 12.3 Production-ready approach

A production-ready approach monitors training stability closely using established GAN training techniques to avoid common failure patterns.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is the discriminator winning completely: its loss goes to zero and the generator's loss keeps rising. Another is mode collapse where all samples look alike even though losses look normal.

### 13.2 Debugging techniques

If samples stop improving check D's accuracy on real and fake batches. Near 100 percent means D is too strong; reduce its learning rate or add noise or label smoothing. If samples lack variety check class counts or FID and try minibatch statistics or a Wasserstein loss.

### 13.3 Monitoring

Monitor generated sample quality visually throughout training since GAN loss values alone can be misleading indicators of progress.

### 13.4 Logging

Log generator and discriminator loss values separately across training helping diagnose which network needs adjustment.

### 13.5 Security

Consider the risk of GAN-generated synthetic data being used for misleading or deceptive purposes when deploying generator models publicly.

### 13.6 Cost optimization

GAN training needs many runs to tune because of instability but serving is cheap since only the generator runs once per sample. This makes GANs cost effective for high volume real time tasks.

---

## 14. Summary

### 14.1 Key takeaways

- A GAN uses a generator and discriminator trained in competition against each other.
- This competitive process can produce very sharp realistic generated data.
- GAN training can be less stable than other generative approaches requiring careful tuning.

### 14.2 Important points to remember

- Only the trained generator is typically deployed for production data generation.
- GANs often produce sharper results than VAEs but with trickier training.
- The next lesson covers diffusion models generating data by reversing noise.

### 14.3 Quick revision

A GAN trains a generator and discriminator in ongoing competition pushing the generator toward producing sharp realistic data. The next lesson covers diffusion models a different generative approach that works by learning to reverse a noising process.

