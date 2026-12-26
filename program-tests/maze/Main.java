import static exercism.Maze.*;

public class Main {
    public static void main(String[] args) {
        move();
        turnLeft();
        if (canMove()) {
            move();
        }
        System.out.println("Finished");
    }
}
