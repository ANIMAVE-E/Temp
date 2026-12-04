# Autoencoders

*AI Engineer › Deep Learning Fundamentals › Generative Models* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/autoencoders

The previous module covered embeddings representing words and sentences as vectors. This module covers generative models that learn to create new data. It starts with autoencoders. A plain autoencoder is not yet a good generator but its encoder and decoder design is the base that variational autoencoders and latent diffusion models build on.

![An input compressed to a small bottleneck and then reconstructed back to the original](../images/autoencoders/1785844057823-544349275.png)

*This is exactly what an autoencoder does: it compresses input down to a small bottleneck and learns to reconstruct it from there.*

---

## 1. Introduction

### 1.1 What is it?

An autoencoder is a neural network trained to output its own input. The trick is that the data must pass through a narrow middle layer called the bottleneck. The encoder compresses the input x into a short code z and the decoder tries to rebuild x from z. No labels are needed because the input is also the target.

### 1.2 Why does it exist?

If the bottleneck is smaller than the input the network cannot simply copy. It has to keep only the information that matters most for rebuilding the data. This turns reconstruction into a way of learning compact features from unlabelled data. A linear autoencoder trained with mean squared error learns the same subspace as PCA so you can think of a nonlinear autoencoder as a more flexible PCA.

### 1.3 Why should you learn it?

Autoencoders are used directly for anomaly detection denoising and compression. They also appear inside bigger systems. Variational autoencoders (next lesson) add a probabilistic bottleneck so you can sample new data. Stable Diffusion runs its diffusion process inside the latent space of an autoencoder. Sparse autoencoders are now a key tool for interpreting what large language models have learned.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Packing a suitcase efficiently for a trip means keeping only the essential items then unpacking them later to recreate what is needed. An autoencoder does something similar compressing data down to its essentials then reconstructing it later.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team wants to compress large images or documents efficiently while still being able to recover the original content well. An autoencoder learns exactly this compression and reconstruction process directly from data.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without autoencoders learning a compact informative representation of complex data would require manual feature engineering rather than letting a model discover useful patterns automatically.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Encoder | The network that maps input x to a short code z |
| Bottleneck or latent code z | The compact representation in the middle of the network |
| Decoder | The network that maps z back to a reconstruction x hat |
| Reconstruction loss | How different x hat is from x such as mean squared error or binary cross entropy |
| Undercomplete autoencoder | One whose bottleneck is smaller than the input which forces compression |
| Denoising autoencoder | Trained to rebuild a clean input from a noisy or corrupted copy |
| Sparse autoencoder | Has a wide code but a penalty that keeps most code values at zero |

### 3.2 Fundamental principles

Input data enters an encoder that compresses it into a bottleneck a compact representation. A decoder then rebuilds the input from this bottleneck producing the reconstructed output.

![Input data going through an encoder that compresses it into a bottleneck then a decoder that rebuilds the input producing reconstructed output](../images/autoencoders/1785774575591-747857369.png)

*This encoder-bottleneck-decoder structure is the defining shape of every autoencoder.*

### 3.3 Important components

- An encoder network compressing input data into a smaller representation.
- A bottleneck layer holding the compact compressed representation.
- A decoder network reconstructing the original data from the bottleneck.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pass input data through the encoder compressing it into a small bottleneck vector.
> - Pass this bottleneck vector through the decoder attempting to reconstruct the original input.
> - Compare the reconstructed output against the original input.
> - Adjust the encoder and decoder weights to reduce this reconstruction difference.

### 4.2 Internal processing

Internally the encoder usually narrows layer by layer (for example 784 to 256 to 64) and the decoder mirrors it in reverse. For images both halves are often convolutional with strided convolutions down and transposed convolutions up. The final activation matches the data: sigmoid for pixels scaled to 0 to 1 and no activation for standardised real values. Training minimises the reconstruction loss L = mean of (x minus x hat)² with ordinary backpropagation.

