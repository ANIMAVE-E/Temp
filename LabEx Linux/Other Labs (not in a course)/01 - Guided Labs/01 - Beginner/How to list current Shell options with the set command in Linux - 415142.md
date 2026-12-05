# How to list current Shell options with the set command in Linux

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Shell Options, Command Execution, Script Execution, Debugging, Error Handling, Configuration Files |
| Lab page | [https://labex.io/labs/linux-how-to-list-current-shell-options-with-the-set-command-in-linux-415142](https://labex.io/labs/linux-how-to-list-current-shell-options-with-the-set-command-in-linux-415142) |

> Explore the set command in Linux to view and modify shell options, enabling you to optimize your command-line experience and productivity.

## Steps

1. 
2. Understanding Shell Options and the Set Command *(checked)*
3. Enabling and Disabling Shell Options *(checked)*
4. Using Shell Options for Debugging and Error Prevention *(checked)*
5. Making Shell Options Persistent *(checked)*
6. 

---

## 1. Introduction

Linux shell options provide a powerful way to customize the behavior of your command-line interface. By understanding and leveraging the `set` command, you can optimize your shell's settings to match your specific needs and enhance your overall productivity. This tutorial will guide you through exploring the `set` command, enabling you to view and modify various shell options. These skills will help you tailor your Linux environment to work more efficiently and prevent common errors during your command-line operations.

## 2. Understanding Shell Options and the Set Command

Shell options in Linux are settings that control the behavior of your command-line interface. These options can make your shell interactions more efficient and help prevent mistakes when working with files and commands.

The `set` command is a built-in shell utility that allows you to view and modify these options. Before we start changing options, let's first learn how to view the current shell settings.

Open your terminal and type the `set` command without any arguments:

```bash
set
```

When you run this command, you will see a lot of output showing all currently defined shell variables and functions. This output includes all environment variables, shell functions, and shell options currently active in your session.

The output may look overwhelming at first. Here's a small portion of what you might see:

```
BASH=/bin/bash
BASHOPTS=checkwinsize:cmdhist:complete_fullquote:expand_aliases:extglob:extquote:force_fignore:histappend:interactive_comments:progcomp:promptvars:sourcepath
BASH_ALIASES=()
BASH_ARGC=()
BASH_ARGV=()
...many more variables and functions...
```

To see just the shell options that are currently enabled, you can use the `-o` flag with the `set` command:

```bash
set -o
```

This will display a more manageable list of shell options with their current status (on or off). Your output will look similar to this:

```
allexport       off
braceexpand     on
emacs           on
errexit         off
errtrace        off
functrace       off
hashall         on
histexpand      on
history         on
ignoreeof       off
interactive-comments    on
keyword         off
monitor         on
noclobber       off
noexec          off
noglob          off
nolog           off
notify          off
nounset         off
onecmd          off
physical        off
pipefail        off
posix           off
privileged      off
verbose         off
vi              off
xtrace          off
```

Each option has a specific purpose that affects how the shell behaves. For example:

- `noclobber`: Prevents accidental overwriting of files
- `xtrace`: Displays commands and their arguments as they are executed
- `nounset`: Treats unset variables as errors when substituting

In the next step, we will learn how to modify these options to customize your shell experience.

*This step is checked by the lab.*

## 3. Enabling and Disabling Shell Options

Now that you can view the current shell options, let's learn how to modify them. The `set` command uses the following syntax to enable or disable options:

- To enable an option: `set -o option_name`
- To disable an option: `set +o option_name`

Note that the minus sign (`-`) enables an option, while the plus sign (`+`) disables it.

Let's try enabling the `noclobber` option, which prevents you from accidentally overwriting existing files with the output redirection operator (`>`):

```bash
set -o noclobber
```

To verify that the option has been enabled, run the `set -o` command again:

```bash
set -o
```

In the output, you should now see that `noclobber` is set to `on`:

```
...
noclobber       on
...
```

Let's test how this option affects your shell behavior. First, create a test file:

```bash
echo "This is a test file" > testfile.txt
```

Now, try to overwrite this file using the redirection operator:

```bash
echo "Attempt to overwrite" > testfile.txt
```

Instead of overwriting the file, you should see an error message similar to:

```
bash: testfile.txt: cannot overwrite existing file
```

This demonstrates how the `noclobber` option protects you from accidentally overwriting files.

If you want to disable this protection, you can turn off the `noclobber` option:

```bash
set +o noclobber
```

Check that the option has been disabled:

```bash
set -o
```

You should see that `noclobber` is now set to `off`:

```
...
noclobber       off
...
```

Now, try to overwrite the file again:

```bash
echo "Successfully overwritten" > testfile.txt
```

This time, the command should execute without any error, and the file content will be replaced.

You can verify the new content by displaying the file:

```bash
cat testfile.txt
```

The output should be:

```
Successfully overwritten
```

This simple example demonstrates how shell options can significantly alter your shell's behavior. In the next step, we will explore more useful shell options and their practical applications.

*This step is checked by the lab.*

## 4. Using Shell Options for Debugging and Error Prevention

Shell options are particularly useful for debugging scripts and preventing common errors. In this step, we will explore two important options: `xtrace` for debugging and `nounset` for error prevention.

### The xtrace Option for Debugging

The `xtrace` option (also known as debug mode) displays each command and its expanded arguments as it is executed. This is extremely useful when debugging shell scripts.

Let's enable the `xtrace` option:

```bash
set -o xtrace
```

Now, when you run commands, you will see them printed to the terminal prefixed with a plus sign (`+`) before they are executed. Let's try a simple command:

```bash
echo "Hello, World!"
```

Your output will include both the command being executed and its result:

```
+ echo 'Hello, World!'
Hello, World!
```

Let's try a slightly more complex example with a variable:

```bash
MY_VAR="Linux"
echo "I am using $MY_VAR"
```

The output will show how the variable is expanded:

```
+ MY_VAR=Linux
+ echo 'I am using Linux'
I am using Linux
```

This feature is invaluable when trying to understand what is happening in complex scripts or commands.

To disable the `xtrace` option when you no longer need it:

```bash
set +o xtrace
```

### The nounset Option for Error Prevention

The `nounset` option helps prevent errors by treating unset variables as errors rather than expanding them to an empty string. This can help catch typos and undefined variables.

Let's enable the `nounset` option:

```bash
set -o nounset
```

Now, if you try to use a variable that hasn't been defined, the shell will produce an error instead of silently using an empty value. Let's test this:

```bash
echo "The value is: $UNDEFINED_VARIABLE"
```

You should see an error message similar to:

```
bash: UNDEFINED_VARIABLE: unbound variable
```

This is much better than having your script continue with an unexpected empty value, which could cause problems later.

If you want to disable this protection:

```bash
set +o nounset
```

Now trying the same command will not produce an error, but will use an empty string instead:

```bash
echo "The value is: $UNDEFINED_VARIABLE"
```

Output:

```
The value is:
```

### Combining Multiple Options

You can enable multiple shell options at once. For example, to enable both `xtrace` and `nounset`:

```bash
set -o xtrace -o nounset
```

Or, using the shorthand notation:

```bash
set -xu
```

Many shell options have single-letter equivalents that can be used with the `-` (enable) and `+` (disable) syntax. For example:

- `-x` is equivalent to `-o xtrace`
- `-u` is equivalent to `-o nounset`
- `-e` is equivalent to `-o errexit`

Check the current status of your shell options again:

```bash
set -o
```

Experiment with different options to find the shell behavior that best suits your needs and working style.

*This step is checked by the lab.*

## 5. Making Shell Options Persistent

So far, we have been setting shell options that only affect our current terminal session. Once you close the terminal or log out, these settings will be lost. To make your preferred shell options persistent across sessions, you can add them to your shell's configuration file.

### Adding Shell Options to Your Shell Configuration

For Bash users, the configuration file is usually `~/.bashrc`, while for Zsh users (the default in this environment), it's `~/.zshrc`.

Let's add some shell options to your Zsh configuration file:

1. Open the `~/.zshrc` file with a text editor:

```bash
nano ~/.zshrc
```

2. Add the following lines at the end of the file:

```bash
## Shell options
set -o noclobber # Prevent accidental file overwrites
## Uncomment the following lines if you want them enabled by default
## set -o xtrace    # Enable debugging output
## set -o nounset   # Treat unset variables as errors
```

3. Save the file by pressing `Ctrl+O`, then `Enter`, and exit nano with `Ctrl+X`.

The next time you start a new terminal session, these options will be automatically enabled. You can test this by logging out and logging back in, or by sourcing the configuration file:

```bash
source ~/.zshrc
```

### Creating Shell Option Aliases

You can also create aliases to quickly enable or disable specific sets of options. This is useful when you need different option configurations for different tasks.

Let's add some useful aliases to your shell configuration:

1. Open the configuration file again:

```bash
nano ~/.zshrc
```

2. Add these aliases at the end of the file:

```bash
## Shell option aliases
alias debug-on='set -o xtrace'
alias debug-off='set +o xtrace'
alias safe-mode='set -o noclobber -o nounset'
alias normal-mode='set +o noclobber +o nounset'
```

3. Save and exit nano as before.

4. Apply these changes to your current session:

```bash
source ~/.zshrc
```

Now you can easily enable debugging mode by typing `debug-on` and disable it with `debug-off`. Similarly, you can enter a safer mode with stricter error checking using `safe-mode` and return to normal settings with `normal-mode`.

Let's test these aliases:

```bash
debug-on
echo "Testing debug mode"
debug-off
```

You should see the debug output for the echo command:

```
+ echo 'Testing debug mode'
Testing debug mode
```

And now try the safe mode:

```bash
safe-mode
set -o
```

You should see that both `noclobber` and `nounset` are set to `on` in the output.

Return to normal mode:

```bash
normal-mode
set -o
```

Now both options should be set to `off` again.

These aliases provide a convenient way to switch between different shell configurations based on your current tasks.

*This step is checked by the lab.*

## 6. Summary

In this lab, you have learned how to work with shell options in Linux using the `set` command. You now know how to:

1. View the current shell options with `set -o`
2. Enable options using `set -o option_name` or `set -X` (single-letter form)
3. Disable options using `set +o option_name` or `set +X` (single-letter form)
4. Use specific options like `noclobber` to prevent file overwrites
5. Enable debugging with the `xtrace` option
6. Catch variable errors with the `nounset` option
7. Make shell options persistent by adding them to your shell configuration file
8. Create aliases for quickly switching between different option configurations

These skills will help you customize your shell environment to match your working style and needs. By setting appropriate shell options, you can improve your productivity, prevent common errors, and make your command-line experience more efficient.

As you become more familiar with Linux, you may want to explore additional shell options and how they can be combined to create a more powerful and personalized command-line environment.

