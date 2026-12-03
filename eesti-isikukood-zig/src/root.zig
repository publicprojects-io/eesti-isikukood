//! Validate the Personal Identification Code (IK) of Estonia (Isikukood (IK)).
//!
//! Eleven digits in the form GYYMMDDSSSC: G encodes sex and century of birth (1–2 for the 19th
//! century, 3–4 for the 20th, 5–6 for the 21st, with odd numbers male and even female); YYMMDD is
//! the date of birth; SSS is a serial number; and C is a Modulus-11 check digit.
//!
//! Eleven digits: a century-and-sex digit (1 to 8), YYMMDD, a serial and a check digit from weights
//! 1 2 3 4 5 6 7 8 9 1 modulo 11, or, when that is 10, weights 3 4 5 6 7 8 9 1 2 3 (and 0 if that
//! is 10 too).
//!
//! The rules are tried in order and the first one broken is reported:
//!
//! - `.characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//! - `.length`: too few or too many characters once separators are removed.
//! - `.structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
//! - `.date`: the embedded date of birth is not a real calendar date.
//! - `.checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
//!
//! Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
//! that passes is well formed; it does not prove that the identifier was issued.
//!
//! This package is the Zig twin of the Rust crate eesti-isikukood: same rules, same error kinds,
//! same worked examples. The contract is in spec/index.md. It needs only the Zig standard library.
//!
//! ```zig
//! const id = @import("eesti_isikukood");
//! _ = id.validate("37605030299"); // null
//! const parsed = try id.Identifier.parse("37605030299");
//! _ = parsed.value(); // "37605030299"
//! ```

const std = @import("std");

/// Why an identifier failed validation: which rule it broke.
///
/// The kinds are the same in every identifier package of this family, and match the Rust
/// crates' Error variants. Neither a kind nor its description contains any part of the input,
/// so both are safe to log.
pub const ErrorKind = enum {
    /// Characters: Characters that cannot appear in this identifier. For this identifier: a
    /// character outside the identifier's alphabet, such as a letter where only digits belong, a
    /// lower-case letter, or a symbol.
    characters,

    /// Length: The wrong number of characters. For this identifier: too few or too many characters
    /// once separators are removed.
    length,

    /// Checksum: The check digit or check letter does not match. For this identifier: the check
    /// digit or check letter does not match the rest of the number, which usually means a typing
    /// mistake.
    checksum,

    /// Date: An embedded date of birth that is not a real calendar date. For this identifier: the
    /// embedded date of birth is not a real calendar date.
    date,

    /// Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
    /// impossible serial). For this identifier: a rule of the scheme is broken, such as an
    /// unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
    /// never issued.
    structure,

    /// A short lower-case description of the rule, the same text as the Rust crate's Display.
    /// It never contains any part of the input.
    pub fn description(self: ErrorKind) []const u8 {
        return switch (self) {
            .characters => "characters that cannot appear in this identifier",
            .length => "the wrong number of characters",
            .checksum => "the check digit or check letter does not match",
            .date => "an embedded date that is not a real calendar date",
            .structure => "a structural rule of the scheme is broken",
        };
    }

    /// The member of `ParseError` for this kind.
    pub fn toError(self: ErrorKind) ParseError {
        return switch (self) {
            .characters => error.Characters,
            .length => error.Length,
            .checksum => error.Checksum,
            .date => error.Date,
            .structure => error.Structure,
        };
    }

    /// The kind for a member of `ParseError`.
    pub fn fromError(err: ParseError) ErrorKind {
        return switch (err) {
            error.Characters => .characters,
            error.Length => .length,
            error.Checksum => .checksum,
            error.Date => .date,
            error.Structure => .structure,
        };
    }
};

/// The errors `Identifier.parse` returns: one per `ErrorKind`, converted with
/// `ErrorKind.toError` and `ErrorKind.fromError`.
pub const ParseError = error{ Characters, Length, Checksum, Date, Structure };

