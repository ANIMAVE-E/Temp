# Save a Terminal Banner

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 10 min |
| Access | Free |
| Content here | Full |
| In courses | Linux for Noobs |
| Skills | Output Redirection |
| Lab page | [https://labex.io/labs/linux-create-personalized-terminal-greeting-446322](https://labex.io/labs/linux-create-personalized-terminal-greeting-446322) |

> Create one reusable ASCII-art banner with a command practiced in the preceding guided lab.

## Steps

1. Introduction
2. Save the ASCII-Art Banner *(checked)*
3. Summary

---

## 1. Introduction

The preceding guided lab showed that terminal output can be saved in a file instead of disappearing into the scrollback. It also introduced `figlet`, which renders ordinary text as large terminal characters.

In this first challenge, you will combine only those two familiar ideas. Success is one small, reusable banner file.

## 2. Save the ASCII-Art Banner

### Current Situation

The empty workspace `/home/labex/project/terminal-greeting` is ready, and `figlet` is installed.

### Scope

- Work in `/home/labex/project/terminal-greeting`.
- Create the file `welcome-banner.txt`.
- Use the default `figlet` font.
- Do not add any other text to the file.

### Your Goal

Save the default `figlet` rendering of `Welcome` in `welcome-banner.txt`.

### Acceptance Criteria

- `welcome-banner.txt` exists and is not empty.
- Its content is exactly the default `figlet` rendering of `Welcome`.

### Hints

<details>
<summary>Which two ideas from the guided lab apply?</summary>

`figlet` creates the banner, and the output-redirection operator from the date and ASCII-art steps saves command output in a file.

</details>

*This step is checked by the lab.*

## 3. Summary

You used two commands and one redirection operator from the guided lab to save a reusable ASCII-art banner.

