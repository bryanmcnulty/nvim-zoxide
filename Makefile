NVIM        ?= nvim
PLENARY_DIR ?= .tests/plenary.nvim
PLENARY_URL ?= https://github.com/nvim-lua/plenary.nvim
TESTS_DIR   ?= tests
MINIMAL     := $(TESTS_DIR)/minimal_init.lua

export PLENARY_DIR

.PHONY: test test-file deps clean

## Run the full test suite
test: deps
	$(NVIM) --headless --noplugin -u $(MINIMAL) \
		-c "PlenaryBustedDirectory $(TESTS_DIR) { minimal_init = '$(MINIMAL)', sequential = true }"

## Run one spec: make test-file FILE=tests/zoxide/zoxide_spec.lua
test-file: deps
	$(NVIM) --headless --noplugin -u $(MINIMAL) -c "PlenaryBustedFile $(FILE)"

## Clone plenary.nvim if it is not already present
deps: $(PLENARY_DIR)

$(PLENARY_DIR):
	git clone --depth 1 $(PLENARY_URL) $@

clean:
	rm -rf .tests
