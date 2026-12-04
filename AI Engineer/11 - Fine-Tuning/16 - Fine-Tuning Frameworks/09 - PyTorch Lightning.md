# PyTorch Lightning

*AI Engineer › Fine-Tuning › Fine-Tuning Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/pytorch-lightning

PyTorch Lightning is a framework that organises a plain PyTorch training loop into a few standard methods and then runs that loop for you. In this lesson you will turn a hand written loop into a LightningModule train it with the Trainer and add checkpointing early stopping and mixed precision with one line each.

![A raw PyTorch training loop structured by Lightning into reusable standard pieces giving less boilerplate with the same full control](../images/pytorch-lightning/1785871618703-397987892.png)

*This is exactly what PyTorch Lightning does: it structures a raw PyTorch training loop into reusable standard pieces reducing boilerplate while keeping full control.*

---

## 1. Introduction

### 1.1 What is it?

PyTorch Lightning is an open source library from Lightning AI that sits on top of PyTorch. You still write normal PyTorch models. You move the parts that change between projects into a LightningModule class: training_step validation_step and configure_optimizers. The Trainer class owns everything that stays the same such as looping over epochs calling backward and step moving tensors to the right device logging and saving checkpoints. Since version 2.0 the package is imported as import lightning as L.

### 1.2 Why does it exist?

A raw PyTorch loop repeats the same plumbing in every project: zero_grad backward step device moves eval mode for validation no_grad blocks checkpoint saving and multi GPU setup. Each copy is a chance for a bug such as forgetting model.eval() during validation. Lightning exists so this plumbing is written and tested once and every project uses it the same way.

### 1.3 Why should you learn it?

Lightning is widely used for research and production training outside of language models too. It also teaches a clean separation between what your model does and how training is run which is useful even if you later use another trainer such as the Hugging Face Trainer or Accelerate.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A standard report template with fixed sections saves a writer from reinventing the layout every time. The writer only fills in the content. Lightning is that template for training code. You fill in the model and the steps and the Trainer handles the rest.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team had five training scripts written by five people. Each one saved checkpoints differently and two of them forgot to switch to eval mode during validation. Moving every project to a LightningModule gave them the same checkpoint format the same logging and correct validation behaviour in all five.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Writing your own training loop is the best way to learn how training works. Once you know it Lightning removes the repetitive parts so you can focus on the model and the data. Accelerate solves a narrower problem by making your own loop run on different hardware while Lightning owns the whole loop.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| LightningModule | A subclass of nn.Module where you define the model training_step validation_step and configure_optimizers |
| Trainer | The class that runs the loop and handles devices precision logging checkpoints and distributed training |
| LightningDataModule | An optional class that groups dataset preparation and the train validation and test DataLoaders |
| Callback | A plug in that runs at set points in training such as ModelCheckpoint or EarlyStopping |
| self.log | The method used inside a step to record a metric for loggers callbacks and the progress bar |
| Boilerplate | Repetitive code that is the same in every project such as backward and optimizer.step |

### 3.2 Fundamental principles

Raw PyTorch makes you write every detail of the loop. Lightning splits the code into research code that you own and engineering code that the Trainer owns. Your LightningModule says what one step does. The Trainer decides when to call it on which device with which precision and what to save.

![Raw PyTorch requiring every training loop detail written manually compared with PyTorch Lightning using a structured class to handle repetitive boilerplate](../images/pytorch-lightning/1785871621417-388119923.png)

*This comparison is exactly why PyTorch Lightning has become popular for keeping training code clean and consistent across projects.*

### 3.3 Important components

- LightningModule with training_step validation_step and configure_optimizers.
- Trainer with settings such as max_epochs accelerator devices and precision.
- Optional LightningDataModule for data preparation and DataLoaders.
- Callbacks such as ModelCheckpoint EarlyStopping and LearningRateMonitor.
- Loggers such as CSVLogger TensorBoardLogger or WandbLogger.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Wrap your nn.Module in a LightningModule.
> - Move the loss computation into training_step and validation_step and log metrics with self.log.
> - Return the optimizer and any scheduler from configure_optimizers.
> - Create a Trainer with the hardware precision and callbacks you need.
> - Call trainer.fit with the model and the DataLoaders or a DataModule.

