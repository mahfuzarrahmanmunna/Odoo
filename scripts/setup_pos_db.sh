#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Create the Sodai Super Shop database from scratch (built by RetailSoftBD).
#
#   scripts/setup_pos_db.sh            # create retailpos_db
#   scripts/setup_pos_db.sh --reset    # drop retailpos_db first, then create
#
# Demo data is not offered: Odoo 17's POS demo records fail to load on top of
# a localised chart of accounts (e.g. Bangladesh) and leave a half-built DB.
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
        --reset) RESET=1 ;;
        *) echo "Unknown option: $arg" >&2; exit 2 ;;
    esac
done

# A running server keeps connections open to its database, so dropping it
# would fail half-way. Matches both ./config/odoo.conf and absolute paths.
if [ "$RESET" = 1 ] && pgrep -f "[o]doo-bin .*config/odoo\.conf" >/dev/null; then
    echo "An Odoo server for this project is running. Stop it before --reset." >&2
    exit 1
fi

echo "==> Database: $DB  (country=$COUNTRY, lang=$LANG_CODE)"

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
echo "==> Installing rspos_suite"
INSTALL_LOG="$ROOT/logs/setup_${DB}.log"
"$PY" "$BIN" -c "$CONF" -d "$DB" -i rspos_suite --without-demo=all \
    --stop-after-init --logfile="$INSTALL_LOG"
# odoo-bin exits 0 even when a module fails to install: check for real.
if grep -qE " (ERROR|CRITICAL) $DB " "$INSTALL_LOG"; then
    echo "Install reported errors, see $INSTALL_LOG:" >&2
    grep -E " (ERROR|CRITICAL) $DB " "$INSTALL_LOG" | head -5 >&2
    exit 1
fi

# 3) Re-run the suite's setup once the chart of accounts is surely loaded
#    (idempotent: wires payment methods for every register).
echo "==> Finalising POS registers"
"$PY" "$BIN" shell -c "$CONF" -d "$DB" --no-http --logfile= <<'SHEOF'
import sys
from odoo.addons.rspos_suite import post_init_hook
state = env['ir.module.module'].search([('name', '=', 'rspos_suite')]).state
if state != 'installed':
    print(f"    rspos_suite is '{state}', not installed")
    sys.exit(1)
post_init_hook(env)
env.cr.commit()
for c in env['pos.config'].search([]):
    print(f"    register: {c.name:<20} payment methods: {', '.join(c.payment_method_ids.mapped('name')) or '-'}")
SHEOF

echo
echo "Done. Start the server with ./start.sh and open http://127.0.0.1:8191"
echo "Login: $LOGIN / $PASSWORD   (change the password after first sign-in)"