| Variant | What changes | Typical use |
|---|---|---|
| Undercomplete | Bottleneck smaller than input | Compression and features |
| Denoising | Input is corrupted and target is clean | Removing noise and robust features |
| Sparse | Wide code with a sparsity penalty | Interpretable features |
| Convolutional | Conv layers in encoder and decoder | Images |
| Variational | Probabilistic code with a KL penalty | Generating new data (next lesson) |

### 4.3 Data flow

Data flows from input through the encoder into the bottleneck then through the decoder out as the reconstructed output.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Training compares the original input against the reconstructed output. The difference is the reconstruction loss and its gradient flows back through the decoder and then the encoder so both halves learn together.

![The original input and reconstructed output being compared producing a reconstruction loss that guides training](../images/autoencoders/1785774577075-92957692.png)

*This reconstruction loss is exactly what teaches the encoder and decoder to work well together.*

### 5.2 Component interaction

- Autoencoders relate closely to the embeddings covered in the previous module since the bottleneck acts as a learned compressed representation.
- Variational autoencoders covered in the next lesson extend this basic structure to support generating new data.
- The encoder-decoder structure here echoes the encoder-decoder transformer architectures covered in an earlier module.

### 5.3 Scalability considerations

Autoencoders train on unlabelled data which is usually plentiful. Training cost is like any network of the same size. At inference you can run only the encoder (for features or compression) or the full model (for reconstruction error). Small dense autoencoders run comfortably on a CPU for tabular data.

### 5.4 Where it fits in production

In production autoencoders are used for anomaly detection on transactions sensor readings and logs for denoising images and audio and as the compression stage of neural image and audio codecs and latent diffusion models.

---

## 6. Examples

### 6.1 Beginner example

Building an autoencoder for 28 × 28 = 784 pixel images with a 64 value bottleneck and checking the shapes and the starting loss before any training.

```python
import torch
import torch.nn as nn

class Autoencoder(nn.Module):
    def __init__(self):
        super().__init__()
        self.encoder = nn.Sequential(nn.Linear(784, 64), nn.ReLU())
        self.decoder = nn.Sequential(nn.Linear(64, 784), nn.Sigmoid())

    def forward(self, x):
        compressed = self.encoder(x)
        reconstructed = self.decoder(compressed)
        return compressed, reconstructed

torch.manual_seed(0)
model = Autoencoder()
image = torch.rand(1, 784)
code, output = model(image)
loss = nn.functional.mse_loss(output, image)

print("Input shape:", tuple(image.shape))
print("Bottleneck shape:", tuple(code.shape))
print("Reconstructed shape:", tuple(output.shape))
print(f"Compression ratio: {784 / 64:.2f} to 1")
print(f"Reconstruction loss before training: {loss.item():.4f}")
```

Output:

```text
Input shape: (1, 784)
Bottleneck shape: (1, 64)
Reconstructed shape: (1, 784)
Compression ratio: 12.25 to 1
Reconstruction loss before training: 0.0827
```

The encoder output is 64 numbers for a 784 pixel image. Before training the reconstruction is random so the loss is high. Training lowers it as you will see in section 7.

### 6.2 Intermediate example

Using reconstruction error to detect unusual transactions. The model is trained only on normal synthetic transactions. Anything it rebuilds badly is flagged.