### 4.2 Internal processing

trainer.fit runs the familiar loop for you. For each training batch it moves the batch to the device calls training_step calls backward on the returned loss then calls optimizer.step and zero_grad. At the end of each epoch it switches the model to eval mode turns off gradients runs validation_step on every validation batch and then switches back to train mode. Callbacks such as ModelCheckpoint read the metrics you logged to decide what to save.

![A LightningModule defined for the model implementing training step and optimizer configuration Trainer handling the loop logging and hardware](../images/pytorch-lightning/1785871623330-9513738.png)

*This flow is exactly how PyTorch Lightning organizes what would otherwise be a large repetitive raw training script into clean reusable pieces.*

### 4.3 Data flow

Batches flow from the DataLoader through the Trainer into training_step. The loss you return flows back to the Trainer which does the backward pass and the optimizer step. Values passed to self.log flow to the logger the progress bar and trainer.callback_metrics where callbacks such as EarlyStopping read them.

![Structuring the training loop helping by reducing repetitive error-prone boilerplate code and making switching hardware setups easier](../images/pytorch-lightning/1785871625234-103610931.png)

*This is exactly why PyTorch Lightning has become a popular choice for keeping training code maintainable across many projects and team members.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A custom training project organizes model and training logic into a LightningModule with the Trainer class managing the loop devices and logging resulting in clean maintainable reusable training code.

![A custom training project organizing model and training logic into a LightningModule Trainer class managing loop devices and logging clean maintainable code](../images/pytorch-lightning/1785871627149-835532045.png)

*This end-to-end view is exactly how PyTorch Lightning fits into building well-organized maintainable training projects.*

### 5.2 Component interaction

- This builds on the raw training and validation loops from the Training Pipeline module and automates them.
- It sits next to the Hugging Face Trainer and Accelerate which solve related problems with a different focus.
- It pairs well with TensorBoard because Lightning can log every self.log metric to it with TensorBoardLogger.

### 5.3 Scalability considerations

The same LightningModule can run on a CPU one GPU many GPUs or many machines by changing Trainer arguments such as devices=4 and strategy="ddp" or strategy="fsdp". Mixed precision is one argument such as precision="bf16-mixed". You do not change the model code.

### 5.4 Where it fits in production

In production pipelines Lightning is used for the training stage. A job reads a config builds the LightningModule and DataModule trains with checkpointing and logging and then exports the best checkpoint for serving. The model inside is a normal nn.Module so it can be saved exported or served like any other PyTorch model.

---

## 6. Examples

### 6.1 Beginner example

The first example trains a small classifier on a toy dataset with a LightningModule and the Trainer. Compare it with your own training loop and notice that there is no backward step zero_grad device move or eval call. Lightning also prints info lines such as which GPU or Apple MPS device it found and some tips. Those depend on your machine and are left out of the output below.

```python
import lightning as L
import torch
import torch.nn as nn
from torch.utils.data import DataLoader, TensorDataset


class LitClassifier(L.LightningModule):
    def __init__(self, learning_rate=1e-2):
        super().__init__()
        self.save_hyperparameters()
        self.model = nn.Sequential(nn.Linear(2, 16), nn.ReLU(), nn.Linear(16, 2))
        self.loss_fn = nn.CrossEntropyLoss()

    def forward(self, x):
        return self.model(x)

    def training_step(self, batch, batch_idx):
        x, y = batch
        loss = self.loss_fn(self(x), y)
        self.log("train_loss", loss)
        return loss

    def validation_step(self, batch, batch_idx):
        x, y = batch
        logits = self(x)
        acc = (logits.argmax(dim=1) == y).float().mean()
        self.log("val_loss", self.loss_fn(logits, y))
        self.log("val_acc", acc, prog_bar=True)

    def configure_optimizers(self):
        return torch.optim.Adam(self.parameters(), lr=self.hparams.learning_rate)


def make_loader(n, shuffle):
    x = torch.randn(n, 2)
    y = (x[:, 0] + x[:, 1] > 0).long()
    return DataLoader(TensorDataset(x, y), batch_size=32, shuffle=shuffle)


if __name__ == "__main__":
    L.seed_everything(0)
    train_loader = make_loader(512, shuffle=True)
    val_loader = make_loader(128, shuffle=False)

    model = LitClassifier()
    trainer = L.Trainer(
        max_epochs=10,
        accelerator="auto",
        devices=1,
        logger=False,
        enable_checkpointing=False,
        enable_progress_bar=False,
        enable_model_summary=False,
    )
    trainer.fit(model, train_loader, val_loader)
    print("Validation accuracy above 90 percent:", trainer.callback_metrics["val_acc"].item() > 0.9)
```

