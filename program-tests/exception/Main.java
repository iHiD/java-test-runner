import static exercism.Maze.*;

public class Main {
    static int first(int[] steps) {
        return steps[3];
    }

    static int count(int[] steps) {
        return first(steps) + 1;
    }

    public static void main(String[] args) {
        move();
        System.out.println(count(new int[] {1, 2}));
    }
}