```python
import numpy as np
import torch
import torch.nn as nn
from sklearn.metrics import roc_auc_score

rng = np.random.default_rng(0)

def normal_transactions(n):
    amount = rng.normal(0.3, 0.05, n)
    hour = rng.normal(0.55, 0.1, n)
    items = amount * 2 + rng.normal(0, 0.02, n)
    distance = rng.normal(0.1, 0.03, n)
    return np.stack([amount, hour, items, distance], axis=1)

def odd_transactions(n):
    amount = rng.normal(0.8, 0.1, n)
    hour = rng.normal(0.1, 0.05, n)
    items = rng.normal(0.2, 0.05, n)
    distance = rng.normal(0.7, 0.1, n)
    return np.stack([amount, hour, items, distance], axis=1)

train = torch.tensor(normal_transactions(2000), dtype=torch.float32)
test_normal = torch.tensor(normal_transactions(200), dtype=torch.float32)
test_odd = torch.tensor(odd_transactions(20), dtype=torch.float32)

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(4, 8), nn.ReLU(), nn.Linear(8, 2), nn.Linear(2, 8), nn.ReLU(), nn.Linear(8, 4))
opt = torch.optim.Adam(model.parameters(), lr=1e-2)
for step in range(500):
    loss = ((model(train) - train) ** 2).mean()
    opt.zero_grad()
    loss.backward()
    opt.step()

with torch.no_grad():
    err_train = ((model(train) - train) ** 2).mean(dim=1)
    err_normal = ((model(test_normal) - test_normal) ** 2).mean(dim=1)
    err_odd = ((model(test_odd) - test_odd) ** 2).mean(dim=1)

threshold = torch.quantile(err_train, 0.99).item()
print(f"threshold (99th percentile of training error): {threshold:.5f}")
print(f"normal flagged: {(err_normal > threshold).sum().item()} of {len(err_normal)}")
print(f"odd flagged: {(err_odd > threshold).sum().item()} of {len(err_odd)}")
scores = torch.cat([err_normal, err_odd]).numpy()
labels = np.r_[np.zeros(len(err_normal)), np.ones(len(err_odd))]
print(f"ROC AUC: {roc_auc_score(labels, scores):.3f}")
```

Output:

```text
threshold (99th percentile of training error): 0.01850
normal flagged: 1 of 200
odd flagged: 20 of 20
ROC AUC: 1.000
```

The model learned that in normal transactions items is about twice the amount. Odd transactions break this pattern so they are rebuilt badly. Real fraud data is much harder and the AUC will be far below 1 but the method is exactly the same.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A payments company in India trains an autoencoder only on past genuine UPI transactions using features such as amount time of day merchant category and distance from the usual location. Each new transaction is scored by its reconstruction error. The top 0.5 percent are sent to a rules engine or a human analyst. Fraud labels are rare and late so learning only what normal looks like is a practical starting point. It is usually combined with supervised models once enough labelled fraud is available.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete training example on the 8 × 8 handwritten digits dataset that ships with scikit-learn so nothing needs to be downloaded. It compresses 64 pixels to 8 numbers and compares the result with PCA using the same 8 dimensions.

```python
import torch
import torch.nn as nn
from sklearn.datasets import load_digits
from sklearn.decomposition import PCA
from sklearn.model_selection import train_test_split

digits = load_digits()
X = digits.data / 16.0
X_train, X_val = train_test_split(X, test_size=0.2, random_state=0)
X_train = torch.tensor(X_train, dtype=torch.float32)
X_val = torch.tensor(X_val, dtype=torch.float32)

class Autoencoder(nn.Module):
    def __init__(self, n_inputs=64, bottleneck=8):
        super().__init__()
        self.encoder = nn.Sequential(nn.Linear(n_inputs, 32), nn.ReLU(), nn.Linear(32, bottleneck))
        self.decoder = nn.Sequential(nn.Linear(bottleneck, 32), nn.ReLU(), nn.Linear(32, n_inputs), nn.Sigmoid())

    def forward(self, x):
        z = self.encoder(x)
        return self.decoder(z)

torch.manual_seed(0)
model = Autoencoder()
optimizer = torch.optim.Adam(model.parameters(), lr=1e-3)
loss_fn = nn.MSELoss()

for epoch in range(1, 301):
    model.train()
    perm = torch.randperm(len(X_train))
    for i in range(0, len(X_train), 64):
        batch = X_train[perm[i:i + 64]]
        loss = loss_fn(model(batch), batch)
        optimizer.zero_grad()
        loss.backward()
        optimizer.step()
    if epoch % 100 == 0:
        model.eval()
        with torch.no_grad():
            val_loss = loss_fn(model(X_val), X_val).item()
        print(f"epoch {epoch} validation MSE {val_loss:.4f}")

pca = PCA(n_components=8).fit(X_train.numpy())
pca_recon = pca.inverse_transform(pca.transform(X_val.numpy()))
print(f"PCA with 8 components validation MSE {((pca_recon - X_val.numpy()) ** 2).mean():.4f}")

with torch.no_grad():
    codes = model.encoder(X_val[:3])
print("64 pixels compressed to", codes.shape[1], "numbers:", [round(v, 2) for v in codes[0].tolist()])
```

