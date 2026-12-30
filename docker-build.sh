#!/bin/sh
#
#	docker-build.sh
#
#	Builds FlexCat for AmigaOS 4 in Docker and puts the executable in
#	ChangedFiles/ so pFTP can fetch it from FileZilla Server.
#
#	Run it from Git Bash in the project folder:  sh docker-build.sh
#	"sh docker-build.sh clean" starts the next build from scratch.
#
#	E: is a FAT32 drive, which Docker Desktop can't mount, so the source
#	is copied into a Docker volume instead. The volume keeps the .o files,
#	so the next build only compiles what changed.
#

IMAGE=walkero/amigagccondocker:os4-gcc15
VOLUME=flexcat-build
OUTDIR=ChangedFiles

export MSYS_NO_PATHCONV=1		# Stops Git Bash rewriting /src into a Windows path

cd "$(dirname "$0")" || exit 1

if ! docker info >/dev/null 2>&1
then
	echo "Docker isn't running. Start Docker Desktop and try again."
	exit 1
fi

if [ "$1" = "clean" ]
then
	docker volume rm "$VOLUME" >/dev/null 2>&1
	echo "Removed the $VOLUME volume; the next build compiles everything."
	exit 0
fi

# A failed build mustn't leave an old executable that looks current
rm -f "$OUTDIR/flexcat"

# DEBUG= makes a release build. DEBUGSYM replaces -gstabs, which GCC 15 doesn't have.
# No -j: the Makefile doesn't say that the objects need their directories first.
CONTAINER=$(docker create -v "$VOLUME":/src -w /src "$IMAGE" \
	make -C src OS=os4 DEBUG= DEBUGSYM=-g) || exit 1

# tar keeps the modification times, so make can tell which files changed
tar -cf - src | docker cp - "$CONTAINER":/src

START=$(date +%s)
docker start -a "$CONTAINER"
RESULT=$?

if [ $RESULT -eq 0 ]
then
	mkdir -p "$OUTDIR"
	docker cp "$CONTAINER":/src/src/bin_os4/flexcat "$OUTDIR/flexcat" && \
		echo "Built in $(( $(date +%s) - START ))s: $OUTDIR/flexcat ($(wc -c < "$OUTDIR/flexcat") bytes)"
	RESULT=$?
else
	echo "Build failed."
fi

docker rm "$CONTAINER" >/dev/null
exit $RESULT
