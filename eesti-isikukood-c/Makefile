# Build and test eesti_isikukood. Targets: all (build/libeesti_isikukood.a), test, clean.

LIB := eesti_isikukood
BUILD := build
WARNINGS := -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion
CFLAGS ?= -O2
ALL_CFLAGS := -std=c11 $(WARNINGS) $(CFLAGS) -Iinclude
SANITIZE := -O1 -g -fsanitize=address,undefined -fno-sanitize-recover=all -fno-omit-frame-pointer

.PHONY: all test clean

all: $(BUILD)/lib$(LIB).a

$(BUILD):
	mkdir -p $(BUILD)

$(BUILD)/$(LIB).o: src/$(LIB).c include/$(LIB).h | $(BUILD)
	$(CC) $(ALL_CFLAGS) -c src/$(LIB).c -o $@

$(BUILD)/lib$(LIB).a: $(BUILD)/$(LIB).o
	$(AR) rcs $@ $^

$(BUILD)/test_$(LIB): tests/test_$(LIB).c $(BUILD)/lib$(LIB).a
	$(CC) $(ALL_CFLAGS) tests/test_$(LIB).c $(BUILD)/lib$(LIB).a -o $@

$(BUILD)/test_$(LIB)_sanitized: tests/test_$(LIB).c src/$(LIB).c include/$(LIB).h | $(BUILD)
	$(CC) -std=c11 $(WARNINGS) $(SANITIZE) -Iinclude src/$(LIB).c tests/test_$(LIB).c -o $@

test: $(BUILD)/test_$(LIB) $(BUILD)/test_$(LIB)_sanitized
	./$(BUILD)/test_$(LIB)
	./$(BUILD)/test_$(LIB)_sanitized

clean:
	rm -rf $(BUILD)