// ---------------------------------------------------------------------------------------------
// Implementation details: the validator and the helpers it uses. Not part of the API.
//
// The validator receives the compact form and applies the scheme's rules in order, returning the
// first rule broken, or null when every rule passes. It returns exactly what the Rust crate's
// validator returns for the same input. Each identifier package carries its own copy of the
// helpers it uses, so the packages share no code and have no dependencies.

/// Writes the identifier with its separators (space, dot, dash, slash) removed into `out`
/// (at least `value.len` bytes) and returns the written part; nothing else is touched.
fn stripSeparators(value: []const u8, out: []u8) []u8 {
    var n: usize = 0;
    for (value) |c| {
        if (c != ' ' and c != '.' and c != '-' and c != '/') {
            out[n] = c;
            n += 1;
        }
    }
    return out[0..n];
}

/// True when the byte `c` is an ASCII digit.
fn isAsciiDigit(c: u8) bool {
    return c >= '0' and c <= '9';
}

/// The value of a byte as a decimal digit: wrapping unsigned `c -% '0'`, matching Rust's
/// `wrapping_sub(b'0')` so non-digit bytes never go negative.
fn digitValue(c: u8) i64 {
    return @as(i64, c -% '0');
}

/// True when `s` is non-empty and every byte is an ASCII digit.
fn isDigits(s: []const u8) bool {
    if (s.len == 0) return false;
    for (s) |c| {
        if (!isAsciiDigit(c)) return false;
    }
    return true;
}

/// Every byte a digit (else `.characters`), and one of the allowed lengths (else `.length`).
fn checkDigits(s: []const u8, lengths: []const usize) ?ErrorKind {
    if (!isDigits(s)) return .characters;
    for (lengths) |length| {
        if (s.len == length) return null;
    }
    return .length;
}

/// The value of each byte of an all-digit string, written into `out`; returns the filled part
/// (as many digits as both `s` and `out` have).
fn digitsOf(s: []const u8, out: []i64) []i64 {
    const n = @min(s.len, out.len);
    for (s[0..n], 0..) |c, i| {
        out[i] = digitValue(c);
    }
    return out[0..n];
}

/// The decimal value of an all-digit string; a value too large saturates.
fn number(s: []const u8) i64 {
    const max = std.math.maxInt(i64);
    var n: i64 = 0;
    for (s) |c| {
        const d = digitValue(c);
        if (n > @divTrunc(max - d, 10)) {
            n = max;
        } else {
            n = n * 10 + d;
        }
    }
    return n;
}

/// The decimal value of a short all-digit field (a day, a month, a year).
fn field(s: []const u8) i64 {
    return number(s);
}

/// The sum of each digit times its weight, over as many digits as both lists have.
fn weightedSum(digits: []const i64, weights: []const i64) i64 {
    var sum: i64 = 0;
    const n = @min(digits.len, weights.len);
    for (digits[0..n], weights[0..n]) |d, w| {
        sum += d * w;
    }
    return sum;
}

/// True when year, month (1 to 12) and day name a real calendar day; the year is a full year.
fn isCalendarDate(year: i64, month: i64, day: i64) bool {
    const leap = (@mod(year, 4) == 0 and @mod(year, 100) != 0) or @mod(year, 400) == 0;
    const last: i64 = switch (month) {
        1, 3, 5, 7, 8, 10, 12 => 31,
        4, 6, 9, 11 => 30,
        2 => if (leap) 29 else 28,
        else => return false,
    };
    return day >= 1 and day <= last;
}

/// The longest compact form a valid value can have.
const max_compact_length: usize = 11;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Only digits (else Characters), exactly eleven (else Length).
    if (checkDigits(s, &.{11})) |e| return e;
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    var buf: [11]i64 = undefined;
    const d = digitsOf(s, &buf);
    // The first digit is 1-8: odd for men, even for women, with each pair naming a century
    // (1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s, 7-8 the 2100s). 0 or 9 is Structure.
    if (!(d[0] >= 1 and d[0] <= 8)) return .structure;
    // Map each pair of first digits to its century: (d - 1) / 2 is 0, 1, 2 or 3.
    const century = 1800 + @divTrunc(d[0] - 1, 2) * 100;
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
    if (!isCalendarDate(century + field(s[1..3]), field(s[3..5]), field(s[5..7]))) return .date;
    // The eleventh digit is the two-pass Modulus-11 check shared with Lithuania.
    if (balticCheck(d) == d[10]) return null;
    return .checksum;
}

