# Quantization Aware Training

*AI Engineer › Fine-Tuning › Quantization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/quantization-aware-training

The previous lesson covered GGUF packaging quantized models for local use. This lesson covers quantization aware training a technique that simulates quantization during the training process itself so the model learns to be robust to reduced precision from the start.

![A model training process simulating quantization during training letting the model learn to be robust to reduced precision](../images/quantization-aware-training/1785869131234-707556928.png)

*This is exactly what quantization aware training does: it simulates quantization effects during training so the model naturally learns to handle reduced precision well.*

---

## 1. Introduction

### 1.1 What is it?

Quantization aware training or QAT trains or fine tunes a model while its forward pass uses quantized values. Fake quantize operations round weights and often activations to the target grid such as int8 or int4 and then turn them back into floats. The loss is therefore computed on the numbers the deployed model will really see and the optimizer learns weights that still work after rounding.

### 1.2 Why does it exist?

Post-training methods like GPTQ and AWQ fix rounding error after the weights are final. At 8 bits that works well. At 4 bits and below the error is large and some accuracy cannot be recovered without changing the weights with gradient descent. QAT lets training move weights away from rounding boundaries and adjust the rest of the network to absorb the noise.

### 1.3 Why should you learn it?

QAT is how several recent small and on device models keep quality at 4 bits and below. Google's Gemma 3 QAT checkpoints and Meta's quantized Llama 3.2 1B and 3B models used it. You need it when post-training quantization is not good enough for your target bit width or device.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Practicing a presentation under the exact conditions it will actually be delivered in like using the real microphone and room prepares someone far better than practicing under ideal different conditions. Quantization aware training prepares a model the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team ships a 1B parameter assistant inside an Android app for users with phones that have 4 GB of RAM. They need 4 bit weights but post-training int4 drops their evaluation score by several points. A short QAT fine tune on their own instruction data brings most of that back while the shipped file stays the same size.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> GPTQ and AWQ from earlier lessons only see a small calibration set and never run gradient descent on the model. QAT does run gradient descent so it can recover accuracy those methods cannot. The price is a training run with data and GPUs.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Quantization aware training | Training or fine tuning with fake quantized weights and activations in the forward pass |
| Fake quantization | Round a float tensor to the quantized grid then convert it back to float so training code keeps working |
| Straight through estimator | A trick that treats rounding as the identity in the backward pass because the true gradient of round is zero almost everywhere |
| Observer | A module that tracks value ranges during training to choose scales and zero points |
| Prepare and convert | The two stages in most QAT toolkits. Prepare inserts fake quantize modules. Convert swaps them for real low bit weights and kernels |

### 3.2 Fundamental principles

Rounding has a gradient of zero almost everywhere so plain backpropagation through it would stop learning. QAT uses the straight through estimator. In the forward pass the weight is rounded. In the backward pass the gradient flows as if no rounding happened so the full precision master weights still get updated. In code this is written as w + (round(w) - w).detach(). Post-training quantization in the next lesson never updates weights at all.

![Post-training quantization applied after training is done compared with quantization aware training simulated during training itself](../images/quantization-aware-training/1785869134914-624762048.png)

*This comparison is exactly the key difference explored further in the next lesson's deep dive into post-training quantization.*

### 3.3 Important components

- Fake quantize modules on weights and usually on activations that use the same bit width group size and scheme as the deployment target.
- Full precision master weights that the optimizer updates while the forward pass uses their rounded copies.
- A short training run on representative data usually starting from an already trained model and not from scratch.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start from a trained full precision model.
> - Prepare it by inserting fake quantize modules that match the deployment format.
> - Fine tune for a short run. The forward pass sees rounded values and the straight through estimator passes gradients to the float weights.
> - Convert the model by replacing fake quantize modules with real low bit weights.
> - Evaluate the converted model and export it to the serving format.

### 4.2 Internal processing

