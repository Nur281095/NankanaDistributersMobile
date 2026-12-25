# Light and dark mode color inventory

Static scan of `mobileapp/lib`: 89 files with 1046 color references. Counts include palette definitions, comments and deliberate brand/image colors; dynamic and indirect styling needs visual review.

## Current setup

- MaterialApp uses only AppTheme.light; no dark theme or mode setting is wired.
- AppColors contains static constants; changing ThemeData alone will not change these colors.
- SharedPreferences is already a dependency.
- Account hub is the natural place for the appearance control.

## Files by area

### lib/core/theme

- `lib/core/theme/app_colors.dart` — 49 references: 47 direct hex, 2 named Colors.
- `lib/core/theme/app_theme.dart` — 20 references: brandPrimary (3), surface (3), danger (2), textPrimary (2), borderDefault (2), accentOrange (1), textOnAccent (1), pageBackground (1), surfaceTint (1), borderCard (1), borderLight (1), textTertiary (1); 1 named Colors.
- `lib/core/theme/app_typography.dart` — 11 references: textPrimary (4), brandDark (4), textSecondary (3).
- `lib/core/theme/app_shadows.dart` — 3 references: 3 direct hex.

### lib/core/widgets

- `lib/core/widgets/product/product_card.dart` — 27 references: textSecondary (7), textTertiary (3), surface (2), danger (2), pageBackgroundCool (1), borderCard (1), textInk (1), brandDark (1), disabledBg (1), borderDefault (1), brandPrimary (1), splashSubtitle (1); 4 direct hex, 1 named Colors.
- `lib/core/widgets/buttons/app_button.dart` — 12 references: brandDark (4), disabledBg (1), textSecondary (1), accentOrange (1), textOnOrange (1), surface (1), danger (1); 2 named Colors.
- `lib/core/widgets/media/fullscreen_image_gallery.dart` — 10 references: 10 named Colors.
- `lib/core/widgets/navigation/app_top_bar.dart` — 10 references: pageBackgroundCool (3), textPrimary (3), danger (2), borderDefault (1); 1 named Colors.
- `lib/core/widgets/feedback/app_toast.dart` — 9 references: errorBannerBg (1), errorBannerBorder (1), errorBannerTitle (1), alertBannerBg (1), alertBannerBorder (1), success (1), warningBg (1), warningBorder (1), warningText (1).
- `lib/core/widgets/feedback/status_badge.dart` — 9 references: success (1), successBg (1), successBorder (1), warningText (1), warningBg (1), warningBorder (1), danger (1), dangerBgSoft (1), dangerBorderSoft (1).
- `lib/core/widgets/inputs/app_text_field.dart` — 9 references: textSecondary (3), danger (2), surfaceMuted (1), surface (1), borderDefault (1), brandPrimary (1).
- `lib/core/widgets/navigation/app_bottom_nav_bar.dart` — 8 references: pageBackgroundCool (2), borderDefault (1), radioSelectedBg (1), brandDark (1), textSecondary (1), danger (1); 1 named Colors.
- `lib/core/widgets/inputs/app_radio_tile.dart` — 7 references: brandPrimary (2), borderDefault (2), radioSelectedBg (1), surface (1), textSecondary (1).
- `lib/core/widgets/product/quantity_stepper.dart` — 7 references: borderDefault (3), surface (1), brandDark (1), textPrimary (1), textTertiary (1).
- `lib/core/widgets/feedback/alert_banner.dart` — 6 references: brandPrimary (2), alertBannerBg (1), alertBannerBorder (1), skeletonBg (1), accentOrange (1).
- `lib/core/widgets/feedback/error_banner.dart` — 5 references: errorBannerTitle (3), errorBannerBg (1), errorBannerBorder (1).
- `lib/core/widgets/media/app_image.dart` — 4 references: surfaceMuted (2), brandPrimary (2).
- `lib/core/widgets/component_library_preview_screen.dart` — 3 references: surface (1), borderDefault (1), borderLight (1).
- `lib/core/widgets/feedback/skeleton_loader.dart` — 2 references: skeletonBg (1), borderDefault (1).
- `lib/core/widgets/navigation/whatsapp_fab.dart` — 2 references: whatsapp (1); 1 named Colors.

