# push_swap

[![CI](https://github.com/danfly1989/push_swap/actions/workflows/ci.yml/badge.svg)](https://github.com/danfly1989/push_swap/actions/workflows/ci.yml)

My push_swap project from 42 Berlin: sort a stack of integers using only a second stack and a fixed set of operations (`sa sb ss pa pb ra rb rr rra rrb rrr`), printing the operations to stdout.

## Build and run

    make
    ./push_swap 3 2 5 1 4
    ./push_swap "3 2 5 1 4"

Invalid input (non-numbers, duplicates, values outside the `int` range) prints `Error` to stderr and exits with a non-zero status.

## Approach

Cost-based insertion in the style of the "Turk" algorithm: push elements from A to B, always choosing the move with the lowest rotation cost, until three remain; sort those three; then insert the elements of B back into A at their correct positions.

## Continuous integration

Every push and pull request runs three GitHub Actions jobs (`.github/workflows/ci.yml`):

- **Build & test**, on both gcc and clang: compiles with `-Wall -Wextra -Werror`, then runs `tests/run_tests.sh`, which covers error handling, trivial inputs, and sorting correctness on random inputs of 2, 3, 5, 100 and 500 numbers (fixed seeds, so runs are reproducible). Sorting is verified by `tests/checker.py`, a small independent checker that replays the printed operations.
- **Memory check**: runs the program under valgrind on valid and invalid inputs and fails on leaks or memory errors.
- **Norminette**: reports 42 norm violations. This job is informational and does not fail the build, because the repository does not fully pass the norm yet.

### Operation-count ceilings

The tests also set a ceiling on the number of operations (for example 1500 for 100 numbers and 17500 for 500 numbers). These are regression guards placed just above the current worst case I measured, not a claim of optimality: the current implementation is above the 42 benchmark targets for 500 numbers, and tightening the ceilings as the algorithm improves is the plan.

## Layout

    src/          push_swap sources
    libft/        libft, ft_printf, get_next_line
    tests/        run_tests.sh, checker.py
    checker_linux 42's provided checker binary (used for manual testing)
