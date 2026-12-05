# [1->9] [7] [9] [*5] [bksp] [*9] [oct] [/3] [0->4]

from std.collections import Set

@fieldwise_init
struct Microwave(Intable, Writable):
    var i: Int

    def write_to(self, mut writer: Some[Writer]):
        writer.write(self.i)
    
    def __int__(self) -> Int:
        return self.i
    
    def mut5(mut self): self.i = self.i*5
    def mut9(mut self): self.i = self.i*9
    def div3(mut self): self.i = self.i//3
    def app7(mut self): self.i = self.i*10+7
    def app9(mut self): self.i = self.i*10+9
    def bksp(mut self): self.i = self.i//10
    
    def octa(mut self):
        var result = 0
        var place = 1
        var rest = self.i
        while rest > 0:
            result += (rest % 8) * place
            place *= 10
            rest //= 8
        self.i = result
        
    def cov4(mut self):
        var result = 0
        var place = 1
        var rest = self.i
        while True:
            var d = rest % 10
            if d == 0:
                d = 4
            result += d * place
            rest //= 10
            place *= 10
            if rest == 0:
                break
        self.i = result
        
    def cov9(mut self): 
        var result = 0
        var place = 1
        var rest = self.i
        while True:
            var d = rest % 10
            if d == 1:
                d = 9
            result += d * place
            rest //= 10
            place *= 10
            if rest == 0:
                break
        self.i = result

        
def next_value(button: Int, v: Int) -> Int:
    var mw = Microwave(v)
    match button:
        case 0:
            mw.cov9()
        case 1:
            mw.app7()
        case 2:
            mw.app9()
        case 3:
            mw.mut5()
        case 4:
            mw.bksp()
        case 5:
            mw.mut9()
        case 6:
            mw.octa()
        case 7:
            mw.div3()
        case 8:
            mw.cov4()
        case _:
            pass
    return mw.i
    

def main() raises:

    comptime combos: Int = 3
    var parse: Set[Int] = {0}
    var options: Set[Int] = {0}
    
    for _ in range(combos):
        var next = Set[Int]()
        for v in parse:
            for b in range(9):
                next.add(next_value(b, v))
        for v in next:
            options.add(v)
        parse = next^

    var total_one = 0
    for v in options:
        total_one += v
    print(total_one)

    comptime limit: Int = 9999
    var prev_size = len(options)
    
    while True:
        var next = Set[Int]()
        for v in parse:
            for b in range(9):
                var val = next_value(b,v)
                if val <= limit:
                    next.add(val)
        for v in next:
            options.add(v)
        var new_size = len(options)
        if new_size == prev_size:
            break
        prev_size = new_size
        parse = next^

    var total_two = 0
    for v in options:
        total_two += v

    print (total_two)
