CC=gcc
CFLAGS=-std=c99 -Wall -Wextra -O2 -Iinclude

all: test

build/sim: sim/sim.c src/control.c include/control.h
	@mkdir -p build
	$(CC) $(CFLAGS) sim/sim.c src/control.c -lm -o $@

build/unit: tests/test_control.c src/control.c include/control.h
	@mkdir -p build
	$(CC) $(CFLAGS) tests/test_control.c src/control.c -lm -o $@

test: build/unit build/sim
	build/unit
	build/sim 0.5
	build/sim 1.0 results/nominal.csv
	build/sim 1.25
	@echo "Overload case (documented limit, FAIL expected):"
	-build/sim 1.5

plot: test
	python3 sim/plot.py

.PHONY: all test plot