/// The Estonian and Lithuanian check digit over the first ten digits of `d`: the weighted sum
/// with weights 1 2 3 4 5 6 7 8 9 1 modulo 11; if that remainder is 10 (not a single digit), a
/// second pass with weights 3 4 5 6 7 8 9 1 2 3; and if that is 10 as well, the check is 0.
fn balticCheck(d: []const i64) i64 {
    // First pass: first-level weights 1 to 9, then 1 again for the tenth digit.
    var chk = @mod(weightedSum(d, &.{ 1, 2, 3, 4, 5, 6, 7, 8, 9, 1 }), 11);
    // A remainder of 10 cannot be written as one digit, so the weights are shifted by two
    // (second-level weights 3 to 9, then 1 to 3) and the remainder taken again.
    if (chk == 10) {
        chk = @mod(weightedSum(d, &.{ 3, 4, 5, 6, 7, 8, 9, 1, 2, 3 }), 11);
        // If the second pass also gives 10, the check digit is defined as 0.
        if (chk == 10) chk = 0;
    }
    // The resulting single digit, 0 to 9.
    return chk;
}

/// Separators removed; see `compact`.
fn compactUnchecked(value: []const u8, out: []u8) []u8 {
    return stripSeparators(value, out);
}

/// How many bytes the compact form can be longer than the input: none.
const compact_growth: usize = 0;

/// Inputs up to this many bytes are compacted in a stack buffer; longer ones in a temporary
/// buffer from `std.heap.page_allocator`.
const stack_buffer_len: usize = 256;

/// Calls `f(context, compact form of value)` and returns its result, with the compact form in a
/// stack buffer, or for long input in a temporary heap buffer.
fn withCompact(value: []const u8, comptime R: type, context: anytype, comptime f: fn (@TypeOf(context), []const u8) R) R {
    var stack: [stack_buffer_len + compact_growth]u8 = undefined;
    const need = compactBufferLen(value.len);
    if (need <= stack.len) {
        return f(context, compactUnchecked(value, stack[0..need]));
    }
    const heap = std.heap.page_allocator.alloc(u8, need) catch @panic("out of memory");
    defer std.heap.page_allocator.free(heap);
    return f(context, compactUnchecked(value, heap));
}

/// Validates the compact form and, when it is valid and `into` is not null, stores it there.
fn validateInto(into: ?*Identifier, s: []const u8) ?ErrorKind {
    if (validateCompact(s)) |kind| return kind;
    if (into) |dest| {
        // A valid compact form is never longer than max_compact_length (validateCompact checks
        // the length), so it always fits.
        if (s.len > Identifier.capacity) @panic("valid value longer than its capacity");
        @memcpy(dest.bytes[0..s.len], s);
        dest.len = @intCast(s.len);
    }
    return null;
}

// ---------------------------------------------------------------------------------------------
// Public API.

/// Validates a Personal Identification Code (IK) (Estonia).
///
/// The value is first reduced to its `compact` form; the rules then run in order and the first
/// one broken is returned. The errors this identifier can report, in that order:
///
/// - `.characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
/// - `.length`: too few or too many characters once separators are removed.
/// - `.structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
/// - `.date`: the embedded date of birth is not a real calendar date.
/// - `.checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
///
/// Returns null when every rule passes, otherwise the first rule broken. A passing value is well
/// formed; it is not proof that the identifier was issued. The value is read as bytes.
pub fn validate(value: []const u8) ?ErrorKind {
    // Separators are removed first, then the identifier's own rules run on what remains.
    return withCompact(value, ?ErrorKind, @as(?*Identifier, null), validateInto);
}

