# Your First Rust Lab

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | File Creation, Command Execution |
| Lab page | [https://labex.io/labs/rust-your-first-rust-lab-101055](https://labex.io/labs/rust-your-first-rust-lab-101055) |

> Hi there, welcome to LabEx! In this first lab, you'll learn the classic 'Hello, World!' program in Rust.

## Steps

1. Introduction
2. Hello Rust *(checked)*
3. Summary

---

## 1. Introduction

<div class="alert alert-warning" role="alert">
<p>🧑‍💻 New to Linux or LabEx? We recommend starting with the <b><a style="color: unset;text-decoration: underline;" href="https://labex.io/courses/quick-start-with-linux" target="_blank">Quick Start with Linux</a></b> course.</p>
</div>

Hi there, welcome to LabEx! In this first lab, you'll learn the classic "Hello, World!" program in Rust.

> Click the **Continue** button below to start the lab.

## 2. Hello Rust

This is the source code of the traditional Hello World program.

Create a file called `hello.rs`:

```bash
cd ~/project
touch hello.rs
```

Add the following code to `hello.rs`:

```rust
// This is a comment, and is ignored by the compiler.
// This is the main function.
fn main() {
    // Statements here are executed when the compiled binary is called.

    // Print text to the console.
    println!("Hello World!");
}
```

`println!` is a *macro* that prints text to the console.

A binary can be generated using the Rust compiler: `rustc`.

```bash
rustc hello.rs
```

`rustc` will produce a `hello` binary that can be executed.

```bash
$ ./hello
Hello World!
```

### Activity

Run above to see the expected output. Next, add a new line with a second `println!` macro so that the output shows:

```plaintext
Hello World!
I'm a Rustacean!
```

*This step is checked by the lab.*

## 3. Summary

Congratulations! You have completed your first LabEx Lab.

If you want to learn more about LabEx and how to use it, you can visit our [Support Center](https://support.labex.io/) . Or you can watch the [video](https://www.youtube.com/watch?v=WzVu4BW3vSY) to learn more about LabEx.

Programming is a long journey, but **Next Lab** is just one click away. Let's do it!

