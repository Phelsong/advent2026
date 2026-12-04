from std.math import max
from std.bit import pop_count, count_trailing_zeros
from std.time import perf_counter


struct Grid(Copyable, Movable):
    """A parsed map: each row packed into `words_per_row` words, bit c = column c."""

    var rows: Int
    var cols: Int
    var words_per_row: Int
    var bits: List[UInt64]

    def __init__(out self, rows: Int, cols: Int, words_per_row: Int, var bits: List[UInt64]):
        self.rows = rows
        self.cols = cols
        self.words_per_row = words_per_row
        self.bits = bits^

def count_squares(grid: Grid, d: Int) -> Int:
    var stride = grid.words_per_row
    var word_shift = d // 64
    var bit_shift = d % 64

    var buf = List[UInt64]()
    for _ in range(stride):
        buf.append(0)

    var total: UInt64 = 0
    for r in range(grid.rows - d):
        var row_a = r * stride
        var row_b = (r + d) * stride

        for w in range(stride):
            buf[w] = grid.bits[row_a + w] & grid.bits[row_b + w]

        for w in range(stride):
            var src = buf[w + word_shift] if w + word_shift < stride else 0
            var piece = src
            if bit_shift > 0:
                var hi = buf[w + word_shift + 1] if w + word_shift + 1 < stride else 0
                piece = (src >> UInt64(bit_shift)) | (hi << UInt64(64 - bit_shift))
            total += pop_count(buf[w] & piece)
    return Int(total)

@always_inline
def is_tree(grid: Grid, x: Int, y: Int) -> Bool:
    if x < 0 or y < 0 or x >= grid.cols or y >= grid.rows:
        return False
    var stride = grid.words_per_row
    return (grid.bits[y * stride + x // 64] >> UInt64(x % 64)) & 1 == 1

def v2_check_squares(grid: Grid) -> Int:
    var xs = List[Int]()
    var ys = List[Int]()
    for y in range(grid.rows):
        var base = y * grid.words_per_row
        for w in range(grid.words_per_row):
            var word = grid.bits[base + w]
            while word != 0:
                var t = count_trailing_zeros(word)
                xs.append(w * 64 + Int(UInt64(t)))
                ys.append(y)
                word &= word - 1  # clear the lowest set bit

    var diagonals: Int = 0
    var n = len(xs)
    for i in range(n):
        var x1 = xs[i]
        var y1 = ys[i]
        for j in range(i + 1, n):
            var x2 = xs[j]
            var y2 = ys[j]
            var dx = x2 - x1
            var dy = y2 - y1
            if (dx - dy) % 2 != 0:
                continue 
            var bx = (x1 + x2 - dy) // 2
            var by = (y1 + y2 + dx) // 2
            var cx = (x1 + x2 + dy) // 2
            var cy = (y1 + y2 - dx) // 2
            if is_tree(grid, bx, by) and is_tree(grid, cx, cy):
                diagonals += 1
    return diagonals // 2

 
def main() raises:
    var content = open("input.md", "r").read()

    var lines: List = content.splitlines()


    var rows = len(lines)
    var cols: Int = 0
    for line in lines:
        cols = max(cols, line.byte_length())

    var words_per_row = (cols + 63) // 64
    var bits = List[UInt64]()
    for _ in range(rows * words_per_row):
        bits.append(0)

    for r in range(rows):
        var line = lines[r]
        for c in range(line.byte_length()):
            if line[byte=c] == "#":
                bits[r * words_per_row + (c // 64)] |= 1 << UInt64(c % 64)

    var grid = Grid(rows, cols, words_per_row, bits^)

    var total_one = 0
    for x in range(1, grid.rows):
        total_one += count_squares(grid, x)

    print(total_one)

    var total_two = v2_check_squares(grid)
    print(total_two)



