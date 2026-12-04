# Dataset Formatting

*AI Engineer › Fine-Tuning › Dataset Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/dataset-formatting

The previous lesson covered dataset cleaning: removing noise from what was collected. This lesson covers dataset formatting. It shapes clean data into the exact structure a fine tuning trainer or API expects.

![Clean but loosely structured data shaped into a consistent expected structure ready for the training pipeline](../images/dataset-formatting/1785847109803-774130554.png)

*This is exactly what dataset formatting does: it takes clean data and gives it the consistent shape a training pipeline actually needs.*

---

## 1. Introduction

### 1.1 What is it?

Dataset formatting is the process of converting every clean example into one fixed schema that your training tool understands. For LLM fine tuning the two most common schemas are a chat format with a list of messages that each have a role and content and a prompt completion format with one input string and one output string. Formatting also includes checking that every example really matches that schema.

### 1.2 Why does it exist?

Data arrives from many sources with different field names such as question and answer in one file and prompt and response in another. A trainer cannot guess which field is the input. If the schema is wrong the run either crashes or worse trains on the wrong text without any error.

### 1.3 Why should you learn it?

Formatting decides exactly which tokens the model learns to produce. Putting the answer in the wrong role or forgetting the system message changes what the model learns. Getting this right is cheap. Getting it wrong can waste a whole GPU run.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A form that accepts information in a specific consistent layout is far easier to process than a pile of notes written in random formats. Dataset formatting gives training data this same kind of consistent processable layout.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Clean data in inconsistent formats can still break a training pipeline expecting one specific structure dataset formatting solves this by reshaping every example into that exact expected structure.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Dataset cleaning covered in the previous lesson removes bad content formatting is the separate step that makes sure the remaining good content is actually structured correctly.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Target format | The structure the trainer expects such as chat messages or prompt and completion |
| Schema | The required fields and their types for every example |
| Chat format | A messages list where each item has a role (system user or assistant) and content |
| Prompt completion format | One prompt string and one completion string per example |
| Reshaping | Mapping source fields such as question and answer onto the target schema |
| Validation | Checking every formatted example against the schema before training |
| JSONL | A file with one JSON object per line. Most fine tuning tools read it |

### 3.2 Fundamental principles

Inconsistent formats make a training pipeline fail or silently learn the wrong thing. One fixed schema plus automatic validation lets every later step trust the data. Pick the format your training tool documents and convert everything to it in one place.

![Inconsistent formats making a training pipeline struggle compared with a consistent format working smoothly](../images/dataset-formatting/1785847111822-970615407.png)

*This comparison is exactly why formatting matters: even perfectly clean data can break a pipeline if it does not follow the expected structure.*

### 3.3 Important components

- The target format: chosen from your trainer's documentation such as the OpenAI chat format or the TRL conversational format.
- A schema class: for example a Pydantic model that defines the fields roles and rules.
- Reshaping functions: map each source's field names into the target format.
- A validator: rejects examples that break the schema and records why.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Read the documentation of your training tool and pick its expected format.
> - Write the schema as code with required fields and allowed roles.
> - Write one mapping function that turns every source shape into that schema.
> - Validate every formatted example and set aside the ones that fail.
> - Write the valid examples to a JSONL file with one example per line.

### 4.2 Internal processing

Every clean example passes through the same mapping function. The validator then checks it. Only examples that pass are written to the final file so the trainer never sees a broken row.

![Clean examples with a target format defined every example reshaped to match it producing a uniformly formatted dataset](../images/dataset-formatting/1785847113577-648210598.png)

*This flow is exactly the standard dataset formatting pattern ensuring consistency across every single example.*

### 4.3 Data flow

Common target formats are prompt completion pairs chat message lists and structured JSON records for tasks such as classification or extraction. The chat format is the default for instruction tuned chat models today.

![Common target formats including prompt completion pairs chat message lists and structured JSON records](../images/dataset-formatting/1785847115108-310115823.png)

*These are exactly the kinds of formats a real fine-tuning project typically needs to shape its data into.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A cleaned dataset goes through mapping then validation and is written as JSONL. The trainer later applies the model's chat template and tokenizes it.

