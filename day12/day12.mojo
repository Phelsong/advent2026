from std.collections.deque import Deque


comptime GRID = 19  # every room is a GRID x GRID grid
comptime CELLS = GRID * GRID # 361
comptime SIDES = 4
comptime NSTATES = CELLS * SIDES # 1444
comptime MAXROOMS = 40
comptime MAXLEVEL = 10  # levels 0 (mundane shape) .. 9 (the workshop)

comptime NORTH = 0
comptime SOUTH = 1
comptime WEST = 2
comptime EAST = 3

comptime INF = 1 << 62


# --- tiny helpers -----------------------------------------------------------


def opposite(side: Int) -> Int:
    if side == NORTH:
        return SOUTH
    if side == SOUTH:
        return NORTH
    if side == WEST:
        return EAST
    return WEST


def door_row(side: Int) -> Int:
    if side == NORTH:
        return 0
    if side == SOUTH:
        return GRID - 1
    return GRID // 2


def door_col(side: Int) -> Int:
    if side == WEST:
        return 0
    if side == EAST:
        return GRID - 1
    return GRID // 2


def step_row(side: Int) -> Int:
    if side == NORTH:
        return -1
    if side == SOUTH:
        return 1
    return 0


def step_col(side: Int) -> Int:
    if side == WEST:
        return -1
    if side == EAST:
        return 1
    return 0


def grid_list(n: Int) -> List[Int64]:
    """A distance array of n entries, all INF."""
    var dist = List[Int64](capacity=n)
    for _ in range(n):
        dist.append(INF)
    return dist^


