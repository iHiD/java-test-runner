import static exercism.Maze.*;

public class Main {
    static void step() {
        move();
        System.out.println("moved");
    }

    public static void main(String[] args) {
        System.out.println("Starting");
        step();
        System.out.print("a\t"); System.out.println("b\\c");
        System.out.printf("%d moves", 3);
    }
}
