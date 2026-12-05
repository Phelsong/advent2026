def min_instructions(imm chars: List[Int]) -> Int:
    var n = len(chars)

    for k in range(1, n + 1):
        var class_char = List[Int]()
        for _ in range(k):
            class_char.append(-1)

        var valid = True
        for i in range(n):
            var c = chars[i]
            if c == 63:
                continue
            var cls = i % k
            if class_char[cls] == -1:
                class_char[cls] = c
            elif class_char[cls] != c:
                valid = False
                break
        if valid:
            return k

    return n


def to_codes(imm s: String) raises -> List[Int]:
    var chars = List[Int]()
    for cp in s.codepoints():
        chars.append(Int(cp))
    return chars^


def main() raises:
    var content = open("input.md", "r").read().splitlines()

    var total: Int = 0
    for line in content:
        if line.byte_length() > 0:
            total += min_instructions(to_codes(String(line)))

    print(total)

    var full = String("")
    for line in content:
        full += String(line)
    var total_two = min_instructions(to_codes(full))

    print(total_two)
