{
    'name': 'RetailSoft POS Suite',
    'version': '17.0.1.0.0',
    'category': 'Sales/Point of Sale',
    'summary': 'Every Point of Sale mode in one install: retail, restaurant, kiosk, loyalty, cashiers',
    'description': """
One-click installer for a POS-only workspace.

* Retail register (point_of_sale)
* Restaurant: floors, tables, kitchen printing, split bill (pos_restaurant)
* Self-order kiosk and QR menu (pos_self_order)
* Cashier login / employees (pos_hr)
* Loyalty, coupons, gift cards (pos_loyalty)
* Global discounts (pos_discount)
* Online payment (pos_online_payment)
* Epson ePOS printers (pos_epson_printer)

Payment terminals (Adyen, Stripe, Six, Viva Wallet...) are left out on
purpose: install the one matching your hardware from Apps.
""",
    'author': 'RetailSoft',
    'license': 'LGPL-3',
    'depends': [
        'rspos_theme',
        # Core + modes
        'point_of_sale',
        'pos_restaurant',
        'pos_self_order',
        'pos_hr',
        'pos_loyalty',
        'pos_discount',
        'pos_online_payment',
        'pos_epson_printer',
        # Bridges (normally auto-installed; listed so the set is explicit)
        'pos_hr_restaurant',
        'pos_restaurant_loyalty',
        'pos_online_payment_self_order',
        'pos_self_order_epson_printer',
    ],
    'data': [
        'data/menu.xml',
    ],
    'post_init_hook': 'post_init_hook',
    'installable': True,
    'application': True,
}
