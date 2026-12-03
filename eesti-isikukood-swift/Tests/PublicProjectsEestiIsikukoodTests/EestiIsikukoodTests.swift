import Foundation
import XCTest
import PublicProjectsEestiIsikukood

final class EestiIsikukoodTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("37605030299", nil),
        ("37605030298", .checksum),
        ("07605030299", .structure),
        ("97605030299", .structure),
        ("37613030299", .date),
        ("3760503029", .length),
        ("3760503029x", .characters),
        ("50002290013", nil),
        ("37605030064", nil),
        ("30001010060", nil),
        ("10002290013", .date),
        ("37605030290", .checksum),
        ("§7605030299", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(EestiIsikukood.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("37605030299", nil)
        XCTAssertTrue(EestiIsikukood.isValid("37605030299"))
        let id = try EestiIsikukood.parse("37605030299")
        sameBytes(id.value, EestiIsikukood.compact("37605030299"))
        sameBytes(id.value, "37605030299")
        sameBytes(id.description, id.value)
        XCTAssertEqual(EestiIsikukood("37605030299"), id)
        XCTAssertEqual(EestiIsikukood(id.description), id)
        XCTAssertEqual(try EestiIsikukood.parse(EestiIsikukood.compact("37605030299")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try EestiIsikukood.parse(EestiIsikukood.compact("37605030299"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"37605030299\"]")
        XCTAssertEqual(try JSONDecoder().decode([EestiIsikukood].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([EestiIsikukood].self, from: Data("[\"§7605030299\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(EestiIsikukood.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(EestiIsikukood(value) == nil, want != nil)
            do {
                let id = try EestiIsikukood.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, EestiIsikukood.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = EestiIsikukood.compact(value)
            sameBytes(EestiIsikukood.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("37605030299".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = EestiIsikukood.validate(value)
                _ = EestiIsikukood.compact(value)
                _ = EestiIsikukood(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = EestiIsikukood.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = EestiIsikukood.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = EestiIsikukood.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = EestiIsikukood.validate("§7605030299")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testChecksTwoPassModulus11AndCentury() {
        expect("50002290013", nil)
        expect("37605030064", nil)
        expect("30001010060", nil)
        expect("97605030299", .structure)
        expect("10002290013", .date)
        expect("37605030290", .checksum)
    }
}
