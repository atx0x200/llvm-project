# Clang + LLVM "Canadian cross" toolchain for Hexagon Linux (musl)
#
# A Canadian cross build produces a compiler that itself RUNS on the
# target machine (host == target == hexagon-unknown-linux-musl), while
# being compiled on a different build machine (e.g. aarch64-linux-gnu).
#
#   build  = whatever machine runs this cmake/ninja invocation
#            (aarch64-linux-gnu in this project)
#   host   = hexagon-unknown-linux-musl  (where the resulting clang/lld run)
#   target = hexagon-unknown-linux-musl  (what the resulting clang/lld emit)
#
# The compiler used to build THIS clang (CC/CXX) is the already-built
# hexagon-unknown-linux-musl-clang from clang+llvm-main/<bootstrap-host>/,
# produced by the ordinary build_llvm_clang{,_cross} step in
# build-toolchain.sh. That compiler already defaults to
# --target=hexagon-unknown-linux-musl, so it compiles this LLVM source
# tree straight into Hexagon object code without extra flags.
#
# This build does NOT rebuild musl/compiler-rt/libc++/libunwind for
# hexagon-unknown-linux-musl -- those are triple-specific, not
# host-machine-specific, and are already present in the bootstrap
# compiler's target/hexagon-unknown-linux-musl sysroot. build-canadian-
# toolchain.sh copies that sysroot into this install tree unchanged.
#
# Usage:
#   cmake -G Ninja \
#     CC=<bootstrap>/bin/hexagon-unknown-linux-musl-clang \
#     CXX=<bootstrap>/bin/hexagon-unknown-linux-musl-clang++ \
#     -DLLVM_HOST_TRIPLE=hexagon-unknown-linux-musl \
#     -DLLVM_NATIVE_TOOL_DIR=<path-to-build-machine-native-tblgen-bin> \
#     -DCMAKE_CROSSCOMPILING:BOOL=ON \
#     -C clang/cmake/caches/hexagon-unknown-linux-musl-clang-canadian.cmake \
#     -DCMAKE_INSTALL_PREFIX=<prefix> \
#     -B <build> -S llvm
#   cmake --build <build> --target install-distribution
#
# See also: hexagon-lldb-server-canadian.cmake (../../lldb/cmake/caches)
# for the (currently non-functional) optional lldb-server add-on.

set(LLVM_TARGETS_TO_BUILD "Hexagon" CACHE STRING "")
set(LLVM_ENABLE_PROJECTS "clang;lld" CACHE STRING "")
set(CMAKE_BUILD_TYPE Release CACHE STRING "")
set(LLVM_ENABLE_PIC ON CACHE BOOL "")

# Hexagon is a 32-bit target; the build machine (aarch64) is 64-bit.
# CMake's own try-compile based detection normally gets this right from
# a real cross compile, but set it explicitly since it's load-bearing
# for several llvm/cmake ABI checks.
set(CMAKE_SIZEOF_VOID_P 4 CACHE STRING "")

# The hexagon-unknown-linux-musl musl sysroot has none of these
# optional libraries, and there is no CMAKE_SYSROOT/FIND_ROOT_PATH set
# up to keep CMake's find_library()/find_package() calls from picking
# up the *build* machine's (aarch64) copies instead -- which would
# fail to link into a hexagon binary. Force them off rather than rely
# on the (mostly graceful, but noisy) auto-detection fallback.
set(LLVM_ENABLE_ZLIB OFF CACHE BOOL "")
set(LLVM_ENABLE_ZSTD OFF CACHE BOOL "")
set(LLVM_ENABLE_LIBXML2 OFF CACHE BOOL "")
set(LLVM_ENABLE_LIBEDIT OFF CACHE BOOL "")
set(LLVM_ENABLE_LIBPFM OFF CACHE BOOL "")

# No LLVM dylib -- this is a self-hosted, statically-linked toolchain
# distribution, same as every other triple built by build-toolchain.sh.
set(LLVM_BUILD_LLVM_DYLIB OFF CACHE BOOL "")
set(LLVM_LINK_LLVM_DYLIB OFF CACHE BOOL "")
set(LLVM_VERSION_SUFFIX "" CACHE STRING "")

set(CMAKE_INSTALL_RPATH "$ORIGIN/../lib" CACHE STRING "")

# Clang defaults: a bare `clang` on the device compiles for the device.
set(LLVM_DEFAULT_TARGET_TRIPLE "hexagon-unknown-linux-musl" CACHE STRING "")
set(CLANG_DEFAULT_CXX_STDLIB "libc++" CACHE STRING "")
set(CLANG_DEFAULT_RTLIB "compiler-rt" CACHE STRING "")
set(CLANG_DEFAULT_UNWINDLIB "libunwind" CACHE STRING "")
set(CLANG_DEFAULT_LINKER "lld" CACHE STRING "")
set(CLANG_DEFAULT_OBJCOPY "llvm-objcopy" CACHE STRING "")

# DEFAULT_SYSROOT is relative to bin/, just like every other triple's
# install tree (clang+llvm-main/<triple>/{bin,target}/...). The sysroot
# itself is copied in by build-canadian-toolchain.sh, not built here.
set(DEFAULT_SYSROOT "../target/hexagon-unknown-linux-musl/" CACHE STRING "")

set(CLANG_LINKS_TO_CREATE
  hexagon-linux-musl-clang++
  hexagon-linux-musl-clang
  hexagon-unknown-linux-musl-clang++
  hexagon-unknown-linux-musl-clang
  hexagon-none-elf-clang++
  hexagon-none-elf-clang
  hexagon-unknown-none-elf-clang++
  hexagon-unknown-none-elf-clang
  hexagon-qurt-clang++
  hexagon-qurt-clang
  hexagon-unknown-qurt-clang++
  hexagon-unknown-qurt-clang
  clang++
  clang-cl
  clang-cpp
  CACHE STRING "")

# Trim, same rationale as the other distribution caches.
set(LLVM_INSTALL_TOOLCHAIN_ONLY ON CACHE BOOL "")
set(LLVM_INCLUDE_TESTS OFF CACHE BOOL "")
set(LLVM_INCLUDE_DOCS OFF CACHE BOOL "")

set(LLVM_TOOLCHAIN_TOOLS
  llvm-addr2line
  llvm-ar
  llvm-config
  llvm-cov
  llvm-cxxfilt
  llvm-dwarfdump
  llvm-mc
  llvm-nm
  llvm-objcopy
  llvm-objdump
  llvm-profdata
  llvm-ranlib
  llvm-readelf
  llvm-readobj
  llvm-size
  llvm-strings
  llvm-strip
  llvm-symbolizer
  CACHE STRING "")

# No ELD, no builtins/runtimes sub-builds here -- this build only
# produces the compiler/linker/tools themselves. builtins, compiler-rt,
# libc++, libc++abi and libunwind for hexagon-unknown-linux-musl are
# copied in from the bootstrap toolchain's sysroot instead of being
# rebuilt, since they are identical bits regardless of which machine
# hosts the compiler.
set(LLVM_DISTRIBUTION_COMPONENTS
  clang
  clang-resource-headers
  lld
  ${LLVM_TOOLCHAIN_TOOLS}
  CACHE STRING "")
