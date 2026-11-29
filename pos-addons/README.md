# Sodai Super Shop: Odoo 17

The business system for **Sodai Super Shop** ([sodaisupershop.com](https://sodaisupershop.com)).
Created by **RetailSoftBD** ([retailsoftbd.com](https://retailsoftbd.com/)).

Database: `retailpos_db` (Bangladesh, BDT).

## Apps

The sidebar lists them in this order: Discuss, Contacts, Sales, Dashboards,
Point of Sale, Accounting, Purchase, Inventory, Employees, Apps, Settings.

Accounting is Odoomates' community accounting (`om_account_accountant`,
loaded from `custom-addons/odoomates`).

Point of Sale comes with three registers:

* **Retail Store**
* **Restaurant**: floors, tables, split bill, kitchen printing
* **Self-Order Kiosk**: also serves the QR menu

Cashier login, loyalty and gift cards, discounts, online payment and Epson
printers are included too. Card-terminal integrations (Adyen, Stripe…) are
not installed. Add the one that matches your hardware from **Apps**.

## Addons

The technical names keep RetailSoftBD's `rspos_` prefix. Everything users see
is branded Sodai Super Shop.

| Module | What it does |
|---|---|
| `rspos_theme` | Brand palette, workspace sidebar and launcher, the logo on the login page, sidebar, POS and favicon, and the RetailSoftBD credit on PDFs. |
| `rspos_suite` | Installs and orders the apps, brands the company, sets up the POS registers, and brands the POS and kiosk pages. |

### Design

* **Palette** comes from the logo: navy `#1c3a6e` for ink and primary
  actions, green `#0b7a5f` as the accent (selection, focus, Pay), and red
  `#d0142c` for errors only. All other surfaces are slate greys. The
  palette lives in `rspos_theme/static/src/scss/tokens.scss`. That file is
  prepended to Odoo's primary SCSS variables, so the backend, login page,
  POS and kiosk all follow it.
* **Workspace shell**: a fixed left sidebar
  (`static/src/webclient/app_rail.*`) lists the apps with line icons. The
  *Workspace* button opens a searchable app launcher; press Enter to open
  the first match and Esc to close. *Collapse* shrinks the sidebar to icons
  only, and the choice is remembered per browser. Below 992px wide the
  sidebar hides and Odoo's own app menu takes over.
* **Logo files** in `static/src/img/` were cut out of the supplied banner
  onto a transparent background:
  * `logo_full.png`: logo with the tagline, used on the login page and
    as the company logo on PDFs and receipts.
  * `logo_wordmark.png`: logo without the tagline, used in the sidebar and
    POS top bar.
  * `icon.png` / `favicon.png`: the cart only.
* **PDFs**: every external layout, plus the internal layout used by
  accounting and POS reports, ends with "Created by RetailSoftBD", linked to
  https://retailsoftbd.com/.

## Setup

```bash
scripts/setup_pos_db.sh            # create retailpos_db
scripts/setup_pos_db.sh --reset    # drop and recreate it (stop the server first)
./start.sh                         # http://127.0.0.1:8191
```

Environment overrides: `POS_DB`, `POS_COUNTRY`, `POS_LANG`,
`POS_ADMIN_LOGIN`, `POS_ADMIN_PASSWORD`.

To apply changes to an existing database:

```bash
./venv/bin/python odoo/odoo-bin -c config/odoo.conf -d retailpos_db -u rspos_theme,rspos_suite --stop-after-init
```

Company branding only fills in values that are still Odoo's defaults. A name,
logo or website already set in Settings is never overwritten.

Odoo caches the asset file list in memory, so **restart the server** after
editing theme files, then hard-reload the browser.

Screenshots: `docs/screenshots/`.
