#!/bin/bash
set -e

if [[ -z $1 ]]; then
    echo "No Input"
    exit 1
fi

if [[ $1 != *.AppImage ]]; then
    echo "$1 is not an AppImage"
    exit 1
fi

filename=$(basename $1 .AppImage)
dname=$(dirname $1)
d="${dname}/${filename}"
appimager="squashfs-root"

mkdir -v ${d}
cd ${d}
echo "cwd: $(pwd)"

$1 --appimage-extract

mkdir -vp ~/.local/share/icons/

cp -vr "${appimager}"/usr/share/icons/* ~/.local/share/icons/
declare -a fdesktop
fdesktop=$(ls -1 ${appimager}/*.desktop)
cp -v "${fdesktop[0]}" ~/.local/share/applications/

desktopfname=$(basename $fdesktop .desktop)
execname=$(cat ${fdesktop[0]} | /bin/grep "^Exec=" | cut -d= -f2 | cut -d' ' -f1)
mkdir -vp ~/.local/bin/
mkdir -vp ~/applications/

cd ..
echo "cwd: $(pwd)"
mv -v "$1" ~/applications/
ln -vs "${HOME}/applications/${filename}.AppImage" "${HOME}/.local/bin/${execname}"

echo "Clean up"
echo "  removing ${d}"
rm -rf "${d}"

echo "Updating desktop database"
update-desktop-database
