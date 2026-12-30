# Motor corrigido para Android
O Godot 4.7.2 pode fechar sozinho em alguns celulares: ao desenhar a interface ele pede memória ao driver de vídeo e escreve nela sem conferir se o driver deu
(https://github.com/godotengine/godot/issues/124947). O remendo confere e, se faltar, envia os dados por outro caminho.

1. Código do Godot 4.7.2-stable, NDK 29.0.14206865 em `$ANDROID_HOME/ndk/29.0.14206865`, `python misc/scripts/install_swappy_android.py`.
2. `patch -p1 < canvas_map_null.patch`
3. `scons platform=android target=template_release arch=arm64 production=yes lto=none swappy=yes` e o mesmo com `arch=arm32`.
4. `tools/engine/template.sh <pasta com as libs> <modelo original> <modelo novo>` troca as bibliotecas do modelo oficial. O modelo novo vai em `custom_template/release` só na hora de exportar o APK.

Ao trocar de versão do Godot, veja se o defeito já foi corrigido lá antes de repetir.
