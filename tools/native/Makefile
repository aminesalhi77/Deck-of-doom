# Native presentation tools (generation-time only; not linked into the game).
CXX ?= c++
CXXFLAGS ?= -std=c++17 -O2 -Wall -Wextra -Werror -pedantic

all: fx_noise_gen

fx_noise_gen: fx_noise_gen.cpp
	$(CXX) $(CXXFLAGS) fx_noise_gen.cpp -o fx_noise_gen

run: fx_noise_gen
	cd ../.. && tools/native/fx_noise_gen shaders/fx-dissolve-noise.png

clean:
	rm -f fx_noise_gen

.PHONY: all run clean
