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
    printf '@launched\ttests.results_per_test\ttests.task_ids\tprograms.stdout\tprograms.executed_lines\tprograms.structured_errors\tprograms.stdout_per_line\n' > "${INTEROP_CALLS}"
fi

runner_dir=$(cd "$(dirname "$0")/.." && pwd)

cd "$1" || exit 1

# javac finds the other source files the program uses in the folder by itself.
compiler_output=$(mktemp)
# -g keeps the names of local variables, which the line trace reports.
javac -g -d classes Main.java 2> "${compiler_output}"
exit_code=$?
cat "${compiler_output}" >&2

if [ "${exit_code}" -ne 0 ] && [ -n "${INTEROP_CALLS:-}" ]; then
    # The compiler can name a file by its full path, which the caller doesn't need.
    sed "s|$(pwd -P)/||g" "${compiler_output}" | awk -v mode=compile -f "${runner_dir}/bin/program_errors.awk" > "${INTEROP_CALLS}"
fi
rm "${compiler_output}"
[ "${exit_code}" -eq 0 ] || exit "${exit_code}"
exec java -Xshare:auto -XX:TieredStopAtLevel=1 -cp /opt/test-runner/line-trace.jar linetrace.Rewriter Main.java classes