```text
Validation accuracy above 90 percent: True
```

### 6.2 Intermediate example

The second example adds the pieces most real projects need. A LightningDataModule prepares the data. ModelCheckpoint keeps the best model by validation loss. EarlyStopping stops when validation loss stops improving. precision="bf16-mixed" turns on mixed precision. Finally load_from_checkpoint restores the best model with its saved hyperparameters. Lightning also prints info lines such as which GPU or Apple MPS device it found and some tips. Those depend on your machine and are left out of the output below.

```python
import lightning as L
import torch
import torch.nn as nn
from lightning.pytorch.callbacks import EarlyStopping, ModelCheckpoint
from torch.utils.data import DataLoader, TensorDataset, random_split


class ToyDataModule(L.LightningDataModule):
    def __init__(self, batch_size=32):
        super().__init__()
        self.batch_size = batch_size

    def setup(self, stage=None):
        x = torch.randn(640, 2)
        y = (x[:, 0] + x[:, 1] > 0).long()
        generator = torch.Generator().manual_seed(0)
        self.train_set, self.val_set = random_split(TensorDataset(x, y), [512, 128], generator=generator)

    def train_dataloader(self):
        return DataLoader(self.train_set, batch_size=self.batch_size, shuffle=True)

    def val_dataloader(self):
        return DataLoader(self.val_set, batch_size=self.batch_size)


class LitClassifier(L.LightningModule):
    def __init__(self, learning_rate=1e-2):
        super().__init__()
        self.save_hyperparameters()
        self.model = nn.Sequential(nn.Linear(2, 16), nn.ReLU(), nn.Linear(16, 2))

    def forward(self, x):
        return self.model(x)

    def training_step(self, batch, batch_idx):
        x, y = batch
        loss = nn.functional.cross_entropy(self(x), y)
        self.log("train_loss", loss)
        return loss

    def validation_step(self, batch, batch_idx):
        x, y = batch
        self.log("val_loss", nn.functional.cross_entropy(self(x), y))

    def configure_optimizers(self):
        return torch.optim.Adam(self.parameters(), lr=self.hparams.learning_rate)


if __name__ == "__main__":
    L.seed_everything(0)
    checkpoint = ModelCheckpoint(monitor="val_loss", mode="min", save_top_k=1)
    early_stop = EarlyStopping(monitor="val_loss", mode="min", patience=3)
    trainer = L.Trainer(
        max_epochs=50,
        accelerator="cpu",
        precision="bf16-mixed",
        callbacks=[checkpoint, early_stop],
        default_root_dir="lit_runs",
        enable_progress_bar=False,
        enable_model_summary=False,
    )
    trainer.fit(LitClassifier(), datamodule=ToyDataModule())

    best = LitClassifier.load_from_checkpoint(checkpoint.best_model_path)
    print("Stopped before epoch 50:", trainer.current_epoch < 50)
    print("Best checkpoint saved:", checkpoint.best_model_path.endswith(".ckpt"))
    print("Restored learning rate:", best.hparams.learning_rate)
```

```text
Stopped before epoch 50: True
Best checkpoint saved: True
Restored learning rate: 0.01
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team keeps one LightningModule per model family and one DataModule per dataset. Experiments differ only in config values. Every run writes checkpoints and metrics in the same format and moving from one GPU to eight is a change of devices and strategy in the Trainer call.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete real Lightning training script. It replaces the earlier simulated example with the actual library so you can run it after pip install lightning.

```python
import lightning as L
import torch
import torch.nn as nn
from torch.utils.data import DataLoader, TensorDataset


