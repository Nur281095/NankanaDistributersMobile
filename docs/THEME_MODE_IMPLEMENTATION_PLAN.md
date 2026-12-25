# Light and dark mode implementation plan

## Goal and scope

Add a working Light / Dark appearance choice in the customer mobile app. Apply it consistently to the actual screens, shared widgets and UI states listed in [the color inventory](DARK_MODE_COLOR_INVENTORY.md). This plan covers the Flutter application; it does not alter the Filament admin panel or external payment pages.

## Current state

- `lib/main.dart` configures `MaterialApp` with `AppTheme.light` only. There is no dark theme, mode controller or appearance control.
- `lib/core/theme/app_colors.dart` exposes fixed constants. Many widgets explicitly use them, so adding `darkTheme` alone will leave large portions of the interface in light colors.
- The inventory identifies 89 files and roughly 1,046 references in a static scan. This includes deliberate brand colors and palette declarations, so treat it as a checklist, not a count of colors to blindly replace.
- `shared_preferences` and Riverpod are already dependencies; the selection can be saved on the device without an API or database migration.
- The Account hub is the existing settings-style entry point for signed-in and guest users. Check both account layouts and put Appearance where both can reach it.

## 1. Define the appearance behavior

1. Offer **Light** and **Dark**, with the current light appearance as the default for existing installations. Make the selected option clear and accessible. Do not add a System option unless it is deliberately added to the product scope; `ThemeMode.system` can be supported later.
2. Save the choice locally and apply changes immediately, without signing the user out, clearing the cart or restarting the app. The preference is per installation, shared between guest and signed-in sessions.
3. Read the saved preference during startup before rendering the first themed application frame. Handle missing, invalid or unreadable preference values by falling back to Light. If storage fails after a change, apply the choice for the current session and handle the failure safely.
4. Keep the branded splash artwork and its dark gradient intentional unless a separate light splash is requested. Update Android and iOS system-bar styling for contrast; the native launch screen can retain its branded background.

## 2. Create the theme foundation

1. Introduce a semantic palette as a `ThemeExtension` (or an equivalent context-dependent theme object) with explicit light and dark values. Use roles such as page background, surface, elevated surface, primary/secondary text, outlines, icon, overlay, disabled, success, warning and error. Define paired foreground/background roles for status chips and banners.
2. Keep the existing `AppColors` light constants as a migration reference. Do not mutate static global colors to switch themes: colors must resolve from the current `BuildContext`, so widgets rebuild correctly and previews/tests can render both modes independently.
3. Add `AppTheme.dark` and update `AppTheme.light` to provide matching semantic roles and component themes: text, scaffold, app bars, cards, inputs, dialogs, bottom sheets, navigation, switches, checkboxes, dropdowns and snackbars. Set brightness and appropriate system overlay styles.
4. Update typography helpers so their defaults are derived from the theme or receive an explicit semantic color. Check `app_typography.dart`, `app_shadows.dart` and all components that currently assume dark text on white backgrounds.
5. Add a Riverpod-backed mode controller and persistent store, then connect `theme`, `darkTheme`, and `themeMode` in `MaterialApp`. Avoid asynchronous writes changing a newer user selection back to an older one.

## 3. Add the appearance control

1. Add an **Appearance** item in the Account/settings area for both guests and authenticated users. Open a small settings screen or selection sheet with Light and Dark choices and a visible selected state.
2. Use semantic labels and adequate tap targets. Selecting a mode updates the whole app immediately and persists it for subsequent launches.
3. Verify back navigation, logout/login, guest-to-account transition and app restart preserve the intended mode.

## 4. Migrate shared components first

Use the inventory to replace fixed presentation colors with semantic theme roles in:

- Top and bottom navigation, notification badge, search field and WhatsApp button.
- Buttons, text fields, radio tiles, quantity steppers, dialogs, sheets, menus and selection controls.
- Product cards, image placeholders, skeletons, empty states, toast, alert and error banners.
- Order status chips and all status foreground/background pairs.

Retain deliberate brand colors and fixed image colors where they remain legible; add theme-aware foregrounds or surfaces around them as needed. Check disabled, focused, selected, error, loading and pressed states. Avoid a global inversion or color filter because it would distort product photos and brand assets.

## 5. Migrate application screens

Work through each inventory group, replacing fixed page, container, border, text and icon colors with semantic roles. Recheck both populated and non-populated states after each group:

1. Bootstrap and authentication: welcome, offline, login, registration, forgot/reset password, logout and delete-account dialogs. Preserve the intentionally branded splash.
2. Home, catalog and search: guest and signed-in home, company/brand/product screens, offer details, search, cards, filters, galleries and loading states.
3. Cart and checkout: guest/authenticated cart, quantity sheet, order summary, checkout steps, address selection, payment cards, webview shell, and payment success/pending/failure screens.
4. Orders and notifications: order list/detail, statuses, cancellation dialog, unread/read/empty/error notifications and preference controls.
5. Account and support: account hub, appearance control, profile, address forms, password, support policies and business hours.
6. Review development/preview screens and any files with direct `Color(...)` or `Colors.*` uses. Keep photo backgrounds, logos and payment-provider branding intentional where appropriate.

External payment webview content is controlled by the payment provider and may not follow the app theme; theme the app-owned toolbar and loading/error states and verify the handoff.

## 6. Validate and release

1. Add focused tests for the mode controller: default, persisted value, immediate switching, restart/restore, invalid value and storage failure. Test the Appearance UI for guest and signed-in states.
2. Add representative widget tests for shared inputs, navigation and cards in both modes, including selected, disabled and error states. Test that theme switching preserves cart and navigation state.
3. Run `flutter analyze` and the relevant Flutter tests; run the full suite once after integration. Verify startup and settings persistence on Android and iOS.
4. Perform a visual pass on real devices or emulators in both modes, including narrow screens, large text and Android system bars. Check text/icon contrast and all loading, empty, error, dialog, sheet and status variants. Compare with the inventory and record any intentional fixed-color exceptions.
5. Ship as a new mobile app release; an admin-panel/backend deployment alone cannot change the installed mobile interface.

## Completion criteria

- Light and Dark are selectable from Account for guest and signed-in users, update immediately, and persist on restart.
- All app-owned screens and states in the inventory are legible and consistent in both modes; branded assets remain correct.
- The app does not flash the wrong theme at startup or lose session/cart/navigation state when changing modes.
- Analysis, automated tests and the device visual checklist pass. Any provider-controlled web content and intentional fixed-color exceptions are documented.
