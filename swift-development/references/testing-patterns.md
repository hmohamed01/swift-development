# Testing Patterns

Comprehensive guide to testing Swift applications with XCTest and Swift Testing frameworks.

## XCTest

```swift
import XCTest
@testable import MyModule

final class MyTests: XCTestCase {
    private var sut: MyService!

    override func setUp() {
        super.setUp()
        sut = MyService()
    }

    func testExample() throws {
        let result = sut.process("input")
        XCTAssertEqual(result, "expected")
    }

    func testAsync() async throws {
        let result = try await sut.fetchData()
        XCTAssertNotNil(result)
    }
}
```

## Swift Testing (Xcode 16+)

```swift
import Testing
@testable import MyModule

@Suite("Feature Tests")
struct FeatureTests {
    let service = MyService()  // Fresh instance per test: each @Test runs on its own suite instance

    @Test("Basic calculation")
    func basicCalc() {
        #expect(Calculator().add(2, 3) == 5)
    }

    @Test("Parameterized", arguments: [1, 2, 3])
    func squares(value: Int) {
        #expect(value * value > 0)
    }

    @Test("Async operation")
    func asyncTest() async throws {
        let result = try await service.fetchData()
        #expect(result != nil)
    }

    @Test("Throwing function")
    func throwingTest() throws {
        #expect(throws: MyError.invalid) {
            try service.validate("invalid")
        }
    }

    @Test("Require precondition")
    func requireTest() throws {
        let config = try #require(loadConfig())  // Fails test if nil
        #expect(config.isValid)
    }
}

// Custom test with multiple expectations
@Test("Value in range")
func valueInRange() {
    let value = 42
    #expect(value > 40)
    #expect(value < 50)
}

// Test organization with tags
@Suite("User Service", .tags(.integration))
struct UserServiceTests {
    let service = UserService()

    @Test("Create user")
    func createUser() async throws {
        let user = try await service.createUser(name: "Test")
        #expect(user.id != nil)
    }
}

extension Tag {
    @Tag static var integration: Self
}
```

## Documentation Sources

Fetch these with WebFetch for details on `@Test`, `#expect`, `#require`, traits, or parameterized tests.

DocC articles, under `https://raw.githubusercontent.com/apple/swift-testing/main/Sources/Testing/Testing.docc/`:

| Topic | Path |
|-------|------|
| Defining, organizing | `DefiningTests.md`, `OrganizingTests.md` |
| Expectations, errors | `Expectations.md`, `testing-for-errors-in-swift-code.md` |
| Parameterized | `ParameterizedTesting.md` |
| Traits | `Traits.md`, `Traits/Trait.md` |
| Tags, comments, bugs | `AddingTags.md`, `AddingComments.md`, `AssociatingBugs.md`, `BugIdentifiers.md` |
| Enabling, time limits, parallelism | `EnablingAndDisabling.md`, `LimitingExecutionTime.md`, `Parallelization.md` |
| Async code | `testing-asynchronous-code.md` |
| Attachments, exit tests, known issues | `Attachments.md`, `exit-testing.md`, `known-issues.md` |
| Migrating from XCTest | `MigratingFromXCTest.md` |

Repository docs, under `https://raw.githubusercontent.com/apple/swift-testing/main/`: `README.md`, `Documentation/Vision.md`, `Documentation/CommandlineDebugging.md`, `Documentation/EnvironmentVariables.md`