![A cleaned dataset going through formatting with a consistent schema applied producing a dataset ready for tokenization](../images/dataset-formatting/1785847116693-879625564.png)

*This end-to-end view is exactly how dataset formatting fits within the broader dataset fundamentals covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers dataset annotation which adds the labels and ideal answers the model learns from.
- This step follows dataset cleaning from the previous lesson.
- The Dataset Preparation for LLMs module later in this course goes deeper into chat templates the JSONL format and the tokenization pipeline.

### 5.3 Scalability considerations

Formatting is a simple per example function so it scales well. For large datasets run it with the Hugging Face datasets map method and write the result with to_json("file.jsonl", lines=True).

### 5.4 Where it fits in production

Production pipelines keep the mapping and schema as versioned code. The same code formats training data and evaluation data so both always match.

---

## 6. Examples

### 6.1 Beginner example

Turning a question and answer pair into a chat example with a system message a user message and an assistant message.

### 6.2 Intermediate example

Merging two sources that use different field names (question and answer versus prompt and response) into one chat format and rejecting rows whose answer is blank.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> OpenAI's fine tuning API expects a JSONL file where every line is an object with a messages list. If even one line is missing the assistant message the upload is rejected during file validation. Running your own validator first avoids that round trip.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a formatter that maps two source shapes into the chat format validates each row with Pydantic and can also produce prompt completion pairs.

```python
import json
from typing import Literal
from pydantic import BaseModel, ValidationError, field_validator

SYSTEM = "You are a helpful support assistant for an Indian online store."

class Message(BaseModel):
    role: Literal["system", "user", "assistant"]
    content: str

    @field_validator("content")
    @classmethod
    def not_blank(cls, v):
        if not v.strip():
            raise ValueError("content is blank")
        return v

class ChatExample(BaseModel):
    messages: list[Message]

    @field_validator("messages")
    @classmethod
    def ends_with_assistant(cls, v):
        if v[-1].role != "assistant":
            raise ValueError("last message must be from the assistant")
        return v

def to_chat(example):
    if "question" in example:
        user, reply = example["question"], example["answer"]
    else:
        user, reply = example["prompt"], example["response"]
    return {"messages": [
        {"role": "system", "content": SYSTEM},
        {"role": "user", "content": user},
        {"role": "assistant", "content": reply},
    ]}

def to_prompt_completion(example):
    chat = to_chat(example)["messages"]
    return {"prompt": chat[1]["content"], "completion": chat[2]["content"]}

if __name__ == "__main__":
    cleaned = [
        {"question": "What is your refund policy?", "answer": "Refunds are allowed within 30 days."},
        {"prompt": "Can I pay with UPI?", "response": "Yes. UPI is available at checkout."},
        {"prompt": "Where is my order?", "response": "   "},
    ]
    good, bad = [], []
    for i, ex in enumerate(cleaned):
        row = to_chat(ex)
        try:
            ChatExample.model_validate(row)
            good.append(row)
        except ValidationError as e:
            bad.append((i, e.errors()[0]["msg"]))
    print(f"Valid: {len(good)}  Invalid: {len(bad)}")
    for i, msg in bad:
        print(f"Example {i} rejected: {msg}")
    print(json.dumps(good[0]))
    print(json.dumps(to_prompt_completion(cleaned[1])))

```

### 7.2 Code explanation

- Message and ChatExample define the schema: allowed roles non blank content and an assistant message at the end.
- to_chat maps both source shapes into one messages list with a fixed system prompt.
- to_prompt_completion shows the same example in the simpler prompt completion format.
- model_validate checks each row and the third example fails because its answer is only spaces.
- The printed JSON lines are exactly what you would write to a JSONL training file.

### 7.3 Best coding practices

- Define the target format from your trainer's documentation before writing any mapping code.
- Keep one mapping function per source shape and one schema for the output.
- Validate every row and save rejected rows with their reason.
- Use the same formatting code for training and evaluation data.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Pydantic: schema classes with clear validation errors.
- Hugging Face datasets: map over large datasets and export to JSONL.
- pandas: rename columns and reshape small tabular datasets.
- jsonschema: validate JSON files against a JSON Schema definition.

