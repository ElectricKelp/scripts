# scripts
just some handy-dandy tools.

## Makefile-Generator.sh
searches the source tree for .c files and generates a posix compliant makefile with dependencies listed in a separate include.

just call at the top of the source tree and follow the prompts.

change the CC variable in the script if you want use a different compiler, currently uses the -MM option from clang to grab dependencies.
