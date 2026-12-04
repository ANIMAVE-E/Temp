# Variational Autoencoders (VAE)

*AI Engineer › Deep Learning Fundamentals › Generative Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/variational-autoencoders-vae

The previous lesson covered autoencoders that compress and reconstruct data. This lesson covers variational autoencoders or VAEs which make the bottleneck probabilistic so that you can sample brand new data from it.

![An encoder outputting a distribution rather than a single point sampled and decoded into a new output](../images/variational-autoencoders-vae/1785844059684-326947273.png)

*This is exactly what a variational autoencoder does: it learns a distribution over representations instead of a single fixed point enabling generation.*

---

## 1. Introduction

### 1.1 What is it?

A variational autoencoder introduced by Kingma and Welling in 2013 is an autoencoder whose encoder outputs a probability distribution instead of one fixed code. For each input it predicts a mean vector μ and a variance vector σ² of a Gaussian. Training also pushes all these Gaussians towards a standard normal distribution N(0 I). After training you can draw z from N(0 I) and decode it to get a new realistic sample.

### 1.2 Why does it exist?

A plain autoencoder places each input at one point and leaves gaps between them. Decoding a random point from a gap usually gives garbage. The VAE fixes this in two ways. Sampling around μ during training forces nearby codes to decode to similar outputs. The KL penalty keeps all codes packed around the origin of a known distribution. Together they give a smooth latent space with no big holes.

### 1.3 Why should you learn it?

VAEs teach the core ideas of probabilistic generative modelling: latent variables the reparameterization trick and the ELBO objective. They are also used inside modern systems. Stable Diffusion uses a KL regularised autoencoder to compress images before diffusion and VQ-VAE style tokenizers turn images and audio into discrete tokens for generative models.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A chef who has only memorised exact recipes can recreate each dish but cannot invent a new one. A chef who understands the space of flavours (how much spice how much sourness) can pick a new point in that space and cook something new that still tastes right. A VAE learns such a smooth space of the data so that any point near the centre decodes into something realistic.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to generate new realistic examples of a certain type of data not just compress and reconstruct existing examples. A VAE's learned probability range makes this kind of generation possible.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a technique like the VAE generating new realistic data from a compressed representation would be unreliable since a standard autoencoder's bottleneck has no smooth structure to sample from.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Variational autoencoder | An autoencoder whose encoder outputs a Gaussian distribution over the latent code |
| Latent space | The space of codes z; a VAE keeps it close to a standard normal distribution |
| μ and log σ² | The mean and log variance the encoder predicts for each input |
| Prior p(z) | The distribution codes should follow; usually N(0 I) |
| Reparameterization trick | Writing z = μ + σ × ε with ε from N(0 I) so gradients can flow through the sampling step |
| KL divergence | A measure of how far the encoder's Gaussian is from the prior; used as a penalty |
| ELBO | Evidence lower bound: reconstruction term minus KL term; maximising it trains the VAE |

### 3.2 Fundamental principles

Input data goes into an encoder. The encoder outputs a mean and a variance which describe a Gaussian rather than one fixed point. The model samples a point z from this Gaussian. A decoder turns z into the output.

![Input data going into an encoder that outputs a range instead of one fixed point sampling a point from this range and a decoder generating output from the sample](../images/variational-autoencoders-vae/1785774650001-333518524.png)

*This range-based bottleneck instead of a single fixed point is exactly what separates a VAE from a standard autoencoder.*

### 3.3 Important components

- An encoder that outputs μ and log σ² for each input.
- A sampling step that uses the reparameterization trick z = μ + σ × ε.
- A decoder that maps z back to data space.
- A loss with two parts: reconstruction error and the KL divergence to N(0 I).

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pass input x through the encoder to get μ and log σ².
> - Draw ε from N(0 I) and compute z = μ + σ × ε.
> - Decode z to get the reconstruction x hat.
> - Compute loss = reconstruction loss + β × KL(N(μ σ²) || N(0 I)) with β = 1 for a standard VAE.
> - Backpropagate and update both networks.
> - To generate draw z from N(0 I) and run only the decoder.

### 4.2 Internal processing