Each training step rounds the current float weights to the target grid and runs the forward pass with them. The loss reflects real quantized behaviour. The backward pass uses the straight through estimator so every float weight gets a gradient. Weights that sit close to a rounding boundary get pushed to one side and other layers adapt to the remaining noise. Activation fake quantize also teaches the model to keep activations in a range that quantizes well.

![A normal forward pass simulating quantization effects model learning to compensate final quantized model performing better than post-training methods](../images/quantization-aware-training/1785869137978-644159502.png)

*This flow is exactly how quantization aware training builds robustness directly into the model's learned weights.*

### 4.3 Data flow

QAT costs a training run and needs data that looks like the original training data. It is usually a fine tune of a few percent of the original training tokens and not a full run from scratch. Using the original data distribution or distilling from the full precision model as teacher avoids the model drifting away from its old behaviour.

![QAT requiring access to the original training pipeline in exchange for often producing higher accuracy than post-training methods alone](../images/quantization-aware-training/1785869140323-998409244.png)

*This is exactly the trade-off to weigh when deciding between quantization aware training and simpler post-training approaches.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A full training pipeline has quantization simulation added during training steps letting the model become naturally robust to reduced precision so the deployed quantized model retains higher accuracy.

![A full training pipeline with quantization simulation added during steps model becoming robust deployed quantized model retaining higher accuracy](../images/quantization-aware-training/1785869142188-498222726.png)

*This end-to-end view is exactly how quantization aware training integrates directly into the training process rather than being a separate step afterward.*

### 5.2 Component interaction

- The next lesson covers post-training quantization applying quantization after training finishes.
- This connects directly to GPTQ and AWQ covered earlier in this module as the alternative post-training approaches this technique is compared against.
- It also connects to the training loop concepts covered throughout this course since QAT modifies the standard training process itself.

### 5.3 Scalability considerations

QAT memory use is close to normal fine tuning plus some overhead for fake quantize ops. For large models teams combine QAT with LoRA so only small adapters are trained while the base weights are fake quantized. Meta used QAT with LoRA adaptors for its quantized Llama 3.2 1B and 3B models.

### 5.4 Where it fits in production

In production QAT is usually done once by the model team before release. The exported model is then served like any other quantized model. For example Google released Gemma 3 QAT models as int4 checkpoints and Q4_0 GGUF files that run in llama.cpp and Ollama.

---

## 6. Examples

### 6.1 Beginner example

Run the PyTorch script in section 7. It trains a small network then quantizes it to 2 bits after training and then fine tunes it with QAT so you can compare all three accuracies.

### 6.2 Intermediate example

Fine tune a small open model such as Qwen2.5-0.5B with int4 weight fake quantization using torchao on your own instruction data and compare its quality with plain post-training int4 of the same model.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Meta's quantized Llama 3.2 1B and 3B release used QAT with LoRA adaptors and reported quality close to the BF16 models while cutting model size and speeding up decoding on phones. Teams building on device features follow the same pattern with their own fine tuning data.

---

## 7. Code Implementation

### 7.1 Complete implementation

This PyTorch script trains a small classifier in full precision then switches on 2 bit fake quantization of all weights. With 2 bit symmetric rounding each weight can only take the values minus scale zero or plus scale. It first measures accuracy with no retraining which is post-training quantization and then fine tunes with QAT for a few epochs.