class LitClassifier(L.LightningModule):
    def __init__(self, learning_rate=1e-2):
        super().__init__()
        self.save_hyperparameters()
        self.model = nn.Sequential(nn.Linear(2, 16), nn.ReLU(), nn.Linear(16, 2))
        self.loss_fn = nn.CrossEntropyLoss()

    def forward(self, x):
        return self.model(x)

    def training_step(self, batch, batch_idx):
        x, y = batch
        loss = self.loss_fn(self(x), y)
        self.log("train_loss", loss)
        return loss

    def validation_step(self, batch, batch_idx):
        x, y = batch
        logits = self(x)
        acc = (logits.argmax(dim=1) == y).float().mean()
        self.log("val_loss", self.loss_fn(logits, y))
        self.log("val_acc", acc, prog_bar=True)

    def configure_optimizers(self):
        return torch.optim.Adam(self.parameters(), lr=self.hparams.learning_rate)


def make_loader(n, shuffle):
    x = torch.randn(n, 2)
    y = (x[:, 0] + x[:, 1] > 0).long()
    return DataLoader(TensorDataset(x, y), batch_size=32, shuffle=shuffle)


if __name__ == "__main__":
    L.seed_everything(0)
    train_loader = make_loader(512, shuffle=True)
    val_loader = make_loader(128, shuffle=False)

    model = LitClassifier()
    trainer = L.Trainer(
        max_epochs=10,
        accelerator="auto",
        devices=1,
        logger=False,
        enable_checkpointing=False,
        enable_progress_bar=False,
        enable_model_summary=False,
    )
    trainer.fit(model, train_loader, val_loader)
    print("Validation accuracy above 90 percent:", trainer.callback_metrics["val_acc"].item() > 0.9)