Output:

```text
epoch 100 validation MSE 0.0196
epoch 200 validation MSE 0.0180
epoch 300 validation MSE 0.0166
PCA with 8 components validation MSE 0.0253
64 pixels compressed to 8 numbers: [-3.88, 5.68, -1.06, -6.22, 1.32, -1.16, -8.68, -2.03]
```

### 7.2 Code explanation

- Pixel values are divided by 16 so they lie between 0 and 1 to match the sigmoid output.
- The encoder goes 64 to 32 to 8 and the decoder mirrors it 8 to 32 to 64.
- The loss compares the reconstruction with the input itself; no labels are used anywhere.
- Validation MSE is checked on held out images to make sure the model is not just memorising.
- The nonlinear autoencoder reaches a lower error than PCA with the same 8 dimensions.
- model.encoder alone gives the 8 number code which can be used as features for clustering or search.

### 7.3 Best coding practices

- Choose a bottleneck small enough to force compression and tune it with validation loss.
- Match the loss and final activation to the data: MSE for real values and binary cross entropy with sigmoid for pixels in 0 to 1.
- Scale inputs consistently and save the scaler with the model.
- Use convolutional encoders and decoders for images instead of flattening large images.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch and TensorFlow with Keras for building custom autoencoders.
- scikit-learn for quick baselines such as PCA and for evaluation metrics like ROC AUC.
- PyOD a Python library for outlier detection that includes autoencoder based detectors.

### 8.2 Frameworks

Standard deep learning frameworks support autoencoders naturally since they are built from ordinary layers trained with a reconstruction loss.

### 8.3 Tools

Plot reconstructions next to the originals and project the bottleneck codes to 2D with t-SNE or UMAP to see whether similar inputs land close together.

### 8.4 When to use each

Use PCA first as a fast baseline. Use a dense autoencoder for tabular anomaly detection when PCA misses nonlinear patterns. Use a convolutional or denoising autoencoder for images. Use a variational autoencoder (next lesson) when you need to sample new data.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Learns useful compressed representations directly from unlabeled data.
- Works well for tasks like anomaly detection and noise reduction.

### 9.2 Drawbacks

- The latent space of a plain autoencoder has gaps; decoding a random point often gives garbage so it is a poor generator.
- Reconstructions of images tend to be blurry because MSE averages over possible details.
- Choosing the bottleneck size and anomaly threshold needs experimentation.
- A model trained on normal data can still reconstruct some anomalies well if they are simple.

### 9.3 Trade-offs

A smaller bottleneck forces stronger compression but can lose important detail while a larger bottleneck preserves more detail but compresses less.

### 9.4 Common mistakes

- Making the bottleneck as large as the input so the network learns an identity mapping.
- Using a sigmoid output with standardised data that has negative values.
- Picking the anomaly threshold from test data instead of from training or validation errors.
- Expecting a plain autoencoder to generate realistic new samples; that needs a VAE or other generative model.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to start with PCA as a baseline and use an autoencoder when it clearly beats PCA on validation reconstruction error or on anomaly detection metrics. Generation tasks use VAEs GANs or diffusion models instead.

### 10.2 Optimization techniques