The encoder predicts log σ² instead of σ because the log can be any real number and is numerically stable. Sampling z directly from N(μ σ²) would block gradients since a random draw has no derivative. The reparameterization trick moves the randomness into ε so z = μ + σ × ε is a normal differentiable function of μ and σ. For Gaussians the KL term has a closed form: KL = −0.5 × Σ (1 + log σ² − μ² − σ²). The full loss is the negative ELBO: reconstruction loss plus KL.

```text
loss = reconstruction_loss(x, x_hat) + beta * KL
KL   = -0.5 * sum(1 + log_var - mu**2 - exp(log_var))
z    = mu + exp(0.5 * log_var) * eps,   eps ~ N(0, I)
```

### 4.3 Data flow

Data flows from input through the encoder into a described range then through sampling then through the decoder to produce final output.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

To generate new data draw a random z from the standard normal prior. Pass it through the decoder. This produces a brand new sample. The encoder is not needed at all during generation.

![Picking a random point in the learned range passing it through the decoder and getting a brand new generated sample](../images/variational-autoencoders-vae/1785774651466-2143966.png)

*This generation process sampling and decoding is exactly what makes VAEs a true generative model unlike the standard autoencoder covered in the previous lesson.*

### 5.2 Component interaction

- VAEs extend the encoder-decoder structure from autoencoders covered in the previous lesson.
- GANs covered in the next lesson offer a different competing-network approach to generation.
- Diffusion models covered later in this module represent yet another generative approach with different trade-offs.

### 5.3 Scalability considerations

VAE training is as cheap as a normal autoencoder of the same size and sampling needs just one decoder pass which makes VAEs much faster to sample from than diffusion models. The main tuning effort is the balance between reconstruction and KL. Large image VAEs use convolutional networks and often add perceptual or adversarial losses to reduce blur.

### 5.4 Where it fits in production

In production VAEs are used as learned compressors inside larger generative systems (the image autoencoder of latent diffusion models) for anomaly detection using reconstruction probability for recommendation (Mult-VAE) and for generating variations of molecules or designs in research settings.

---

## 6. Examples

### 6.1 Beginner example

Checking the two key formulas by hand: the reparameterization trick lets gradients reach μ and log σ² and the closed form KL matches PyTorch's built in KL divergence.

```python
import torch
from torch.distributions import Normal, kl_divergence

mu = torch.tensor([0.5, -1.0], requires_grad=True)
logvar = torch.tensor([0.0, -2.0], requires_grad=True)

torch.manual_seed(0)
std = torch.exp(0.5 * logvar)
eps = torch.randn(2)
z = mu + eps * std
print("sampled z:", [round(v, 4) for v in z.tolist()])

z.sum().backward()
print("gradient reaches mu:", mu.grad.tolist())
print("gradient reaches logvar:", [round(v, 4) for v in logvar.grad.tolist()])

kl_formula = -0.5 * torch.sum(1 + logvar - mu.pow(2) - logvar.exp())
kl_torch = kl_divergence(Normal(mu, std), Normal(0.0, 1.0)).sum()
print(f"KL by formula: {kl_formula.item():.4f}")
print(f"KL by torch.distributions: {kl_torch.item():.4f}")
```

Output:

```text
sampled z: [2.041, -1.1079]
gradient reaches mu: [1.0, 1.0]
gradient reaches logvar: [0.7705, -0.054]
KL by formula: 1.1927
KL by torch.distributions: 1.1927
```

Gradients reach both μ and log σ² because z is a plain arithmetic expression of them. The closed form KL equals PyTorch's built in value.

### 6.2 Intermediate example

Training the same VAE with different β values to see the trade-off between reconstruction and KL. A latent dimension counts as active if its average KL is above 0.1.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F
from sklearn.datasets import load_digits

X = torch.tensor(load_digits().data / 16.0, dtype=torch.float32)

