{
    'name': 'RetailSoft POS Theme',
    'version': '17.0.1.0.0',
    'category': 'Themes/Backend',
    'summary': 'Minimal monochrome design for backend, login and Point of Sale',
    'description': """
Design tokens (zinc greys + one teal accent) are injected into Odoo's primary
SCSS variables, so every bundle (backend, login, POS, self-order) shares one
palette. Component-level refinements live in scoped stylesheets.
""",
    'author': 'RetailSoft',
    'license': 'LGPL-3',
    'depends': ['web', 'point_of_sale'],
    'data': [
        'views/login_templates.xml',
    ],
    'assets': {
        # Design tokens: must come BEFORE Odoo's own !default variables.
        'web._assets_primary_variables': [
            ('prepend', 'rspos_theme/static/src/scss/tokens.scss'),
        ],
        'web.assets_backend': [
            'rspos_theme/static/src/scss/backend.scss',
            'rspos_theme/static/src/js/title.js',
        ],
        'web.assets_frontend': [
            'rspos_theme/static/src/scss/login.scss',
        ],
        'point_of_sale._assets_pos': [
            'rspos_theme/static/src/scss/pos.scss',
            'rspos_theme/static/src/xml/navbar.xml',
        ],
    },
    'installable': True,
    'application': False,
}
