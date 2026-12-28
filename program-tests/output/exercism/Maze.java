package exercism;

public final class Maze {
    private Maze() {
    }

    public static void move() {
        Interop.exec("move");
    }

    public static void turnLeft() {
        Interop.exec("turn_left");
    }

    public static boolean canMove() {
        return Interop.exec("can_move").equals("true");
    }
}
