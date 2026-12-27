import static exercism.Maze.*;

public class Main {
    static int walk(int count) {
        int moved = 0;
        for (int i = 0; i < count; i++) {
            move();
            moved += 1;
        }
        return moved;
    }

    static void turnAround() {
        turnLeft();
        String facing = "back\tagain";
    }

    public static void main(String[] args) {
        int total = walk(2);
        turnAround();
        total = total + 1;
    }
}
