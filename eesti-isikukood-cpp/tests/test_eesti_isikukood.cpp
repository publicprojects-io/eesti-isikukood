// Tests for publicprojects::eesti_isikukood: the worked examples of spec/index.md, the properties every
// identifier library of this family shares, the README examples and the scheme-specific cases
// ported from the Rust crate. A plain program with no test framework: it prints each failure and
// exits non-zero if there was any.

#undef NDEBUG
#include <publicprojects/eesti_isikukood.hpp>

#include <cassert>
#include <cstdio>
#include <exception>
#include <functional>
#include <optional>
#include <stdexcept>
#include <string>
#include <string_view>
#include <unordered_set>
#include <utility>
#include <vector>

// Defined in second_unit.cpp, which includes the header too: linking both proves that every
// function in the header is inline.
bool second_unit_is_valid(std::string_view value);

namespace {

using namespace publicprojects::eesti_isikukood;
using namespace std::string_literals;
using namespace std::string_view_literals;

int failures = 0;

// CHECK records a failure, with its line, and carries on.
#define CHECK(condition) check((condition), #condition, __LINE__)

void check(bool ok, const char* text, int line) {
    if (!ok) {
        ++failures;
        std::fprintf(stderr, "test_eesti_isikukood.cpp:%d: CHECK failed: %s\n", line, text);
    }
}

// The name of a result, for failure messages.
const char* name(std::optional<error_kind> result) {
    if (!result) {
        return "valid";
    }
    switch (*result) {
    case error_kind::characters:
        return "characters";
    case error_kind::length:
        return "length";
    case error_kind::checksum:
        return "checksum";
    case error_kind::date:
        return "date";
    case error_kind::structure:
        return "structure";
    }
    return "?";
}

// expect asserts the result of validate for one value; std::nullopt means valid.
void expect(std::string_view value, std::optional<error_kind> want) {
    const auto got = validate(value);
    if (got != want) {
        ++failures;
        std::fprintf(stderr, "validate(\"%.*s\") = %s, want %s\n", static_cast<int>(value.size()), value.data(),
                     name(got), name(want));
    }
}

struct worked_example {
    std::string_view value;
    std::optional<error_kind> want;
};

// Every worked example in spec/index.md, with its documented result (std::nullopt when valid).
const worked_example worked[] = {
    {"37605030299"sv, std::nullopt},
    {"37605030298"sv, error_kind::checksum},
    {"07605030299"sv, error_kind::structure},
    {"97605030299"sv, error_kind::structure},
    {"37613030299"sv, error_kind::date},
    {"3760503029"sv, error_kind::length},
    {"3760503029x"sv, error_kind::characters},
    {"50002290013"sv, std::nullopt},
    {"37605030064"sv, std::nullopt},
    {"30001010060"sv, std::nullopt},
    {"10002290013"sv, error_kind::date},
    {"37605030290"sv, error_kind::checksum},
    {"\302\2477605030299"sv, error_kind::characters},
};

// The characters of UTF-8 text, each as its own string.
std::vector<std::string> characters_of(std::string_view s) {
    std::vector<std::string> out;
    for (char c : s) {
        if (out.empty() || (static_cast<unsigned char>(c) & 0xC0) != 0x80) {
            out.emplace_back();
        }
        out.back().push_back(c);
    }
    return out;
}

void test_example_is_valid_and_every_constructor_agrees() {
    expect("37605030299"sv, std::nullopt);
    CHECK(is_valid("37605030299"sv));
    CHECK(second_unit_is_valid("37605030299"sv));
    const identifier id = identifier::parse("37605030299"sv);
    CHECK(id.value() == compact("37605030299"sv));
    CHECK(id.value() == "37605030299"sv);
    const identifier again = identifier::parse(compact("37605030299"sv));
    CHECK(id == again && !(id != again) && !(id < again) && id <= again && !(id > again) && id >= again);
    const auto tried = identifier::try_parse("37605030299"sv);
    CHECK(tried.has_value() && *tried == id);
    CHECK(std::hash<identifier>{}(id) == std::hash<identifier>{}(again));
    std::unordered_set<identifier> set{id, again};
    CHECK(set.size() == 1);
}

void test_worked_examples() {
    for (const auto& w : worked) {
        expect(w.value, w.want);
        CHECK(is_valid(w.value) == !w.want.has_value());
        CHECK(second_unit_is_valid(w.value) == !w.want.has_value());
        const auto tried = identifier::try_parse(w.value);
        CHECK(tried.has_value() == !w.want.has_value());
        try {
            const identifier id = identifier::parse(w.value);
            CHECK(!w.want.has_value() && id.value() == compact(w.value));
        } catch (const identifier_error& e) {
            CHECK(w.want.has_value() && e.kind() == *w.want);
        }
    }
}

void test_compact_is_idempotent() {
    for (const auto& w : worked) {
        const std::string once = compact(w.value);
        CHECK(compact(once) == once);
        expect(once, w.want);
    }
}

void test_validation_is_total() {
    const std::vector<std::string> chars = characters_of("37605030299"sv);
    const std::string replacements[] = {"\303\251"s, "\342\202\254"s, "\360\235\237\230"s, std::string(1, '\0'), "a"s, "Z"s, "-"s, " "s};
    for (std::size_t i = 0; i < chars.size(); ++i) {
        for (const std::string& r : replacements) {
            std::string value;
            for (std::size_t j = 0; j < chars.size(); ++j) {
                value += j == i ? r : chars[j];
            }
            static_cast<void>(validate(value));
            static_cast<void>(compact(value));
            static_cast<void>(identifier::try_parse(value));
        }
    }
    const std::string wide[] = {"\303\251"s, "\303\237"s, "\303\221"s, "\360\235\237\230"s};
    for (std::size_t i = 0; i + 1 < chars.size(); ++i) {
        for (const std::string& r : wide) {
            std::string value;
            for (std::size_t j = 0; j < chars.size(); ++j) {
                if (j == i) {
                    value += r;
                } else if (j != i + 1) {
                    value += chars[j];
                }
            }
            static_cast<void>(validate(value));
        }
    }
    const std::string units[] = {"0"s, "9"s, "A"s, "\303\251"s, "\342\202\254"s, "\302\247"s};
    for (std::size_t n = 0; n < 40; ++n) {
        for (const std::string& unit : units) {
            std::string value;
            for (std::size_t k = 0; k < n; ++k) {
                value += unit;
            }
            static_cast<void>(validate(value));
            static_cast<void>(compact(value));
        }
    }
    // Long input, overlong/control bytes, and bytes that are not UTF-8 at all, are strings too.
    static_cast<void>(validate(std::string(100000, '9')));
    static_cast<void>(validate("\377\376"sv));
    static_cast<void>(compact("\377\376"sv));
    for (const std::string_view edge : {"\300\240"sv, "\340\200\240"sv, "\360\200\200\240"sv,
                                         "\355\240\200"sv, "\364\220\200\200"sv,
                                         std::string_view("\0\x01\x1f\x2f\x80\xff", 6)}) {
        static_cast<void>(validate(edge));
        static_cast<void>(compact(edge));
        static_cast<void>(identifier::try_parse(edge));
    }
    static_cast<void>(validate(""sv));
}

void test_errors_name_the_rule_and_never_echo_the_input() {
    const auto error = validate("\302\2477605030299"sv);
    CHECK(error == error_kind::characters);
    try {
        static_cast<void>(identifier::parse("\302\2477605030299"sv));
        CHECK(false);
    } catch (const std::invalid_argument& e) {
        const std::string_view what = e.what();
        CHECK(what == "characters that cannot appear in this identifier"sv);
        CHECK(what.find("\302\247") == std::string_view::npos);
        const auto* typed = dynamic_cast<const identifier_error*>(&e);
        CHECK(typed != nullptr && typed->kind() == error_kind::characters);
    }
    CHECK(describe(error_kind::checksum) == "the check digit or check letter does not match"sv);
    const error_kind kinds[] = {error_kind::characters, error_kind::length, error_kind::checksum, error_kind::date,
                               error_kind::structure};
    for (std::size_t i = 0; i < 5; ++i) {
        CHECK(static_cast<std::size_t>(kinds[i]) == i);
        CHECK(!describe(kinds[i]).empty() && describe(kinds[i]) != "unknown error kind"sv);
        CHECK(std::string_view(identifier_error(kinds[i]).what()) == describe(kinds[i]));
    }
}

// The README's code examples, generated from the same snippets as the README, so that the README
// cannot drift from the code.

// README: 1. Validate what the user typed
void readme_example_1() {
    namespace id = publicprojects::eesti_isikukood;
    const std::string typed = "37605030299";
    if (const auto error = id::validate(typed); !error) {
        // No rule is broken: accept the value.
    }
    assert(id::is_valid(typed));
}

// README: 2. Tell the user what is wrong
void readme_example_2() {
    namespace id = publicprojects::eesti_isikukood;
    const auto message = [](id::error_kind error) -> std::string_view {
        switch (error) {
        case id::error_kind::characters:
            return "This number contains characters that are not allowed.";
        case id::error_kind::length:
            return "This number has the wrong number of characters.";
        case id::error_kind::checksum:
            return "This number looks mistyped: its check digit does not match.";
        case id::error_kind::date:
            return "The date of birth in this number is not a real date.";
        case id::error_kind::structure:
            return "This number does not follow the issuing rules.";
        }
        return "This number is not valid.";
    };

    const auto error = id::validate("\302\2477605030299");
    assert(error && message(*error) == "This number contains characters that are not allowed.");
}

// README: 3. Keep the validated value
void readme_example_3() {
    namespace id = publicprojects::eesti_isikukood;
    const id::identifier parsed = id::identifier::parse("37605030299");
    assert(parsed.value() == "37605030299");
    assert(parsed.value().size() == 11);
}

// README: 4. Normalize before storing
void readme_example_4() {
    namespace id = publicprojects::eesti_isikukood;
    assert(id::compact("37605030299") == "37605030299");
}

// README: 5. Check many values at once
void readme_example_5() {
    namespace id = publicprojects::eesti_isikukood;
    const std::vector<std::string> inputs = {"37605030299", "\302\2477605030299", ""};
    std::vector<std::string> accepted;
    int problems = 0;
    for (const std::string& value : inputs) {
        if (id::is_valid(value)) {
            accepted.push_back(value);
        } else {
            ++problems;
        }
    }
    assert(accepted.size() == 1 && accepted[0] == "37605030299");
    assert(problems == 2);
}

// README: 6. Catch an invalid value
void readme_example_6() {
    namespace id = publicprojects::eesti_isikukood;
    try {
        static_cast<void>(id::identifier::parse("\302\2477605030299"));
        assert(false && "parse accepted an invalid value");
    } catch (const id::identifier_error& e) {
        assert(e.kind() == id::error_kind::characters);
        assert(std::string_view(e.what()) == "characters that cannot appear in this identifier");
    }
    assert(!id::identifier::try_parse("\302\2477605030299"));
}

// Scheme-specific cases, ported from the Rust crate's tests.

void test_checks_two_pass_modulus11_and_century() {
    expect("50002290013", std::nullopt);
    expect("37605030064", std::nullopt);
    expect("30001010060", std::nullopt);
    expect("97605030299", error_kind::structure);
    expect("10002290013", error_kind::date);
    expect("37605030290", error_kind::checksum);
}

}  // namespace

