# Time Machine Identity Configuration

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Repository Initialization, Git Configuration, Repository Structure, Directory Creation |
| Lab page | [https://labex.io/labs/git-time-machine-identity-configuration-387720](https://labex.io/labs/git-time-machine-identity-configuration-387720) |

> Learn Git configuration in this time-travel themed challenge. Learn to set up global and local user identities for your Git repositories, essential skills for any aspiring Git user.

## Steps

1. Introduction
2. Configuring Your Temporal Identity *(checked)*
3. Summary

---

## 1. Introduction

Greetings, aspiring chrononaut! Your time machine (Git repository) is ready for action, but it needs a proper identity configuration before you embark on your temporal adventures. Your mission is to set up your chrono-identity for both global operations and a specific local experiment. Are you ready to establish your presence across the space-time continuum?

## 2. Configuring Your Temporal Identity

### Tasks

1. Create a new directory called `chrono-lab` in the `~/project` folder and initialize it as a Git repository.
2. Set your global Git user name to `Chrononaut Alice`.
3. Set your global Git user email to `alice@timestream.com`.
4. Create a local (repository-specific) Git configuration for the `chrono-lab` repository that sets your user name to `Temporal Agent Bob`.
5. Verify your global and local configurations.

### Requirements

- All operations must be performed in the `~/project/chrono-lab` directory.
- Use Git configuration commands to complete the tasks.
- The global user name must be exactly `Chrononaut Alice`.
- The global user email must be exactly `alice@timestream.com`.
- The local user name for the `chrono-lab` repository must be exactly `Temporal Agent Bob`.
- Do not change the local user email for the `chrono-lab` repository.

### Example

After completing the challenge, running `git config --local --list` in your `chrono-lab` directory should show output including:

```
user.name=Temporal Agent Bob
user.email=alice@timestream.com
```

And running `git config --global --list` should include:

```
user.name=Chrononaut Alice
user.email=alice@timestream.com
```

**Note:** `git config --list` shows both local and global configurations. To view only local configurations, use `git config --local --list`.

*This step is checked by the lab.*

## 3. Summary

Congratulations, certified chrono-engineer! You've successfully configured your time machine's identity for both global operations and a specific local experiment. In this challenge, you've demonstrated your ability to:

1. Initialize a new Git repository, creating a fresh timeline for your adventures.
2. Set global Git configurations, establishing your primary identity across all timelines.
3. Create local Git configurations, allowing you to assume a different identity for a specific mission.

These skills are crucial for any serious time traveler. By setting up your global and local identities, you've ensured that your contributions will be properly attributed across different timelines and missions. The ability to maintain different identities for global and local operations gives you the flexibility needed for various temporal experiments.

Remember, proper identity configuration is key to maintaining the integrity of the time-space continuum. As you continue your journey through the Git-time continuum, these configuration skills will prove invaluable. They'll help you collaborate with other time travelers, manage multiple timelines, and keep your temporal records clear and organized.

Keep exploring, keep configuring, and most importantly, keep committing! The future (and past) of code awaits your properly attributed contributions. Safe travels, Temporal Agent!

