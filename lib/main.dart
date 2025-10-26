import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const SnakeApp());
}

class SnakeApp extends StatelessWidget {
  const SnakeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: SnakeGame(),
      debugShowCheckedModeBanner: false,
    );
  }
}

enum Direction { up, down, left, right }

class SnakeGame extends StatefulWidget {
  const SnakeGame({super.key});

  @override
  State<SnakeGame> createState() => _SnakeGameState();
}

class _SnakeGameState extends State<SnakeGame> {
  final int rows = 20;
  final int cols = 20;
  final int speed = 200; // milliseconds per move
  List<Point<int>> snake = [const Point(10, 10)];
  late Point<int> food;
  Direction direction = Direction.right;
  Timer? timer;
  int score = 0;
  bool isGameOver = false;

  @override
  void initState() {
    super.initState();
    spawnFood();
    startGame();
  }

  void startGame() {
    timer = Timer.periodic(Duration(milliseconds: speed), (t) {
      setState(moveSnake);
    });
  }

  void spawnFood() {
    final random = Random();
    food = Point(random.nextInt(cols), random.nextInt(rows));
  }

  void moveSnake() {
    if (isGameOver) return;

    Point<int> newHead;

    switch (direction) {
      case Direction.up:
        newHead = Point(snake.first.x, snake.first.y - 1);
        break;
      case Direction.down:
        newHead = Point(snake.first.x, snake.first.y + 1);
        break;
      case Direction.left:
        newHead = Point(snake.first.x - 1, snake.first.y);
        break;
      case Direction.right:
        newHead = Point(snake.first.x + 1, snake.first.y);
        break;
    }

    // Check collision with walls or itself
    if (newHead.x < 0 ||
        newHead.y < 0 ||
        newHead.x >= cols ||
        newHead.y >= rows ||
        snake.contains(newHead)) {
      gameOver();
      return;
    }

    snake.insert(0, newHead);

    if (newHead == food) {
      score++;
      spawnFood();
    } else {
      snake.removeLast();
    }
  }

  void gameOver() {
    timer?.cancel();
    setState(() => isGameOver = true);
  }

  void resetGame() {
    setState(() {
      snake = [const Point(10, 10)];
      direction = Direction.right;
      score = 0;
      isGameOver = false;
      spawnFood();
      startGame();
    });
  }

  void changeDirection(Direction newDir) {
    if ((direction == Direction.left && newDir == Direction.right) ||
        (direction == Direction.right && newDir == Direction.left) ||
        (direction == Direction.up && newDir == Direction.down) ||
        (direction == Direction.down && newDir == Direction.up))
        
      return;

    setState(() => direction = newDir);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final cellSize = size.width / cols;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          const SizedBox(height: 40),
          Text('Score: $score',
              style: const TextStyle(color: Colors.white, fontSize: 20)),
          const SizedBox(height: 10),
          Container(
            width: cellSize * cols,
            height: cellSize * rows,
            decoration: BoxDecoration(
                color: Colors.grey[900],
                border: Border.all(color: Colors.grey.shade800)),
            child: Stack(
              children: [
                // Snake
                for (var p in snake)
                  Positioned(
                    left: p.x * cellSize,
                    top: p.y * cellSize,
                    child: Container(
                      width: cellSize,
                      height: cellSize,
                      color: Colors.green,
                    ),
                  ),
                // Food
                Positioned(
                  left: food.x * cellSize,
                  top: food.y * cellSize,
                  child: Container(
                    width: cellSize,
                    height: cellSize,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (isGameOver)
            Column(
              children: [
                const Text("Game Over!",
                    style: TextStyle(color: Colors.red, fontSize: 24)),
                ElevatedButton(
                    onPressed: resetGame, child: const Text("Play Again"))
              ],
            ),
          const Spacer(),
          buildControllers(),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget buildControllers() {
    return Column(
      children: [
        IconButton(
          icon: const Icon(Icons.keyboard_arrow_up, color: Colors.white, size: 40),
          onPressed: () => changeDirection(Direction.up),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon:
                  const Icon(Icons.keyboard_arrow_left, color: Colors.white, size: 40),
              onPressed: () => changeDirection(Direction.left),
            ),
            const SizedBox(width: 40),
            IconButton(
              icon:
                  const Icon(Icons.keyboard_arrow_right, color: Colors.white, size: 40),
              onPressed: () => changeDirection(Direction.right),
            ),
          ],
        ),
        IconButton(
          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 40),
          onPressed: () => changeDirection(Direction.down),
        ),
      ],
    );
  }
}
