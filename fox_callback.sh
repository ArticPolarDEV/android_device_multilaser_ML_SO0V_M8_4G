#!/bin/bash
# Chamado pelo OrangeFox: $1 = pasta, $2 = --first-call (ramdisk) ou --last-call
[ "$2" = "--first-call" ] || exit 0
R="$1"

# A boot tem 32 MB: kernel+dtb+header deixam ~16,8 MB para o ramdisk. A medida
# abaixo tende a sair um pouco MAIOR que a final (o OrangeFox ainda compacta e
# remove arquivos depois).
BUDGET=16800000
AQUI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
tamanho() { (cd "$R" && find . | LC_ALL=C sort | cpio -o -H newc 2>/dev/null | gzip -9 | wc -c); }

# Apaga uma biblioteca somente se nenhum outro arquivo citar o nome dela
limpa_libs() {
    local mudou=1 lib f
    while [ $mudou = 1 ]; do
        mudou=0
        for lib in libandroidicu.so libicui18n.so libicuuc.so libchrome.so libevent.so \
                   libclang_rt.ubsan_standalone-aarch64-android.so libncurses.so; do
            f="$R/system/lib64/$lib"
            [ -f "$f" ] || continue
            if ! grep -rlF --exclude="$lib" --exclude=linker64 --exclude='ramdisk-files.*' -- "$lib" "$R/system" "$R/sbin" "$R/vendor" >/dev/null 2>&1; then
                rm -f "$f"; mudou=1; echo "fox_callback: removida $lib (sem uso)"
            fi
        done
    done
}

[ -d "$R/twres/languages" ] && find "$R/twres/languages" -type f -name '*.xml' \
    ! -name 'en.xml' ! -name 'pt_BR.xml' ! -name 'pt_PT.xml' -delete
limpa_libs
atual=$(tamanho); echo "fox_callback: ramdisk estimado $atual / $BUDGET"

# A libsqlite (usada pelo keystore2) puxa ~1,8 MB de ICU so para ordenar texto.
# Troca por um substituto vazio, somente se ele cobrir todos os simbolos usados.
if [ "$atual" -gt $BUDGET ] && [ -f "$R/system/lib64/libandroidicu.so" ] && [ -f "$R/system/lib64/libsqlite.so" ]; then
    stub="$AQUI/stub/libandroidicu_stub.so"
    faltam=$(comm -23 \
        <(readelf --dyn-syms -W "$R/system/lib64/libsqlite.so" | awk '$7=="UND" && $8 ~ /_android/ {sub(/@.*/,"",$8); print $8}' | LC_ALL=C sort -u) \
        <(readelf --dyn-syms -W "$stub" | awk '$7!="UND" && $8 ~ /_android/ {print $8}' | LC_ALL=C sort -u))
    if [ -z "$faltam" ]; then
        echo "fox_callback: trocando ICU por substituto minimo"
        cp "$stub" "$R/system/lib64/libandroidicu.so"
        limpa_libs
        atual=$(tamanho); echo "fox_callback: ramdisk estimado $atual / $BUDGET"
    else
        echo "fox_callback: substituto ICU incompleto, mantendo a original. Faltam: $faltam"
    fi
fi

if [ "$atual" -gt $BUDGET ]; then
    echo "fox_callback: removendo update_engine_sideload (sem OTA por sideload)"
    rm -f "$R/system/bin/update_engine_sideload" "$R/system/bin/keystore_cli_v2"
    limpa_libs
    atual=$(tamanho); echo "fox_callback: ramdisk estimado $atual / $BUDGET"
fi

if [ "$atual" -gt $BUDGET ]; then
    echo "fox_callback: removendo copias em /vendor de bibliotecas que ja existem em /system"
    for f in "$R"/vendor/lib64/*.so; do
        [ -f "$R/system/lib64/$(basename "$f")" ] && rm -f "$f"
    done
    atual=$(tamanho); echo "fox_callback: ramdisk estimado $atual / $BUDGET"
fi
[ "$atual" -gt $BUDGET ] && echo "fox_callback: AVISO - ramdisk ainda acima do teto"
exit 0
