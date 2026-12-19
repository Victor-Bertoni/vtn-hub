#!/usr/bin/env bash
# Baixa do Sinduscon-MG as tabelas do CUB/m² dos últimos 36 meses que ainda não estão em cub/.
set -u
mkdir -p cub
MESES=(janeiro fevereiro marco abril maio junho julho agosto setembro outubro novembro dezembro)
UA='Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Safari/537.36'
base=$(date -u +%Y-%m-15)
for v in $(seq 1 36); do
  ref=$(date -u -d "$base -$v month" +%Y-%m)
  ano=${ref%-*}; mes=$((10#${ref#*-}))
  nome="tabela_cub_${MESES[$((mes-1))]}_${ano}.pdf"
  [ -s "cub/$nome" ] && continue
  for d in 1 0 2; do
    p=$(date -u -d "$ref-15 +$d month" +%Y/%m)
    url="https://sinduscon-mg.org.br/wp-content/uploads/$p/$nome"
    if curl -fsSL -A "$UA" --max-time 60 -o /tmp/cub.pdf "$url" && [ "$(head -c 4 /tmp/cub.pdf)" = "%PDF" ]; then
      mv /tmp/cub.pdf "cub/$nome"; echo "baixado: $url"; break
    fi
    rm -f /tmp/cub.pdf
  done
done
# índice que o app lê
python3 - <<'P'
import os, json
a = sorted(f for f in os.listdir('cub') if f.startswith('tabela_cub_') and f.endswith('.pdf'))
json.dump({'arquivos': a}, open('cub/indice.json', 'w'))
print(len(a), 'tabelas')
P
