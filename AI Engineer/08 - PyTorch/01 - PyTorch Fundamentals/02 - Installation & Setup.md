# Installation & Setup

*AI Engineer › PyTorch › PyTorch Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/installation-setup

The previous lesson introduced what PyTorch is and why it exists. This lesson covers installation and setup getting PyTorch correctly installed and verified on your own machine so you are ready for every hands-on lesson that follows.

![A fresh machine with no deep learning tools installed PyTorch installer setting up the right build for your hardware resulting in machine ready to build and train models](../images/installation-setup/1785931596344-181834778.png)

*This is exactly what PyTorch setup does: taking a fresh machine and getting it ready for real tensor and model work.*

---

## 1. Introduction

### 1.1 What is it?

PyTorch installation and setup is the process of choosing and installing the correct PyTorch build for your operating system and hardware then verifying it works before starting any real development.

### 1.2 Why does it exist?

Installation and setup exists as a distinct step because PyTorch ships different builds for different hardware. There is a CPU-only build and there are CUDA builds for NVIDIA GPUs and ROCm builds for AMD GPUs. On Apple silicon Macs the normal build already supports the Mac GPU through a backend called MPS. Picking the wrong build does not always fail loudly. Often it just runs everything on the CPU and you only notice when training is very slow.

### 1.3 Why should you learn it?

Every later lesson in this PyTorch course runs code. A clean and verified setup means that when something breaks later you know the problem is in your code and not in your environment. Knowing how to read torch.version.cuda and nvidia-smi also saves hours when you move to cloud GPUs in later modules.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Buying the right size and type of tire for your specific car matters more than just buying any tire. Choosing the right PyTorch build for your specific hardware works the same way avoiding problems down the road.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A new team member installed a CPU-only version of PyTorch on a machine with a powerful GPU and their training runs took hours instead of minutes without anyone realizing why. Reinstalling with the correct GPU-enabled build immediately fixed the slowdown.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The introduction to PyTorch covered in the previous lesson explains what the library does conceptually. Installation and setup instead gets it actually running on your machine a necessary first practical step before anything else in this category.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| CUDA | NVIDIA's platform enabling GPU-accelerated computation that PyTorch can use |
| NVIDIA driver | The system software that lets programs talk to an NVIDIA GPU. It must be new enough for the CUDA version your PyTorch build uses |
| MPS | Metal Performance Shaders the backend PyTorch uses to run on Apple silicon GPUs |
| Virtual environment | An isolated Python setup keeping a project's dependencies separate from others |
| Package manager | A tool like pip or uv used to install PyTorch and its dependencies |
| Wheel | A prebuilt Python package file. PyTorch GPU wheels already include the CUDA runtime libraries they need |

### 3.2 Fundamental principles

Manually compiling deep learning libraries is slow and error-prone. PyTorch's official installer instead gives one command matched to your setup.

