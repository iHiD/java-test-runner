# Output (`programs.stdout_per_line`)

For each print to `System.out`, the program sends a `stdout_written` event.
Its fields are the line of `Main.java` that printed it and the text.
The line is empty when the print didn't come from `Main.java`.
The caller then knows which calls each piece of output came between.
The text still goes to the program's output.

```
move	5
@stdout_written	6	moved\n
```

`bin/run-program.sh` starts the JVM with `stdout-per-line.jar` as an agent, built in the image from the runner's `stdout-per-line/` folder.
Before the program starts, the agent replaces `System.out` with a stream that sends each print as one event.
It takes the line from the innermost frame of `Main.java` on the stack.

- `println`, `print`, `printf`, `format`, `append` and `write` each send one event, with all the text the call printed.
- A tab, a new line, a carriage return and a backslash in the text are escaped, so one print is always one line on the pipe.
- Output written to `System.err` sends no event.
