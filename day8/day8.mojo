# Seed: krtmwjgn
# Password start: 1268
# Password length: 16

def extend(ref seed: String, target_length: Int) raises -> String:
    var s: String = seed
    var step = 1
    while s.byte_length() < target_length:
        var chunk = ""
        for i in range(step):
            chunk = s[byte=step - 1 + i] + chunk
            # print(chunk)
        s += chunk
        step += 1
    return s

def main() raises:
    comptime seed: String = "krtmwjgn"
    comptime start: Int = 1268
    comptime plength: Int = 16
    comptime max_seed: Int = ((seed.byte_length()+1) * seed.byte_length())/2

    var extended = extend(seed, start - 1 + plength)
    print(extended[byte=start - 1:start - 1 + plength])

    comptime start_two: Int = 100000000001268

    # var extended_two = extend(seed, start_two - 1 + plength)
    # print(extended_two[byte=start_two - 1:start_two - 1 + plength])

# ngtrwmtgjwmkktrw
# ggmkngjwrtkngjmw