def train_vae(beta, latent=8, epochs=60):
    torch.manual_seed(0)
    enc = nn.Sequential(nn.Linear(64, 128), nn.ReLU(), nn.Linear(128, 2 * latent))
    dec = nn.Sequential(nn.Linear(latent, 128), nn.ReLU(), nn.Linear(128, 64), nn.Sigmoid())
    opt = torch.optim.Adam(list(enc.parameters()) + list(dec.parameters()), lr=1e-3)
    for _ in range(epochs):
        for i in range(0, len(X), 128):
            x = X[i:i + 128]
            mu, logvar = enc(x).chunk(2, dim=1)
            z = mu + torch.randn_like(mu) * torch.exp(0.5 * logvar)
            recon = F.binary_cross_entropy(dec(z), x, reduction="sum") / len(x)
            kl = -0.5 * torch.sum(1 + logvar - mu.pow(2) - logvar.exp()) / len(x)
            loss = recon + beta * kl
            opt.zero_grad()
            loss.backward()
            opt.step()
    with torch.no_grad():
        mu, logvar = enc(X).chunk(2, dim=1)
        recon = F.binary_cross_entropy(dec(mu), X, reduction="sum") / len(X)
        kl_per_dim = (-0.5 * (1 + logvar - mu.pow(2) - logvar.exp())).mean(0)
    active = int((kl_per_dim > 0.1).sum())
    return recon.item(), kl_per_dim.sum().item(), active

for beta in [0.1, 1.0, 10.0]:
    recon, kl, active = train_vae(beta)
    print(f"beta {beta:>4}: reconstruction {recon:6.2f}  KL {kl:5.2f}  active latent dims {active} of 8")
```

Output:

```text
beta  0.1: reconstruction  17.55  KL 13.42  active latent dims 8 of 8
beta  1.0: reconstruction  20.37  KL  2.81  active latent dims 5 of 8
beta 10.0: reconstruction  27.79  KL  0.00  active latent dims 0 of 8
```

Small β gives the best reconstruction but a large KL so codes drift away from N(0 I) and random samples are worse. β = 1 balances both. β = 10 shows posterior collapse: the KL drops to zero no latent dimension is used and every image is reconstructed as the same average digit.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Netflix researchers published Mult-VAE in 2018 a VAE for collaborative filtering. Each user's click history is encoded into a latent Gaussian and the decoder predicts a probability for every item. It beat many strong recommender baselines on public datasets. An Indian OTT or e-commerce team can apply the same idea to watch or purchase histories.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete VAE in PyTorch trained on scikit-learn's 8 × 8 digits. It generates 500 new digits from random noise and interpolates between a 0 and a 1 in latent space. A logistic regression classifier trained on real digits labels the generated images.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F
from collections import Counter
from sklearn.datasets import load_digits
from sklearn.linear_model import LogisticRegression

digits = load_digits()
X = torch.tensor(digits.data / 16.0, dtype=torch.float32)

class VAE(nn.Module):
    def __init__(self, n_inputs=64, hidden=128, latent=8):
        super().__init__()
        self.enc = nn.Sequential(nn.Linear(n_inputs, hidden), nn.ReLU())
        self.mu = nn.Linear(hidden, latent)
        self.logvar = nn.Linear(hidden, latent)
        self.dec = nn.Sequential(nn.Linear(latent, hidden), nn.ReLU(), nn.Linear(hidden, n_inputs))

    def encode(self, x):
        h = self.enc(x)
        return self.mu(h), self.logvar(h)

    def reparameterize(self, mu, logvar):
        std = torch.exp(0.5 * logvar)
        eps = torch.randn_like(std)
        return mu + eps * std

    def decode(self, z):
        return torch.sigmoid(self.dec(z))

    def forward(self, x):
        mu, logvar = self.encode(x)
        z = self.reparameterize(mu, logvar)
        return self.decode(z), mu, logvar

def vae_loss(x_hat, x, mu, logvar, beta=1.0):
    recon = F.binary_cross_entropy(x_hat, x, reduction="sum") / x.size(0)
    kl = -0.5 * torch.sum(1 + logvar - mu.pow(2) - logvar.exp()) / x.size(0)
    return recon + beta * kl, recon, kl

torch.manual_seed(0)
model = VAE()
opt = torch.optim.Adam(model.parameters(), lr=1e-3)
for epoch in range(1, 151):
    perm = torch.randperm(len(X))
    for i in range(0, len(X), 128):
        batch = X[perm[i:i + 128]]
        x_hat, mu, logvar = model(batch)
        loss, recon, kl = vae_loss(x_hat, batch, mu, logvar)
        opt.zero_grad()
        loss.backward()
        opt.step()
    if epoch % 50 == 0:
        with torch.no_grad():
            x_hat, mu, logvar = model(X)
            loss, recon, kl = vae_loss(x_hat, X, mu, logvar)
        print(f"epoch {epoch} loss {loss.item():.2f} reconstruction {recon.item():.2f} KL {kl.item():.2f}")

classifier = LogisticRegression(max_iter=2000).fit(digits.data / 16.0, digits.target)

model.eval()
with torch.no_grad():
    z = torch.randn(500, 8)
    generated = model.decode(z).numpy()
counts = Counter(classifier.predict(generated).tolist())
print("classes of 500 generated digits:", dict(sorted(counts.items())))

with torch.no_grad():
    mu_a, _ = model.encode(X[digits.target == 0][:1])
    mu_b, _ = model.encode(X[digits.target == 1][:1])
    path = torch.cat([(1 - t) * mu_a + t * mu_b for t in torch.linspace(0, 1, 7)])
    steps = classifier.predict(model.decode(path).numpy())
print("interpolating from a 0 to a 1:", steps.tolist())
```