### lib/features/account

- `lib/features/account/push_notification_flow_screen.dart` — 22 references: brandDark (4), borderDefault (4), textInk (4), surface (2), pageBackgroundCool (1), alertBannerBg (1), alertBannerBorder (1), danger (1), textOnDark (1), surfaceReadonly (1), textSecondary (1); 1 named Colors.
- `lib/features/account/account_hub_screen.dart` — 21 references: borderLight (9), surface (3), borderDefault (3), textInk (2), textOnOrange (1), textSecondary (1), surfaceMuted (1), textTertiary (1).
- `lib/features/account/support_screen.dart` — 20 references: textInk (5), surfaceTint (2), brandPrimary (2), surface (2), borderDefault (2), pageBackgroundCool (1), whatsapp (1), warningBg (1), warningText (1), textTertiary (1), surfaceMuted (1); 1 direct hex.
- `lib/features/account/address_form_screen.dart` — 18 references: danger (4), textInk (3), surface (2), borderDefault (2), textSecondary (2), pageBackgroundCool (1), borderLight (1), brandDark (1), textTertiary (1), brandPrimary (1).
- `lib/features/account/widgets/address_card.dart` — 14 references: textInk (2), textSecondary (2), surface (1), borderDefault (1), surfaceTint (1), brandDark (1), pageBackgroundCool (1), dangerBgSoft (1), dangerBorderSoft (1), danger (1), accentOrange (1), textOnOrange (1).
- `lib/features/account/edit_profile_screen.dart` — 11 references: surface (3), borderDefault (2), pageBackgroundCool (1), brandPrimary (1), textOnOrange (1), brandDark (1), textOnDark (1), textInk (1).
- `lib/features/account/change_password_screen.dart` — 8 references: surface (2), borderDefault (2), textSecondary (2), pageBackgroundCool (1), textInk (1).
- `lib/features/account/address_book_screen.dart` — 7 references: pageBackgroundCool (2), brandPrimary (1), borderDefault (1), textTertiary (1), textInk (1), danger (1).
- `lib/features/account/widgets/account_menu_tile.dart` — 7 references: danger (4), textInk (1), brandDark (1), textTertiary (1).
- `lib/features/account/widgets/customer_area_field.dart` — 5 references: textInk (2), danger (1), surface (1), borderDefault (1).
- `lib/features/account/widgets/profile_avatar.dart` — 1 references: accentOrange (1).

### lib/features/auth

- `lib/features/auth/widgets/auth_text_field.dart` — 14 references: danger (5), textInk (2), textSecondary (2), borderDefault (1), brandPrimary (1), textTertiary (1), surfaceReadonly (1), surface (1).
- `lib/features/auth/login_screen.dart` — 13 references: borderDefault (3), textSecondary (3), brandPrimary (2), pageBackgroundCool (1), surface (1), surfaceMuted (1), textInk (1), brandDark (1).
- `lib/features/auth/session_expired_screen.dart` — 12 references: textSecondary (2), textTertiary (2), pageBackgroundCool (1), textInk (1), brandDark (1); 4 direct hex, 1 named Colors.
- `lib/features/auth/register_screen.dart` — 9 references: brandDark (3), pageBackgroundCool (1), surface (1), textInk (1), textSecondary (1); 2 direct hex.
- `lib/features/auth/reset_password_screen.dart` — 8 references: pageBackground (1), surface (1), brandPrimary (1), textInk (1), textSecondary (1), brandDark (1); 2 direct hex.
- `lib/features/auth/delete_account_confirmation_sheet.dart` — 7 references: surface (1), borderDefault (1), danger (1), textInk (1), textSecondary (1); 2 direct hex.
- `lib/features/auth/logout_confirmation_sheet.dart` — 7 references: surface (1), borderDefault (1), danger (1), textInk (1), textSecondary (1); 2 direct hex.
- `lib/features/auth/forgot_password_screen.dart` — 5 references: pageBackground (1), surface (1), borderDefault (1), brandPrimary (1), textInk (1).

