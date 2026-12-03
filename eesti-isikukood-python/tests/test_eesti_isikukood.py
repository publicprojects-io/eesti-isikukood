"""
Tests for publicprojects_eesti_isikukood.

The contract in spec/index.md, the worked examples, and the scheme's own cases.
"""

from __future__ import annotations

import copy
import pickle

import pytest

from publicprojects_eesti_isikukood import (
    EestiIsikukood,
    ErrorKind,
    IdentifierError,
    compact,
    is_valid,
    validate,
)

# Every worked example in spec/index.md, with its documented result (None when valid).
WORKED: list[tuple[str, ErrorKind | None]] = [
    ("37605030299", None),
    ("37605030298", ErrorKind.CHECKSUM),
    ("07605030299", ErrorKind.STRUCTURE),
    ("97605030299", ErrorKind.STRUCTURE),
    ("37613030299", ErrorKind.DATE),
    ("3760503029", ErrorKind.LENGTH),
    ("3760503029x", ErrorKind.CHARACTERS),
    ("50002290013", None),
    ("37605030064", None),
    ("30001010060", None),
    ("10002290013", ErrorKind.DATE),
    ("37605030290", ErrorKind.CHECKSUM),
    ("\u00a77605030299", ErrorKind.CHARACTERS),
]


def expect(value: str, expected: ErrorKind | None) -> None:
    """Assert the result of validate for one value; None means valid."""
    assert validate(value) is expected, value


def test_example_is_valid_and_every_constructor_agrees() -> None:
    expect("37605030299", None)
    assert is_valid("37605030299")
    number = EestiIsikukood.parse("37605030299")
    assert number.value == compact("37605030299") == "37605030299"
    assert str(number) == number.value
    assert EestiIsikukood("37605030299") == number
    assert EestiIsikukood.try_parse("37605030299") == number
    assert hash(EestiIsikukood.parse(compact("37605030299"))) == hash(number)
    assert not number < EestiIsikukood.parse("37605030299")
    assert {number, EestiIsikukood.parse("37605030299")} == {number}
    assert repr(number) == f"EestiIsikukood({number.value!r})"


def test_values_are_immutable_and_copyable() -> None:
    number = EestiIsikukood.parse("37605030299")
    with pytest.raises(AttributeError):
        number.value = "0"  # type: ignore[misc]
    with pytest.raises(AttributeError):
        del number._value
    assert pickle.loads(pickle.dumps(number)) == number
    assert copy.deepcopy(number) == number
    error = IdentifierError(ErrorKind.CHECKSUM)
    assert pickle.loads(pickle.dumps(error)).kind is ErrorKind.CHECKSUM


@pytest.mark.parametrize(("value", "expected"), WORKED)
def test_worked_examples(value: str, expected: ErrorKind | None) -> None:
    expect(value, expected)
    assert is_valid(value) == (expected is None)
    if expected is None:
        assert EestiIsikukood.parse(value).value == compact(value)
    else:
        with pytest.raises(IdentifierError) as raised:
            EestiIsikukood.parse(value)
        assert raised.value.kind is expected
        assert EestiIsikukood.try_parse(value) is None


@pytest.mark.parametrize(("value", "expected"), WORKED)
def test_compact_is_idempotent(value: str, expected: ErrorKind | None) -> None:
    once = compact(value)
    assert compact(once) == once
    expect(once, expected)


def test_validation_is_total() -> None:
    chars = list("37605030299")
    for i in range(len(chars)):
        for replacement in ["\u00e9", "\u20ac", "\U0001d7d8", "\x00", "a", "Z", "-", " "]:
            value = "".join([*chars[:i], replacement, *chars[i + 1 :]])
            assert validate(value) in (None, *ErrorKind)
            assert isinstance(compact(value), str)
    for i in range(len(chars) - 1):
        for replacement in ["\u00e9", "\u00df", "\u00d1", "\U0001d7d8"]:
            value = "".join([*chars[:i], replacement, *chars[i + 2 :]])
            assert validate(value) in (None, *ErrorKind)
    for n in range(40):
        for c in ["0", "9", "A", "\u00e9", "\u20ac", "\u00a7"]:
            assert validate(c * n) in (None, *ErrorKind)
    # Lone surrogates are str values too.
    assert validate("\ud800\udfff") in (None, *ErrorKind)


def test_non_strings_are_programming_errors() -> None:
    for wrong in [None, 9434765919, b"bytes", ["list"]]:
        with pytest.raises(TypeError):
            validate(wrong)  # type: ignore[arg-type]
        with pytest.raises(TypeError):
            is_valid(wrong)  # type: ignore[arg-type]
        with pytest.raises(TypeError):
            compact(wrong)  # type: ignore[arg-type]
        with pytest.raises(TypeError):
            EestiIsikukood.parse(wrong)  # type: ignore[arg-type]
        with pytest.raises(TypeError):
            EestiIsikukood.try_parse(wrong)  # type: ignore[arg-type]


def test_errors_name_the_rule_and_never_echo_the_input() -> None:
    expect("\u00a77605030299", ErrorKind.CHARACTERS)
    with pytest.raises(IdentifierError) as raised:
        EestiIsikukood.parse("\u00a77605030299")
    assert raised.value.kind is ErrorKind.CHARACTERS
    assert str(raised.value) == ErrorKind.CHARACTERS.description
    assert "\u00a7" not in str(raised.value)
    assert "\u00a7" not in repr(raised.value)
    assert isinstance(raised.value, ValueError)
    assert ErrorKind.CHECKSUM.description == "the check digit or check letter does not match"
    assert list(ErrorKind) == [
        ErrorKind.CHARACTERS,
        ErrorKind.LENGTH,
        ErrorKind.CHECKSUM,
        ErrorKind.DATE,
        ErrorKind.STRUCTURE,
    ]
    assert [kind.value for kind in ErrorKind] == [
        "Characters",
        "Length",
        "Checksum",
        "Date",
        "Structure",
    ]


# Scheme-specific cases, ported from the Rust crate's tests.


def test_checks_two_pass_modulus11_and_century() -> None:
    expect("50002290013", None)
    expect("37605030064", None)
    expect("30001010060", None)
    expect("97605030299", ErrorKind.STRUCTURE)
    expect("10002290013", ErrorKind.DATE)
    expect("37605030290", ErrorKind.CHECKSUM)
