// A second translation unit that includes the header. The test program links it with
// test_eesti_isikukood.cpp, which proves that every function in the header is inline: a function that
// is not would be defined twice and fail to link.

#include <publicprojects/eesti_isikukood.hpp>

#include <string_view>

bool second_unit_is_valid(std::string_view value);

bool second_unit_is_valid(std::string_view value) {
    return publicprojects::eesti_isikukood::is_valid(value);
}
