# bfc: a Brainf\*\*k compiler in Free Pascal

A small Brainf\*\*k compiler written in Free Pascal / Lazarus. It translates BF source into Pascal, then calls `fpc` to build a native executable.

## How it works

```
program.bf  ->  bfc  ->  program_gen.pas  ->  fpc  ->  native executable
```

- Runs of `+ - > <` are collapsed into single statements.
- `[` and `]` become `while m[p] <> 0 do begin ... end;`.
- Unmatched brackets are reported as errors.
- The tape is 65,536 byte cells. Cells and the pointer wrap around.
- Characters other than the eight BF commands are treated as comments.

## Requirements

- [Free Pascal](https://www.freepascal.org/) (`fpc`) 3.x, which is also bundled with [Lazarus](https://www.lazarus-ide.org/)
- `fpc` must be on your `PATH`

On Debian/Ubuntu:

```bash
sudo apt install fpc
```

## Building the compiler

```bash
fpc bfc.pas
```

Or in Lazarus: create a new console program, paste in `bfc.pas`, then choose **Run → Build**.

## Usage

```bash
./bfc                    # compile the built-in Hello World -> ./hello
./bfc program.bf         # compile program.bf -> ./program
./bfc program.bf myexe   # compile program.bf -> ./myexe
```

The generated Pascal source is kept next to the executable as `<name>_gen.pas`.

On Windows, the output has a `.exe` extension, so run `hello.exe`.

## Example

Save this as `hello.bf`. It prints `Hello World`:

```brainfuck
++++++++[>+++++++++<-]>.
++++++++++ ++++++++++ +++++++++ .
+++++++ . .
+++ .
---------- ---------- ---------- ---------- ---------- ---------- ---------- --------- .
++++++++++ ++++++++++ ++++++++++ ++++++++++ ++++++++++ +++++ .
++++++++++ ++++++++++ ++++ .
+++ .
------ .
-------- .
```

Compile and run it:

```bash
./bfc hello.bf
./hello
```

Expected output:

```
Hello World
```

## Command reference

| Command | Meaning |
|---------|---------|
| `>` | Move the pointer right |
| `<` | Move the pointer left |
| `+` | Increment the current cell |
| `-` | Decrement the current cell |
| `.` | Output the current cell as a character |
| `,` | Read one character into the current cell (0 at end of input) |
| `[` | Jump past the matching `]` if the current cell is 0 |
| `]` | Jump back to the matching `[` if the current cell is not 0 |

## Troubleshooting

| Problem | Fix |
|---------|-----|
| `Could not find fpc in PATH` | Install Free Pascal, or add its folder to `PATH`. You can also compile by hand: `fpc -O2 -ohello hello_gen.pas` |
| Garbage output or odd errors | Make sure you passed a `.bf` file, not a `.pas` file, to `bfc` |
| `Unmatched '[' / ']'` | Check that your brackets are balanced |

## License

Choose a license for your repository (for example MIT) and add a `LICENSE` file.
