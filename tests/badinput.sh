#!/bin/sh
#
# Checks that FlexCat neither crashes nor fails silently on broken input.
#
#   tests/badinput.sh [path to flexcat, default src/bin_unix/flexcat]

F=$1
[ -n "$F" ] || F=$(dirname "$0")/../src/bin_unix/flexcat
F=$(realpath "$F")
D=$(mktemp -d) && cd "$D" || exit 1
FAILED=0

# check <expected exit code> <text expected in the output> <arguments...>
check()
{
  WANT=$1; TEXT=$2; shift 2
  "$F" "$@" >out 2>&1
  GOT=$?
  if [ $GOT -ne "$WANT" ] || { [ -n "$TEXT" ] && ! grep -qF -- "$TEXT" out; }
  then
    echo "FAILED (exit code $GOT, expected $WANT): flexcat $*"
    cat out
    FAILED=1
  fi
}

mkdir dir.x
printf 'MSG_A (0//)\nHello\\n\n' >a.cd
cp a.cd dir.x/noext
: >empty.cd
printf '#language' >lang.cd
printf '#bogus\n' >bogus.cd
printf '#lengthbytes 9\n' >length.cd
printf '#lengthbytes 2\nMSG_A (0//)\nHello\n' >len2.cd
printf '%%f2 %%o3 %%b %%l %%2a%%2t%%z %%s\n' >all.sd
printf 'x%%f' >eol.sd
printf '%%11a\n' >width.sd
printf '##stringtype pascal\n%%s\n' >pascal.sd
printf '##stringtype C\n%%s\n' >c.sd
printf '## version $VER: a.catalog 1.0 (1.1.2026)\n## language deutsch\n## codeset 0\n' >head
{ cat head; printf '## chunk AB\n'; } >chunk.ct
{ cat head; printf '; **Neu**\nMSG_A\nHallo\n'; } >ok.ct
printf '## rcsid $Date: 2026/01/02 $ $Revision: 1.4 $\n## name a\n## language deutsch\n## codeset 0\nMSG_A\nHallo\n' >rcs.ct

check 10 "cannot open catalog description 'typo.cd'" typo.cd a.h=c.sd
check 10 "cannot open source description file 'typo.sd'" a.cd a.h=typo.sd
check 10 "cannot open source file 'typo/a.h'" a.cd typo/a.h=c.sd
check 10 "cannot create catalog translation 'typo/a.ct'" a.cd NEWCTFILE typo/a.ct
check 10 "error while reading 'dir.x'" a.cd a.h=dir.x
check 10 "giving up because of the problems in 'bogus.cd'" bogus.cd
check 10 "lengthbytes cannot be larger" length.cd
check 10 "control sequence" a.cd a.h=eol.sd
check 10 "field width 11 is too large" a.cd a.h=width.sd
check 10 "chunk ID must be" a.cd chunk.ct CATALOG a.catalog
check 10 "missing argument for 'OLDMSGNEW'" a.cd OLDMSGNEW
check 0 "" dir.x/noext dir.x/a.h=all.sd
check 0 "" empty.cd a.h=all.sd
check 0 "" lang.cd a.h=all.sd
check 0 "" a.cd ok.ct NEWCTFILE new.ct COPYMSGNEW "OLDMSGNEW=**Neu**"
check 0 "" a.cd rcs.ct CATALOG a.catalog
check 0 "" a.cd a.pas=pascal.sd
grep -qF "'Hello'#10''" a.pas || { echo "FAILED: Pascal string"; FAILED=1; }
check 0 "" len2.cd len.h=c.sd
grep -qF '"\000\005Hello"' len.h || { echo "FAILED: length bytes"; FAILED=1; }
if [ -e /dev/full ]
then
  check 10 "error while writing '/dev/full'" a.cd ok.ct CATALOG /dev/full
fi

cd / && rm -r "$D"
[ $FAILED -eq 0 ] && echo "All tests passed."
exit $FAILED