#   grids[row * GRID + col]  child room index at that cell of the name grid
#   shapes[row * GRID + col] 1 = floor, 0 = wall
#   costs[(level, room)]     4x4 matrix: door-to-door cost; INF = no such path
struct Workshop:
    var nrooms: Int
    var char_to_room: List[Int8]  # indexed by character code, -1 = unseen
    var grids: List[Int16]
    var shapes: List[UInt8]
    var costs: List[Int64]

    def __init__(out self):
        self.nrooms = 0
        self.char_to_room = List[Int8](capacity=256)
        for _ in range(256):
            self.char_to_room.append(-1)
        self.grids = List[Int16](capacity=MAXROOMS * CELLS)
        self.shapes = List[UInt8](capacity=MAXROOMS * CELLS)
        for _ in range(MAXROOMS * CELLS):
            self.grids.append(-1)
            self.shapes.append(0)
        self.costs = List[Int64](capacity=MAXLEVEL * MAXROOMS * SIDES * SIDES)
        for _ in range(MAXLEVEL * MAXROOMS * SIDES * SIDES):
            self.costs.append(INF)

    def room_of(mut self, ch: Int) -> Int:
        var idx = Int(self.char_to_room[ch])
        if idx < 0:
            idx = self.nrooms
            self.char_to_room[ch] = Int8(idx)
            self.nrooms += 1
        return idx

    def child_room(self, room: Int, row: Int, col: Int) -> Int:
        return Int(self.grids[room * CELLS + row * GRID + col])

    def is_floor(self, room: Int, row: Int, col: Int) -> Bool:
        return self.shapes[room * CELLS + row * GRID + col] != 0

    def cost(self, level: Int, room: Int, p: Int, q: Int) -> Int64:
        var slot = (level * MAXROOMS + room) * SIDES * SIDES + p * SIDES + q
        return self.costs[slot]

    def set_cost(mut self, level: Int, room: Int, p: Int, q: Int, v: Int64):
        var slot = (level * MAXROOMS + room) * SIDES * SIDES + p * SIDES + q
        self.costs[slot] = v

    def parse(mut self, var content: String) raises:
        var spans: List = content.splitlines()
        var lines = List[String](capacity=len({spans}))
        for span in spans:
            lines.append(String(span))
        var i = 0
        while i < len(lines):
            var line = String(lines[i])
            if line.byte_length() > 6 and line[byte=0] == "R":
                var room = self.room_of(ord(line[byte=6]))
                i += 1
                i = self._skip_blank(lines, i)
                i = self._read_grid(room, lines, i)
                i = self._skip_blank(lines, i)
                i = self._read_shape(room, lines, i)
            else:
                i += 1

    def _skip_blank(self, lines: List[String], start: Int) -> Int:
        var i = start
        while i < len(lines) and lines[i].byte_length() == 0:
            i += 1
        return i

    def _read_grid(mut self, room: Int, lines: List[String], start: Int) -> Int:
        var i = start
        for row in range(GRID):
            var text = String(lines[i])
            i += 1
            for col in range(GRID):
                self.grids[room * CELLS + row * GRID + col] = Int16(
                    self.room_of(ord(text[byte=col]))
                )
        return i

    def _read_shape(
        mut self, room: Int, lines: List[String], start: Int
    ) -> Int:
        var i = start
        for row in range(GRID):
            var text = String(lines[i])
            i += 1
            for col in range(GRID):
                var floor = 1 if text[byte=col] == "." else 0
                self.shapes[room * CELLS + row * GRID + col] = UInt8(floor)
        return i


    def solve_mundane(mut self, room: Int) raises:
        """BFS inside room's wall shape between its four middle doors."""
        for a in range(SIDES):
            var dist = grid_list(CELLS)
            var queue = Deque[Int]()
            var start = door_row(a) * GRID + door_col(a)
            dist[start] = 0
            queue.append(start)
            while len(queue) > 0:
                var cur = queue.popleft()
                var row = cur // GRID
                var col = cur % GRID
                var d = dist[cur]
                for side in range(SIDES):
                    var r2 = row + step_row(side)
                    var c2 = col + step_col(side)
                    if r2 < 0 or r2 >= GRID or c2 < 0 or c2 >= GRID:
                        continue
                    if not self.is_floor(room, r2, c2):
                        continue
                    var nxt = r2 * GRID + c2
                    if d + 1 < dist[nxt]:
                        dist[nxt] = d + 1
                        queue.append(nxt)
            for b in range(SIDES):
                var door = door_row(b) * GRID + door_col(b)
                self.set_cost(0, room, a, b, dist[door])


    def solve_recursive(mut self, level: Int, room: Int) raises:
        """Dijkstra's over room's name grid of level-(level-1) children.
        """
        for entry in range(SIDES):
            var dist = grid_list(NSTATES)
            var queue = Deque[Int]()

            if entry == NORTH or entry == SOUTH:
                var brow = 0 if entry == NORTH else GRID - 1
                for col in range(GRID):
                    self._seed(dist, queue, brow, col, entry)
            else:
                var bcol = 0 if entry == WEST else GRID - 1
                for row in range(GRID):
                    self._seed(dist, queue, row, bcol, entry)

            while len(queue) > 0:
                var cur = queue.popleft()
                var d = dist[cur]
                var side = cur % SIDES
                var cell = cur // SIDES
                var ci = cell // GRID
                var cj = cell % GRID

                var child = self.child_room(room, ci, cj)
                for q in range(SIDES):
                    if q == side:
                        continue
                    var inner = self.cost(level - 1, child, side, q)
                    if inner == INF:
                        continue
                    self._relax(dist, queue, cell * SIDES + q, d + inner)

                var r2 = ci + step_row(side)
                var c2 = cj + step_col(side)
                if r2 < 0 or r2 >= GRID or c2 < 0 or c2 >= GRID:
                    var best = self.cost(level, room, entry, side)
                    if best == INF or d < best:
                        self.set_cost(level, room, entry, side, d)
                else:
                    self._relax(
                        dist,
                        queue,
                        (r2 * GRID + c2) * SIDES + opposite(side),
                        d + 1,
                    )

    def _seed(
        self,
        mut dist: List[Int64],
        mut queue: Deque[Int],
        row: Int,
        col: Int,
        side: Int,
    ):
        var state = (row * GRID + col) * SIDES + side
        dist[state] = 0
        queue.append(state)

    def _relax(
        mut self,
        mut dist: List[Int64],
        mut queue: Deque[Int],
        state: Int,
        cost: Int64,
    ):
        if cost < dist[state]:
            dist[state] = cost
            queue.append(state)


    def solve(mut self, root: Int, levels: Int) raises -> Int64:
        for room in range(self.nrooms):
            self.solve_mundane(room)
        for level in range(1, levels + 1):
            for room in range(self.nrooms):
                self.solve_recursive(level, room)
        return self.cost(levels, root, WEST, EAST)


def main() raises:
    var content = open("input.md", "r").read()
    var workshop = Workshop()
    workshop.parse(content^)

    var root = workshop.room_of(ord("T"))
    print(workshop.solve(root, 9))
