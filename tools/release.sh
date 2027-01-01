#!/bin/bash
# tools/release.sh <versao> "<notas>"  publica o conteudo do jogo como atualizacao direta
set -euo pipefail
cd "$(dirname "$0")/.."
REPO=sirleodeveloper/jogo1v1
T=${COMMIT_TRAILER:-}; name=$1; notes=${2:-}
build=$(( $(python3 -c 'import json;print(json.load(open("version.json"))["build"])') + 1 ))
tools/dev/t.sh tools/dev/test_sim.gd | tail -1 | grep -q "FALHAS: 0" || { echo "testes falharam"; exit 1; }
echo "{\"build\": $build, \"name\": \"$name\"}" > version.json
tools/export.sh pack >/dev/null 2>&1
f=build/pack.pck
x=build/extra.pck; xsha=$(sha256sum $x | cut -d' ' -f1); xasset=extra-${xsha:0:16}.pck # os lugares que nao cabem nos 100 MB (tools/slim.py)
[ "$(stat -c%s $f)" -lt 104857600 ] && [ "$(stat -c%s $x)" -lt 104857600 ] || { echo "pacote passou de 100 MiB"; exit 1; }
sha=$(sha256sum $f | cut -d' ' -f1); size=$(stat -c%s $f); asset=real-$build.pck
git add -A; git diff --cached --quiet || git commit -qm "Versão $name$T"; git push -q origin HEAD:realista
# os pacotes ficam no ramo "downloads", separado do codigo
w=$(mktemp -d); git worktree prune
git fetch -q origin downloads:refs/remotes/origin/downloads; git worktree add -q --detach "$w" origin/downloads
cp $f "$w/$asset"; cp $x "$w/$xasset"; git -C "$w" add -A; git -C "$w" commit -qm "Pacote $name$T"; git -C "$w" push -q origin HEAD:downloads
git worktree remove --force "$w"
url=https://raw.githubusercontent.com/$REPO/downloads/$asset
NOTES="$notes" python3 - "$build" "$name" "$url" "$sha" "$size" <<'P'
import json,sys,os
b,n,u,s,z=sys.argv[1:]
json.dump({"build":int(b),"name":n,"url":u,"sha256":s,"size":int(z),"min_apk":14,"notes":os.environ["NOTES"]},open("updates/version.json","w"),indent=1,ensure_ascii=False)
P
curl -fsSL "$url" | sha256sum | grep -q "$sha" || { echo "o pacote no ar nao confere"; exit 1; }
curl -fsSL "https://raw.githubusercontent.com/$REPO/downloads/$xasset" | sha256sum | grep -q "$xsha" || { echo "o pacote de lugares no ar nao confere"; exit 1; }
# o aviso so muda depois que o pacote ja esta no ar
git add updates; git commit -qm "Publica a atualização $name$T"; git push -q origin HEAD:realista
echo "publicado $name (build $build)"
