#!/bin/bash
# tools/release.sh <versao> "<notas>"  publica o conteudo do jogo como atualizacao direta
set -euo pipefail
cd "$(dirname "$0")/.."
REPO=sirleodeveloper/jogo1v1
name=$1; notes=${2:-}
build=$(( $(python3 -c 'import json;print(json.load(open("version.json"))["build"])') + 1 ))
tools/dev/t.sh tools/dev/test_sim.gd | tail -1 | grep -q "FALHAS: 0" || { echo "testes falharam"; exit 1; }
echo "{\"build\": $build, \"name\": \"$name\"}" > version.json
tools/export.sh pack >/dev/null 2>&1
f=build/pack.pck
sha=$(sha256sum $f | cut -d' ' -f1); size=$(stat -c%s $f); asset=pack-$build.pck
git add -A; git commit -qm "Versão $name"; git push -q origin HEAD:main
id=$(gh api repos/$REPO/releases -f tag_name=v$name -f name="$name" -f body="$notes" --jq .id)
url=$(gh api --method POST "https://uploads.github.com/repos/$REPO/releases/$id/assets?name=$asset" -H "Content-Type: application/octet-stream" --input $f --jq .browser_download_url)
NOTES="$notes" python3 - "$build" "$name" "$url" "$sha" "$size" <<'P'
import json,sys,os
b,n,u,s,z=sys.argv[1:]
json.dump({"build":int(b),"name":n,"url":u,"sha256":s,"size":int(z),"min_apk":1,"notes":os.environ["NOTES"]},open("updates/version.json","w"),indent=1,ensure_ascii=False)
P
# o aviso so muda depois que o pacote ja esta no ar
git add updates; git commit -qm "Publica a atualização $name"; git push -q origin HEAD:main
echo "publicado $name (build $build)"
