from std.math import max, min

comptime ITEM: Int = 2026
comptime INF: Int = 1 << 60


@fieldwise_init
struct Instr(Copyable, Movable):
    var add: Bool
    var x: Int
    var cond: Bool
    var cond_less: Bool
    var y: Int


@fieldwise_init
struct Interval(Copyable, Movable):
    var lo: Int
    var hi: Int


def parse(line: String) raises -> Instr:
    var tokens = line.split(" ")
    var end = len(tokens)
    if len(tokens) > 5 and String(tokens[len(tokens) - 4]) == "if":
        end = len(tokens) - 4
        var _less = String(tokens[len(tokens) - 2]) == "<"
        var y = Int(String(tokens[len(tokens) - 1]))
        var add = String(tokens[3]) == "+"
        var x: Int
        if add:
            x = Int(String(tokens[end - 1]))
        else:
            x = Int(String(tokens[2]))
        return Instr(add, x, True, _less, y)
    var add = String(tokens[3]) == "+"
    var x: Int
    if add:
        x = Int(String(tokens[end - 1]))
    else:
        x = Int(String(tokens[2]))
    return Instr(add, x, False, False, 0)


def run(instrs: List[Instr], acc: Int) -> Int:
    var a = acc
    for ins in instrs:
        if ins.cond:
            if ins.cond_less:
                if not a < ins.y:
                    continue
            else:
                if not a > ins.y:
                    continue
        if ins.add:
            a = a + ins.x
        else:
            a = ins.x - a
    return a


def append_interval(mut intervals: List[Interval], lo: Int, hi: Int):
    if lo <= hi:
        intervals.append(Interval(lo, hi))


def compress(mut src: List[Interval]) -> List[Interval]:
    var out: List[Interval] = []
    for iv in src:
        var lo = iv.lo
        var hi = iv.hi
        if lo > hi:
            continue
        var changed = True
        while changed:
            changed = False
            for j in range(len(out)):
                if lo <= out[j].hi + 1 and out[j].lo <= hi + 1:
                    var o = out.pop(j)
                    lo = min(lo, o.lo)
                    hi = max(hi, o.hi)
                    changed = True
                    break
        out.append(Interval(lo, hi))
    return out^


def inverse_intervals(instrs: List[Instr], target: Int) raises -> List[Interval]:
    var intervals: List[Interval] = [Interval(target, target)]
    for j in range(len(instrs)):
        var ins = instrs[len(instrs) - 1 - j].copy()
        var nxt: List[Interval] = []
        for iv in intervals:
            var a = iv.lo
            var b = iv.hi
            var plo: Int
            var phi: Int
            if ins.add:
                plo = a - ins.x
                phi = b - ins.x
            else:
                plo = ins.x - b
                phi = ins.x - a
            if ins.cond:
                var tlo = -INF if ins.cond_less else ins.y + 1
                var thi = ins.y - 1 if ins.cond_less else INF
                append_interval(nxt, max(plo, tlo), min(phi, thi))
                # skipped branch: value passes through unchanged
                var flo = ins.y if ins.cond_less else -INF
                var fhi = INF if ins.cond_less else ins.y
                append_interval(nxt, max(a, flo), min(b, fhi))
            else:
                append_interval(nxt, plo, phi)
        intervals = compress(nxt)
    return intervals^


def count_inverse(instrs: List[Instr], target: Int) raises -> Int:
    var count: Int = 0
    for x in inverse_intervals(instrs, target):
        assert x.lo > -INF and x.hi < INF, "unbounded solution set"
        count += x.hi - x.lo + 1
    return count


def load_instrs() raises -> List[Instr]:
    var content = open("input.md", "r").read()
    var instrs: List[Instr] = []
    for line in content.splitlines():
        if line.byte_length() > 0:
            instrs.append(parse(String(line)))
    return instrs^


def main() raises:
    var instrs = load_instrs()
    print(run(instrs, ITEM))
    print(count_inverse(instrs, ITEM))
