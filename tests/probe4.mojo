from std.collections import List

@fieldwise_init
struct Foo(Copyable, Movable, ImplicitlyCopyable):
    var s: String
    var n: Int

struct Bar(Copyable, Movable, ImplicitlyCopyable):
    var items: List[Int]

def mk() -> Foo:
    return Foo("hi", 1)

def main() raises:
    var a = mk()
    var b = a
    print(b.s, b.n)
    var x = List[Foo]()
    x.append(Foo("a", 1))
    var c = x[0]
    c.n = 5
    print(x[0].n, c.n)
