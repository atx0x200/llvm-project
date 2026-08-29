# Optional add-on to hexagon-unknown-linux-musl-clang-canadian.cmake to
# also build lldb-server for the Hexagon Linux Canadian-cross toolchain.
#
# ============================================================================
# KNOWN BLOCKER -- read before enabling this file
# ============================================================================
# lldb-server's ptrace-based Linux backend
# (lldb/source/Plugins/Process/Linux/NativeRegisterContextLinux_*.cpp) has
# no Hexagon implementation, upstream or in this fork. Every existing file
# in that directory (NativeRegisterContextLinux_{arm,arm64,x86,riscv64,
# ppc64le,s390x,loongarch64}.cpp) is wrapped in
#     #if defined(__<arch>__)
#     ...
#     #endif
# and none of those guards match __hexagon__. When compiled for Hexagon,
# every one of those translation units is empty, so
# NativeRegisterContextLinux::CreateHostNativeRegisterContextLinux (declared
# in NativeRegisterContextLinux.h, called from NativeThreadLinux.cpp) has NO
# definition anywhere. This is an undefined-reference LINK FAILURE, not a
# graceful runtime fallback -- enabling this cache file today will make
# `cmake --build ... --target lldb-server` fail.
#
# What exists already in this fork that a real port could build on:
#   - lldb/source/Plugins/ABI/Hexagon/ABISysV_hexagon.cpp   (calling convention)
#   - lldb/source/Plugins/DynamicLoader/Hexagon-DYLD/       (dynamic loader)
# What's missing:
#   - NativeRegisterContextLinux_hexagon.{h,cpp} (ptrace GETREGSET/SETREGSET,
#     breakpoint/watchpoint support)
#   - RegisterInfoPOSIX_hexagon.{h,cpp} (register number tables / DWARF regnums)
#   - CMakeLists.txt wiring in lldb/source/Plugins/Process/Linux
# The kernel-side ABI to build this against is in the RubikPi Hexagon Linux
# tree: arch/hexagon/include/uapi/asm/ptrace.h and uapi/asm/user.h (the
# latter has a flat 48-word struct user_regs_struct -- r0-r31, sa0/lc0/sa1/
# lc1, m0/m1, usr, p3_0, gp, ugp, pc, cause, badva, cs0/cs1), plus
# arch/hexagon/kernel/ptrace.c for how the kernel implements GETREGSET.
#
# Until that port exists, this file is provided so the wiring is ready to
# go, not because building lldb-server will currently succeed.
# ============================================================================

set(LLVM_ENABLE_PROJECTS "clang;lld;lldb" CACHE STRING "" FORCE)

# Only lldb-server is wanted on-device, not the full interactive lldb
# driver -- drop everything that pulls in Python/editline/curses/Lua so a
# minimal ptrace-only debug stub is all that's being asked of the (missing)
# Hexagon backend.
set(LLDB_ENABLE_PYTHON OFF CACHE BOOL "" FORCE)
set(LLDB_ENABLE_LUA OFF CACHE BOOL "" FORCE)
set(LLDB_ENABLE_LIBEDIT OFF CACHE BOOL "" FORCE)
set(LLDB_ENABLE_CURSES OFF CACHE BOOL "" FORCE)
set(LLDB_ENABLE_LZMA OFF CACHE BOOL "" FORCE)
set(LLDB_INCLUDE_TESTS OFF CACHE BOOL "" FORCE)
