package exercism;

import java.io.BufferedReader;
import java.io.FileReader;
import java.io.FileWriter;
import java.io.IOException;
import java.io.PrintWriter;
import java.io.UncheckedIOException;

public final class Interop {
    private static final PrintWriter CALLS;
    private static final BufferedReader REPLIES;

    static {
        try {
            CALLS = new PrintWriter(new FileWriter(System.getenv("INTEROP_CALLS")), true);
            REPLIES = new BufferedReader(new FileReader(System.getenv("INTEROP_REPLIES")));
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
        send("program_started", 0);
    }

    private Interop() {
    }

    public static String exec(String name, Object... args) {
        // Two frames up is the student's code: it called the generated function, which called this.
        return send(name, new Throwable().getStackTrace()[2].getLineNumber(), args);
    }

    private static String send(String name, int line, Object... args) {
        var call = new StringBuilder(name).append('\t').append(line);
        for (var arg : args) {
            call.append('\t').append(arg);
        }
        CALLS.print(call.append('\n'));
        CALLS.flush();

        String[] reply;
        try {
            var text = REPLIES.readLine();
            reply = (text == null ? "" : text).split("\t", 2);
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
        if (reply[0].equals("done")) {
            System.exit(0);
        }
        if (!reply[0].equals("ok")) {
            System.exit(1);
        }
        return reply.length > 1 ? reply[1] : "";
    }
}
