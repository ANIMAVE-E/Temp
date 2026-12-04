# Environment Variable Leak

| | |
|---|---|
| Type | Challenge |
| Level | Advanced |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Environment Variables, Text Pattern Searching, Terminal Sessions, Security Objectives |
| Lab page | [https://labex.io/labs/linux-environment-variable-leak-596217](https://labex.io/labs/linux-environment-variable-leak-596217) |

> In this challenge, you'll act as a security analyst to find secret flags leaked in environment variables across different shells, simulating a common real-world vulnerability.

## Steps

1. Introduction
2. Environment Variable Leak Challenge (Advanced Version) *(checked)*
3. Environment Variable Leak Challenge (Beginner Version) *(checked)*
4. Summary

---

## 1. Introduction

Welcome, junior security analyst! You've successfully gained initial shell access to a target server during a security assessment. Initial reconnaissance suggests that a careless developer might have left sensitive information exposed. A common and critical mistake is leaving secrets, like API keys or flags, in environment variables.

Your mission is to explore the server's environment, locate all secret flags, and prove that these vulnerabilities exist. This is a classic first step in many real-world penetration tests, often leading to privilege escalation or further data exfiltration.

Mastering this skill is crucial. By completing this challenge, you'll gain hands-on experience in identifying one of the most common web application vulnerabilities, a skill highly valued in any cybersecurity role. Let the hunt begin!

## 2. Environment Variable Leak Challenge (Advanced Version)

Locate and retrieve the secret flag hidden in the system's environment variables. This challenge is designed for advanced users who know their way around Linux environment inspection, with no hints provided to test your expertise.

### Your Mission

**Find all secret flags hidden in the environment variables and display their values on your terminal.**

**Flag Format Reference:** `labex{...}`

If you're finding this challenge too difficult, don't worry! You can always skip to the next step for a beginner-friendly version with detailed guidance.

*This step is checked by the lab.*

## 3. Environment Variable Leak Challenge (Beginner Version)

Your objective is to locate and retrieve all hidden flags. The server's environment variables are your hunting ground, but some flags might be hidden in specific shell configurations.

#### Tasks

1. List all the environment variables currently set on the system.
2. Carefully inspect the list to find variables containing secret flags.
3. If you can't find all flags, consider switching to different shells.
4. Retrieve the values of all secret flags.

#### Requirements

- All commands must be executed in the terminal.
- You must find all secret flags hidden in environment variables.
- Some flags might only be available in specific shells.

#### Hints

- Think about standard Linux commands that display system or user environment information.
- Commands like `env` or `printenv` are specifically designed for this purpose.
- The list of variables can be long. You can use the `grep` command to filter the output.
- Different shells might have different environment configurations.
- Try switching between shells like `bash` and `zsh` if you can't find all flags.

*This step is checked by the lab.*

## 4. Summary

Excellent work, analyst! You've successfully located and retrieved all secret flags from the environment variables across different shells.

In this challenge, you demonstrated how to:

- Use commands like `env` and `printenv` to inspect system environments across multiple shells.
- Combine commands with `grep` to efficiently search for specific information.
- Identify that environment variables can be configured differently in various shells.
- Think creatively about where sensitive data might be hidden beyond the obvious locations.
- Identify common security vulnerabilities where sensitive data is improperly exposed.

This exercise highlights the critical importance of proper secrets management. Storing sensitive data like API keys, passwords, or flags directly in environment variables is a significant risk, especially when the variables are only visible in specific shell environments. In real-world applications, developers should use dedicated secret management tools (like HashiCorp Vault or AWS Secrets Manager) or encrypted configuration files to protect sensitive information.

You've taken a valuable step in learning to think and act like a security professional. Keep this momentum going!

