#! /usr/bin/env bash
#
# searches the source tree for .c files and generates
# a portable makefile include with dependencies listed

rm_flag=-i

while :
do
    case "$1" in
        -f | --force)
            rm_flag=-f
            shift
            ;;
        -*)
            echo "Error: Unknown option: $1" >&2
            exit 1
            ;;
        *)
            break
            ;;
    esac
done

if [ -f Makefile ]; then
    rm $rm_flag Makefile
fi

if [ -f Makefile.in ]; then
    rm $rm_flag Makefile.in
fi

printf ".POSIX:\n\
CC      =clang\n\
CFLAGS  =-Wall -g\n\
LDLIBS  =\n\
LDFLAGS =\n\n" > Makefile

# search the source tree and create a list of source.c file paths
tmp_file=$(mktemp)
du -ah | sed -n '/.*\.c/p' | sed 's/.*\t\.\///' > $tmp_file

# generate dependencies using compiler of choice
CC="clang"
objs=""
tmp_file_in=$(mktemp)
while read -r line; do
    $CC -MM $line >> $tmp_file_in
    tmp=${line##*/}
    objs+="build/${tmp%c}o "
done < $tmp_file

# $^ is not posix compliant but the alternative is a huge eye sore...
printf "exe: %s\n\t\$(CC) \$(LDFLAGS) -o exe $^ \$(LDLIBS)\n" "$objs" >> Makefile
printf "clean:\n\trm -f exe %s\n\ninclude Makefile.in" "$objs" >> Makefile

mkdir -p build

sed '/.*\.o/s/^/build\//' < $tmp_file_in > Makefile.in
awk '/build\/.*\.o/ {
    if ($NF == "\\") { 
        do {
            print; getline; 
        } while ($NF == "\\")
    }
    print;
    print "\t$(CC) $(CFLAGS) -c $< -o $@"
}' < Makefile.in > $tmp_file_in

cat $tmp_file_in > Makefile.in

echo \~ Happy coding! \~
