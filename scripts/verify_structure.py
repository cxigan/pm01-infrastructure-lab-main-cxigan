#!/usr/bin/env python3
import json, pathlib, re, sys
root=pathlib.Path(__file__).resolve().parents[1]
vs=json.loads((root/'data/variants.json').read_text(encoding='utf-8'))
assert len(vs)==14 and len({v['variant'] for v in vs})==14
assert len({v['unit_code'] for v in vs})==14
for p in ['compose.yaml','.devcontainer/devcontainer.json','nginx/default.conf','app/server.mjs','database/001_schema.sql']:
 assert (root/p).is_file(),p
j=json.loads((root/'.devcontainer/devcontainer.json').read_text())
assert j['portsAttributes']['8080']['visibility']=='private'
compose=(root/'compose.yaml').read_text(); assert '127.0.0.1:8080:80' in compose
print('OK: 14 вариантов, файлы среды, приватный порт 8080')
