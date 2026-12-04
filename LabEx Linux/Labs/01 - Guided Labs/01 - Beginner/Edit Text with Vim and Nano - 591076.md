# Edit Text with Vim and Nano

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 35 min |
| Access | Free |
| Content here | Full |
| In courses | CompTIA Linux+ Certification Training Labs |
| Skills | Terminal File Editing, File Creation, Text Pattern Searching, Command Help, File Viewing |
| Lab page | [https://labex.io/labs/comptia-edit-text-files-in-linux-with-vim-and-nano-591076](https://labex.io/labs/comptia-edit-text-files-in-linux-with-vim-and-nano-591076) |

> In this lab, you will learn the fundamental skills to use two essential text editors in Linux: vi/vim and nano. You will practice creating files, editing text, saving files, and navigating with both editors. This comprehensive introduction covers the most commonly used text editing tools in Linux environments.

## Steps

1. Introduction
2. Create a File and Enter Text in Insert Mode *(checked)*
3. Save and Quit the File using :w and :wq *(checked)*
4. Navigate and Search Text using gg, h, j, k, l, and / *(checked)*
5. Delete a Word with dw and Quit without Saving with :q! *(checked)*
6. Launch the Interactive vimtutor for Further Practice *(checked)*
7. Introduction to the nano Editor *(checked)*
8. Comparing nano and vi/vim: When to Use Each Editor *(checked)*
9. Summary

---

## 1. Introduction

In this lab, you will learn the fundamental skills required to use two essential text editors in Linux: `vi`/`vim` and `nano`. These are the most commonly used text editors in Linux environments, each with its own strengths and use cases.

You will start with the `vi` text editor, a powerful and ubiquitous tool in Unix-like systems. You'll learn to create files, enter text using Insert Mode, save your work with commands like `:w` and `:wq`, navigate using movement keys, search for text, and perform basic editing operations like deleting words.

In the second part of the lab, you will explore `nano`, a more user-friendly editor that's perfect for beginners. You'll discover its intuitive interface, learn basic editing operations, and understand when to choose nano over vim for different tasks.

By the end of this lab, you'll be comfortable using both editors and will understand which tool is best suited for different scenarios in your Linux workflow.

## 2. Create a File and Enter Text in Insert Mode

In this step, you will learn how to use the `vi` editor to create a new text file and enter text. `vi` (and its modern version, `vim`) is a powerful and ubiquitous text editor in Unix-like operating systems. It operates in different modes, the two most basic being Normal Mode (for commands) and Insert Mode (for typing text).

First, let's ensure you are in the correct working directory. All work for this lab will be done in the `~/project` directory.

1. Open a terminal. The prompt should show you are in the `project` directory. You can verify the full path with the `pwd` (print working directory) command.

    ```bash
    pwd
    ```

    You should see the following output, confirming your location:

    ```plaintext
    /home/labex/project
    ```

    ![Terminal showing current directory](../../images/591076/20250625-11-08-17-LiDk6hRJ.png)

2. Now, start the `vi` editor and create a new file named `test.txt`. When you run this command, `vi` will start and take over your terminal window.

    ```bash
    vi test.txt
    ```

    Your terminal will clear and you will see a screen with tildes (`~`) down the left side. These indicate empty lines. At the bottom of the screen, you will see the filename `"test.txt" [New File]`. You are currently in **Normal Mode**.

3. To start typing text, you need to switch to **Insert Mode**. Press the `i` key on your keyboard.

    ```plaintext
    i
    ```

    Notice that at the bottom of the screen, `-- INSERT --` appears. This confirms you are in Insert Mode and can now type text directly into the file.

4. Enter the following sentence:

    `Now is the time for all good men to come to the aid of their country.`

    ![vi editor showing inserted text in insert mode](../../images/591076/20250625-11-07-49-Oafvfi2l.png)

    At this point, the text you've typed exists in the editor's memory buffer but has not yet been saved to the disk. In the next step, you will learn how to save your work and exit the editor.

*This step is checked by the lab.*

## 3. Save and Quit the File using :w and :wq

In this step, you will learn how to save your changes and exit the `vi` editor. These actions are performed using commands in **Normal Mode**. Since you are currently in Insert Mode from the previous step, you first need to return to Normal Mode.

1. To switch from Insert Mode back to Normal Mode, press the `Esc` key.

    ```plaintext
    Esc
    ```

    You will notice that the `-- INSERT --` indicator at the bottom of the screen disappears. This means you are now in Normal Mode, where keystrokes are interpreted as commands instead of text input.

2. Now, let's save the file. In Normal Mode, commands that are preceded by a colon (`:`) are displayed on a command line at the bottom of the screen. To write (save) the file, you use the `:w` command.

    Type the following sequence and press `Enter`:

    ```bash
    :w
    ```

    After you press `Enter`, `vi` will write the contents of the buffer to the `test.txt` file. You will see a confirmation message at the bottom, similar to this:

    ```plaintext
    "test.txt" [New] 1L, 79C written
    ```

    This message confirms that the file `test.txt` was saved, containing 1 line and 79 characters.

3. Finally, to exit `vi`, you can use the `:q` command for "quit". A more common command is `:wq`, which combines writing the file and quitting into a single action. Since you are already in Normal Mode, type the following and press `Enter`:

    ```bash
    :wq
    ```

    This command saves any final changes and then closes the `vi` editor, returning you to the shell prompt in your terminal. Your terminal should now display the familiar command prompt, and the `test.txt` file is saved in your `~/project` directory.

*This step is checked by the lab.*

## 4. Navigate and Search Text using gg, h, j, k, l, and /

In this step, you'll practice some of `vi`'s powerful navigation and search commands. These commands allow you to move the cursor and find text efficiently without using the mouse. All of these operations are performed in **Normal Mode**.

1. First, you need to open the `test.txt` file again. From your shell prompt in the `~/project` directory, enter the following command:

    ```bash
    vi test.txt
    ```

    The editor will open with the file's content displayed. The cursor will likely be at the beginning of the first line.

2. To ensure the cursor is at the very beginning of the file, you can use the `gg` command. While in Normal Mode (press `Esc` if you are not sure), type `gg`.

    ```plaintext
    gg
    ```

    The cursor will immediately jump to the first character of the first line, which is 'N' in our file.

3. The primary way to move the cursor in `vi` is with the `h`, `j`, `k`, and `l` keys. This is a core skill for any `vi` user.

    - `h` moves the cursor one character to the left.
    - `l` moves the cursor one character to the right.
    - `j` moves the cursor one line down.
    - `k` moves the cursor one line up.

    Try pressing these keys to move the cursor around the sentence. This method of navigation works in any terminal environment.

4. Now, let's search for text. The `/` command is used to search forward in the file. To search for all occurrences of the letter 'a', follow these steps:
    a. Make sure you are in Normal Mode (press `Esc`).
    b. Type `/` followed by the character you want to search for, in this case, `a`. Then press `Enter`.

    ```bash
    /a
    ```

    The cursor will jump to the first 'a' it finds after your current cursor position.

    c. To find the next instance of the same search term, simply press the `n` key (for "next").

    ```plaintext
    n
    ```

    Press `n` several times to cycle through all the 'a's in the file.

You have now practiced basic navigation and searching. In the next step, you will learn how to delete text.

*This step is checked by the lab.*

## 5. Delete a Word with dw and Quit without Saving with :q!

In this step, you will learn how to delete text and how to exit `vi` without saving your changes. This is a crucial skill for when you make a mistake and want to revert to the last saved version of the file. You should still have `vi` open with the `test.txt` file from the previous step.

1. First, let's move the cursor to the word we want to delete. Ensure you are in **Normal Mode** (press `Esc` if you are not sure). Use the `h` and `l` keys to move the cursor until it is positioned on the first letter of the word `time`.

2. With the cursor on the `t` of `time`, type the `dw` command. This command stands for "delete word".

    ```plaintext
    dw
    ```

    You will see the word `time` and the space following it disappear from the screen. The sentence now looks incorrect, which is perfect for our next action.

3. You have now modified the file in the editor's buffer. Let's pretend this deletion was a mistake. Instead of saving this incorrect version, you will quit and discard the change. The command to do this is `:q!`. The `q` is for "quit" and the `!` forces the action, ignoring any unsaved changes.

    a. Make sure you are in Normal Mode (press `Esc`).
    b. Type the following command and press `Enter`:

    ```bash
    :q!
    ```

    This command will immediately exit the `vi` editor and return you to the shell prompt. Because you used `:q!`, the deletion of the word `time` was **not** saved to the `test.txt` file. If you were to open the file again, the word `time` would still be there.

*This step is checked by the lab.*

## 6. Launch the Interactive vimtutor for Further Practice

In this step, you will discover `vimtutor`, an interactive tutorial designed to teach you `vi`/`vim` skills in a hands-on way. This lab has covered the absolute basics, but `vimtutor` provides a comprehensive, self-paced course that is highly recommended for all new users.

1. You should be at the shell prompt in the `~/project` directory. To start the tutorial, simply type the command `vimtutor` and press `Enter`.

    ```bash
    vimtutor
    ```

2. This command opens `vi` with a special tutorial file. The file itself contains all the instructions. You will read the text, and then practice the commands described directly in the tutorial file. It is a safe and effective way to learn because you are practicing on a temporary copy of the file.

    The tutorial is divided into lessons and is estimated to take about 25-30 minutes to complete. You can work through it at your own pace.

3. When you are finished with the tutorial (or want to leave at any time), you can exit just like you would from any `vi` session. Since you don't need to save any changes to the tutorial file, the best way to exit is by using the `:q!` command.

    a. Press `Esc` to ensure you are in Normal Mode.
    b. Type `:q!` and press `Enter`.

    ```bash
    :q!
    ```

This concludes the hands-on portion of this lab. By completing these steps, you have learned the fundamental skills for creating, editing, saving, and navigating files with the `vi` editor.

*This step is checked by the lab.*

## 7. Introduction to the nano Editor

In this step, you will learn how to use `nano`, a user-friendly text editor that's perfect for beginners and quick edits. Unlike `vi`, `nano` displays helpful shortcuts at the bottom of the screen and doesn't have different modes, making it more intuitive for new users.

1. First, let's create a new file using `nano`. From your shell prompt in the `~/project` directory, enter the following command:

   ```bash
   nano welcome.txt
   ```

   The `nano` editor will open with a blank file. Notice the helpful menu at the bottom showing available functions.

2. Unlike `vi`, you can immediately start typing in `nano` without switching modes. Copy and paste the following text:

   ![nano editor interface showing shortcuts at bottom](../../images/591076/20250627-08-29-49-xV1pEfB9.png)

   ```plaintext
   Welcome to Linux Text Editing!

   This file was created using the nano editor.
   Nano is beginner-friendly and intuitive.

   Key advantages of nano:
   - No modes to switch between
   - Shortcuts displayed at bottom
   - Easy to learn and use
   - Perfect for quick edits
   ```

3. Now let's save the file. In `nano`, "Save" is called **Write Out**. Press `Ctrl+O` to start Write Out. You'll see a prompt asking for the filename. The current name `welcome.txt` is already shown, so press `Enter` to confirm and save the file.

   You'll see a message at the bottom indicating the file was written successfully, showing the number of lines written.

4. To exit `nano`, press `Ctrl+X`. Since you've already saved the file, `nano` will exit immediately and return you to the shell prompt. If you press `Ctrl+X` before saving, `nano` will ask whether to save changes; press `Y` and then `Enter` to save and exit.

*This step is checked by the lab.*

## 8. Comparing nano and vi/vim: When to Use Each Editor

In this final step, you will learn about the key differences between `nano` and `vi`/`vim`, and understand when to use each editor. Let's create a comparison file using both editors to demonstrate their differences.

1. First, let's use `nano` to create a comparison file:

   ```bash
   nano editor_comparison.txt
   ```

2. Enter the following content in nano:

   ```plaintext
   TEXT EDITOR COMPARISON: nano vs vi/vim

   NANO EDITOR:
   Pros:
   - Beginner-friendly interface
   - No modes to learn
   - Shortcuts displayed on screen
   - Immediate text input
   - Good for quick edits and simple tasks

   Cons:
   - Limited advanced features
   - Less efficient for complex editing
   - Not available on all systems
   ```

3. Save the file and exit nano.

4. Now, let's open the same file with `vi` to add more content:

   ```bash
   vi editor_comparison.txt
   ```

5. Navigate to the end of the file using `G` (capital G), then press `o` to open a new line and enter Insert Mode. Add the following content:

   ```plaintext
   VI/VIM EDITOR:
   Pros:
   - Extremely powerful and feature-rich
   - Available on virtually all Unix/Linux systems
   - Highly efficient once mastered
   - Excellent for programming and complex editing
   - Extensive customization options

   Cons:
   - Steep learning curve
   - Modal interface can be confusing for beginners
   - Requires memorizing many commands
   ```

6. Press `Esc` to return to Normal Mode, then save and exit with `:wq`.

7. Let's view the completed comparison file:

   ```bash
   cat editor_comparison.txt
   ```

   This will display the complete comparison showing content added by both editors.

**When to use each editor:**

- **Use nano when:**

  - You're new to Linux text editing
  - Making quick, simple edits
  - Working on configuration files occasionally
  - You prefer a straightforward, intuitive interface

- **Use vi/vim when:**
  - You're doing extensive programming or text manipulation
  - Working on remote servers (vi is always available)
  - You need advanced features like macros, plugins, or complex search/replace
  - Efficiency and speed are important once you've learned the commands

Both editors are valuable tools in a Linux user's toolkit, and knowing both gives you flexibility in different situations.

*This step is checked by the lab.*

## 9. Summary

In this lab, you learned how to use two essential text editors in Linux: `vi`/`vim` and `nano`.

**With vi/vim**, you mastered the fundamental concepts of modal editing, learning to switch between Normal Mode and Insert Mode. You practiced creating files, entering text, saving with `:w` and `:wq`, navigating with movement keys (`h`, `j`, `k`, `l`), searching with `/`, editing with commands like `dw`, and quitting without saving using `:q!`. You also discovered the interactive `vimtutor` for continued learning.

**With nano**, you experienced a more beginner-friendly approach to text editing. You learned to create and edit files without worrying about modes, used the intuitive interface with shortcuts displayed at the bottom of the screen, and practiced basic operations like saving and exiting files.

**Key takeaways:**

- `nano` is perfect for beginners and quick edits with its intuitive interface and visible shortcuts
- `vi`/`vim` is more powerful and efficient for complex editing tasks, but requires more learning investment
- Both editors are valuable tools - nano for simplicity and vim for power and availability
- Understanding when to use each editor will make you more effective in different Linux scenarios

You now have the foundation to choose the right text editor for your specific needs and can continue developing your skills with both tools.

