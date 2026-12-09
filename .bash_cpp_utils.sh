# C++ utility functions. Sourced from ~/.bashrc.

# cppinit <name>: scaffold a CMake C++ project in the current directory.
cppinit() {
  if [ $# -eq 0 ]; then
    echo "Please supply a executable name" >&2
    return 1
  fi

  if [ $# -gt 1 ]; then
    echo "Please supply only one executable name" >&2
    return 1
  fi

  mkdir -p src build include || return 1
  printf "#include <iostream>\n\nint main(){\n\tstd::cout << \"Hello\\\\n\";\n\treturn 0;\n}\n" >src/main.cpp

  printf "cmake_minimum_required(VERSION 3.23)\nproject(%s)\nadd_executable(%s)\ntarget_sources(%s PRIVATE src/main.cpp)\n" "$1" "$1" "$1" >CMakeLists.txt
}

# Shared argument handling for cppadd and cpprm. Sets name, lib, srcdir and
# incdir, which the caller declares local.
_cpp_paths() {
  local usage="usage: ${FUNCNAME[1]} [-i] <filename> [libname]   (-i needs a libname)"
  local arg nested=0 args=()
  for arg in "$@"; do
    case "$arg" in
      -i) nested=1 ;;
      -*) echo "$usage" >&2; return 1 ;;
      *) args+=("$arg") ;;
    esac
  done

  if [ ${#args[@]} -lt 1 ] || [ ${#args[@]} -gt 2 ] ||
    { [ "$nested" -eq 1 ] && [ ${#args[@]} -ne 2 ]; }; then
    echo "$usage" >&2
    return 1
  fi

  name="${args[0]}" lib="${args[1]:-}"
  srcdir="./src${lib:+/$lib}" incdir="./include${lib:+/$lib}"
  [ "$nested" -eq 1 ] && incdir="$incdir/include"
  return 0
}

# cppadd [-i] <filename> [libname]: create src/[libname/]<filename>.cpp and
# include/[libname/]<filename>.h, creating folders as needed.
# With -i the header goes in include/<libname>/include/ instead.
cppadd() {
  local name lib srcdir incdir
  _cpp_paths "$@" || return 1

  mkdir -p "$srcdir" "$incdir" || return 1

  touch "$srcdir/$name.cpp" "$incdir/$name.h" || return 1

  echo "created $srcdir/$name.cpp and $incdir/$name.h"
}

# cpprm [-i] <filename> [libname]: remove the .cpp/.h pair that cppadd created
# with the same arguments. Also removes the libname folders if that leaves them
# empty.
cpprm() {
  local name lib srcdir incdir
  _cpp_paths "$@" || return 1

  local cpp="$srcdir/$name.cpp" hdr="$incdir/$name.h" removed=0 f
  for f in "$cpp" "$hdr"; do
    if [ -f "$f" ]; then
      rm -- "$f" || return 1
      echo "removed $f"
      removed=1
    fi
  done

  if [ "$removed" -eq 0 ]; then
    echo "cpprm: neither $cpp nor $hdr exists" >&2
    return 1
  fi

  if [ -n "$lib" ]; then
    rmdir -- "$srcdir" "$incdir" 2>/dev/null
    # With -i, incdir was include/<lib>/include, so its parent may be empty too.
    rmdir -- "./include/$lib" 2>/dev/null
  fi
  return 0
}
