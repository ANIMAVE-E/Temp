# Remove Unnecessary Public Port

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | Linux Security for DevSecOps |
| Skills | Directory Navigation, Network Connection Inspection, Text Pattern Searching, Terminal File Editing, Service Control, Connectivity Testing, Attack Surface |
| Lab page | [https://labex.io/labs/linux-remove-unnecessary-public-port-662316](https://labex.io/labs/linux-remove-unnecessary-public-port-662316) |

> Clean up a Linux web host after a compatibility test by removing an unnecessary public port while keeping the main site available.

## Steps

1. Introduction
2. Disable the Legacy Public Listener *(checked)*
3. Summary

---

## 1. Introduction

You are reviewing a Linux web host after a compatibility check that temporarily enabled an extra listener. The primary site is still required, but the legacy port was never meant to stay exposed once the test window ended.

Before the host is handed back to routine service, you need to confirm which listener is still required, disable the leftover public port through the existing configuration, and make sure the main site remains available. This is a common cleanup task after temporary rollout or migration work.

The boundary is the host's listening surface: the primary port is required, the legacy compatibility port is not.

## 2. Disable the Legacy Public Listener

You are reviewing a web service after a compatibility test. The main site is still needed, but an extra public listener from the test was never removed and is now unnecessary exposure.

The service is already running, so use the live socket table to confirm the current state before changing configuration. Your job is to remove only the legacy listener and leave the primary site working.

Use the listener table as your before-and-after evidence. A correct fix removes the extra port without changing the service users still depend on.

### Current Situation

The project lives at `/home/labex/project`.

The application stack is controlled by a project configuration file and a restart helper. One listener is the primary site; the other is the leftover compatibility endpoint that should disappear.

### Scope

Only TCP ports `18180` and `18182` are in scope. Treat any other listeners on the host as unrelated platform noise.

Use the existing `service.env` and `restart-service.sh`. Do not replace the stack with a new server invented for the exercise.

### Your Goal

- Move to `/home/labex/project`.
- Inspect which of the in-scope ports are listening and how they are bound.
- Change the project configuration so the legacy listener is no longer started.
- Reload the stack using the project helper script so the change applies to the running process.
- Confirm the primary site still responds and the legacy port no longer listens.

### Acceptance Criteria

- The primary public site remains available on port `18180`.
- The unnecessary listener on port `18182` is no longer present.
- The change is made through the provided project configuration and restart helper.

### Hints

<details>
<summary>How do I focus on the right listeners?</summary>

Run `ss -lntp` and, if the table is large, filter to this task with `grep -E '18180|18182'`. Compare the `18180` line with the `18182` line before you change configuration.

</details>

<details>
<summary>I need the legacy port to disappear after editing.</summary>

The runnable service reads simple flags and ports from `service.env`. Turn off the legacy listener there, then run `./restart-service.sh` from the project directory and check `ss` again for `18182`.

</details>

*This step is checked by the lab.*

## 3. Summary

In this challenge, you cleaned up a realistic post-test exposure issue on a Linux host. You identified a leftover public listener, disabled it through the existing service configuration, and verified that the required public site still worked. This is a common hardening task: remove temporary exposure without disrupting the service users still need.

The required listener stays available, while the compatibility listener no longer expands the host's public surface.

