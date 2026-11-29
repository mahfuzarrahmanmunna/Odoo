#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Create the RetailSoft POS database from scratch.
#
#   scripts/setup_pos_db.sh            # create retailpos_db (no demo data)
#   scripts/setup_pos_db.sh --demo     # same, with Odoo demo products/orders
#   scripts/setup_pos_db.sh --reset    # drop retailpos_db first, then create
#
# Environment overrides: POS_DB, POS_COUNTRY (ISO code, default BD),
# POS_LANG (default en_US), POS_ADMIN_LOGIN / POS_ADMIN_PASSWORD (admin/admin).
# ---------------------------------------------------------------------------
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CONF="$ROOT/config/odoo.conf"
PY="$ROOT/venv/bin/python"
BIN="$ROOT/odoo/odoo-bin"

DB="${POS_DB:-retailpos_db}"
COUNTRY="${POS_COUNTRY:-BD}"
LANG_CODE="${POS_LANG:-en_US}"
LOGIN="${POS_ADMIN_LOGIN:-admin}"
PASSWORD="${POS_ADMIN_PASSWORD:-admin}"
DEMO=0
RESET=0
for arg in "$@"; do
    case "$arg" in
        --demo)  DEMO=1 ;;
        --reset) RESET=1 ;;
        *) echo "Unknown option: $arg" >&2; exit 2 ;;
    esac
done

if pgrep -f "odoo-bin.*$CONF" >/dev/null; then
    echo "An Odoo server using $CONF is running. Stop it first." >&2
    exit 1
fi

echo "==> Database: $DB  (country=$COUNTRY, lang=$LANG_CODE, demo=$DEMO)"

# 1) Create (or recreate) the database with the company country set, so the
#    matching chart of accounts and currency are installed automatically.
ODOO_ROOT="$ROOT/odoo" "$PY" - "$CONF" "$DB" "$DEMO" "$LANG_CODE" "$LOGIN" "$PASSWORD" "$COUNTRY" "$RESET" <<'PYEOF'
import os, sys
sys.path.insert(0, os.environ['ODOO_ROOT'])
conf, db, demo, lang, login, password, country, reset = sys.argv[1:9]
import odoo
from odoo.service import db as dbs
odoo.tools.config.parse_config(['-c', conf])
odoo.tools.config['without_demo'] = '' if demo == '1' else 'all'
odoo.tools.config['list_db'] = True  # db management API is gated on this; server config keeps it off
existing = dbs.list_dbs(force=True)
if db in existing:
    if reset == '1':
        print(f"    dropping existing {db}")
        dbs.exp_drop(db)
    else:
        sys.exit(f"Database {db} already exists. Use --reset to recreate it.")
print("    creating database (this takes a minute)")
dbs.exp_create_database(db, demo == '1', lang, user_password=password,
                        login=login, country_code=country)
print("    base installed")
PYEOF

# 2) Install the POS suite (pulls in every POS mode + the theme).
DEMO_FLAG=(--without-demo=all)
[ "$DEMO" = 1 ] && DEMO_FLAG=(--without-demo=)
echo "==> Installing rspos_suite"
"$PY" "$BIN" -c "$CONF" -d "$DB" -i rspos_suite "${DEMO_FLAG[@]}" \
    --stop-after-init --logfile=

# 3) Re-run the suite's setup once the chart of accounts is surely loaded
#    (idempotent: wires payment methods for every register).
echo "==> Finalising POS registers"
"$PY" "$BIN" shell -c "$CONF" -d "$DB" --no-http --logfile= <<'SHEOF'
from odoo.addons.rspos_suite import post_init_hook
post_init_hook(env)
env.cr.commit()
for c in env['pos.config'].search([]):
    print(f"    register: {c.name:<20} payment methods: {', '.join(c.payment_method_ids.mapped('name')) or '-'}")
SHEOF

echo
echo "Done. Start the server with ./start.sh and open http://127.0.0.1:8191"
echo "Login: $LOGIN / $PASSWORD   (change the password after first sign-in)"