```python
import torch
import torch.nn as nn
import torch.nn.functional as F

torch.manual_seed(0)

def fake_quant(w, bits=2):
    qmax = 2 ** (bits - 1) - 1
    scale = w.abs().amax(dim=1, keepdim=True).clamp(min=1e-8) / qmax
    w_q = torch.clamp(torch.round(w / scale), -qmax, qmax) * scale
    return w + (w_q - w).detach()

class QLinear(nn.Linear):
    def __init__(self, *args, qat=False, **kwargs):
        super().__init__(*args, **kwargs)
        self.qat = qat
    def forward(self, x):
        w = fake_quant(self.weight) if self.qat else self.weight
        return F.linear(x, w, self.bias)

def make_model():
    return nn.Sequential(QLinear(20, 64), nn.ReLU(), QLinear(64, 64), nn.ReLU(), QLinear(64, 2))

def set_qat(model, on):
    for m in model.modules():
        if isinstance(m, QLinear):
            m.qat = on

X = torch.randn(4000, 20)
y = ((X[:, :10] ** 2).sum(1) > (X[:, 10:] ** 2).sum(1)).long()
X_train, y_train, X_test, y_test = X[:3000], y[:3000], X[3000:], y[3000:]

def train(model, epochs, lr):
    opt = torch.optim.Adam(model.parameters(), lr=lr)
    for _ in range(epochs):
        for i in range(0, 3000, 100):
            loss = F.cross_entropy(model(X_train[i:i + 100]), y_train[i:i + 100])
            opt.zero_grad()
            loss.backward()
            opt.step()

def accuracy(model):
    with torch.no_grad():
        return (model(X_test).argmax(1) == y_test).float().mean().item()

model = make_model()
train(model, epochs=30, lr=1e-2)
print(f"Full precision accuracy: {accuracy(model):.3f}")

set_qat(model, True)
print(f"2 bit PTQ accuracy:      {accuracy(model):.3f}")

train(model, epochs=10, lr=1e-3)
print(f"2 bit QAT accuracy:      {accuracy(model):.3f}")

```

Running the file on CPU prints this.

```text
Full precision accuracy: 0.902
2 bit PTQ accuracy:      0.698
2 bit QAT accuracy:      0.846
```

Post-training rounding to 2 bits loses about 20 points. Ten epochs of QAT recover most of that because training adjusts the weights to the coarse grid.

### 7.2 Code explanation

- fake_quant rounds each row of the weight to the grid with a per row scale and returns w + (w_q - w).detach(). The forward pass sees w_q but the gradient flows straight through to w.
- QLinear is a normal linear layer that uses fake quantized weights when qat is on. This is what QAT toolkits insert in their prepare step.
- train runs plain Adam updates on the float weights. The same loop is used for normal training and for QAT.
- The PTQ number uses the same rounding with no retraining so the gap to the QAT number is exactly what training on quantized values bought.

### 7.3 Best coding practices

- Use torchao for PyTorch LLM work. It inserts fake quantize modules in a prepare step and swaps in real int4 or int8 weights in a convert step. The older torch.ao.quantization eager QAT flow is mainly for CNN style int8 models.
- Match the fake quantize settings to the deployment target exactly including bit width group size and symmetric or asymmetric scheme.
- Start QAT from a trained model with a lower learning rate than the original training.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- torchao the PyTorch native library for low bit training and inference which has QAT for int8 activations with int4 weights and other schemes.
- torchtune and Axolotl style fine tuning tools that expose QAT recipes on top of torchao.
- NVIDIA TensorRT Model Optimizer which supports QAT for models served with TensorRT-LLM.
- TensorFlow Model Optimization Toolkit for Keras models including mobile deployment with LiteRT.

### 8.2 Frameworks

QAT is a training feature so it lives in training frameworks. The exported result is then served by an inference engine such as ExecuTorch on phones or llama.cpp and vLLM on servers.

### 8.3 Tools

Evaluate with the same harness you use for the full precision model such as lm-evaluation-harness and compare three numbers. Full precision then post-training quantized then QAT.

### 8.4 When to use each

Use QAT when post-training quantization at your target bit width misses your quality bar and you have data and GPUs for a fine tune. At 8 bits PTQ is usually enough. At 4 bits on small models or at 2 to 3 bits QAT is often worth it.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Quantization aware training often produces higher accuracy than post-training quantization alone.
- It builds robustness to reduced precision directly into the model's learned weights.

### 9.2 Drawbacks

- It requires access to the original training pipeline and data.
- It takes significantly more time and compute than applying quantization after training.

