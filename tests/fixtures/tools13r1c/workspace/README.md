# Developer Studio Native Guest Navigation Fixture

This disposable four-file C++ workspace supports the TOOLS_RECOVERY4R1 guest navigation checks. It has no generated binaries or external dependencies.

All files use UTF-8 without a byte-order mark and LF line endings. Guest paths are rooted at `/TOOLS13R1C/workspace`; source line numbers are 1-based.

## Navigation targets

- Go to File: open `main.cpp`.
- Go to Line: open `main.cpp` at line 6, the `double_value` call.
- Symbol navigation: follow `double_value` from `main.cpp:6` to its declaration in `helpers.h:3` and definition in `helpers.cpp:3`.
- Back/Forward history: navigate from `main.cpp:6` to `helpers.cpp:3`, go Back to `main.cpp:6`, then Forward to `helpers.cpp:3`.
- Task List: activate the TODO at `main.cpp:4` and FIXME at `helpers.cpp:4`.

Expected Task List entries are `main.cpp`, line 4, TODO and `helpers.cpp`, line 4, FIXME. Both annotations are saved in source files and reside in genuine C++ line comments.