/// True when `validate` accepts the identifier.
pub fn isValid(value: []const u8) bool {
    return validate(value) == null;
}

/// The number of bytes `compact` may write for a value of `len` bytes: the size its `out`
/// buffer needs. Usable at comptime to size an array.
pub fn compactBufferLen(len: usize) usize {
    return len + compact_growth;
}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
///
/// Writes the compact form into `out`, which must hold at least `compactBufferLen(value.len)`
/// bytes (it panics otherwise), and returns the written part of `out`. `validate` calls this
/// first, and `Identifier` stores its result. It never fails: validation, not normalization,
/// decides whether a value is acceptable. Applying it twice gives the same result as applying it
/// once.
pub fn compact(value: []const u8, out: []u8) []u8 {
    if (out.len < compactBufferLen(value.len)) @panic("compact: the output buffer is too small");
    return compactUnchecked(value, out);
}

/// The compact form of `value` (see `compact`) in memory from `allocator`, which the caller
/// frees.
pub fn compactAlloc(allocator: std.mem.Allocator, value: []const u8) std.mem.Allocator.Error![]u8 {
    const buffer = try allocator.alloc(u8, compactBufferLen(value.len));
    errdefer allocator.free(buffer);
    const n = compactUnchecked(value, buffer).len;
    return allocator.realloc(buffer, n);
}

/// A Personal Identification Code (IK) (Estonia) that has passed `validate`, held in its `compact`
/// form in a fixed inline buffer: copying it copies the value, and it needs no allocator and no
/// deinit.
///
/// Make one only with `parse`, which validates first, so holding one proves the value is well
/// formed. Do not set the fields directly.
pub const Identifier = struct {
    /// The longest compact form a valid value can have, in bytes.
    pub const capacity: usize = max_compact_length;

    /// The compact form is `bytes[0..len]`.
    bytes: [capacity]u8,
    len: u8,

    /// Validates the identifier and keeps its `compact` form; the error names the first rule
    /// broken.
    pub fn parse(input: []const u8) ParseError!Identifier {
        var result: Identifier = .{ .bytes = undefined, .len = 0 };
        if (withCompact(input, ?ErrorKind, @as(?*Identifier, &result), validateInto)) |kind| {
            return kind.toError();
        }
        return result;
    }

    /// The identifier in its compact form; the slice points into `self`.
    pub fn value(self: *const Identifier) []const u8 {
        return self.bytes[0..self.len];
    }

    /// True when both hold the same compact form.
    pub fn eql(self: *const Identifier, other: *const Identifier) bool {
        return std.mem.eql(u8, self.value(), other.value());
    }

    /// Writes the compact form, for `{f}` in a format string.
    pub fn format(self: *const Identifier, writer: *std.Io.Writer) std.Io.Writer.Error!void {
        try writer.writeAll(self.value());
    }
};

// ---------------------------------------------------------------------------------------------
// Tests: the worked examples of spec/index.md, the properties every identifier package of this
// family shares, and the scheme-specific cases ported from the Rust crate. The README examples
// are in readme_test.zig.

/// Asserts the result of `validate` for one value; null means valid.
fn expect(value: []const u8, want: ?ErrorKind) !void {
    std.testing.expectEqual(want, validate(value)) catch |err| {
        std.debug.print("validate(\"{s}\")\n", .{value});
        return err;
    };
}

/// Asserts the compact form of one value.
fn expectCompact(value: []const u8, want: []const u8) !void {
    const got = try compactAlloc(std.testing.allocator, value);
    defer std.testing.allocator.free(got);
    try std.testing.expectEqualStrings(want, got);
}

const WorkedExample = struct { value: []const u8, want: ?ErrorKind };

