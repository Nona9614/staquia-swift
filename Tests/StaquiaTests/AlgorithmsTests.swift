@testable import NonaStaquia
import Testing

/// The port of the JavaScript algorithm tests, with the names of the Rust tests.
@Suite struct AlgorithmsTests {
    typealias A = AlphabetDigits

    @Test("after: Should go one value after: the last digit carries to a new one")
    func after() {
        let result = Algorithms.after(A.base, A.alpha("z"), trim: false)
        #expect(result.upper == 1)
        #expect(A.text(result) == "a!")
    }

    @Test(
        "after_number: Should go one value after, resolving the overflows",
        arguments: [("aaa", "0,2,aab"), ("az", "0,1,b!"), ("azzz", "0,3,b!!!")])
    func afterNumber(value: String, expected: String) {
        #expect(A.shape(Algorithms.after(A.base, A.alpha(value), trim: false)) == expected)
    }

    @Test(
        "before_number: Should go one value before",
        arguments: [("z", "0,0,y"), ("z!", "0,1,yz")])
    func beforeNumber(value: String, expected: String) {
        #expect(A.shape(Algorithms.before(A.base, A.alpha(value), trim: false)) == expected)
    }

    @Test(
        "between: Should get the middle of two numbers",
        arguments: [
            ("yz", "za", false, "0,1,z!"), ("akz", "abyn", false, "0,3,!ort"), ("!!abz", "abzaa", false, "0,4,!o!b!"),
            ("abyzz", "abz", true, "0,4,!o!am"), ("r", "ri", false, "-1,1,imm"), ("a", "z", false, "-1,0,mm"),
            ("a", "z", true, "0,0,n"), ("a", "c", true, "0,0,b"),
        ])
    func between(left: String, right: String, round: Bool, expected: String) {
        #expect(A.shape(Algorithms.between(A.base, A.alpha(left), A.alpha(right), round: round)) == expected)
    }

    @Test(
        "diverge: Should find the shortest number between two others",
        arguments: [
            ("!xca", "!xaa", "0,2,!xb"), ("yz", "zzzy", "0,1,zl"), ("a", "zz", "0,0,n"), ("!!a", "!!z", "0,2,!!n"),
            ("az", "b!", "-1,1,azm"), ("ng", "n", "0,1,nd"), ("abba", "abccc", "0,3,abbo"),
            ("nnnn", "nnno", "-1,3,nnnnm"), ("!", "z", "0,0,m"), ("a", "z", "0,0,n"),
        ])
    func diverge(left: String, right: String, expected: String) {
        #expect(A.shape(Algorithms.diverge(A.base, A.alpha(left), A.alpha(right))) == expected)
    }

    @Test(
        "clean: Should remove the digits that are not needed between two others",
        arguments: [
            ("yz", "zlzz", "zzzy", "0,1,zl"), ("!xaa", "!xba", "!xca", "0,2,!xb"), ("az", "azm", "b!", "0,2,azm"),
        ])
    func clean(before: String, value: String, after: String, expected: String) {
        #expect(A.shape(Algorithms.clean(A.alpha(value), A.alpha(before), A.alpha(after))) == expected)
    }

    @Test("substract_mmmm_from_mmmn: Should resolve when the left operand is smaller and result in 1")
    func substractMmmmFromMmmn() {
        let (difference, negative) = Algorithms.substract(A.base, A.alpha("mmmm"), A.alpha("mmmn"))
        #expect(negative)
        #expect(A.shape(difference) == "0,0,a")
    }
}
