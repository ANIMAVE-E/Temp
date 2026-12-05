# Secrets and Security

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Password Security, Security Controls, Repository Cloning, File Creation, Terminal File Editing, Environment Variables, Staging Changes, Commit Creation, Pushing, Security Logging |
| Lab page | [https://labex.io/labs/secrets-and-security-636595](https://labex.io/labs/secrets-and-security-636595) |

> In this lab, you will learn how to protect sensitive keys and credentials in a CI/CD environment. You will store a secret in GitHub and create a workflow to securely access it.

## Steps

1. Introduction
2. Create a Secret *(checked)*
3. Use the Secret *(checked)*
4. Verify Masking *(checked)*
5. Summary

---

## 1. Introduction

In the previous lab, our robot assistant automatically logged into a warehouse. But where did it get the password?

In real automation, workflows often need sensitive data such as API keys, passwords, or tokens. **You must never hard-code these values into repository files.**

GitHub provides **Secrets** as a protected storage mechanism for sensitive values used by workflows. This is a core CI/CD security practice because pipelines often need privileged access.

This is one of the most important boundaries in automation security. Pipelines need credentials, but those credentials should be injected at runtime from protected storage rather than committed into version control.

In this lab, you will:

- Create a secret password in the vault.
- Teach the robot how to retrieve it.
- Prove that even if the robot tries to print the password, GitHub will censor it.

### Prerequisites

We will continue using the `github-actions-basics` repository.

## 2. Create a Secret

Let's imagine our application needs to connect to a database. We need to store the database password safely.

We will create a secret named `DB_PASSWORD`.

1. Open your `github-actions-basics` repository on GitHub.
2. Click on the **Settings** tab.
3. In the left sidebar, look for the **Secrets and variables** menu item and click to expand it.
4. Select **Actions**.
5. Click the green button that says **New repository secret**.

![New repository secret](../../../images/636595/20260121-15-03-10-bSLHh64K.png)

You will see a simple form:

- **Name**: Enter `DB_PASSWORD`. (It is standard practice to use ALL CAPS for secret names).
- **Secret**: Enter `SuperSafePassword123!`.

Click **Add secret**.

You should now see `DB_PASSWORD` listed. Notice that **you cannot see the value anymore**. Once a secret is saved, it is locked away forever. You can update it or delete it, but you (and no one else) can ever view it again.

*This step is checked by the lab.*

## 3. Use the Secret

Now that the password is in the safe, let's write a workflow to use it.

The important pattern here is indirection: the workflow references a secret by name, and GitHub resolves the value securely during execution.

In your workflow file, you can access any secret using the syntax `${{ secrets.YOUR_SECRET_NAME }}`.

Navigate to your project directory.

```bash
cd ~/project
git clone https://github.com/your-username/github-actions-basics.git
cd github-actions-basics
```

*Note: Replace `your-username` with your actual GitHub username.*

Create a new workflow file named `security-test.yml` inside the `.github/workflows` folder.

```bash
touch .github/workflows/security-test.yml
```

Open it with `nano`.

```bash
nano .github/workflows/security-test.yml
```

Add the following content:

```yaml
name: Security Test

on: [push]

jobs:
  test-secret:
    runs-on: ubuntu-latest
    steps:
      - name: Try to print secret
        env:
          MY_PASSWORD: ${{ secrets.DB_PASSWORD }}
        run: echo "The password is $MY_PASSWORD"
```

Here, we are doing something interesting. We are moving the secret from the GitHub Vault into an **Environment Variable** named `MY_PASSWORD`. Then, we try to print it using `echo`.

**Wait!** Isn't printing a password to the log a terrible idea? Yes, it is! But we are doing this to demonstrate a powerful security feature of GitHub Actions.

Save and exit `nano`.

*This step is checked by the lab.*

## 4. Verify Masking

Let's run this workflow and see what happens when we try to leak a secret.

Commit and push your changes.

```bash
git add .
git commit -m "Test secret masking"
git push
```

Go to the **Actions** of your repository on GitHub.

1. Click on the "Security Test" workflow run.
2. Click on the `test-secret` job.
3. Expand the "Try to print secret" step.

Look at the output. You should see something like this:

```text
The password is ***
```

![Secret masked](../../../images/636595/20260121-15-05-26-uqbWpA3E.png)

GitHub Actions automatically recognized that the value of `$MY_PASSWORD` came from a secret. Before printing anything to the log, it scans for that sensitive value and replaces it with `***`.

Masking reduces the damage from accidental disclosure in logs, but it is still better practice not to print secrets at all. Security features are a safety net, not an excuse for careless handling.

This "Masking" feature protects you. Even if you accidentally try to print a secret, or if a tool you are using is too verbose, GitHub catches it and scrubs the sensitive data from the logs.

**A Note on `GITHUB_TOKEN`**: Remember the `${{ secrets.GITHUB_TOKEN }}` we used in the previous lab? That works exactly the same way. It is a secret that GitHub creates automatically for every run, and its value is also masked in the logs.

*This step is checked by the lab.*

## 5. Summary

In this lab, you learned the essentials of security in automation.

- **Vault**: You used GitHub Secrets to store sensitive data like passwords.
- **Access**: You used `${{ secrets.NAME }}` to give your robot key-card access to that data.
- **Masking**: You verified that GitHub automatically redacts secrets from logs (`***`) to prevent accidental leaks.

You now have a secure, automated pipeline. In the final lab, we will tackle the ultimate goal of DevOps: **Continuous Deployment**. We will learn how to make your robot deploy your code to a live server!

