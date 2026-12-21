#!/usr/bin/env bash
url="${1:-http://127.0.0.1:8080/api/health}"

if code=$(curl -sS -o /dev/null -w "%{http_code}" --max-time 5 "$url"); then     
    if [[ "$code" == "200" ]]; then
        printf "OK: %s returned HTTP %s\n" "$url" "$code";
        exit 0; 
    fi;
       
    printf "Error: %s returned HTTP %s\n" "$url" "$code" >&2;
    exit 1;
fi

printf "Check failed: curl error for %s\n" "$url" >&2; 
exit 1
