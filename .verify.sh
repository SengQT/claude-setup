set -euo pipefail

git ls-files -z '*.sh' | xargs -0 -n1 bash -n
git ls-files -z '*.json' | xargs -0 -n1 python3 -I -c 'import json, sys; json.load(open(sys.argv[1]))'

checks=()
git ls-files -z '*.test.cjs' '*/test_*.mjs' | xargs -0 node --test --test-reporter=dot &
checks+=($!)
python3 skills/honeypot-setup/tests/test_decoyctl.py &
checks+=($!)
python3 skills/security/deep/delegate/omp-source.test.py &
checks+=($!)
uv run --no-project --with pyyaml bash skills/cross-vendor-security-audit/scripts/selftest/run-selftest.sh &
checks+=($!)
claude plugin test mods/usage-bar &
checks+=($!)
for check in "${checks[@]}"; do wait "$check"; done
