#!/usr/bin/env bash
# Claude Code statusrad: modell och hur stor kontexten är just nu.
# Får sessionens JSON på stdin, första raden vi skriver ut visas.
jq -r '
  (.context_window.current_usage // {}) as $u
  | (($u.input_tokens // 0) + ($u.cache_read_input_tokens // 0) + ($u.cache_creation_input_tokens // 0)) as $t
  | "\(.model.display_name) · \($t / 1000 | floor)k tokens (\(.context_window.used_percentage // 0 | floor)%)"
'