int main() {
    const std::pair<const char*, void (*)()> tests[] = {
        {"test_example_is_valid_and_every_constructor_agrees", test_example_is_valid_and_every_constructor_agrees},
        {"test_worked_examples", test_worked_examples},
        {"test_compact_is_idempotent", test_compact_is_idempotent},
        {"test_validation_is_total", test_validation_is_total},
        {"test_errors_name_the_rule_and_never_echo_the_input", test_errors_name_the_rule_and_never_echo_the_input},
        {"readme_example_1", readme_example_1},
        {"readme_example_2", readme_example_2},
        {"readme_example_3", readme_example_3},
        {"readme_example_4", readme_example_4},
        {"readme_example_5", readme_example_5},
        {"readme_example_6", readme_example_6},
        {"test_checks_two_pass_modulus11_and_century", test_checks_two_pass_modulus11_and_century},
    };
    for (const auto& [test_name, run] : tests) {
        try {
            run();
        } catch (const std::exception& e) {
            ++failures;
            std::fprintf(stderr, "%s threw: %s\n", test_name, e.what());
        }
    }
    if (failures != 0) {
        std::fprintf(stderr, "eesti_isikukood: %d failures\n", failures);
        return 1;
    }
    std::printf("eesti_isikukood: all %zu tests passed\n", sizeof tests / sizeof tests[0]);
    return 0;
}