### lib/features/bootstrap

- `lib/features/bootstrap/welcome_screen.dart` — 12 references: pageBackgroundCool (3), textSecondary (2), brandPrimary (1), surface (1), borderDefault (1); 4 direct hex.
- `lib/features/bootstrap/splash_screen.dart` — 5 references: 5 direct hex.
- `lib/features/bootstrap/offline_bootstrap_screen.dart` — 3 references: pageBackgroundCool (1), brandPrimary (1), textSecondary (1).
- `lib/features/bootstrap/home_placeholder_screen.dart` — 1 references: pageBackground (1).

### lib/features/cart

- `lib/features/cart/widgets/cart_line_item.dart` — 29 references: danger (7), textSecondary (6), borderDefault (3), textInk (3), brandDark (2), surfaceReadonly (2), errorBannerBg (1), surface (1), pageBackgroundCool (1), success (1), textTertiary (1); 1 direct hex.
- `lib/features/cart/widgets/cart_checkout_footer.dart` — 12 references: textInk (4), surface (2), borderDefault (2), brandDark (2), danger (1); 1 direct hex.
- `lib/features/cart/widgets/product_quantity_sheet.dart` — 11 references: borderDefault (3), surface (2), brandDark (2), textInk (1), pageBackgroundCool (1), danger (1), textTertiary (1).
- `lib/features/cart/widgets/free_delivery_banner.dart` — 9 references: success (2), accentOrangeAlt (2), surface (1), borderDefault (1), textInk (1), textSecondary (1); 1 direct hex.
- `lib/features/cart/widgets/cart_empty_state.dart` — 7 references: textTertiary (1), textInk (1), textSecondary (1), brandDark (1); 1 direct hex, 2 named Colors.
- `lib/features/cart/widgets/cart_order_summary.dart` — 7 references: borderDefault (2), brandDark (2), surface (1), danger (1), textInk (1).
- `lib/features/cart/cart_screen.dart` — 5 references: brandPrimary (2), pageBackgroundCool (1), textInk (1), brandDark (1).

### lib/features/catalog

- `lib/features/catalog/product_detail_screen.dart` — 32 references: borderDefault (5), brandDark (5), surface (4), textTertiary (4), textSecondary (4), textInk (3), surfaceReadonly (1), warningText (1), disabledBg (1); 4 direct hex.
- `lib/features/catalog/brand_products_screen.dart` — 18 references: textSecondary (3), textInk (3), surface (3), borderDefault (3), textTertiary (2), brandDark (2), pageBackgroundCool (1); 1 named Colors.
- `lib/features/catalog/company_brands_screen.dart` — 18 references: brandPrimary (4), textSecondary (3), borderDefault (2), textInk (2), pageBackgroundCool (1), surface (1), surfaceReadonly (1), textTertiary (1); 3 direct hex.
- `lib/features/catalog/widgets/brand_grid_card.dart` — 9 references: surfaceReadonly (2), borderDefault (1), textTertiary (1); 2 direct hex, 3 named Colors.
- `lib/features/catalog/widgets/company_row.dart` — 9 references: surface (2), borderDefault (2), textTertiary (2), surfaceReadonly (1), textInk (1); 1 direct hex.
- `lib/features/catalog/offer_placeholder_screen.dart` — 6 references: pageBackgroundCool (1), surfaceReadonly (1), borderDefault (1), textTertiary (1), textInk (1), textSecondary (1).
- `lib/features/catalog/catalog_tab_screen.dart` — 4 references: textTertiary (2), brandPrimary (1), textInk (1).
- `lib/features/catalog/widgets/catalog_loading_skeleton.dart` — 2 references: pageBackgroundCool (1), borderDefault (1).
- `lib/features/catalog/offer_detail_screen.dart` — 1 references: pageBackgroundCool (1).

