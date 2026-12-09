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

# cppadd <filename> [libname]: create src/[libname/]<filename>.cpp and
# include/[libname/]<filename>.h, creating folders as needed.
cppadd() {
  if [ $# -lt 1 ] || [ $# -gt 2 ]; then
    echo "usage: cppadd <filename> [libname]" >&2
    return 1
  fi

  local srcdir="./src" incdir="./include"
  if [ $# -eq 2 ]; then
    srcdir="./src/$2"
    incdir="./include/$2"
  fi

  mkdir -p "$srcdir" "$incdir" || return 1

  touch "$srcdir/$1.cpp" "$incdir/$1.h" || return 1

  echo "created $srcdir/$1.cpp and $incdir/$1.h"
}

# cpprm <filename> [libname]: remove the .cpp/.h pair that cppadd created.
# Also removes the libname folders if that leaves them empty.
cpprm() {
  if [ $# -lt 1 ] || [ $# -gt 2 ]; then
    echo "usage: cpprm <filename> [libname]" >&2
    return 1
  fi

  local srcdir="./src" incdir="./include"
  if [ $# -eq 2 ]; then
    srcdir="./src/$2"
    incdir="./include/$2"
  fi

  local cpp="$srcdir/$1.cpp" hdr="$incdir/$1.h" removed=0 f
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

  if [ $# -eq 2 ]; then
    rmdir -- "$srcdir" "$incdir" 2>/dev/null
  fi
  return 0
}