Tune the bottleneck size depth and learning rate on a validation set. Denoising (adding noise to inputs during training) and dropout often give more robust features. Early stopping on validation loss prevents memorisation.

### 10.3 Performance recommendations

Monitor reconstruction loss on a validation set to ensure the autoencoder generalizes beyond just memorizing training examples.

---

## 11. Real Company Usage

### 11.1 Google

Google researchers published end to end optimised image compression in 2017 which uses an autoencoder style encoder and decoder with a quantised bottleneck. Google DeepMind also released Gemma Scope a set of sparse autoencoders for studying the internals of Gemma models.

### 11.2 OpenAI

OpenAI published research in 2024 on training sparse autoencoders on GPT-4 activations to find interpretable features inside the model.

### 11.3 Meta

Meta released EnCodec a neural audio codec whose encoder compresses audio into a small quantised code and whose decoder rebuilds the waveform. It is an autoencoder used for compression.

### 11.4 Anthropic

Anthropic used sparse autoencoders in its 2024 Scaling Monosemanticity work to extract millions of human interpretable features from a production Claude model.

### 11.5 Stability AI

Stable Diffusion first compresses images with an autoencoder into a smaller latent grid and runs diffusion there. This is why it can generate large images on a single consumer GPU. You will see this again in the diffusion lesson.

### 11.6 Research roots

Hinton and Salakhutdinov's 2006 Science paper showed deep autoencoders beating PCA for dimensionality reduction and Vincent and colleagues introduced denoising autoencoders in 2008.

### 11.7 Production architecture

A typical production anomaly detection system trains the autoencoder offline on recent normal data sets a threshold from the error distribution on validation data and serves the model behind an API that returns an anomaly score for each event. Thresholds and the model are refreshed as normal behaviour changes.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an autoencoder-based anomaly detector for a simple dataset of normal and unusual data points.

### 12.2 Step-by-step implementation

1. Generate or download a dataset of normal records and a smaller set of anomalies.
2. Train an autoencoder only on normal records and keep a validation split.
3. Compute reconstruction error for validation and test records.
4. Set the threshold at a high percentile (for example the 99th) of validation error.
5. Report precision recall and ROC AUC on the test set and compare with an Isolation Forest baseline.

### 12.3 Production-ready approach

A production-ready approach continuously monitors reconstruction error distributions adjusting anomaly thresholds as normal data patterns shift over time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is evaluating the threshold on the same data used for training which makes the error look smaller than it will be in production. Another is forgetting model.eval() so dropout stays active during scoring and anomaly scores become noisy.

### 13.2 Debugging techniques

Inspect reconstructed outputs visually or numerically to confirm the autoencoder is capturing important patterns rather than producing poor reconstructions.

### 13.3 Monitoring

Monitor reconstruction loss trends over time in production since a sudden increase can signal a shift in incoming data patterns.

### 13.4 Logging

Log bottleneck size and reconstruction loss for each trained autoencoder version for reproducibility.

### 13.5 Security

Review training data for sensitive content before it becomes encoded into a shared autoencoder's learned representations.

### 13.6 Cost optimization

Autoencoders are cheap to train and serve compared to large generative models. For tabular anomaly detection a few thousand parameters are often enough and the model runs on a CPU.

---

## 14. Summary

### 14.1 Key takeaways

- An autoencoder learns to compress data into a small bottleneck then reconstruct it.
- It trains using a reconstruction loss comparing output against the original input.
- It is well suited for tasks like anomaly detection denoising and compression.

### 14.2 Important points to remember

- The bottleneck size controls the trade-off between compression strength and reconstruction quality.
- A standard autoencoder is not well suited for generating new realistic data on its own.
- The next lesson covers variational autoencoders that learn a range to generate new data from.

### 14.3 Quick revision

An autoencoder learns to compress data into a compact bottleneck and reconstruct it making it useful for compression denoising and anomaly detection. The next lesson covers variational autoencoders that extend this idea to support generating entirely new data.