### lib/features/checkout

- `lib/features/checkout/checkout_flow_screen.dart` — 61 references: textInk (18), brandDark (13), borderDefault (9), surfaceReadonly (5), surface (5), brandPrimary (2), pageBackgroundCool (1), danger (1), textTertiary (1), success (1); 5 direct hex.
- `lib/features/checkout/screens/payment_initiating_screen.dart` — 15 references: brandPrimary (3), textSecondary (2), warningText (2), pageBackgroundCool (1), alertBannerBg (1), alertBannerBorder (1), danger (1), textInk (1), brandDark (1), warningBg (1), warningBorder (1).
- `lib/features/checkout/screens/order_success_screen.dart` — 13 references: brandDark (3), pageBackgroundCool (1), surface (1), borderDefault (1), successBg (1), successBorder (1), success (1), textInk (1), surfaceTint (1), alertBannerBorder (1), whatsapp (1).
- `lib/features/checkout/screens/payment_success_screen.dart` — 11 references: pageBackgroundCool (1), surface (1), borderDefault (1), successBg (1), successBorder (1), success (1), textInk (1), surfaceTint (1), alertBannerBorder (1), brandDark (1), textSecondary (1).
- `lib/features/checkout/screens/payment_webview_screen.dart` — 11 references: textInk (4), pageBackgroundCool (2), brandPrimary (2), surface (1), brandDark (1), danger (1).
- `lib/features/checkout/widgets/checkout_stepper.dart` — 11 references: brandDark (4), surface (1), borderDefault (1), textTertiary (1), textSecondary (1); 1 direct hex, 2 named Colors.
- `lib/features/checkout/screens/payment_failed_screen.dart` — 10 references: pageBackgroundCool (1), surface (1), borderDefault (1), dangerBgSoft (1), dangerBorderSoft (1), danger (1), textInk (1), textSecondary (1), whatsapp (1), brandDark (1).
- `lib/features/checkout/screens/payment_pending_screen.dart` — 9 references: textInk (2), pageBackgroundCool (1), surface (1), borderDefault (1), warningBg (1), warningBorder (1), warningText (1), surfaceMuted (1).
- `lib/features/checkout/widgets/payment_method_card.dart` — 8 references: brandDark (4), pageBackgroundCool (1), borderDefault (1), textTertiary (1), textInk (1).
- `lib/features/checkout/widgets/address_select_card.dart` — 7 references: brandDark (2), surface (1), borderDefault (1), textInk (1), brandPrimary (1), splashSubtitle (1).
- `lib/features/checkout/widgets/checkout_sticky_cta.dart` — 4 references: pageBackgroundCool (2), borderDefault (1); 1 direct hex.
- `lib/features/checkout/widgets/payment_brand_badge.dart` — 3 references: 2 direct hex, 1 named Colors.

### lib/features/home