/// Every worked example in spec/index.md, with its documented result (null when valid).
const worked = [_]WorkedExample{
    .{ .value = "37605030299", .want = null },
    .{ .value = "37605030298", .want = .checksum },
    .{ .value = "07605030299", .want = .structure },
    .{ .value = "97605030299", .want = .structure },
    .{ .value = "37613030299", .want = .date },
    .{ .value = "3760503029", .want = .length },
    .{ .value = "3760503029x", .want = .characters },
    .{ .value = "50002290013", .want = null },
    .{ .value = "37605030064", .want = null },
    .{ .value = "30001010060", .want = null },
    .{ .value = "10002290013", .want = .date },
    .{ .value = "37605030290", .want = .checksum },
    .{ .value = "§7605030299", .want = .characters },
};

/// Appends `part` to `buffer` at `n.*`.
fn append(buffer: []u8, n: *usize, part: []const u8) void {
    @memcpy(buffer[n.* .. n.* + part.len], part);
    n.* += part.len;
}

/// The byte length of the UTF-8 character that starts at `s[i]`.
fn charLen(s: []const u8, i: usize) usize {
    var j = i + 1;
    while (j < s.len and s[j] & 0xC0 == 0x80) j += 1;
    return j - i;
}

test "example is valid and every constructor agrees" {
    try expect("37605030299", null);
    try std.testing.expect(isValid("37605030299"));
    const parsed = try Identifier.parse("37605030299");
    try expectCompact("37605030299", parsed.value());
    try std.testing.expectEqualStrings("37605030299", parsed.value());
    const again = try Identifier.parse(parsed.value());
    try std.testing.expect(parsed.eql(&again));
    var printed: [Identifier.capacity]u8 = undefined;
    try std.testing.expectEqualStrings("37605030299", try std.fmt.bufPrint(&printed, "{f}", .{parsed}));
    try std.testing.expect(11 <= Identifier.capacity);
}

test "worked examples" {
    for (worked) |w| {
        try expect(w.value, w.want);
        try std.testing.expectEqual(w.want == null, isValid(w.value));
        if (Identifier.parse(w.value)) |parsed| {
            try std.testing.expect(w.want == null);
            try expectCompact(w.value, parsed.value());
        } else |err| {
            try std.testing.expectEqual(w.want, ErrorKind.fromError(err));
        }
    }
}

test "compact is idempotent" {
    for (worked) |w| {
        const once = try compactAlloc(std.testing.allocator, w.value);
        defer std.testing.allocator.free(once);
        try expectCompact(once, once);
        try expect(once, w.want);
    }
}

test "validation is total" {
    const example = "37605030299";
    const replacements = [_][]const u8{ "\xc3\xa9", "\xe2\x82\xac", "\xf0\x9d\x9f\x98", "\x00", "a", "Z", "-", " " };
    const wide = [_][]const u8{ "\xc3\xa9", "\xc3\x9f", "\xc3\x91", "\xf0\x9d\x9f\x98" };
    var buffer: [512]u8 = undefined;
    var out: [512]u8 = undefined;
    var i: usize = 0;
    while (i < example.len) : (i += charLen(example, i)) {
        const next = i + charLen(example, i);
        for (replacements) |r| {
            var n: usize = 0;
            append(&buffer, &n, example[0..i]);
            append(&buffer, &n, r);
            append(&buffer, &n, example[next..]);
            _ = validate(buffer[0..n]);
            _ = compact(buffer[0..n], &out);
            _ = Identifier.parse(buffer[0..n]) catch {};
        }
        // A two-byte or four-byte character in place of two characters.
        if (next < example.len) {
            const after = next + charLen(example, next);
            for (wide) |r| {
                var n: usize = 0;
                append(&buffer, &n, example[0..i]);
                append(&buffer, &n, r);
                append(&buffer, &n, example[after..]);
                _ = validate(buffer[0..n]);
            }
        }
    }
    const units = [_][]const u8{ "0", "9", "A", "\xc3\xa9", "\xe2\x82\xac", "\xc2\xa7" };
    for (0..40) |count| {
        for (units) |unit| {
            var n: usize = 0;
            for (0..count) |_| append(&buffer, &n, unit);
            _ = validate(buffer[0..n]);
            _ = compact(buffer[0..n], &out);
            _ = Identifier.parse(buffer[0..n]) catch {};
        }
    }
    // Long input, overlong/control bytes, and bytes that are not UTF-8 at all, are strings too.
    const long: [100000]u8 = @splat('9');
    _ = validate(&long);
    _ = validate("\xff\xfe");
    _ = compact("\xff\xfe", &out);
    for ([_][]const u8{ "\xc0\xa0", "\xe0\x80\xa0", "\xf0\x80\x80\xa0", "\xed\xa0\x80", "\xf4\x90\x80\x80", "\x00\x01\x1f\x2f\x80\xff" }) |edge| {
        _ = validate(edge);
        _ = compact(edge, &out);
        _ = Identifier.parse(edge) catch {};
    }
    _ = validate("");
}

