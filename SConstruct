#!/usr/bin/env python3
import os

# The setup script downloads this pinned Godot 4.3-compatible dependency.
if not os.path.isdir("third_party/godot-cpp"):
    raise RuntimeError("Run ./scripts/setup.sh first to download godot-cpp.")

# Generate bindings on a fresh checkout or when the UI profile changes, then reuse them.
profile = os.path.abspath("godot-cpp-profile.json")
generated = "third_party/godot-cpp/gen/include/godot_cpp/core/ext_wrappers.gen.inc"
if not os.path.exists(generated) or os.path.getmtime(profile) > os.path.getmtime(generated):
    ARGUMENTS.setdefault("generate_bindings", "yes")
ARGUMENTS.setdefault("build_profile", profile)
env = SConscript("third_party/godot-cpp/SConstruct")
env.Append(CPPPATH=["src"])
env.Append(CXXFLAGS=["-std=c++17"])

sources = Glob("src/*.cpp") + Glob("src/core/*.cpp")
output = "game/bin/libdeck_of_doom{}{}".format(env["suffix"], env["SHLIBSUFFIX"])
library = env.SharedLibrary(output, source=sources)
env.NoCache(library)
Default(library)