- `lib/features/home/widgets/home_product_card.dart` — 33 references: brandDark (4), surfaceReadonly (2), accentOrangeAlt (2), brandPrimary (2), borderCard (1), textTertiary (1), textOnOrange (1), textSecondary (1), textInk (1); 6 direct hex, 12 named Colors.
- `lib/features/home/widgets/home_guest_content.dart` — 26 references: textInk (5), brandDark (4), borderDefault (4), surfaceMuted (3), brandPrimary (3), pageBackgroundCool (2), surfaceReadonly (1), surface (1); 1 direct hex, 2 named Colors.
- `lib/features/home/widgets/home_loading_skeleton.dart` — 10 references: surface (5), borderDefault (5).
- `lib/features/home/widgets/home_empty_state.dart` — 6 references: surfaceReadonly (1), textTertiary (1), textInk (1), brandDark (1); 2 named Colors.
- `lib/features/home/widgets/home_sections.dart` — 6 references: surfaceReadonly (1), brandPrimary (1); 1 direct hex, 3 named Colors.
- `lib/features/home/home_screen.dart` — 4 references: brandPrimary (2), textTertiary (1), textInk (1).
- `lib/features/home/widgets/home_section_header.dart` — 2 references: textInk (1), brandDark (1).
- `lib/features/home/home_shell.dart` — 1 references: pageBackgroundCool (1).

### lib/features/notifications

- `lib/features/notifications/notifications_screen.dart` — 28 references: textInk (5), brandPrimary (4), surfaceTint (2), brandDark (2), warningBg (2), pageBackgroundCool (1), textTertiary (1), statusReceivedBg (1), textOnOrange (1), warningText (1), statusPaidText (1), statusPaidBg (1), textSecondary (1), surfaceMuted (1), surface (1), borderDefault (1), danger (1); 1 direct hex.
- `lib/features/notifications/notification_preferences_screen.dart` — 1 references: pageBackgroundCool (1).

### lib/features/orders

- `lib/features/orders/order_detail_screen.dart` — 49 references: textInk (10), brandDark (6), surface (5), borderDefault (5), textTertiary (4), danger (4), pageBackgroundCool (3), whatsapp (3), brandPrimary (2), textSecondary (2), warningText (2), borderLight (1), success (1); 1 direct hex.
- `lib/features/orders/widgets/order_chip.dart` — 24 references: statusReceivedBg (2), statusReceivedText (2), dangerBgSoft (2), danger (2), warningBg (2), warningText (2), statusPendingChipBg (2), textSecondary (2), statusPackedBg (1), statusPackedText (1), statusOnWayBg (1), statusOnWayText (1), successBg (1), success (1), statusPaidBg (1), statusPaidText (1).
- `lib/features/orders/orders_tab_screen.dart` — 19 references: brandPrimary (4), textInk (4), surface (2), brandDark (2), surfaceMuted (1), textSecondary (1), textTertiary (1), borderDefault (1), surfaceTint (1); 1 direct hex, 1 named Colors.
- `lib/features/orders/widgets/order_status_stepper.dart` — 19 references: brandDark (4), warningText (3), danger (2), warningBg (1), dangerBgSoft (1), dangerBorderSoft (1), surface (1), borderDefault (1), textTertiary (1), textSecondary (1); 1 direct hex, 2 named Colors.
- `lib/features/orders/widgets/cancel_order_dialog.dart` — 5 references: surface (1), dangerBgSoft (1), dangerBorderSoft (1), danger (1), textInk (1).
- `lib/features/orders/widgets/order_list_card.dart` — 5 references: borderDefault (2), surface (1), textInk (1), brandDark (1).

### lib/features/search

- `lib/features/search/search_screen.dart` — 15 references: brandDark (3), borderDefault (3), textSecondary (2), textInk (2), pageBackgroundCool (1), textPrimary (1), textTertiary (1), surface (1), surfaceReadonly (1).
- `lib/features/search/widgets/search_empty_state.dart` — 8 references: textInk (2), textSecondary (2), brandPrimary (1), textTertiary (1), borderDefault (1); 1 direct hex.

## Manual review checklist

- Text, icons, borders, backgrounds, sheets, dialogs, menus, loaders and error states.
- Brand colors, logos, status badges, images and payment webviews should be evaluated individually; not every fixed color should invert.
- Verify light/dark appearance on login, home, catalog, search, cart, checkout, order, notification and account flows, including guest, loading, empty, error and disabled states.
- Check selection persistence, startup, system bars and accessibility contrast.
