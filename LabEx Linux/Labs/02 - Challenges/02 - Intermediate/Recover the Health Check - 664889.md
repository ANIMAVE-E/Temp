# Recover the Health Check

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Text Stream Editing, Connectivity Testing |
| Lab page | [https://labex.io/labs/linux-recover-the-health-check-664889](https://labex.io/labs/linux-recover-the-health-check-664889) |

> Correct a local health check port and produce the passing health artifact.

## Steps

1. Introduction
2. Recover the Health Check *(checked)*
3. Summary

---

## 1. Introduction

Health checks often fail because the service is down, the endpoint is wrong, or the check configuration points to stale connection details. A useful recovery result is a check that reaches the real service and leaves behind clear health output.

In this challenge, a local health service is running, but the health check configuration points to the wrong port. The expected result is a repaired config and a healthy response artifact produced by the prepared check script.

## 2. Recover the Health Check

The local service is running, but the prepared health check fails. The expected health URL is known, and the config file controls what the check script actually calls.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The health check config is `health-recovery/health-check.conf`, and the prepared check script is `health-recovery/run-health-check.sh`.

The previous failed check output is saved at `health-recovery/last-health-check.log`. The local health service should answer at `http://127.0.0.1:18092/health`, but the config still points somewhere else.

### Scope

- Config file: `health-recovery/health-check.conf`
- Check script: `health-recovery/run-health-check.sh`
- Expected artifact: `health-recovery/output/health.txt`
- Useful commands: `cat`, `ss`, `python3`, `sed` or an editor, script execution

### Your Goal

The prepared health check should reach the running local service and produce its healthy response artifact.

When you are finished, `health-recovery/health-check.conf` must point to port `18092`, `health-recovery/run-health-check.sh` must pass, and `health-recovery/output/health.txt` must contain the healthy response from the service.

### Acceptance Criteria

- `health-check.conf` points to port `18092`.
- `run-health-check.sh` exits successfully.
- `output/health.txt` contains the healthy service response.

### Hints

<details>
<summary>How can I confirm the service port?</summary>

Use `ss -ltn` to inspect listening TCP ports. The check script itself performs the HTTP request after the config is repaired.

</details>

<details>
<summary>Where should I make the fix?</summary>

The check script reads `health-check.conf`, so the config is the narrowest place to repair the stale target.

</details>

*This step is checked by the lab.*

## 3. Summary

You recovered a local health check by comparing the expected service URL with the stale config, correcting the port, and generating the passing health response artifact.

