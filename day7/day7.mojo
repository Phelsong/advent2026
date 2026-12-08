
@fieldwise_init
struct Node(Movable,Copyable):
    var name: String
    var x: Int
    var y: Int
    var left: String
    var right: String
    var known: Bool

def parse_coord(ref line:String) raises -> Node:
    var chunks: List = line.split(" ")
    var coords: List = chunks[3].split(",")
    return Node(String(chunks[0]), Int(coords[0]), Int(coords[1]), "", "", True)

def parse_line(ref line:String) raises -> Node:
    var chunks: List = line.split(" ")
    var x: Int = 0
    var y: Int = 0
    var le: String = ""
    var ri: String = ""
    if chunks[2].find(",") > 0:
        var coords: List = chunks[2].split(",")
        x = Int(coords[0])
        y = Int(coords[1])
        ri = String(chunks[4]) 
    else:
        le = String(chunks[3])
        ri = String(chunks[5])
    return Node(String(chunks[0]), x, y, le, ri, False)

def find_shovel(mut tree: List[Node], idx: Int) raises:
    var index = Dict[String, Int]()
    for i,x in enumerate(tree):
        index.setdefault(x.name, i)

    var progress = True
    while not tree[idx].known and progress:
        progress = False
        for i in range(len(tree)):
            ref n = tree[i]
            if n.known:
                continue
            if n.left == "":
                if n.right in index and tree[index[n.right]].known:
                    ref p = tree[index[n.right]]
                    n.x += p.x
                    n.y += p.y
                    n.known = True
                    progress = True
            else:
                if (
                    n.left in index
                    and n.right in index
                    and tree[index[n.left]].known
                    and tree[index[n.right]].known
                ):
                    ref a = tree[index[n.left]]
                    ref b = tree[index[n.right]]
                    n.x = (a.x + b.x) // 2
                    n.y = (a.y + b.y) // 2
                    n.known = True
                    progress = True
    print(tree[idx].x, ",", tree[idx].y, sep="")

        
def main() raises:
    var content = open("input.md", "r").read()
    var lines: List = content.splitlines()

    var tree: List[Node] = []
    var shovel_idx: Int = 0
    
    for x in lines:
        if x[byte=x.byte_length()-1].is_ascii_digit():
            tree.append(parse_coord(String(x)))
        else:
            tree.append(parse_line(String(x)))
            if x.startswith("SHOVEL"):
                shovel_idx = len(tree)-1
    find_shovel(tree, shovel_idx)
