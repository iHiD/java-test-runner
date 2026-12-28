# Program runs: `executed_lines`

When `bin/run-program.sh` runs a program built by `bin/build-program.sh`, the caller is told each line of `Main.java` as it runs.
A caller can use the lines to play the run back one line at a time.

## The events

An event is one line on the calls pipe, made of fields separated by tabs.
The first field is `@` and the event's name.
An event gets no reply.
Calls and events share one pipe, so the caller reads them in the order they happened.

| Event | Fields | When |
|---|---|---|
| `@line_started` | The line | Before each line of `Main.java` runs |
| `@variable_changed` | The line that made the change, the variable's name, its value | Once for each local variable or parameter that a line changed |
| `@lines_stopped` | The line | After 10,000 `@line_started` events |

- Inside a field, a tab is written `\t`, a new line `\n`, a carriage return `\r` and a backslash `\\`.
- The changes a line made are sent before the next `@line_started` of the same method call, or before the method returns.
  So a change made by a method's last line arrives before the method returns.
- If a line calls a method and then sets a variable from the result, the change arrives after the called method's lines, and it names the calling line.
- A method's parameters are sent as changes on the method's first line, straight after its `@line_started`.
- No event carries a depth.
- Each value is text, cut at 100 characters.
  A string shows as `"maze"`, a `char` as `'a'`, an array as `[1, 2]`, a list as `[1, 2]`, and a lambda as `<lambda>`.
  An object of the student's own class with no `toString` shows its fields, as `Robot { position = 3 }`.
- After `@lines_stopped` the program carries on with no more line or variable events, and its calls still reach the caller.

For example, `program-tests/lines/Main.java` sends the lines in `program-tests/lines/expected_calls.txt`.
In this part of it, line 19 is `int total = walk(2);`, and lines 5 to 10 are `walk`:

```
@line_started	19
@line_started	5
@variable_changed	5	count	2
@variable_changed	5	moved	0
@line_started	6
@variable_changed	6	i	0
@line_started	7
program_started	0
move	7
@line_started	8
@variable_changed	8	moved	1
...
@line_started	10
@variable_changed	19	total	2
```

## How it works

`bin/build-program.sh` compiles with `-g`, so the class files keep the names of local variables.
It then runs the rewriter in `line-trace.jar` on the classes from `Main.java`, which inserts the calls that report each line.
`bin/run-program.sh` puts the jar on the classpath, because the rewritten classes call it.
[line-trace/README.md](../../line-trace/README.md) says how the rewriter works.
The Dockerfile builds the jar from `line-trace/` in a stage of its own.

## What it leaves out

- Only `Main.java` is traced.
  Other files run untraced.
- A field is not a local variable, so a method that changes a field of its own object shows no change on that line.
  The change shows on the caller's line if the caller holds the object in a variable.
  Static fields never show.
- A variable that goes out of scope on the line that sets it, such as one declared on the last line of a block, isn't sent.
- Several statements on one line make one `@line_started`.
- The line of a field's initialiser, and the line of a record, run as lines when an object is created.
- A variable with a name that starts with `_` is left out, and so is `args` in `main`.
- Events from two threads would mix.
  This has not been tried.

## What it costs

These were measured in the image on a Mac, so they vary from run to run.

- The rewriter adds about 0.2 seconds to the build, on top of about 0.9 seconds for `javac`.
- A short program runs about 0.05 seconds slower.
- A full trace of 10,000 lines adds about 0.17 seconds, about 17 microseconds a line.
  On the Mac itself, outside Docker, a line costs about 5 microseconds.
