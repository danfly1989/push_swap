import sys
def main():
    nums = [int(x) for x in sys.argv[1:]]
    a, b = list(nums), []
    def sw(s):
        if len(s) > 1: s[0], s[1] = s[1], s[0]
    def push(src, dst):
        if src: dst.insert(0, src.pop(0))
    def rot(s):
        if s: s.append(s.pop(0))
    def rrot(s):
        if s: s.insert(0, s.pop())
    ops = {
        "sa": lambda: sw(a), "sb": lambda: sw(b), "ss": lambda: (sw(a), sw(b)),
        "pa": lambda: push(b, a), "pb": lambda: push(a, b),
        "ra": lambda: rot(a), "rb": lambda: rot(b), "rr": lambda: (rot(a), rot(b)),
        "rra": lambda: rrot(a), "rrb": lambda: rrot(b), "rrr": lambda: (rrot(a), rrot(b)),
    }
    for line in sys.stdin.read().split():
        if line not in ops:
            print("Error"); return 1
        ops[line]()
    ok = not b and a == sorted(nums)
    print("OK" if ok else "KO")
    return 0 if ok else 1
sys.exit(main())
