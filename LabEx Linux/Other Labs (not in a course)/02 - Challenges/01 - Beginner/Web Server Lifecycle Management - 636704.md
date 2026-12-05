# Web Server Lifecycle Management

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Elevated Privileges, Package Lifecycle, Package Updates, Package Inspection, Connectivity Testing |
| Lab page | [https://labex.io/labs/web-server-setup-636704](https://labex.io/labs/web-server-setup-636704) |

> In this challenge, you will assume the role of a DevOps Engineer to safely provision, verify, and clean up a web server environment.

## Steps

1. Introduction
2. Package Index Refresh (update) *(checked)*
3. Metadata Inspection (show) *(checked)*
4. Service Deployment (install) *(checked)*
5. Diagnostic Tooling (curl) *(checked)*
6. System Hardening (purge) *(checked)*
7. Summary

---

## 1. Introduction

**Scenario:** manage the lifecycle of a web server application.
**Goal:** Provision, verify, and clean up environments using `apt`.

**Your Mission:**

1. **Prepare**: Update package index (`update`).
2. **Inspect**: Check package details (`show`).
3. **Deploy**: Install web server (`install`).
4. **Verify**: Test with `curl` (Diagnostic tool).
5. **Harden**: Remove temporary tools (`purge`).

## 2. Package Index Refresh (update)

Sync your package list to see latest versions.

### Tasks

1. **Update**: Refresh the local package index.

### Requirements

- Run the package index refresh command before installing anything else.
- Update the local package list with `apt`.

### Examples

```bash
sudo apt update
```

### Hints

<details>
<summary>Hint: Refresh package metadata first</summary>

Run the standard APT command that updates the local package index before you inspect or install packages.

</details>

*This step is checked by the lab.*

## 3. Metadata Inspection (show)

Check details for `apache2` before installing.

### Tasks

1. **Show Info**: Display metadata for `apache2`.
2. **Do Not Install**: Just view the info.

### Requirements

- Show package information for `apache2`.
- Do not install the package in this step.

### Examples

```bash
apt show apache2
```

### Hints

<details>
<summary>Hint: Inspect without installing</summary>

Use the APT subcommand that prints package metadata and point it at `apache2`.

</details>

*This step is checked by the lab.*

## 4. Service Deployment (install)

Install the web server.

### Tasks

1. **Install**: Install `apache2`.
2. **Confirm**: Use `-y` flag.

### Requirements

- Install the `apache2` package with `apt`.
- Include the `-y` flag so the command can continue without an interactive confirmation prompt.

### Examples

```bash
sudo apt install apache2 -y
```

### Hints

<details>
<summary>Hint: Non-interactive install</summary>

Use the standard install subcommand and include the confirmation flag so APT does not stop for user input.

</details>

*This step is checked by the lab.*

## 5. Diagnostic Tooling (curl)

Install `curl` and test the server.

### Tasks

1. **Install**: Install `curl`.
2. **Test**: Run `curl localhost`.

### Requirements

- Install the `curl` package.
- After installation, run `curl` against `localhost` or `127.0.0.1`.

### Examples

```bash
sudo apt install curl -y
curl localhost
```

### Hints

<details>
<summary>Hint: Install then test</summary>

Install `curl` first, then use it to request the default web server response from the local machine.

</details>

*This step is checked by the lab.*

## 6. System Hardening (purge)

Remove `curl` and its configs to secure the system.

### Tasks

1. **Purge**: Completely remove `curl` (binaries + config).

### Requirements

- Remove the `curl` package with `apt purge`.
- Include the `-y` flag so the purge completes without an extra confirmation prompt.
- This step must remove the package configuration in addition to the package itself.

### Examples

```bash
sudo apt purge curl -y
```

### Hints

<details>
<summary>Hint: Remove package and config</summary>

Use the APT command that removes both the package files and its configuration data, not just the package binary.

</details>

*This step is checked by the lab.*

## 7. Summary

Congratulations! You have successfully completed the Web Server Lifecycle Management challenge.

You have demonstrated command of the core package management workflow:

1. **Updating** the package index to ensure data freshness.
2. **Inspecting** package metadata (`apt show`) for verification.
3. **Installing** services (`apt install`) for production use.
4. **Verifying** functionality with auxiliary tools (`curl`).
5. **Purging** temporary tools (`apt purge`) to maintain a clean and secure system.

These skills form the backbone of routine Linux system administration.

