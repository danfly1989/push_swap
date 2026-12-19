#!/usr/bin/env bash
# Functional tests for push_swap.
#   bash tests/run_tests.sh             -> correctness + operation-count tests
#   bash tests/run_tests.sh --valgrind  -> leak/error check under valgrind
# Expects ./push_swap to be built already (make).

set -u
cd "$(dirname "$0")/.." || exit 1

PS=./push_swap
CHECKER="python3 tests/checker.py"
FAILS=0

pass() { echo "  PASS  $1"; }
fail() { echo "  FAIL  $1"; FAILS=$((FAILS + 1)); }

gen() { # gen <count> <seed>: unique random integers, reproducible
	python3 -c "import random; random.seed($2); print(*random.sample(range(-100000, 100000), $1))"
}

if [ ! -x "$PS" ]; then
	echo "push_swap binary not found - run make first"
	exit 1
fi

if [ "${1:-}" = "--valgrind" ]; then
	echo "== valgrind =="
	VG="valgrind --leak-check=full --show-leak-kinds=all --error-exitcode=99 -q"
	for n in 5 100; do
		ARGS=$(gen "$n" 7)
		$VG $PS $ARGS > /dev/null 2>&1
		[ $? -ne 99 ] && pass "no leaks/errors, $n numbers" || fail "valgrind errors, $n numbers"
	done
	for bad in "1 2 a" "1 2 2" "2147483648"; do
		$VG $PS $bad > /dev/null 2>&1
		[ $? -ne 99 ] && pass "no leaks/errors on invalid input '$bad'" || fail "valgrind errors on invalid input '$bad'"
	done
	[ "$FAILS" -eq 0 ] && echo "ALL PASSED" || { echo "$FAILS FAILED"; exit 1; }
	exit 0
fi

echo "== error handling =="
for bad in "1 2 a" "1 2 2" "2147483648" "-2147483649" "1 +"; do
	out=$($PS $bad 2>/tmp/ps_err); rc=$?
	if [ $rc -ne 0 ] && [ -z "$out" ] && grep -q "Error" /tmp/ps_err; then
		pass "rejects '$bad'"
	else
		fail "should reject '$bad' (rc=$rc)"
	fi
done

echo "== trivial inputs =="
out=$($PS 2>&1); rc=$?
[ $rc -eq 0 ] && [ -z "$out" ] && pass "no arguments: no output" || fail "no arguments (rc=$rc, out='$out')"
out=$($PS 42 2>&1)
[ -z "$out" ] && pass "single number: no output" || fail "single number should print nothing"
out=$($PS 1 2 3 4 5 2>&1)
[ -z "$out" ] && pass "already sorted: no output" || fail "already sorted should print nothing"

echo "== sorting correctness + operation ceilings =="
# Ceilings are regression guards set just above the measured baseline,
# not claims of optimality (see README).
check_size() { # check_size <count> <max_ops> <seeds>
	local n=$1 max=$2 seeds=$3 s ARGS OUT OPS RES worst=0 bad=0
	for s in $(seq 1 "$seeds"); do
		ARGS=$(gen "$n" "$s")
		OUT=$($PS $ARGS)
		OPS=$(echo "$OUT" | grep -c .)
		RES=$(echo "$OUT" | $CHECKER $ARGS)
		[ "$OPS" -gt "$worst" ] && worst=$OPS
		[ "$RES" != "OK" ] && bad=$((bad + 1))
		[ "$OPS" -gt "$max" ] && bad=$((bad + 1))
	done
	if [ "$bad" -eq 0 ]; then
		pass "$n numbers x $seeds seeds: sorted, worst case $worst ops (ceiling $max)"
	else
		fail "$n numbers: $bad problem(s) (sorted? ops <= $max? worst seen $worst)"
	fi
}
check_size 2 3 20
check_size 3 3 20
check_size 5 12 20
check_size 100 1500 10
check_size 500 17500 5

echo
[ "$FAILS" -eq 0 ] && echo "ALL PASSED" || { echo "$FAILS FAILED"; exit 1; }
