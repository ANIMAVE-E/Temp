# Build the Client Config

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Creation, Output Redirection |
| Lab page | [https://labex.io/labs/linux-build-the-client-config-664825](https://labex.io/labs/linux-build-the-client-config-664825) |

> Create a tiny three-line client configuration file for a small automation tool.

## Steps

1. Introduction
2. Build the Client Configuration *(checked)*
3. Summary

---

## 1. Introduction

A client onboarding handoff needs a small configuration file before the next tool can start. The request gives the exact three lines expected by the tool.

Your task is to create the client configuration file with the exact lines shown in the challenge. This challenge introduces a here-document, a shell pattern that can send several lines of text into one file in a single command block.

## 2. Build the Client Configuration

You are preparing a client handoff for a small automation tool. The tool expects a fixed-format config file with one key-value setting per line.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The target configuration file is `client-handoff/client.conf`.

### Scope

Only these paths are in scope:

- `client-handoff/client.conf`
- Required content, in order: `client=northwind`, `channel=stable`, `retries=3`
- Do not add extra lines.

### Your Goal

Provide the automation tool with its exact client configuration file.

When you are finished, `client-handoff/client.conf` must contain exactly these three lines in this order:

```text
client=northwind
channel=stable
retries=3
```

Do not add extra lines or other text.

### Acceptance Criteria

- `client-handoff/client.conf` exists as a regular file.
- `client.conf` contains the three requested key-value lines in order.
- `client.conf` does not contain extra lines.

### Hints

<details>
<summary>How do I write several lines into one file?</summary>

Use a here-document with `cat` and `>` when you need to write several visible lines into a file. The marker line starts the text block, and the same marker by itself ends the text block.

</details>

<details>
<summary>What should I watch for?</summary>

The ending marker must be on its own line. After the marker, check the file with a display command.

</details>

*This step is checked by the lab.*

## 3. Summary

You created a small multi-line configuration file with a here-document, keeping the file content limited to the requested key-value lines.