### 8.2 Frameworks

Fine tuning frameworks each document an expected format. TRL's SFTTrainer accepts conversational messages or prompt and completion columns. Axolotl and LLaMA-Factory use YAML configs to name the dataset type and field mapping.

### 8.3 Tools

OpenAI's file upload checks format before training starts. Locally a small script that loads every line and validates it does the same job for any trainer.

### 8.4 When to use each

Use the chat format for chat models and multi turn data. Use prompt completion for single turn tasks or base models. Use structured JSON outputs inside the assistant message when the task is extraction or classification.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A trainer can read every example reliably.
- Validation catches structural problems before an expensive training run.
- One format makes it easy to mix data from many sources.

### 9.2 Drawbacks

- Formatting needs care to match each tool's exact expected fields.
- A mapping bug can silently put the answer in the wrong field across the whole dataset.

### 9.3 Trade-offs

Dataset formatting trades a little upfront work for a training run that reads every example correctly.

### 9.4 Common mistakes

- Not validating formatted output so a broken row reaches training.
- Putting the expected answer in the user message instead of the assistant message.
- Changing the format midway without reformatting older data.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice is to keep data in JSONL using the chat messages format and to validate every row before training.

### 10.2 Optimization techniques

Automate formatting so new data can be reformatted with one command.

### 10.3 Performance recommendations

Print and read a few formatted rows before every training run. Most format bugs are obvious once you look.

---

## 11. Real Company Usage

### 11.1 Google

Google's Vertex AI supervised tuning for Gemini models expects JSONL with a contents list of user and model turns.

### 11.2 OpenAI

OpenAI's chat fine tuning expects JSONL where each line has a messages list of system user and assistant messages.

### 11.3 Meta

Meta's Llama models use a specific chat template with special header tokens. Hugging Face tokenizers apply it for you through apply_chat_template.

### 11.4 Hugging Face

Hugging Face TRL's SFTTrainer reads datasets in conversational messages or prompt and completion form and applies the model's chat template automatically.

### 11.5 Amazon

Amazon Bedrock model customisation expects JSONL training files stored in S3 in the format documented for each base model.

### 11.6 Microsoft

Azure OpenAI fine tuning uses the same chat messages JSONL format as OpenAI and validates the file on upload.

### 11.7 Production architecture

A typical production pipeline maps all sources into one chat schema validates each row and writes versioned JSONL files for training and evaluation.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a formatter that converts two differently shaped sources into validated chat JSONL.

### 12.2 Step-by-step implementation

1. Define a Pydantic schema for chat messages.
2. Write a mapping function for each source shape.
3. Validate each row and collect rejected rows with reasons.
4. Write valid rows to train.jsonl and open it to read a few lines.

### 12.3 Production-ready approach

A production version runs in the data pipeline uses the same schema for evaluation data and fails the run if the rejection rate is unusually high.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a mapping function that silently swaps or drops fields for one source so the model learns to repeat questions instead of answering them.

### 13.2 Debugging techniques

When training loss looks strange print a few formatted examples and then the same examples after the chat template is applied. Check that the assistant text is where you expect.

### 13.3 Monitoring

Track formatting validation failures over time revealing edge cases the formatting logic does not yet handle.

### 13.4 Logging

Log any example that fails format validation along with the specific reason for later review.

### 13.5 Security

Make sure formatting does not copy internal fields such as customer ids or agent notes into the messages.

### 13.6 Cost optimization

Catching formatting errors before training starts avoids the significant cost of a wasted failed training run.

---

## 14. Summary

### 14.1 Key takeaways

- Formatting maps clean data into one schema such as chat messages or prompt and completion.
- Validate every row before training.
- Use the format your trainer documents and keep the code versioned.

### 14.2 Important points to remember

- Always validate formatted data against the expected schema.
- Automate formatting so it can be reapplied consistently over time.
- The next lesson covers dataset annotation adding labels the model needs to learn from.

### 14.3 Quick revision

Dataset formatting shapes clean data into the specific consistent structure a training pipeline expects validated before training begins. The next lesson covers dataset annotation adding labels the model needs to learn from.