### 9.3 Trade-offs

Quantization aware training trades additional training cost and complexity for typically better final quantized accuracy.

### 9.4 Common mistakes

- Using quantization aware training when a much simpler post-training method would have been sufficient.
- Not verifying the accuracy benefit actually justifies the added training cost for a specific project.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice reserves quantization aware training for cases where post-training methods do not meet accuracy requirements.

### 10.2 Optimization techniques

Start with post-training quantization first moving to quantization aware training only if accuracy needs are not met.

### 10.3 Performance recommendations

Compare quantization aware training results directly against post-training methods before committing to the extra training investment.

---

## 11. Real Company Usage

### 11.1 Google

Google released quantization aware trained versions of Gemma 3 in 2025 that keep quality close to BF16 at int4 and published them as Q4_0 GGUF and other formats.

### 11.2 Apple

Apple has described compressing its on device foundation model to about 2 bits per weight using quantization aware training.

### 11.3 Meta

Meta's quantized Llama 3.2 1B and 3B models used QAT with LoRA adaptors and were built for mobile deployment.

### 11.4 Microsoft

Microsoft's BitNet b1.58 models are trained from scratch with ternary weights which is quantization aware training taken to the extreme.

### 11.5 NVIDIA

NVIDIA's TensorRT Model Optimizer offers QAT so that models can be fine tuned for low precision formats before serving with TensorRT-LLM.

### 11.6 PyTorch

The PyTorch team maintains QAT in torchao and has published recipes for recovering int4 accuracy on Llama models.

### 11.7 Production architecture

A typical production pipeline uses quantization aware training specifically when post-training quantization alone does not meet accuracy targets.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extend the section 7 script into a small study of bit width against recovered accuracy.

### 12.2 Step-by-step implementation

1. Run the script for 2 3 4 and 8 bits and record PTQ and QAT accuracy for each.
2. Add activation fake quantization to QLinear and see how much more accuracy is lost.
3. Try QAT with only the last layer quantized and then with all layers to see which layers are most sensitive.
4. Plot the results and write down the bit width where PTQ alone becomes good enough.

### 12.3 Production-ready approach

A production-ready approach uses a framework's built-in quantization aware training support compares results against post-training methods and reserves it for accuracy-critical use cases.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are fake quantize settings that do not match the export target such as per tensor in training but per group at export and forgetting to call the convert step so the saved model is still in float. Another is a learning rate that is too high which wipes out what the model knew before QAT.

### 13.2 Debugging techniques

Check that the converted model gives the same outputs as the fake quantized model on a few inputs. A large gap means the training simulation and the real kernels disagree. Compare against PTQ at every step so you know QAT is actually helping.

### 13.3 Monitoring

Monitor training loss and final quantized accuracy together to confirm quantization aware training is delivering its expected benefit.

### 13.4 Logging

Log the quantization aware training configuration used for every training run for reproducibility.

### 13.5 Security

Treat quantization aware training configuration as part of the reproducibility record for any deployed model.

### 13.6 Cost optimization

Weigh the additional training cost of quantization aware training against the deployment savings it enables through better quantized accuracy.

---

## 14. Summary

### 14.1 Key takeaways

- QAT fine tunes a model with fake quantized weights and activations so it learns to work after rounding.
- The straight through estimator passes gradients through rounding to full precision master weights.
- It is usually a short fine tune from a trained model and matters most at 4 bits and below.

### 14.2 Important points to remember

- Start with post-training quantization before considering quantization aware training.
- Compare results directly to confirm the extra training cost is justified.
- The next lesson covers post-training quantization applying quantization after training finishes.

### 14.3 Quick revision

QAT rounds values in the forward pass and uses the straight through estimator in the backward pass so the model learns weights that survive quantization. It costs a fine tune but recovers accuracy that PTQ cannot at low bit widths. The next lesson covers post-training quantization applying quantization after training finishes.

