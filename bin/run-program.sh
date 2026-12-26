#!/usr/bin/env sh

# Synopsis:
# Run the program in a folder once.

# Arguments:
# $1: path to the folder that holds the program, with Main.java as its entry file

# Environment:
# INTEROP_CALLS and INTEROP_REPLIES are the paths of two named pipes, set by the caller.
# The program inherits them, and its library uses them to talk to the caller.

# Output:
# The program's output, error output and exit code.
# If the program doesn't compile, the error output and exit code are the compiler's.

# Example:
# INTEROP_CALLS=/tmp/calls INTEROP_REPLIES=/tmp/replies ./bin/run-program.sh path/to/program/folder/

if [ $# -lt 1 ]
then
    echo "Usage:" >&2
    echo "./bin/run-program.sh path/to/program/folder/" >&2
    exit 1
fi

cd "$1" || exit 1

# Given a source file, java compiles it in memory with every other source file the
# program uses from the folder, then runs it. Nothing is written to the folder, and
# no process is left behind.
exec java Main.java