Output:

```text
epoch 50 loss 24.90 reconstruction 22.23 KL 2.67
epoch 100 loss 24.53 reconstruction 21.45 KL 3.08
epoch 150 loss 24.38 reconstruction 21.27 KL 3.11
classes of 500 generated digits: {0: 33, 1: 51, 2: 28, 3: 66, 4: 65, 5: 50, 6: 67, 7: 45, 8: 46, 9: 49}
interpolating from a 0 to a 1: [0, 0, 0, 8, 8, 1, 1]
```

### 7.2 Code explanation

- encode returns μ and log σ² from two separate linear heads on a shared hidden layer.
- reparameterize implements z = μ + σ × ε so sampling stays differentiable.
- vae_loss adds binary cross entropy (pixels are in 0 to 1) and the closed form KL term both averaged per example.
- Generation samples z from N(0 I) and calls only decode.
- The generated digits cover all ten classes which shows the latent space is filled without big holes.
- Moving in a straight line between the codes of a 0 and a 1 changes the decoded image gradually and passes through shapes the classifier reads as 8 before reaching 1.

### 7.3 Best coding practices

- Predict log σ² not σ to keep values stable.
- Sum the reconstruction loss over pixels and average over the batch so it is on the same scale as the KL term.
- Use KL warm up (start β at 0 and raise it to 1 over the first epochs) to avoid posterior collapse.
- Choose a latent dimension that fits the data and watch how many dimensions stay active.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch and TensorFlow for custom VAEs; torch.distributions provides Normal and kl_divergence.
- Hugging Face Diffusers which ships AutoencoderKL the image VAE used by Stable Diffusion.
- Pyro a probabilistic programming library built on PyTorch with VAE tutorials and tools for variational inference.

### 8.2 Frameworks

Standard deep learning frameworks support VAEs naturally since they extend ordinary autoencoder building blocks with a sampling step.

### 8.3 Tools

Plot decoded images on a grid of latent values (for a 2D latent) and plot the per dimension KL to see which latent dimensions the model actually uses.

### 8.4 When to use each

Use a VAE when you need fast sampling a smooth latent space for interpolation or a learned compressor. Use GANs (next lesson) or diffusion models when sample sharpness matters most.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Supports generating new realistic data by sampling from a learned range.
- Produces a smooth well organized range that supports meaningful interpolation between examples.

### 9.2 Drawbacks

- Samples are often blurry because the Gaussian likelihood and averaging over z favour safe average outputs.
- Posterior collapse: with a powerful decoder or large β the encoder output ignores the input and the KL goes to zero.
- The ELBO is only a bound so its value is not the exact likelihood.

### 9.3 Trade-offs

VAEs give stable training fast one pass sampling and a meaningful encoder but usually blurrier samples than GANs or diffusion models. Raising β gives a smoother and more disentangled latent space at the cost of worse reconstructions.

### 9.4 Common mistakes

