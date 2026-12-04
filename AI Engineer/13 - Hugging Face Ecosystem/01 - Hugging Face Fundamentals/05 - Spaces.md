# Spaces

*AI Engineer › Hugging Face Ecosystem › Hugging Face Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/spaces

The previous lesson covered datasets ready-made data collections. This final lesson of the Hugging Face Fundamentals module covers Spaces hosting an interactive demo of a model directly on the Hub letting anyone try it live in a browser.

![A working model sitting only in a developer's code Hugging Face Spaces hosting it as a live shareable demo resulting in anyone able to try the model directly in a browser](../images/spaces/1785937941114-44792365.png)

*This is exactly what Spaces does: taking a working model and giving it a live public home anyone can try no setup required.*

---

## 1. Introduction

### 1.1 What is it?

A Space is a Git repository on the Hugging Face Hub that holds a small app instead of model weights. When you push to it Hugging Face builds the app and runs it on its own servers. Anyone you share the link with can then use the model in a browser without installing Python or downloading anything. Most Spaces use the Gradio SDK. Streamlit apps and any custom web server run as Docker Spaces and plain HTML pages run as static Spaces.

### 1.2 Why does it exist?

A model that only runs on a developer's laptop is invisible to everyone else. Asking a product manager or a client to install Python and download weights just to test a model rarely works. Spaces solve this by giving every demo a public or private URL backed by free or paid hardware that Hugging Face manages.

### 1.3 Why should you learn it?

This closes the Hugging Face Fundamentals module. You have already met the Hub and model and dataset repositories. Spaces are the third repository type and the way you will show your own fine tuned models to others later in this course.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A shop with a storefront window display letting passersby see and try a product directly reaches far more people than one hidden in a back room. Hugging Face Spaces gives a model that same public try-it-yourself storefront.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A data scientist wanted feedback on a new model from non-technical colleagues but the only way to try it required running Python code locally something most colleagues could not do. Hosting the same model as a Hugging Face Space let anyone click a link and try it directly gathering real feedback the same day.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Models and datasets both covered earlier in this module are the raw building blocks. Spaces is what turns a working model into something a genuinely non-technical audience can try directly useful for demos feedback and community sharing.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Space | A Hub repository of type space that holds an app and is built and run by Hugging Face |
| SDK | How the Space is run: gradio or docker or static. It is set in the README metadata |
| Gradio | A Python library that turns a function into a web interface with inputs and outputs |
| README.md metadata | The YAML block at the top of README.md that sets sdk and app_file and other options |
| requirements.txt | The Python packages Hugging Face installs before starting the app |
| Hardware tier | The machine a Space runs on. CPU basic (2 vCPU and 16 GB RAM) is free and GPU tiers are paid per hour |
| ZeroGPU | Shared GPUs that a Gradio Space borrows only while a function marked with @spaces.GPU runs |
| Secrets | Private values such as API keys set in the Space settings and read as environment variables |
| Sleep | A free Space is paused after about 48 hours without visitors and restarts on the next visit |

### 3.2 Fundamental principles

A Space is just a repository plus a build step. The repository holds app.py and requirements.txt and a README.md whose YAML header says which SDK to use. Every push triggers a fresh build. The running app is reached at huggingface.co/spaces/owner/name and can be public or private like any other repository.

![A demo running only locally being visible only to the developer compared with Hugging Face Spaces being hosted publicly letting anyone with the link try it](../images/spaces/1785937943061-120682343.png)

*This comparison shows exactly what Spaces adds: genuine public accessibility instead of a demo trapped on one developer's machine.*

### 3.3 Important components

- The Space repository holding app.py and requirements.txt and README.md.
- The README metadata that sets sdk (gradio or docker or static) and app_file and optional fields such as title and emoji.
- The app itself which is usually a Gradio Interface or Blocks app wrapping a model call.
- The hardware tier and sleep time chosen in the Space settings.
- Secrets and variables that the app reads with os.environ at run time.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Build a small demo app using Gradio or Streamlit.
> - Push that app to a Hugging Face Space repository.
> - Hugging Face automatically builds and hosts the app live.
> - Anyone with the link tries the model directly in a browser.

### 4.2 Internal processing

When you push a commit Hugging Face reads the README metadata to pick the SDK. For a Gradio Space it builds a container image and installs requirements.txt then starts app_file. The build log and the run log are both visible in the Logs tab. If the build fails the old version keeps running and the Space shows a build error. Once the app starts the Space status changes to Running and visitors are routed to it.

![Building a small demo app using Gradio or Streamlit pushing that app to a Hugging Face Space repository Hugging Face automatically building and hosting the app live anyone with the link tries the model directly in a browser](../images/spaces/1785937944737-218954704.png)

*This flow is exactly the practical process behind turning a working model into a publicly shareable Space.*

### 4.3 Data flow

Each request from a visitor goes from the browser to the Gradio server inside the Space. Gradio calls your Python function with the input value and sends the return value back to the page. Requests are queued by default so one slow model call does not crash the app when several people use it at once. The model weights are downloaded from the Hub when the app starts and stay in memory until the Space sleeps or restarts.

![Why use Spaces instead of sharing code alone including letting a non-technical person try a model without any setup at all being hosted publicly free for most small community demos and providing immediate honest feedback on a model's real behavior](../images/spaces/1785937946448-315945561.png)

*Recognizing these benefits together is exactly what a developer needs to see why Spaces is such a valuable low-friction way to share real working AI.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A typical Space has three parts. A Hub model repository holds the weights. The Space repository holds app.py and requirements.txt. The running container loads the weights once at start up and serves the Gradio page. Keeping weights in a separate model repository means you can update the model without touching the app code and reuse the same weights in production serving.

![A team needing to share a working model demo broadly demo app built with Gradio or Streamlit and pushed to a Space Hugging Face hosting and running that app live automatically stakeholders try the model directly no setup or installation needed](../images/spaces/1785937948313-485683928.png)

*This end-to-end view is exactly how Spaces fits into a real project needing to share a working model broadly.*

### 5.2 Component interaction

- The previous lesson covered dataset repositories and this lesson adds the third repository type which is the Space.
- The next module covers Transformers starting with the Pipeline API which is the call most Gradio demos wrap.
- Gradio was introduced in the Data Visualization category and is the same library used to build a Space's interface.

### 5.3 Scalability considerations

A free CPU basic Space is fine for small text models. Image generation or large language models need a GPU tier or ZeroGPU. Gradio's queue handles a few concurrent users. A Space is a single container though so heavy traffic needs a proper inference endpoint instead.

### 5.4 Where it fits in production

Teams use Spaces for demos and stakeholder review and leaderboards and internal tools. Production apps with strict uptime or latency targets usually move to Inference Endpoints or their own servers. The Inference API and Endpoints lessons later in this course cover that path.

---

## 6. Examples

### 6.1 Beginner example

Before you push anything test the model function on its own. This is the exact function the Gradio app will call. The output below is from a real run.

```python
from transformers import pipeline

classifier = pipeline(
    "text-classification",
    model="distilbert/distilbert-base-uncased-finetuned-sst-2-english",
)

def predict_sentiment(text):
    result = classifier(text)[0]
    return f"{result['label']} (confidence: {result['score']:.2f})"

for review in ["The delivery was quick and the food was hot.", "The app crashed twice while I was paying."]:
    print(review, "->", predict_sentiment(review))
```

```text
The delivery was quick and the food was hot. -> POSITIVE (confidence: 1.00)
The app crashed twice while I was paying. -> NEGATIVE (confidence: 1.00)
```

### 6.2 Intermediate example

Create the Space and upload the folder from Python with huggingface_hub. You need to be logged in with hf auth login or have HF_TOKEN set. The folder review-sentiment holds app.py and requirements.txt and README.md. The Space is created private here so only you can see it until you are ready to share.

```python
from huggingface_hub import HfApi

api = HfApi()
repo_id = "your-username/review-sentiment"

api.create_repo(
    repo_id=repo_id,
    repo_type="space",
    space_sdk="gradio",
    private=True,
    exist_ok=True,
)
api.upload_folder(repo_id=repo_id, repo_type="space", folder_path="review-sentiment")
print(api.get_space_runtime(repo_id).stage)
```

The first print usually shows BUILDING. After a minute or two get_space_runtime returns RUNNING. To move the Space to a GPU later call api.request_space_hardware(repo_id, "t4-small") which needs a payment method on the account.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Model leaderboards are some of the most visited Spaces. The Open LLM Leaderboard and the MTEB embedding leaderboard both ran as Docker Spaces. Model releases such as Whisper and FLUX also shipped with official Spaces so people could try them in a browser on the day of release.

---

## 7. Code Implementation

### 7.1 Complete implementation

A Gradio Space needs three files. The first is app.py below. It pins the model ID so the Space does not silently pick a default model and it adds example inputs so visitors can try it with one click.

```python
import gradio as gr
from transformers import pipeline

classifier = pipeline(
    "text-classification",
    model="distilbert/distilbert-base-uncased-finetuned-sst-2-english",
)

def predict_sentiment(text):
    result = classifier(text)[0]
    return f"{result['label']} (confidence: {result['score']:.2f})"

demo = gr.Interface(
    fn=predict_sentiment,
    inputs=gr.Textbox(label="Enter a review"),
    outputs=gr.Textbox(label="Sentiment"),
    title="Review Sentiment",
    examples=["The delivery was quick and the food was hot.", "The app crashed twice while I was paying."],
)

if __name__ == "__main__":
    demo.launch()
```

- pipeline loads a sentiment model from the Hub once when the app starts. Pinning the model name keeps the demo stable.
- gr.Interface wraps predict_sentiment in a page with a text box for input and a text box for output. examples shows clickable sample inputs.
- demo.launch() starts the web server. On a Space it is called for you when app.py runs and locally it opens at http://127.0.0.1:7860.
- launch() blocks the script while the server runs so put any setup code before it.

The second file is requirements.txt with the packages the app needs. Gradio itself is installed by the Space because the SDK is gradio.

```text
transformers
torch
```

The third file is README.md. Its YAML header tells Hugging Face how to run the Space.

```markdown
---
title: Review Sentiment
emoji: 🛒
sdk: gradio
app_file: app.py
pinned: false
---

Sentiment demo for short customer reviews.
```

- The pipeline loads a pre-trained sentiment model exactly as covered in the introduction lesson.
- gr.Interface wraps that model in a simple ready-made web interface with a text input and output.
- This exact file typically saved as app.py is what a Space repository runs to serve the live demo.

### 7.3 Best coding practices

- Pin the model ID and package versions so a rebuild does not change behaviour.
- Load the model once at module level and not inside the prediction function.
- Add examples so visitors see what kind of input works.
- Read API keys from environment variables set as Space secrets and never commit them to the repository.
- Choose a hardware tier matched to the model and use the free tier whenever it is enough.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Gradio is the most common library for a Space's interface. gr.Interface suits one function and gr.Blocks suits custom layouts.
- huggingface_hub creates Spaces and uploads files and reads build status from Python.
- Streamlit and FastAPI apps run as Docker Spaces with your own Dockerfile.
- The spaces package provides the @spaces.GPU decorator used with ZeroGPU hardware.

### 8.2 Frameworks

The Hub hosts and builds every Space. The SDK chosen in the README decides whether Hugging Face runs a Gradio app or builds your Dockerfile or simply serves static HTML.

### 8.3 Tools

Git works on a Space exactly as on a model or dataset repository. You can clone it and commit and push. The Duplicate this Space button copies someone else's Space into your account which is the quickest way to start from a working example.

### 8.4 When to use each

Use a Gradio Space for model demos and feedback. Use a Docker Space when you need Streamlit or a custom server. Use a static Space for a plain HTML page. Use Inference Endpoints or your own servers for real production traffic.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A non-technical person can try a model with just a link.
- Small demos run free on CPU basic hardware.
- Every Space is a Git repository so changes are versioned and easy to roll back.
- Secrets and private Spaces let teams share internal demos safely.

### 9.2 Drawbacks

- Free CPU hardware is too slow for large models and paid GPUs cost money every hour they run.
- Free Spaces sleep after about 48 hours without visitors so the next visitor waits for a restart.
- A Space is a single container and is not built for high traffic production serving.

### 9.3 Trade-offs

Spaces trade production grade scaling and uptime for very fast sharing. You get a working public URL in minutes but you do not get autoscaling or service level guarantees.

### 9.4 Common mistakes

- Not pinning a model so the default model changes and the demo behaves differently after a rebuild.
- Forgetting a package in requirements.txt so the build fails.
- Hard coding an API key in app.py which anyone can read in a public Space.
- Using a Space as the only production server for a high traffic app.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to ship a Space alongside a model release or paper so people can try the model immediately. Teams also use private Spaces for internal review before a model goes to production.

### 10.2 Optimization techniques

Load the model once at start up. Keep inputs small and set sensible limits such as maximum text length. Move to a GPU tier or ZeroGPU only when CPU latency is too high.

### 10.3 Performance recommendations

Try the Space with short and long and empty inputs before sharing the link. Check the Logs tab for warnings during start up.

---

## 11. Real Company Usage

### 11.1 Hugging Face

The Open LLM Leaderboard that ranked open language models for several years ran as a Space. It is one of the best known examples of a Space used as a public tool rather than a simple demo.

### 11.2 MTEB

The MTEB leaderboard which compares text embedding models is hosted as the Space mteb/leaderboard. Teams use it to pick embedding models for search and RAG.

### 11.3 LMArena

LMArena publishes its leaderboard of chat models built from human votes as a Space on the Hub.

### 11.4 OpenAI

When OpenAI released the Whisper speech recognition model an official Whisper demo Space let people transcribe audio in the browser.

### 11.5 Black Forest Labs

Black Forest Labs published Spaces for its FLUX image generation models so people could test prompts without setting up a GPU.

### 11.6 Gradio

The Gradio team keeps many small example Spaces such as gradio/hello_world which are a good starting point to duplicate.

### 11.7 Production architecture

A typical setup keeps weights in a model repository and a demo in a Space that loads them. Once the model is proven the same weights move to Inference Endpoints or a team's own serving stack. The Space stays as the public demo.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build and publish a review sentiment Space that anyone on your team can try from a link.

### 12.2 Step-by-step implementation

1. Write and test predict_sentiment locally with a pinned model.
2. Wrap it in a Gradio Interface with examples and run python app.py to try it at http://127.0.0.1:7860.
3. Create requirements.txt and README.md with sdk: gradio.
4. Create a private Space with huggingface_hub and upload the folder.
5. Watch the Logs tab until the Space shows Running then share the link with a friend and collect feedback.

### 12.3 Production-ready approach

A production ready Space pins its model and package versions and keeps secrets out of the code. It has example inputs and input limits. It is treated as a demo layer while real traffic goes to a proper serving system.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a Space stuck in Build error because a package is missing from requirements.txt or a version conflicts with the Gradio version the Space installs. Another is Runtime error from running out of memory when a model is too big for CPU basic.

### 13.2 Debugging techniques

Open the Logs tab and read the Build and Container logs. You can also call api.get_space_runtime(repo_id) to read the stage from Python. Reproduce the problem locally with the same requirements.txt before pushing a fix.

### 13.3 Monitoring

Watch the Space status and the Logs tab after each push. On paid hardware check usage regularly because a GPU Space costs money for every hour it is awake. Set a sleep time so an idle paid Space pauses itself.

### 13.4 Logging

Print useful messages from app.py such as model load time and errors. Anything printed appears in the container logs.

### 13.5 Security

Never put tokens or passwords in app.py or README.md. Add them as secrets in the Space settings and read them with os.environ. Remember that a public Space shows all its files to anyone.

### 13.6 Cost optimization

Use the free CPU tier when it is enough. Try ZeroGPU for occasional GPU use. Set a short sleep time on paid hardware so you do not pay for idle hours.

---

## 14. Summary

### 14.1 Key takeaways

- A Space is a Hub repository that Hugging Face builds and runs as a web app.
- Gradio Spaces need app.py and requirements.txt and a README.md with sdk: gradio.
- Free CPU basic hardware suits small models and GPU tiers or ZeroGPU suit heavy ones.
- Spaces suit demos and leaderboards and internal tools rather than high traffic production.

### 14.2 Important points to remember

- Pin the model ID and package versions.
- Keep secrets in Space settings and never in code.
- The next module covers Transformers starting with the Pipeline API.

### 14.3 Quick revision

A Space is a Git repository on the Hub that Hugging Face builds and runs as a web app. Push app.py and requirements.txt and a README with sdk: gradio and anyone with the link can try your model. The next module covers Transformers starting with the Pipeline API.

