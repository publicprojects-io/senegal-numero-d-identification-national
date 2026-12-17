import Foundation
import XCTest
import PublicProjectsSenegalNumeroDIdentificationNational

final class SenegalNumeroDIdentificationNationalTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("1 234 1985 01234", nil),
        ("123419850123", .length),
        ("3234198501234", .structure),
        ("22341985012341", nil),
        ("§ 234 1985 01234", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(SenegalNumeroDIdentificationNational.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("1 234 1985 01234", nil)
        XCTAssertTrue(SenegalNumeroDIdentificationNational.isValid("1 234 1985 01234"))
        let id = try SenegalNumeroDIdentificationNational.parse("1 234 1985 01234")
        sameBytes(id.value, SenegalNumeroDIdentificationNational.compact("1 234 1985 01234"))
        sameBytes(id.value, "1234198501234")
        sameBytes(id.description, id.value)
        XCTAssertEqual(SenegalNumeroDIdentificationNational("1 234 1985 01234"), id)
        XCTAssertEqual(SenegalNumeroDIdentificationNational(id.description), id)
        XCTAssertEqual(try SenegalNumeroDIdentificationNational.parse(SenegalNumeroDIdentificationNational.compact("1 234 1985 01234")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try SenegalNumeroDIdentificationNational.parse(SenegalNumeroDIdentificationNational.compact("1 234 1985 01234"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"1234198501234\"]")
        XCTAssertEqual(try JSONDecoder().decode([SenegalNumeroDIdentificationNational].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([SenegalNumeroDIdentificationNational].self, from: Data("[\"§ 234 1985 01234\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(SenegalNumeroDIdentificationNational.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(SenegalNumeroDIdentificationNational(value) == nil, want != nil)
            do {
                let id = try SenegalNumeroDIdentificationNational.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, SenegalNumeroDIdentificationNational.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = SenegalNumeroDIdentificationNational.compact(value)
            sameBytes(SenegalNumeroDIdentificationNational.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("1 234 1985 01234".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = SenegalNumeroDIdentificationNational.validate(value)
                _ = SenegalNumeroDIdentificationNational.compact(value)
                _ = SenegalNumeroDIdentificationNational(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = SenegalNumeroDIdentificationNational.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = SenegalNumeroDIdentificationNational.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = SenegalNumeroDIdentificationNational.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = SenegalNumeroDIdentificationNational.validate("§ 234 1985 01234")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("123419850123", .length)
        expect("3234198501234", .structure)
        expect("22341985012341", nil)
    }
}
