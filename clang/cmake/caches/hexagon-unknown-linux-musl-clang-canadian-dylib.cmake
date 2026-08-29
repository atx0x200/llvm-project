# Shared-library LLVM/clang for the Hexagon Linux Canadian-cross toolchain.
#
# Loaded after hexagon-unknown-linux-musl-clang-canadian.cmake to override
# its static-linking defaults. FORCE is required: that base cache file
# already sets these OFF as cache entries, and a later `-C` file's plain
# `set(... CACHE ...)` (without FORCE) is a no-op once a cache entry exists.
#
# clang/lld normally statically link every LLVM/clang library they use,
# which is why a single clang binary balloons to 100+ MB. Building
# libLLVM.so (and libclang-cpp.so, which clang links against once
# LLVM_LINK_LLVM_DYLIB is on -- see clang/CMakeLists.txt's
# CLANG_LINK_CLANG_DYLIB default) once and having clang/ld.lld link against
# it dynamically instead trades a few MB of runtime dynamic-linking
# overhead for a much smaller install and much smaller individual
# binaries, at the cost of needing the shared libs on-device at runtime
# (they get installed to lib/ alongside bin/, and CMAKE_INSTALL_RPATH is
# already $ORIGIN/../lib, so this is self-contained).
#
# The LLVM and clang-cpp distribution components (libLLVM.so and
# libclang-cpp.so) must also be added to LLVM_DISTRIBUTION_COMPONENTS for
# them to actually get installed -- build-canadian-toolchain.sh does that
# via a -D override when ENABLE_DYLIB=1, same as build-toolchain.sh does
# for its own zig dylib cross-builds.

set(LLVM_BUILD_LLVM_DYLIB ON CACHE BOOL "" FORCE)
set(LLVM_LINK_LLVM_DYLIB ON CACHE BOOL "" FORCE)
set(CLANG_LINK_LLVM_DYLIB ON CACHE BOOL "" FORCE)

# Clear version suffix to prevent versioned library names like
# libLLVM.so.23.0.0-rc1, which lld doesn't recognize.
set(LLVM_VERSION_SUFFIX "" CACHE STRING "" FORCE)
