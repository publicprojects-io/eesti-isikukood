# Build and run the tests twice: with strict warnings as errors, then under AddressSanitizer and
# UndefinedBehaviorSanitizer. Usage: make test (or just make); make clean.
# EXTRA_CXXFLAGS adds flags to both builds, for example EXTRA_CXXFLAGS=-Wdocumentation with clang.

STD = -std=c++17
WARNINGS = -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow
CXXFLAGS = -O2
SANITIZE = -O1 -g -fsanitize=address,undefined -fno-omit-frame-pointer -fno-sanitize-recover=all
EXTRA_CXXFLAGS =
HEADER = include/publicprojects/eesti_isikukood.hpp
SOURCES = tests/test_eesti_isikukood.cpp tests/second_unit.cpp
OUT = build/make

.PHONY: all test clean

all: test

test: $(OUT)/test $(OUT)/test-sanitize
	$(OUT)/test
	$(OUT)/test-sanitize

$(OUT)/test: $(SOURCES) $(HEADER)
	@mkdir -p $(OUT)
	$(CXX) $(STD) $(WARNINGS) $(CXXFLAGS) $(EXTRA_CXXFLAGS) -Iinclude $(SOURCES) -o $@

$(OUT)/test-sanitize: $(SOURCES) $(HEADER)
	@mkdir -p $(OUT)
	$(CXX) $(STD) $(WARNINGS) $(SANITIZE) $(EXTRA_CXXFLAGS) -Iinclude $(SOURCES) -o $@

clean:
	rm -rf build
