IMAGE ?= aoc26-riscv
PROGRAM ?= hello
RUNS ?= 100
GOFMT ?= gofmt
ASM_FORMAT ?= asm-format
export RUNS

DAYS := 1 2 3 4 5 6 7 8 9 10 11 12
day_dir = day$(if $(filter 10 11 12,$(1)),,0)$(1)
DAY_DIRS := $(foreach day,$(DAYS),$(call day_dir,$(day)))
SELECTORS := $(foreach day,$(DAYS),$(day).1 $(day).2)
TIME_PROGRAMS := $(foreach day,$(DAY_DIRS),build/$(day)/part1 build/$(day)/part2)
ASM_SOURCES := $(foreach dir,$(DAY_DIRS),$(wildcard $(dir)/*.s $(dir)/*.inc))
DAY02_SHARED_DIR := day02/internal/colors
GO_FORMAT_DIRS := day02/part1 day02/part2 $(DAY02_SHARED_DIR)
TASKS := all toolchain run time shell clean format format-check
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

DOCKER_RUN = docker run --rm --pull=never --network=none \
	--user "$$(id -u):$$(id -g)" \
	--mount "type=bind,source=$(CURDIR),target=/work" --workdir /work

.PHONY: $(TASKS) $(selector)
.DELETE_ON_ERROR:
.SECONDARY:

all: build/$(PROGRAM)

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

build/%.o: %.s Makefile
	mkdir -p "$(@D)"
	$(DOCKER_RUN) "$(IMAGE)" riscv64-linux-gnu-as -march=rv64gc -mabi=lp64d -o "$@" "$<"

build/%: build/%.o Makefile
	$(DOCKER_RUN) "$(IMAGE)" riscv64-linux-gnu-ld -static -o "$@" "$<"

run: build/$(RUN_PROGRAM)
	@$(DOCKER_RUN) -i "$(IMAGE)" bash scripts/puzzle.sh "$(RUN_PROGRAM)"

time: $(TIME_PROGRAMS)
	@$(DOCKER_RUN) --env RUNS "$(IMAGE)" bash scripts/time.sh $(DAY_DIRS)

format:
	"$(ASM_FORMAT)" -i $(ASM_SOURCES)
	"$(GOFMT)" -w $(GO_FORMAT_DIRS)

format-check:
	@status=0; \
	"$(ASM_FORMAT)" --dry-run --Werror $(ASM_SOURCES) || status=1; \
	files=$$("$(GOFMT)" -l $(GO_FORMAT_DIRS)) || status=1; \
	if [ -n "$$files" ]; then printf 'Needs gofmt:\n%s\n' "$$files"; status=1; fi; \
	exit $$status

shell:
	@$(DOCKER_RUN) -it "$(IMAGE)" /bin/sh

clean:
	rm -rf build
