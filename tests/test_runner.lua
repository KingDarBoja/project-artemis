--- @class TestRunner Minimal zero-dependency unit test runner for LÖVE2D/LuaJIT.
local TestRunner = {
    passed = 0,
    failed = 0,
    errors = {},
}

--- Run a named test suite.
--- @param suiteName string Suite label.
--- @param fn fun() Suite callback containing `it()` cases.
function TestRunner.describe(suiteName, fn)
    print(string.format("\n[%s]", suiteName))
    fn()
end

--- Run a single test case.
--- @param caseName string Test case description.
--- @param fn fun() Test body.
function TestRunner.it(caseName, fn)
    local ok, err = pcall(fn)
    if ok then
        TestRunner.passed = TestRunner.passed + 1
        print(string.format("  PASS: %s", caseName))
    else
        TestRunner.failed = TestRunner.failed + 1
        local msg = string.format("  FAIL: %s -> %s", caseName, tostring(err))
        table.insert(TestRunner.errors, msg)
        print(msg)
    end
end

--- Assert two values are strictly equal.
--- @param actual any
--- @param expected any
--- @param message? string
function TestRunner.assertEq(actual, expected, message)
    if actual ~= expected then
        error(
            string.format(
                "%s (expected %s, got %s)",
                message or "assertion failed",
                tostring(expected),
                tostring(actual)
            ),
            2
        )
    end
end

--- Assert a condition is truthy.
--- @param value any
--- @param message? string
function TestRunner.assertTrue(value, message)
    if not value then
        error(message or "expected truthy value, got falsy", 2)
    end
end

--- Assert a value is nil.
--- @param value any
--- @param message? string
function TestRunner.assertNil(value, message)
    if value ~= nil then
        error(string.format("%s (expected nil, got %s)", message or "assertion failed", tostring(value)), 2)
    end
end

--- Assert that calling `fn` raises an error.
--- @param fn fun()
--- @param message? string
function TestRunner.assertError(fn, message)
    local ok = pcall(fn)
    if ok then
        error(message or "expected error to be raised, but call succeeded", 2)
    end
end

--- Print final test summary and return whether all tests passed.
--- @return boolean allPassed
function TestRunner.summary()
    print(string.format("\nResults: %d passed, %d failed", TestRunner.passed, TestRunner.failed))
    return TestRunner.failed == 0
end

return TestRunner