![Manually compiling deep learning libraries being slow and error-prone compared with PyTorch's official installer giving one command matched to your setup](../images/installation-setup/1785931598206-563682684.png)

*This comparison shows exactly why the official installer matters: it removes a genuinely painful error-prone manual process.*

### 3.3 Important components

- The operating system and hardware check determining which PyTorch build you need.
- The virtual environment keeping your PyTorch installation isolated from other projects.
- The verification step confirming PyTorch imports correctly and detects your GPU if available.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Check whether your machine has an NVIDIA GPU by running nvidia-smi or whether it is an Apple silicon Mac.
> - Create and activate a fresh virtual environment.
> - Copy the install command from the selector on pytorch.org for your operating system and compute platform.
> - Verify the installation by importing PyTorch and checking its version and the available device.
> - Run a tiny tensor calculation on that device as a smoke test.

### 4.2 Internal processing

Behind the scenes pip downloads a wheel that matches your Python version and operating system. A CUDA wheel also pulls in NVIDIA runtime libraries such as cuBLAS and cuDNN as separate pip packages. That is why you do not need to install the full CUDA Toolkit yourself. You only need a recent NVIDIA driver because the driver is the one part pip cannot install.

![Checking whether your machine has a compatible GPU choosing the matching PyTorch build CPU-only or GPU-enabled running the official install command for your system verifying the installation by importing PyTorch and checking its version environment ready for tensors models and training](../images/installation-setup/1785931599774-593911547.png)

*This flow is exactly the practical process behind getting PyTorch installed and verified correctly.*

### 4.3 Data flow

Reasons to use the official installer instead of installing PyTorch manually include automatically matching the build to your GPU and CUDA version avoiding common dependency conflicts and version mismatches and getting you running correctly in minutes not hours.

![Why use the official installer instead of installing PyTorch manually including automatically matching the build to your GPU and CUDA version avoiding common dependency conflicts and version mismatches and getting you running correctly in minutes not hours](../images/installation-setup/1785931601481-293008597.png)

*Recognizing these benefits together is exactly what a developer needs to see why the official installer is worth using over a manual approach.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A developer needing a working PyTorch environment has the correct build chosen based on operating system and GPU availability. PyTorch installs into a Python environment virtual or conda resulting in a verified working setup ready for the rest of the course.

![Developer needing a working PyTorch environment correct build chosen based on operating system and GPU availability PyTorch installed into a Python environment virtual or conda verified working setup ready for the rest of the course](../images/installation-setup/1785931603067-276200841.png)

*This end-to-end view is exactly how installation and setup fits into starting real PyTorch development.*

### 5.2 Component interaction

- The next lesson covers tensors the core data structure every PyTorch operation is built on.
- This builds directly on the introduction to PyTorch covered in the previous lesson.
- It also connects to GPU (CUDA) basics covered later in this module that assumes a correctly installed GPU-enabled setup.

### 5.3 Scalability considerations

A local setup works fine for learning and small experiments while production training typically moves to a cloud-based GPU environment with the same installation principles applied at scale.

### 5.4 Where it fits in production

Production teams standardize their PyTorch installation using containerized environments ensuring every training or serving machine has a consistent verified setup.

---

## 6. Examples

### 6.1 Beginner example

Create a fresh virtual environment and install PyTorch into it. On macOS and Windows the default pip install gives you the right build for most laptops. On Linux without a GPU the extra index URL below avoids downloading several gigabytes of CUDA libraries you cannot use.

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
pip install torch torchvision
python -c "import torch; print(torch.__version__)"

pip install torch torchvision --index-url https://download.pytorch.org/whl/cpu
```

On Windows activate the environment with .venv\Scripts\activate instead of the source line. Use the last line only on a Linux machine without an NVIDIA GPU.

### 6.2 Intermediate example

On a Linux or Windows machine with an NVIDIA GPU first confirm the driver works with nvidia-smi. The CUDA Version shown in its top right corner is the highest CUDA version your driver supports. Then install a PyTorch build whose CUDA version is equal or lower and check that PyTorch can see the GPU.

```bash
nvidia-smi
pip install torch torchvision --index-url https://download.pytorch.org/whl/cu128
python -c "import torch; print(torch.cuda.is_available(), torch.version.cuda, torch.cuda.get_device_name(0))"
```

Here cu128 means a build for CUDA 12.8. Treat it as an example and copy the exact tag the pytorch.org selector shows for the current release. If the last command prints False then the driver is too old or a CPU-only build was installed.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A machine learning team builds a Docker image on top of an official PyTorch or NVIDIA NGC base image. The image pins exact versions of torch and every other library. Every developer laptop CI job and training server runs this same image so a model that trains on one machine trains the same way on the others.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a verification script you can keep in every project. It reports the versions and the best available device and then runs a tiny matrix multiplication on that device as a smoke test.

```python
import platform
import torch


def pick_device():
    if torch.cuda.is_available():
        return torch.device("cuda")
    if torch.backends.mps.is_available():
        return torch.device("mps")
    return torch.device("cpu")


def check_installation():
    device = pick_device()
    info = {
        "python": platform.python_version(),
        "torch": torch.__version__,
        "built_with_cuda": torch.version.cuda,
        "cuda_available": torch.cuda.is_available(),
        "mps_available": torch.backends.mps.is_available(),
        "device": str(device),
    }
    if info["cuda_available"]:
        info["gpu_name"] = torch.cuda.get_device_name(0)
    a = torch.ones(2, 2, device=device)
    info["smoke_test"] = (a @ a).sum().item()
    return info


if __name__ == "__main__":
    for key, value in check_installation().items():
        print(f"{key}: {value}")
```

Example output on an Apple silicon Mac. On a Linux machine with an NVIDIA GPU built_with_cuda shows a version such as 12.8 and device shows cuda. Your version numbers will differ.

```text
python: 3.12.15
torch: 2.15.0
built_with_cuda: None
cuda_available: False
mps_available: True
device: mps
smoke_test: 8.0
```

### 7.2 Code explanation

- torch.__version__ confirms exactly which PyTorch version is installed.
- torch.version.cuda is the CUDA version the build was compiled for. It is None for CPU-only and Mac builds which is a quick way to spot a wrong build.
- torch.cuda.is_available checks whether PyTorch can actually see and use an NVIDIA GPU and torch.backends.mps.is_available does the same for an Apple silicon GPU.
- The smoke test multiplies two 2 by 2 matrices of ones on the chosen device. The sum is 8.0 so a correct number proves the device really computes.

### 7.3 Best coding practices

- Always install PyTorch inside a dedicated virtual or conda environment avoiding conflicts with other projects.
- Run a verification check immediately after installation before writing any real training code.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pip with a virtual environment which is the officially supported way to install PyTorch.
- uv a fast drop-in replacement for pip and venv that many teams now use.
- conda for managing environments. PyTorch stopped publishing new releases on its own conda channel after version 2.5 so inside conda you usually install PyTorch with pip.
- NVIDIA driver which must be installed at the system level for GPU builds. The full CUDA Toolkit is only needed if you compile custom CUDA extensions.

### 8.2 Frameworks

Docker packages a verified PyTorch installation so a whole team uses the same environment. Official images include pytorch/pytorch on Docker Hub and nvcr.io/nvidia/pytorch from NVIDIA NGC. GPU containers also need the NVIDIA Container Toolkit on the host.

### 8.3 Tools

Google Colab and Kaggle notebooks come with PyTorch preinstalled and offer free GPU time with limits. They are handy when your laptop has no GPU.

### 8.4 When to use each

Use a local CPU or GPU installation for learning and small experiments and a cloud or containerized setup when training needs to scale or be shared across a team.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- The official installer automatically matches the build to your specific GPU and CUDA version.
- It avoids common dependency conflicts that a manual installation process would risk.

### 9.2 Drawbacks

- GPU setup can still be tricky if drivers or CUDA versions are outdated or mismatched.
- Different projects needing different PyTorch versions require careful environment management.

### 9.3 Trade-offs

A local installation trades some setup simplicity for full control while a cloud or containerized setup trades some control for consistency and ease of scaling.

### 9.4 Common mistakes

- Installing a CPU-only build on a machine that actually has a usable GPU causing training to run far slower than expected.
- Skipping the verification step only discovering an installation problem much later during actual training.
- Installing into the system Python with sudo pip which can break operating system tools.
- Installing the full CUDA Toolkit and assuming PyTorch uses it. pip wheels bring their own CUDA runtime so the toolkit version is not what matters.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses isolated virtual environments and verifies every new installation immediately with a simple check script.

### 10.2 Optimization techniques

Install the newest PyTorch build whose CUDA version your driver supports. Newer builds usually include faster kernels for recent GPUs. Update the driver first if it is too old rather than picking an old PyTorch.

### 10.3 Performance recommendations

Pin exact versions in a requirements file or lock file such as torch==2.x.y once a project works. An unpinned install can silently pick up a new major release months later and change behaviour.

---

## 11. Real Company Usage

### 11.1 Meta

PyTorch was created at Meta AI and since 2022 it is governed by the PyTorch Foundation under the Linux Foundation. The official install selector on pytorch.org is maintained by this project.

### 11.2 NVIDIA

NVIDIA publishes a PyTorch container on its NGC catalog that is rebuilt regularly with matching CUDA cuDNN and driver-tested libraries. Many GPU teams use it as their base image.

### 11.3 Amazon Web Services

AWS publishes Deep Learning Containers and Deep Learning AMIs with PyTorch preinstalled and tested for EC2 and SageMaker.

### 11.4 Microsoft Azure

Azure Machine Learning offers curated environments with PyTorch already installed so training jobs do not start from a bare machine.

### 11.5 Google

Google Cloud offers Deep Learning VM images and prebuilt PyTorch containers on Vertex AI. Google Colab notebooks also ship with PyTorch installed.

### 11.6 Kaggle

Kaggle notebooks run inside a public Docker image that includes PyTorch. Competitors can reproduce each other's notebooks because everyone shares the same environment.

### 11.7 Production architecture

A typical production architecture builds a container image with a verified PyTorch installation deployed identically across every training and serving machine.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Install PyTorch on your own machine and build a small script verifying the installation.

### 12.2 Step-by-step implementation

1. Create a fresh virtual environment for this course's work.
2. Install PyTorch using the official installer matched to your hardware.
3. Write a script checking the installed version and whether a GPU is available.
4. Run the script and confirm the output matches your expected setup.

### 12.3 Production-ready approach

A production-ready approach uses an isolated environment verifies the installation immediately and documents the exact setup for reproducibility across a team.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an installed PyTorch build that does not match the machine's actual CUDA version causing GPU detection to silently fail.

### 13.2 Debugging techniques

When PyTorch does not detect a GPU run nvidia-smi first. If it fails the driver is the problem. If it works compare its CUDA Version with torch.version.cuda. A None value means a CPU-only build was installed and a higher build CUDA version than the driver supports means you need a newer driver or an older build.

### 13.3 Monitoring

Monitor which PyTorch version is installed across a team's machines watching for a mismatch that could cause inconsistent training behavior.

### 13.4 Logging

Log the PyTorch version and hardware details at the start of every training run supporting debugging of environment-related issues.

### 13.5 Security

Install PyTorch only from PyPI or download.pytorch.org. In December 2022 a malicious PyPI package named torchtriton reached some users of PyTorch nightly builds through dependency confusion. Copy commands from pytorch.org and avoid unofficial mirrors and look-alike package names.

### 13.6 Cost optimization

Verifying a correct GPU-enabled installation early avoids the wasted cost of running slow CPU-only training by mistake.

---

## 14. Summary

### 14.1 Key takeaways

- PyTorch installation involves choosing the correct build for your operating system and hardware.
- Verifying the installation immediately catches problems before they waste time during real training.
- A containerized setup keeps installations consistent across a team or production environment.

### 14.2 Important points to remember

- Use an isolated virtual or conda environment for your PyTorch installation.
- Always verify the installation including GPU detection before writing training code.
- The next lesson covers tensors the core data structure every PyTorch operation is built on.

### 14.3 Quick revision

PyTorch installation and setup means choosing the correct build for your hardware installing it in an isolated environment and verifying it works before starting real development. The next lesson covers tensors the core data structure every PyTorch operation is built on.

