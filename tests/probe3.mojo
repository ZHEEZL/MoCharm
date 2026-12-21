def main() raises:
    var s = "hello world"
    var a = s.find("lo")
    print("a", a)
    var b = s.find("zz")
    print("b", b)
    try:
        print("cmp", a < 0)
    except e:
        print("cmp error", e)
    try:
        var c: Int = s.find("lo")
        print("c", c)
    except e:
        print("conv error", e)
    try:
        print("eq", a == -1)
    except e:
        print("eq error", e)
    try:
        print("or", a.or_default(-1))
    except e:
        print("or error", e)
    var needle = "lo"
    var d = s.find(needle)
    print("d", d)