- Forgetting the KL term which turns the model back into a plain autoencoder.
- Averaging the reconstruction loss over pixels while summing KL so the KL dominates.
- Sampling z with torch.normal on μ and σ directly instead of the reparameterization trick which breaks gradients.
- Choosing a latent dimension too small for the data.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to start with β = 1 and KL warm up track reconstruction and KL separately and report sample quality with a metric such as FID for images.

### 10.2 Optimization techniques

Tune β and use KL warm up or free bits to avoid collapse. For images add a perceptual loss or a small adversarial loss to sharpen outputs as Stable Diffusion's autoencoder does.

### 10.3 Performance recommendations

Evaluate both reconstruction quality and the diversity of generated samples when assessing a trained VAE.

---

## 11. Real Company Usage

### 11.1 Google DeepMind

DeepMind researchers published VQ-VAE (2017) and VQ-VAE-2 (2019) which replace the Gaussian code with a learned discrete codebook and produced high quality images and audio.

### 11.2 OpenAI

OpenAI's Jukebox music model used a VQ-VAE to compress raw audio and the first DALL-E used a discrete VAE to turn images into tokens.

### 11.3 Stability AI and CompVis

Stable Diffusion uses a KL regularised autoencoder that turns a 512 × 512 image into a 64 × 64 latent with 4 channels so the diffusion model can work on a much smaller tensor.

### 11.4 Netflix

Netflix researchers published Mult-VAE a variational autoencoder for collaborative filtering at the WWW conference in 2018.

### 11.5 Research origins

Kingma and Welling's Auto-Encoding Variational Bayes and Rezende Mohamed and Wierstra's paper at DeepMind introduced the VAE independently in 2013 and 2014.

### 11.6 Microsoft

Microsoft Research published Optimus in 2020 a large VAE for language that uses BERT as the encoder and GPT-2 as the decoder.

### 11.7 Production architecture

A typical production setup trains the VAE offline and ships only the part that is needed: the decoder for generation the encoder for features or anomaly scores or both when the VAE is the compression stage of a larger model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a VAE on a simple image dataset and generate new images by sampling from its learned range.

### 12.2 Step-by-step implementation

1. Build an encoder that outputs μ and log σ² and a decoder from z to data.
2. Implement the reparameterization trick and the closed form KL.
3. Train with β = 1 and a short KL warm up and log reconstruction and KL separately.
4. Sample from N(0 I) and decode a grid of new images.
5. Interpolate between two encoded images and view the steps.
6. Repeat with β = 0.1 and β = 4 and compare sample quality and active dimensions.

### 12.3 Production-ready approach

A production-ready approach evaluates generated sample quality and diversity regularly retraining the VAE as target data patterns evolve.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is posterior collapse where the KL drops to almost zero and every input gets the same code. Check the per dimension KL. If it is near zero everywhere lower β add KL warm up or make the decoder weaker.

### 13.2 Debugging techniques

Inspect generated samples visually or numerically to confirm the VAE produces reasonable diverse outputs across different sampled points.

### 13.3 Monitoring

Monitor both reconstruction loss and generated sample diversity since a healthy VAE needs to balance both well.

### 13.4 Logging

Log the latent dimension size and loss balance settings used for each trained VAE for reproducibility.

### 13.5 Security

Review training data for sensitive content before it becomes encoded into a VAE's learned range since generated outputs could otherwise leak patterns from that data.

### 13.6 Cost optimization

VAEs are cheaper to train than diffusion models and much cheaper to sample from because generation is a single decoder pass. This makes them attractive when quality is good enough.

---

## 14. Summary

### 14.1 Key takeaways

- A VAE learns a probability range in its bottleneck rather than a fixed point.
- Sampling from this range and decoding produces new generated data.
- It offers smoother more controllable generation than a standard autoencoder.

### 14.2 Important points to remember

- Balancing reconstruction quality and range smoothness is key to training a good VAE.
- VAE-generated outputs can be slightly less sharp than GAN-generated outputs.
- The next lesson covers GANs generating data through a competing pair of networks.

### 14.3 Quick revision

A variational autoencoder learns a smooth structured range in its bottleneck letting it generate new data by sampling from that range and decoding the result. The next lesson covers GANs a different generative approach built around a competing pair of networks.

