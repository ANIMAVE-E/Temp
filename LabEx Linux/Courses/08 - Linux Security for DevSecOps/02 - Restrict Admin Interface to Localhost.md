# Restrict Admin Interface to Localhost

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | Linux Security for DevSecOps |
| Skills | Directory Navigation, Network Connection Inspection, Terminal File Editing, Service Control, Connectivity Testing, Attack Surface, Access Control Models |
| Lab page | [https://labex.io/labs/linux-restrict-admin-interface-to-localhost-662317](https://labex.io/labs/linux-restrict-admin-interface-to-localhost-662317) |

> Audit a Linux web host during a release handoff, rebind an exposed admin interface to localhost, and keep the public site available.

## Steps

1. Introduction
2. Restrict the Admin Interface *(checked)*
3. Summary

---

## 1. Introduction

You are taking over a small Linux web host near the end of a release rehearsal. The public landing page still needs to stay reachable for the team, but the internal admin interface should never have been left open on the network.

Before the host is handed back, you need to confirm how the two rehearsal listeners are bound, find the configuration that controls the admin service binding, and tighten it without interrupting the public page. This is the kind of low-drama, high-importance cleanup that often lands on platform or DevSecOps teams after a deployment window.

The boundary is bind address, not service existence: the public page may listen broadly, but the admin interface should be host-local.

## 2. Restrict the Admin Interface

You are taking over a small web host after a release rehearsal. The previous operator left one important requirement in the handoff note: the landing page can stay public, but the admin interface is only meant to be reachable from the host itself.

The system is already running, so start from what the host is actually exposing now. Your job is to confirm the current bind state, find the setting that controls the admin listener, and narrow that listener without breaking the public site.

Keep the two listeners conceptually separate while you work. The public page and admin interface have different exposure requirements even though they run on the same host.

### Current Situation

The project lives at `/home/labex/project`.

Two task listeners are running for this exercise: the public landing page and the admin interface. The admin interface currently needs a bind-address correction, not a port change or a replacement server.

### Scope

Only TCP ports `18080` and `18081` are in scope. Treat every other listener on the host as platform noise.

Work with the files already provided in the project directory. Do not start parallel replacement HTTP servers just to make a check pass.

### Your Goal

- Move to `/home/labex/project`.
- Inspect the bind addresses in use for TCP ports `18080` and `18081`.
- Change the admin listener so port `18081` is bound only to `127.0.0.1`, without moving it to another port.
- Reload or restart that admin service in the way this project expects, so your change takes effect.
- Confirm the public experience on port `18080` still works and the admin interface on `18081` still answers on localhost.

### Acceptance Criteria

- The public site remains available on port `18080`.
- The admin interface remains on port `18081`.
- The admin listener is bound only to localhost.
- The project restart path has been used so the running service reflects the configuration change.

### Hints

<details>
<summary>How do I confirm what is listening on `18080` and `18081`?</summary>

Use `ss -lntp`, piping through `grep -E '18080|18081'` if the full listing is noisy. Check the local address for each port before and after your change.

</details>

<details>
<summary>I updated the config but the listener did not change.</summary>

Edit `admin-service.env` so the bind address is localhost and the port stays `18081`, then run `./restart-admin-service.sh` from the project directory so the admin process reloads those settings.

</details>

*This step is checked by the lab.*

## 3. Summary

In this challenge, you completed a realistic post-release cleanup on a Linux host. You confirmed how the rehearsal listeners were bound, tracked down the configuration that controlled the admin listener, restricted it to localhost, and verified that the public landing page still worked. This is a common DevSecOps hardening task: reduce unnecessary exposure without breaking the service that still needs to stay online.

The public page remains reachable, while the admin interface is limited to the host-local boundary where it belongs.