test "errors name the rule and never echo the input" {
    try std.testing.expectEqual(ErrorKind.characters, validate("§7605030299").?);
    try std.testing.expectError(error.Characters, Identifier.parse("§7605030299"));
    try std.testing.expectEqualStrings("the check digit or check letter does not match", ErrorKind.checksum.description());
    const kinds = [_]ErrorKind{ .characters, .length, .checksum, .date, .structure };
    for (kinds, 0..) |kind, i| {
        try std.testing.expectEqual(i, @backingInt(kind));
        try std.testing.expect(kind.description().len > 0);
        try std.testing.expect(std.mem.indexOf(u8, kind.description(), "\xc2\xa7") == null);
        try std.testing.expectEqual(kind, ErrorKind.fromError(kind.toError()));
    }
    try std.testing.expectEqual(0, @backingInt(ErrorKind.characters));
    try std.testing.expectEqual(4, @backingInt(ErrorKind.structure));
}

test "compact of empty input" {
    var out: [compactBufferLen(0)]u8 = undefined;
    try std.testing.expectEqualStrings("", compact("", &out));
    const empty = try compactAlloc(std.testing.allocator, "");
    defer std.testing.allocator.free(empty);
    try std.testing.expectEqual(0, empty.len);
}

test "compactAlloc frees buffer when realloc fails" {
    var failing = std.testing.FailingAllocator.init(std.testing.allocator, .{ .fail_index = 0 });
    try std.testing.expectError(error.OutOfMemory, compactAlloc(failing.allocator(), "37605030299"));

    const ShrinkFailAllocator = struct {
        backing: std.mem.Allocator,
        allocated: bool = false,
        fn alloc(ctx: *anyopaque, len: usize, alignment: std.mem.Alignment, ret_addr: usize) ?[*]u8 {
            const self: *@This() = @ptrCast(@alignCast(ctx));
            if (self.allocated) return null;
            self.allocated = true;
            return self.backing.rawAlloc(len, alignment, ret_addr);
        }
        fn resize(_: *anyopaque, _: []u8, _: std.mem.Alignment, _: usize, _: usize) bool {
            return false;
        }
        fn remap(_: *anyopaque, _: []u8, _: std.mem.Alignment, _: usize, _: usize) ?[*]u8 {
            return null;
        }
        fn free(ctx: *anyopaque, memory: []u8, alignment: std.mem.Alignment, ret_addr: usize) void {
            const self: *@This() = @ptrCast(@alignCast(ctx));
            self.backing.rawFree(memory, alignment, ret_addr);
        }
        fn allocator(self: *@This()) std.mem.Allocator {
            return .{
                .ptr = self,
                .vtable = &.{ .alloc = alloc, .resize = resize, .remap = remap, .free = free },
            };
        }
    };
    var shrink_fail = ShrinkFailAllocator{ .backing = std.testing.allocator };
    try std.testing.expectError(error.OutOfMemory, compactAlloc(shrink_fail.allocator(), "37605030299"));
}

// Scheme-specific cases, ported from the Rust crate's tests.

test "checks_two_pass_modulus11_and_century" {
    try expect("50002290013", null);
    try expect("37605030064", null);
    try expect("30001010060", null);
    try expect("97605030299", .structure);
    try expect("10002290013", .date);
    try expect("37605030290", .checksum);
}
