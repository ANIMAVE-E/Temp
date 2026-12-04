# Download the Release Artifact

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Remote File Transfer, Connectivity Testing |
| Lab page | [https://labex.io/labs/linux-download-the-release-artifact-664849](https://labex.io/labs/linux-download-the-release-artifact-664849) |

> Download a small release artifact from a local URL and place it at the handoff path.

## Steps

1. Introduction
2. Download the Release Artifact *(checked)*
3. Summary

---

## 1. Introduction

The release endpoint now serves the artifact body that another team needs for the next validation step. The handoff is not complete until the artifact exists at the expected path with the content from the endpoint.

Your job is to leave the required handoff file containing the artifact body currently served by the local endpoint.

## 2. Download the Release Artifact

The release artifact is available from a local endpoint. Your task is to fetch it into the handoff folder so the next validation step can use the file directly.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The local endpoint is already running.

The output directory already exists.

### Scope

- Artifact URL: `http://127.0.0.1:18158/artifacts/release-package.txt`
- Required output file: `release-download/release-package.txt`
- Suggested client: `curl`

### Your Goal

The release artifact should exist as a local file at the handoff path.

When you are finished, `release-download/release-package.txt` must match the body served by `http://127.0.0.1:18158/artifacts/release-package.txt`, and the endpoint must remain reachable.

### Acceptance Criteria

- The required artifact file exists.
- The file contains the release artifact body served by the endpoint.
- The endpoint remains reachable when checked again.

### Hints

<details>
<summary>How can I save a URL response to a file?</summary>

`curl -o PATH URL` writes the response body to the file path you choose.

</details>

<details>
<summary>What should the output file contain?</summary>

It should contain the response body from the artifact URL, not a summary of the download command.

</details>

*This step is checked by the lab.*

## 3. Summary

You downloaded a release artifact from a local endpoint and saved it at the required handoff path. This turns an endpoint URL into a local file that later checks can verify and consume.

