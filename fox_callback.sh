#!/bin/bash
# Chamado pelo OrangeFox: $1 = pasta, $2 = --first-call (ramdisk) ou --last-call
[ "$2" = "--first-call" ] || exit 0
[ -d "$1/twres/languages" ] || exit 0
find "$1/twres/languages" -type f -name '*.xml' \
    ! -name 'en.xml' ! -name 'pt_BR.xml' ! -name 'pt_PT.xml' -delete
echo "fox_callback: mantidos apenas en, pt_BR e pt_PT"
