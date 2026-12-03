# What is the difference between a shell and a terminal

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-a-shell-and-a-terminal

#### **Interviewer:**

What is the difference between a shell and a terminal?

#### **Himanshu:**

The terminal is just the window.

It is the application that displays text and takes your keystrokes.

The shell is the program running inside that window and interpreting your commands.

Bash and zsh are shells.

The terminal just shows you the shell's output.

#### **Interviewer:**

Can you have multiple shells running inside one terminal?

#### **Himanshu:**

Yes. Definitely.

If you run bash and then type zsh inside it and you now have a shell running inside another shell.

Exit the inner one and you land back at the first and same terminal window the entire time.

This nesting can go quite a few levels deep. Though it rarely needs to in practice.

#### **Interviewer:**

Does the terminal itself execute any commands on its own?

#### **Himanshu:**

No. Not really.

It just passes your keystrokes to whatever shell is running and displays whatever that shell sends back.

The terminal is essentially dumb in that sense.

All the actual logic and command parsing and execution happens in the shell and not the terminal.

#### **Interviewer:**

Why does this distinction matter in day to day work?

#### **Himanshu:**

It matters when you are troubleshooting something odd.

If colors look wrong or special keys are not working and that is usually a terminal emulator issue.

If a command behaves unexpectedly or an alias is not found and that is a shell configuration issue instead.

Knowing which layer is responsible saves a lot of wasted debugging time.

Also worth knowing and remote tools like SSH connect you to a shell on the remote machine.

Your local terminal is still just displaying it and the actual shell session is running entirely on the remote side.
