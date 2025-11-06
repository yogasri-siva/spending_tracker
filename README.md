## Credit Card Spending Tracker

This Flutter application is a credit card spending tracker that lets you quickly log purchases, watch your progress against a monthly budget, and gain insights into where your money goes.  It’s designed with a bright, friendly feel and smooth micro‑interactions to encourage daily use.

### Features

- **Add spend entry** with amount, merchant, and category (Food, Travel, Shopping, Bills, Other).
- **Visualise progress** towards a monthly limit with an animated circular progress ring.  When you hit 80 % of your budget, the ring colour subtly shifts as a warning and a small banner appears.
- **Insights screen** shows a pie chart of spending by category and lists the top three categories for the current month.
- **Local persistence** using `shared_preferences` keeps your entries and limit between app launches.
- **Delightful UX** with smooth animations, haptic feedback on important interactions, and friendly empty states (using Lottie if desired).
- **Customisable theme** based on the provided colour palette.  All colours are defined in one place so you can adjust them to suit your brand.

### Getting Started (Windows 11 + VS Code)

1. **Verify your Flutter setup.**  In a terminal, run:

   ```powershell
   flutter doctor
   ```

   Ensure all dependencies are installed.  If you see issues with the Android SDK or an emulator, follow Flutter’s suggested fixes.  You can install Android emulators via the Android Studio Device Manager or use Windows Subsystem for Android (WSA).

2. **Create and open the project.**  In a terminal:

   ```powershell
   flutter create spending_tracker
   cd spending_tracker
   ```

3. **Add dependencies.**  Inside the project directory, add the required packages:

   ```powershell
   flutter pub add fl_chart shared_preferences intl google_fonts
   ```

   - `fl_chart` → draws the animated pie chart.
   - `shared_preferences` → simple local storage for your entries and limit.
   - `intl` → formats dates and currency (₹) properly for the en_IN locale.
   - `google_fonts` → (optional) adds the Inter font for clean typography.

4. **Replace the contents of `lib/`** with the files included in this repository (`main.dart`, the `core/`, `data/`, `features/`, and `widgets/` folders).  You can copy/paste the provided code over the generated files.

5. **Run the app.**  Launch an emulator or connect a physical device, then execute:

   ```powershell
   flutter devices         # shows your devices
   flutter run -d <deviceId>
   ```

   On first launch, the app seeds a few sample entries to demonstrate functionality.  Use the quick actions on the home screen to add spends, view insights, and change the monthly limit.

### Folder Structure

```
lib/
  main.dart
  core/
    theme/app_theme.dart
    utils/formatters.dart
    constants.dart
  data/
    models/spend_entry.dart
    local/spend_store.dart
  features/
    home/
      home_screen.dart
      widgets/balance_ring.dart
      widgets/quick_actions.dart
    add_entry/
      add_entry_screen.dart
    insights/
      insights_screen.dart
      widgets/category_pie.dart
  widgets/
    primary_button.dart
    card_container.dart
```

### Extending This App

Future enhancements could include:

- Exporting your transaction history to CSV.
- Weekly or category‑based spending reminders.
- Cloud sync between devices.
- Budget alerts per category.
- Customisable categories with icons.
