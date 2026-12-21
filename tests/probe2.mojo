from std.collections import List

@fieldwise_init
struct H(Movable, Copyable):
    var x: Int
    var a: Int

struct Box(Movable, Copyable):
    var hs: List[H]
    var name: String

    def __init__(out self):
        self.hs = List[H]()
        self.name = "box"

    def add(mut self, x: Int, a: Int):
        self.hs.append(H(x, a))

    def mark(mut self, i: Int):
        self.hs[i].a = 99

    def drop(mut self, i: Int):
        var n = List[H]()
        for k in range(len(self.hs)):
            if k != i:
                n.append(self.hs[k].copy())
        self.hs = n^

    def first(self) -> Int:
        return self.hs[0].a


def pair() -> Tuple[Int, String]:
    return (7, "ok")


def mix(c: UInt32) -> UInt32:
    var r = (c >> 16) & 0xFF
    var g = (c >> 8) & 0xFF
    var b = c & 0xFF
    return 0xFF000000 | (r << 16) | (g << 8) | b


def main() raises:
    var b = Box()
    b.add(5, 1)
    b.add(6, 2)
    b.mark(0)
    print("first", b.first(), len(b.hs))
    b.drop(0)
    print("after", b.first(), len(b.hs))
    var (v, s) = pair()
    print(v, s, mix(0xFF181A1F))
    var names = List[String]()
    names.append("alpha")
    names.append("beta")
    for i in range(len(names)):
        print(i, names[i])
