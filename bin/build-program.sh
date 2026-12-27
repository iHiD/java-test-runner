#!/usr/bin/env sh

# Synopsis:
# Compile the program in a folder, so that bin/run-program.sh can run it.

# Arguments:
# $1: path to the folder that holds the program, with Main.java as its entry file

# Output:
# Writes the compiled classes to the classes folder inside the program's folder.
# The classes from Main.java are rewritten to report each line they run (see docs/programs/executed_lines.md).
# The output, error output and exit code are the compiler's.

# Example:
# ./bin/build-program.sh path/to/program/folder/

if [ $# -lt 1 ]
then
    echo "Usage:" >&2
    echo "./bin/build-program.sh path/to/program/folder/" >&2
    exit 1
fi

if [ -n "${INTEROP_CALLS:-}" ]; then
    printf '@launched\ttests.results_per_test\ttests.task_ids\tprograms.stdout\tprograms.executed_lines\n' > "${INTEROP_CALLS}"
fi

cd "$1" || exit 1

# javac finds the other source files the program uses in the folder by itself.
# -g keeps the names of local variables, which the line trace reports.
javac -g -d classes Main.java || exit $?
exec java -Xshare:auto -XX:TieredStopAtLevel=1 -cp /opt/test-runner/line-trace.jar linetrace.Rewriter Main.java classes