```

```text
Validation accuracy above 90 percent: True
```

### 7.2 Code explanation

- LitClassifier subclasses L.LightningModule so it is still an nn.Module with forward.
- save_hyperparameters stores learning_rate in self.hparams and in every checkpoint.
- training_step returns the loss. The Trainer calls backward optimizer.step and zero_grad for you.
- validation_step runs in eval mode with gradients off and logs val_acc which appears in trainer.callback_metrics.
- configure_optimizers returns the optimizer. It can also return a learning rate scheduler.
- accelerator="auto" picks a GPU Apple MPS device or CPU automatically.

### 7.3 Best coding practices

- Keep model and step logic in the LightningModule and leave loop mechanics to the Trainer.
- Log every metric you care about with self.log so callbacks and loggers can use it.
- Call save_hyperparameters so checkpoints can rebuild the model.
- Use callbacks for checkpointing and early stopping instead of custom code inside the steps.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch Lightning imported as lightning which is the framework covered here.
- Lightning Fabric a lighter tool from the same project that keeps your own loop and only handles devices and precision.
- TorchMetrics for accuracy F1 and other metrics that work correctly across many GPUs.
- PyTorch itself since every LightningModule is a normal nn.Module.

### 8.2 Frameworks

Lightning supports distributed strategies such as DDP FSDP and DeepSpeed through the strategy argument. Hydra or LightningCLI can build Trainer and model settings from config files.

### 8.3 Tools

Built in loggers write to CSV TensorBoard Weights and Biases MLflow and others. The profiler argument of the Trainer gives a quick timing summary of each training stage.

### 8.4 When to use each

Use Lightning when you want a full managed loop with callbacks and multi GPU support for custom models. Use the Hugging Face Trainer for standard Transformers fine tuning. Use Accelerate or Lightning Fabric when you want to keep writing your own loop.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Far less boilerplate and fewer loop bugs such as forgetting eval mode.
- Hardware precision and distributed training change through Trainer arguments only.
- A consistent structure for checkpoints logs and code across projects.

### 9.2 Drawbacks

- You have to learn Lightning's hooks and conventions.
- Unusual training logic such as several optimizers with custom schedules needs manual optimization mode.
- Errors can be harder to trace because the loop runs inside the library.

### 9.3 Trade-offs

Lightning trades some direct control over the loop for cleaner code and tested features. If you need full control but still want device and precision handling Lightning Fabric or Accelerate is the middle ground.

### 9.4 Common mistakes

- Calling loss.backward() or optimizer.step() inside training_step which the Trainer already does.
- Calling .to(device) or .cuda() on tensors inside steps instead of letting the Trainer move batches.
- Not returning the loss from training_step so nothing is trained.
- Monitoring a metric in a callback that is never logged with self.log.

---

## 10. Best Practices

### 10.1 Industry standards

Teams keep one LightningModule per model family use DataModules for data log every metric with self.log and rely on ModelCheckpoint and EarlyStopping instead of custom saving code.

### 10.2 Optimization techniques

Turn on mixed precision with precision="bf16-mixed" or "16-mixed" and scale out with devices and strategy rather than editing model code.

### 10.3 Performance recommendations

Set num_workers on DataLoaders as Lightning's own warnings suggest and use the built in profiler to see whether data loading or the training step is the bottleneck.

---

## 11. Real Company Usage

### 11.1 Lightning AI

Lightning AI maintains PyTorch Lightning Lightning Fabric and TorchMetrics as open source projects and builds its cloud platform around them.

### 11.2 NVIDIA NeMo

NVIDIA's NeMo framework for speech and language models has used PyTorch Lightning as the base of its training loop.

### 11.3 Stable Diffusion

The original latent diffusion and Stable Diffusion training code released by the CompVis group was built on PyTorch Lightning.

### 11.4 Microsoft TorchGeo

Microsoft's open source TorchGeo library for satellite imagery provides ready Lightning trainers and data modules for geospatial tasks.

### 11.5 Intel Anomalib

Intel's open source Anomalib library for visual anomaly detection uses Lightning to train and evaluate its models.

### 11.6 Production architecture

A typical production team keeps model code in LightningModules data code in DataModules and run settings in config files. Training jobs produce checkpoints that are exported to a normal PyTorch format for serving.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Convert a hand written PyTorch training loop to Lightning and compare the two.

### 12.2 Step-by-step implementation

1. Start from a working raw PyTorch loop for a small classifier.
2. Move the model into a LightningModule with training_step validation_step and configure_optimizers.
3. Train it with L.Trainer and confirm validation accuracy matches the raw loop.
4. Add ModelCheckpoint EarlyStopping and precision="bf16-mixed".
5. Reload the best checkpoint with load_from_checkpoint and run a prediction.

### 12.3 Production-ready approach

A production ready approach uses a DataModule config driven Trainer settings logged metrics with callbacks a fixed random seed and exports the best checkpoint for serving.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is doing the Trainer's job inside a step such as calling backward or moving tensors to a device by hand. Another is a callback that monitors val_loss when the code logs it under a different name which raises an error or silently does nothing.

### 13.2 Debugging techniques

Run Trainer(fast_dev_run=True) to push one batch through training and validation and catch errors in seconds. Set overfit_batches=1 to check that the model can memorise a single batch which proves the loss and gradients are wired correctly.

### 13.3 Monitoring

Watch training and validation metrics logged with self.log in TensorBoard or another logger. LearningRateMonitor adds the learning rate to the same charts.

### 13.4 Logging

Use a logger such as CSVLogger or TensorBoardLogger and call save_hyperparameters so each run records its settings and metrics together.

### 13.5 Security

Only load checkpoints you trust because Lightning checkpoints are saved with torch.save and loaded with pickle. Keep the library updated for bug and security fixes.

### 13.6 Cost optimization

Mixed precision early stopping and easy multi GPU scaling all cut GPU hours. Less custom loop code also means fewer failed runs from loop bugs.

---

## 14. Summary

### 14.1 Key takeaways

- PyTorch Lightning splits training code into a LightningModule you write and a Trainer that runs the loop.
- Callbacks add checkpointing early stopping and more without changing the model code.
- Devices precision and distributed strategy are Trainer arguments.

### 14.2 Important points to remember

- Do not call backward step or .to(device) yourself inside steps.
- Log metrics with self.log and save hyperparameters.
- Use fast_dev_run and overfit_batches to debug quickly.

### 14.3 Quick revision

PyTorch Lightning structures a PyTorch training loop into a LightningModule and lets the Trainer handle the loop devices precision checkpoints and logging. Use callbacks and Trainer arguments instead of custom loop code and debug quickly with fast_dev_run.

