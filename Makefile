IMAGE ?= aoc26-riscv
PROGRAM ?= hello
RUNS ?= 100
GOFMT ?= gofmt
ASM_FORMAT ?= asm-format
CARGO ?= cargo
CLANG_FORMAT ?= clang-format
SCALAFMT ?= scalafmt
SHFMT ?= shfmt
export RUNS

DAYS := 1 2 3 4 5 6 7 8 9 10 11 12
day_dir = day$(if $(filter 10 11 12,$(1)),,0)$(1)
DAY_DIRS := $(foreach day,$(DAYS),$(call day_dir,$(day)))
SELECTORS := $(foreach day,$(DAYS),$(day).1 $(day).2)
TIME_PROGRAMS := $(foreach day,$(filter-out day03,$(DAY_DIRS)),build/$(day)/part1 build/$(day)/part2)
ASM_SOURCES := $(foreach dir,$(DAY_DIRS),$(wildcard $(dir)/*.s $(dir)/*.inc))
C_FORMAT_SOURCES := $(foreach dir,$(DAY_DIRS) utilities,$(wildcard $(dir)/*.c $(dir)/*.h))
SCALA_FORMAT_SOURCES := day03/chisel/src $(filter-out %/metals.sbt,$(wildcard day03/chisel/*.sbt day03/chisel/project/*.sbt day03/chisel/project/*.scala))
SHELL_FORMAT_SOURCES := $(wildcard scripts/*.sh) day03/chisel/sbtw
DAY02_SHARED_DIR := day02/internal/colors
GO_FORMAT_DIRS := day02/part1 day02/part2 $(DAY02_SHARED_DIR)
RUST_MANIFEST := day04/Cargo.toml
RUST_TARGET := build/rust-day04
TASKS := all toolchain run time shell clean format format-check chisel-demo
RUN_PROGRAM := $(PROGRAM)

# Make treats the second word in `make run 1.1` as a goal, not an argument.
ifneq ($(filter run,$(MAKECMDGOALS)),)
  selector := $(filter-out $(TASKS),$(MAKECMDGOALS))
  ifneq ($(selector),)
    ifneq ($(words $(selector)),1)
      $(error Select one puzzle at a time, e.g. make run 1.1)
    endif
    ifeq ($(filter $(SELECTORS),$(selector)),)
      $(error Unknown puzzle '$(selector)'; use DAY.PART with days 1-12 and parts 1-2)
    endif
    day := $(basename $(selector))
    part := $(subst .,,$(suffix $(selector)))
    RUN_PROGRAM := $(call day_dir,$(day))/part$(part)
  endif
endif

CHISEL_PART := $(patsubst day03/part%,%,$(filter day03/part1 day03/part2,$(RUN_PROGRAM)))
CHISEL_SBT = cd day03/chisel && bash sbtw
CHISEL_RUN = export AOC_ROOT="$(CURDIR)" AOC_INPUT="$(INPUT)" AOC_WAVES="$(WAVES)" AOC_MAX_CYCLES="$(MAX_CYCLES)"; $(CHISEL_SBT) -error

DOCKER_RUN = docker run --rm --pull=never --network=none \
	--user "$$(id -u):$$(id -g)" \
	--mount "type=bind,source=$(CURDIR),target=/work" --workdir /work

.PHONY: $(TASKS) $(selector)
.DELETE_ON_ERROR:
.SECONDARY:

ifneq ($(CHISEL_PART),)
all:
	@$(CHISEL_SBT) compile
else
all: build/$(PROGRAM)
endif

ifneq ($(selector),)
$(selector): run
	@:
endif

toolchain:
	docker build --tag "$(IMAGE)" - < Dockerfile

build/day01/part1.o build/day01/part2.o: day01/common.inc

build/day02/part1: $(wildcard day02/part1/*.go)
build/day02/part2: $(wildcard day02/part2/*.go)
build/day02/part1 build/day02/part2: $(DAY02_SHARED_DIR) $(wildcard $(DAY02_SHARED_DIR)/*.go)
build/day02/part1 build/day02/part2: build/day02/%: day02/%/main.go day02/% day02/go.mod Makefile
	mkdir -p "$(@D)"
	$(DOCKER_RUN) --env CGO_ENABLED=0 --env GOCACHE=/work/build/go-cache "$(IMAGE)" go -C day02 build -o "/work/$@" "./$*"

build/day04/part1 build/day04/part2: build/day04/%: day04/src/bin/%.rs day04/src/lib.rs $(RUST_MANIFEST) day04/Cargo.lock Makefile
	mkdir -p "$(@D)"
	$(DOCKER_RUN) --env CARGO_HOME=/tmp/cargo "$(IMAGE)" cargo build --release --locked --offline \
		--manifest-path "$(RUST_MANIFEST)" --target-dir "$(RUST_TARGET)" --bin "$(@F)"
	cp "$(RUST_TARGET)/release/$(@F)" "$@"

build/day05/part1 build/day05/part2: build/day05/%: day05/%.c utilities/file_utils.c utilities/file_utils.h Makefile
	mkdir -p "$(@D)"
	$(DOCKER_RUN) "$(IMAGE)" cc -std=c17 -O2 -Wall -Wextra -Wpedantic "$<" utilities/file_utils.c -o "$@" -lm

build/%.o: %.s Makefile
	mkdir -p "$(@D)"
	$(DOCKER_RUN) "$(IMAGE)" riscv64-linux-gnu-as -march=rv64gc -mabi=lp64d -o "$@" "$<"

build/%: build/%.o Makefile
	$(DOCKER_RUN) "$(IMAGE)" riscv64-linux-gnu-ld -static -o "$@" "$<"

ifneq ($(CHISEL_PART),)
run:
	@$(CHISEL_RUN) "runMain aoc.Day03Main $(CHISEL_PART)"
else
run: build/$(RUN_PROGRAM)
	@$(DOCKER_RUN) -i "$(IMAGE)" bash scripts/puzzle.sh "$(RUN_PROGRAM)" "$(INPUT)"
endif

chisel-demo:
	@$(CHISEL_RUN) "runMain aoc.Day03Main demo"

time: $(TIME_PROGRAMS)
	@$(DOCKER_RUN) --env RUNS "$(IMAGE)" bash scripts/time.sh $(DAY_DIRS)

format:
	"$(ASM_FORMAT)" -i $(ASM_SOURCES)
	"$(GOFMT)" -w $(GO_FORMAT_DIRS)
	"$(CARGO)" fmt --manifest-path "$(RUST_MANIFEST)"
	"$(CLANG_FORMAT)" -i $(C_FORMAT_SOURCES)
	"$(SCALAFMT)" --config .scalafmt.conf $(SCALA_FORMAT_SOURCES)
	"$(SHFMT)" -w $(SHELL_FORMAT_SOURCES)

format-check:
	@status=0; \
	"$(ASM_FORMAT)" --dry-run --Werror $(ASM_SOURCES) || status=1; \
	files=$$("$(GOFMT)" -l $(GO_FORMAT_DIRS)) || status=1; \
	if [ -n "$$files" ]; then printf 'Needs gofmt:\n%s\n' "$$files"; status=1; fi; \
	"$(CARGO)" fmt --manifest-path "$(RUST_MANIFEST)" --check || status=1; \
	"$(CLANG_FORMAT)" --dry-run --Werror $(C_FORMAT_SOURCES) || status=1; \
	"$(SCALAFMT)" --config .scalafmt.conf --test $(SCALA_FORMAT_SOURCES) || status=1; \
	"$(SHFMT)" -l $(SHELL_FORMAT_SOURCES) || status=1; \
	exit $$status

shell:
	@$(DOCKER_RUN) -it "$(IMAGE)" /bin/sh

clean:
	rm -rf build
