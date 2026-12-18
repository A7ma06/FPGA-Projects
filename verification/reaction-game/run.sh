#!/bin/sh
set -eu
cd "$(dirname "$0")"
rtl=../../hw/rtl/reaction-game
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT

verilator --lint-only --top-module top "$rtl"/*.sv
verilator --cc --exe --build -j 4 --Mdir "$build/top" --top-module top \
    "$rtl"/*.sv "$PWD/check_top.cpp"
"$build/top/Vtop"

verilator --cc --exe --build -j 4 --Mdir "$build/oled" --top-module oled_controller \
    "$rtl/spi_master.sv" "$rtl/oled_controller.sv" "$PWD/check_oled.cpp"
"$build/oled/Voled_controller"

verilator --binary --timing -CFLAGS "-std=c++20" -j 4 --Mdir "$build/fsm" \
    --top-module test_game "$rtl/game_fsm.sv" test_game.sv
"$build/fsm/Vtest_game"
