# Restore Client Routing

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Environment Variables, Text Pattern Searching, Connectivity Testing |
| Lab page | [https://labex.io/labs/linux-restore-client-routing-664896](https://labex.io/labs/linux-restore-client-routing-664896) |

> Fix a local client route so it reaches the running status service again.

## Steps

1. Introduction
2. Restore Client Routing *(checked)*
3. Summary

---

## 1. Introduction

Many command-line clients use a small config file to decide which local service endpoint to call. If the service moves to a new port but the client config still points to the old one, the service can be healthy while the client workflow fails.

In this challenge, a local status API is already running, but the client cannot reach it. The expected result is a client configuration that points to the reachable local endpoint and a saved response from the status API.

## 2. Restore Client Routing

The status API is running locally, but the client still fails because its route points to the wrong endpoint. The client route is controlled by a small environment file in the project workspace.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The client script is `client-routing/run-client.sh`, and its route is controlled by `client-routing/client.env`.

The local status API should answer `/health`. A successful client run writes `client-routing/out/client-response.txt`.

### Scope

- Client script: `client-routing/run-client.sh`
- Client config: `client-routing/client.env`
- Expected response file: `client-routing/out/client-response.txt`
- Useful commands: `cat`, `ss`, `grep`, text editor, `sed`, `python3`

### Your Goal

The local client should reach the running status API and save its response.

When you are finished, `client-routing/client.env` must use `API_HOST=127.0.0.1`, the running status API port, and `ENDPOINT_PATH=/health`. `client-routing/out/client-response.txt` must contain `routing=restored` and `service=status-api`.

### Acceptance Criteria

- `client.env` points to host `127.0.0.1`.
- `client.env` points to the running status API port.
- `client.env` keeps `ENDPOINT_PATH=/health`.
- `out/client-response.txt` contains `routing=restored` and `service=status-api`.

### Hints

<details>
<summary>How can I find the local listening port?</summary>

Use `ss -ltnp` and look for the local Python process that is listening on `127.0.0.1`.

</details>

<details>
<summary>How can I test the client after editing?</summary>

Run `client-routing/run-client.sh`; it writes the response file only after a successful request.

</details>

*This step is checked by the lab.*

## 3. Summary

You diagnosed a local client routing failure, found the running service port, corrected the client configuration, and confirmed the client received the status API response.

