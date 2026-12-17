import 'dart:math';

class SudokuEngine {
  static const int size = 9;
  static const int boxSize = 3;

  /// Generates a puzzle with exactly one solution, plus that solution.
  /// [difficulty] ranges from 0 (easy) to 1 (hard).
  static SudokuPuzzle generate({double difficulty = 0.5}) {
    final solution = List.generate(size, (_) => List.filled(size, 0));
    _fillGrid(solution);

    final puzzle = [for (final row in solution) List<int>.from(row)];
    final cellsToRemove =
        (size * size * (0.4 + difficulty * 0.4)).toInt();
    _removeNumbers(puzzle, cellsToRemove);

    return SudokuPuzzle(puzzle, solution);
  }

  /// Returns only the puzzle grid of [generate].
  static List<List<int>> generatePuzzle({double difficulty = 0.5}) =>
      generate(difficulty: difficulty).puzzle;

  static bool _fillGrid(List<List<int>> grid) {
    for (int row = 0; row < size; row++) {
      for (int col = 0; col < size; col++) {
        if (grid[row][col] == 0) {
          List<int> numbers = List.generate(size, (i) => i + 1)..shuffle();
          for (int num in numbers) {
            if (isValid(grid, row, col, num)) {
              grid[row][col] = num;
              if (_fillGrid(grid)) return true;
              grid[row][col] = 0;
            }
          }
          return false;
        }
      }
    }
    return true;
  }

  /// Removes up to [count] clues, keeping each removal only if the puzzle
  /// still has a single solution. May remove fewer than [count].
  static void _removeNumbers(List<List<int>> grid, int count) {
    final cells = List.generate(size * size, (i) => i)..shuffle(Random());
    int removed = 0;
    for (final cell in cells) {
      if (removed >= count) break;
      final row = cell ~/ size;
      final col = cell % size;
      final value = grid[row][col];
      grid[row][col] = 0;
      if (countSolutions(grid) == 1) {
        removed++;
      } else {
        grid[row][col] = value;
      }
    }
  }

  /// Counts the solutions of [grid], stopping at [limit].
  /// The givens must not conflict. [grid] is left unchanged.
  static int countSolutions(List<List<int>> grid, {int limit = 2}) {
    // Branch on the empty cell with the fewest candidates.
    int bestRow = -1;
    int bestCol = -1;
    List<int> best = const [];
    for (int row = 0; row < size; row++) {
      for (int col = 0; col < size; col++) {
        if (grid[row][col] != 0) continue;
        final options = [
          for (int n = 1; n <= size; n++)
            if (isValid(grid, row, col, n)) n,
        ];
        if (options.isEmpty) return 0;
        if (bestRow == -1 || options.length < best.length) {
          bestRow = row;
          bestCol = col;
          best = options;
        }
      }
    }
    if (bestRow == -1) return 1;

    int found = 0;
    for (final n in best) {
      grid[bestRow][bestCol] = n;
      found += countSolutions(grid, limit: limit - found);
      grid[bestRow][bestCol] = 0;
      if (found >= limit) break;
    }
    return found;
  }

  static bool isValid(List<List<int>> grid, int row, int col, int num) {
    // Check row
    for (int x = 0; x < size; x++) {
      if (grid[row][x] == num) return false;
    }

    // Check column
    for (int x = 0; x < size; x++) {
      if (grid[x][col] == num) return false;
    }

    // Check 3x3 box
    int startRow = row - row % boxSize;
    int startCol = col - col % boxSize;
    for (int i = 0; i < boxSize; i++) {
      for (int j = 0; j < boxSize; j++) {
        if (grid[i + startRow][j + startCol] == num) return false;
      }
    }

    return true;
  }

  static bool solve(List<List<int>> grid) {
    return _fillGrid(grid);
  }

  static bool isComplete(List<List<int>> grid) {
    for (var row in grid) {
      if (row.contains(0)) return false;
    }
    return true;
  }
}

class SudokuPuzzle {
  final List<List<int>> puzzle;
  final List<List<int>> solution;

  const SudokuPuzzle(this.puzzle, this.solution);
}
