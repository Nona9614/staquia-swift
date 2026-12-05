@testable import NonaStaquia
import Testing

/// The port of the JavaScript `number/compare.test.ts` and `number/shape.test.ts`.
@Suite struct NumberTests {
    typealias A = AlphabetDigits

    @Test(
        "compare: Should compare numbers ignoring the leading zeroes",
        arguments: [
            ("a", "b", -1), ("b", "a", 1), ("cba", "abc", 1), ("xyz", "xyy", 1), ("!!n", "!n", 0), ("n", "!!!n", 0),
            ("abc", "cba", -1), ("xyy", "xyzr", -1), ("n", "n", 0), ("xyz", "xyz", 0), ("tr!xu!", "tr!kzn", 1),
            ("!ufad", "ufad", 0), ("plkg", "plkga", -1),
        ])
    func compare(left: String, right: String, expected: Int) {
        #expect(A.alpha(left).compare(A.alpha(right)) == expected)
    }

    @Test("clone: Should clone all the digits")
    func cloneDigits() {
        let sut = A.fromMap([0: 1, 1: 1, 2: 1])
        var copy = sut.duplicate()
        #expect((sut.lower, sut.upper) == (0, 2))
        #expect((copy.lower, copy.upper) == (0, 2))
        #expect(A.toMap(copy) == [0: 1, 1: 1, 2: 1])
        copy[0] = 5
        #expect(sut[0] == 1)
    }

    @Test("pop: Should pop the last digit")
    func pop() {
        var sut = A.fromMap([0: 1, 1: 1, 2: 1])
        sut.pop()
        #expect((sut.lower, sut.upper) == (0, 1))
        #expect([sut[0], sut[1], sut[2]] == [1, 1, 0])
    }

    @Test("expand: Should extend the number with 2 zeroes to the left")
    func expand() {
        var abz = A.alpha("abz")
        abz.expand(2)
        #expect(A.text(abz) == "!!abz")
    }

    @Test("extend: Should extend the number with 2 zeroes to the right")
    func extend() {
        var abz = A.alpha("abz")
        abz.extend(2)
        #expect(A.text(abz) == "abz!!")
    }

    @Test("stack: Should stack the passed number to the top of the caller")
    func stack() {
        var number = A.alpha("zzzz")
        number.stack(A.alpha("nnnn"))
        #expect(A.text(number) == "nnnnzzzz")
    }

    @Test(
        "compact_number: Should remove all leading zeroes",
        arguments: [("!!!z!!!", "z!!!"), ("!!!!!!", "!")])
    func compact(value: String, expected: String) {
        var number = A.alpha(value)
        number.compact()
        #expect(A.text(number) == expected)
    }

    @Test("shrink: Should remove the least significant digits")
    func shrink() {
        var sut = A.fromMap([0: 1, 1: 2, 2: 3, 3: 4])
        sut.shrink(2)
        #expect((sut.lower, sut.upper) == (0, 1))
        #expect(A.toMap(sut) == [0: 3, 1: 4])
    }

    @Test("shrink_all: Should keep one digit when shrinking every digit")
    func shrinkAll() {
        var sut = A.fromMap([0: 1, 1: 2])
        sut.shrink(5)
        #expect(sut.upper == 0)
        #expect(sut[0] == 0)
    }
}
