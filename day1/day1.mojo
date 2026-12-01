
def main() raises:
    var data: String
    with open("./input.md", "r") as fi:
        data = fi.read()

    var first: List[Int] = [1,1,10000,1]
    var second: List[Int] = [1,1,10000,2]
    var third: List[Int] = [1,1,10000,3]
    var list = data.splitlines()
    for x in range(len(list)):
        var counter: Int = list.count(list[x])
        if counter > first[0]:
            first[0] = counter
            first[1] = Int(list[x])
        elif counter > second[0] and Int(list[x]) != first[1]:
            second[0] = counter
            second[1] = Int(list[x])
        elif counter > third[0] and Int(list[x]) != first[1] and Int(list[x]) != second[1]:
            third[0] = counter
            third[1] = Int(list[x])
        # -----
        if counter < first[2]:
            second[2] = first[2]
            second[3] = first[3]
            first[2] = counter
            first[3] = Int(list[x])
        elif counter < second[2] and Int(list[x]) != first[3] and Int(list[x]) != third[3]:
            third[2] = second[2]
            third[3] = second[3]
            second[2] = counter
            second[3] = Int(list[x])
        elif counter < third[2] and Int(list[x]) != first[3] and Int(list[x]) != second[3]:
            third[2] = counter
            third[3] = Int(list[x])


    var solution_one: Int = first[1]*second[1]*third[1]
    var solution_two: Int = first[3]*second[3]*third[3]
    print(first)
    print(second)
    print(third)
    print(solution_one)
    print(solution_two)
    
    # print(list.count("232"))    
