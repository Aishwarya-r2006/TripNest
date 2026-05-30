# TripNest — Travel Together. Split Smarter. ✈️

TripNest is an investor-ready, production-grade Flutter application designed for group travellers to plan trip itineraries, track shared expenses, automatically split bills, and settle balances seamlessly with minimum transfers. 

The app features a custom iOS-like light UI/UX, glassmorphism-style components, beautiful smooth charts, animations, and a clean offline-first state management architecture.

---

## 📱 Core Features

1. **Premium Onboarding**: A full-screen visual introductory experience containing illustrations, logo, and the core app tagline.
2. **Interactive Home Dashboard**: Track upcoming trips (e.g., Bali Escape 🌴, Dubai Getaway 🏙️) showing coverage image, participant counts, total spending, and owe/get status.
3. **Trip Details & Modules**:
   * **Expenses**: Lists all group bills sorted chronologically with category icons, search filters, and swipe-to-delete.
   * **People**: Visual breakdown of individual contributions, total paid vs owed, and current net balances.
   * **Itinerary Plan**: Day-by-day activity timelines, route maps, and quick activity addition.
   * **Settlements**: Minimal transactions calculator displaying who owes whom.
   * **Gallery**: Grid showcase of beautiful visual memories.
4. **Custom Split Expense Sheet**: Supports paid-by dropdowns, multi-currency support (INR/USD/EUR), category picker, and equal/custom split types.
5. **Detailed Analytics**: Spend by category donut chart, daily spending line chart, and spent comparison badges using `fl_chart`.
6. **Timeline Activity Feed**: Tracks logs like expense creation, deletion, or new participant joining with quick "Undo Deletion" action.
7. **Interactive Group Chat**: Integrated chat messenger inside each trip with memory gallery.
8. **Power Settings Grid**: Offline mode switch, Dark mode switch, multi-currency exchange, and report exporting triggers.

---

## 🛠️ Tech Stack & Packages

* **Frontend Framework**: Flutter (Dart)
* **State Management**: `Provider` (for unified reactive architecture)
* **Local Storage**: `Hive` (scalable NoSQL database for rapid offline state read/write)
* **Analytics Charts**: `fl_chart` (custom interactive widget layers)
* **Typography**: `google_fonts` (Plus Jakarta Sans & Poppins typefaces)
* **Animations**: `flutter_animate` (springs, elastic fades, micro-interactions)
* **Helpers & Assets**: `intl` (date/currency formatting), `cached_network_image` (performant network caching)

---

## 📐 1. Architecture Decisions

TripNest employs a strictly separated **layered modular architecture** to guarantee robust maintainability, ease of testing, and loose coupling of components.

### Folder Structure & Layer Separation
* **`lib/core/`**: Houses app-wide resources that are independent of business models. This includes static design constants (`app_constants.dart`), themes (`app_theme.dart`), and formatting/calculation helper functions (`helpers.dart`).
* **`lib/data/`**: Comprises physical representation of entities (`models/` like `Trip`, `Expense`, `Participant`, `ActivityLog`, `Settlement`, `ChatMessage`, and `TripPlanItem`) and mock datasets used for instant hydration (`seed_data.dart`).
* **`lib/providers/`**: The reactive state controller layer which aggregates business processes, coordinates CRUD operations on trips and expenses, manages system preferences, and manages local persistence updates.
* **`lib/services/`**: Utility computation blocks, such as `settlement_service.dart`, isolating complex numerical calculations from structural widget views.
* **`lib/screens/` & `lib/widgets/`**: Pure UI layer. Screens coordinate tab layouts and detail pages, while widgets encompass highly decoupled, custom-styled visual elements.

```mermaid
graph TD
    A[main.dart & app.dart] --> B[screens/ UI View Layer]
    B --> C[providers/ Reactive Controller Layer]
    C --> D[data/ Model & Entities Layer]
    C --> E[services/ Business Logic Calculators]
    C --> F[Hive Box / Local persistence]
    B --> G[widgets/ Reusable UI Pieces]
    B --> H[core/ Design & Utility Constants]
```

### Decoupled Core Services & Auth Wrapper
1. **Firebase strictly for Secure Auth**: Rather than relying heavily on cloud-hosted remote databases (which introduces round-trip latencies, security rules overhead, and poor offline compatibility), Firebase is restricted strictly to authentication in `TripAuthProvider`.
2. **Hive as High-Performance Local Database**: All database requirements (trips, expenses, itinerary schedules, logs, and messaging history) are housed within the local memory-mapped Hive DB. This allows the application to execute lightning-fast CRUD cycles synchronously, providing a bulletproof offline-first experience.

---

## ⚡ 2. State Management Choice

We selected **Provider** as our primary state management tool. Combined with `ChangeNotifier` and reactive widgets (`Consumer`, `Consumer2`), it provides an optimal blend of reactivity, testability, and development speed.

### State Decoupling Architecture
We split state operations into two dedicated, decoupled controller providers:
- **`TripAuthProvider`**: Manages the reactive state of the current session, handling user registrations, active sessions, and secure login gates.
- **`TripProvider`**: The central operational engine. It boots up upon application launch, opening performance-optimized Hive boxes (`trips` and `settings`), loading user choices (like Dark Theme status, active currency, and synchronization mode), and managing memory-resident trip and expense arrays.

### Synchronous Persistence Sync
To prevent complex data discrepancies and lag spikes, a **synchronous serialization-to-disk pipeline** is active:
1. When a user creates an expense, updates a timeline item, or posts a chat message, the in-memory array is updated.
2. The operational models are converted to JSON structures (`toJson()`).
3. The resulting string is persisted directly into the Hive `allTrips` box.
4. `notifyListeners()` is triggered, refreshing all charts, totals, and timeline feeds across the app simultaneously.

### Global Synchronized Exchange Settings
Rather than hardcoding calculations on screen layouts, a specialized currency framework operates globally. System settings like `currencyCode` are saved in Hive `settings`. When changed (e.g. from INR `₹` to USD `$`), the provider updates dynamic conversion ratios (`Helpers.conversionRate`) and triggers reactive rebuilds. The whole app instantly converts all numbers.

---

## 🧮 3. Split Settlement Logic & Greedy Engine

At the heart of TripNest is a mathematical **Greedy Balance Matching Engine** (implemented in `lib/services/settlement_service.dart` and `lib/providers/trip_provider.dart`), designed to minimize the absolute count of transaction transfers between trip mates.

### Step-by-Step Balance Matching
1. **Net Balance Tallying**:
   $$Net\_Balance_p = Paid\_Amount_p - Owed\_Share_p$$
   - `Paid_Amount`: Sum of all expenses paid directly by participant $p$.
   - `Owed_Share`: Sum of all split shares assigned to participant $p$ from group expenditures.
2. **Historical Settlement Preservation**:
   Before matching balances, the engine reviews historically finalized settlements (marked as `isSettled: true`). It modifies the current net balances by adding/subtracting settled amounts:
   $$Adjusted\_Balance_{debtor} += Settled\_Amount$$
   $$Adjusted\_Balance_{creditor} -= Settled\_Amount$$
   This ensures settled amounts are not repeatedly requested while recalculating new expenses.
3. **Partitioning & Sorting**:
   - Participants with negative balances ($Adjusted\_Balance < -0.01$) are labeled **Debtors**.
   - Participants with positive balances ($Adjusted\_Balance > 0.01$) are labeled **Creditors**.
   - Both lists are sorted in descending order of absolute values (largest absolute debt/receivable first).
4. **Greedy Matching Loop**:
   Using two index pointers starting at the head of each list:
   - Calculate the transaction amount: $T = \min(|Debtor\_Balance|, Creditor\_Balance)$.
   - Generate a pending `Settlement` transaction between the debtor and creditor.
   - Adjust both remaining balances.
   - Increment pointers if a balance matches $0$ within floating point tolerance.
   - Terminate once pointers reach the end of either list.

```mermaid
graph TD
    Start[Calculate Net Balances: Paid - Owed] --> Adjust[Adjust with Historic Settled Amounts]
    Adjust --> Split[Split into Debtors & Creditors]
    Split --> Sort[Sort both arrays descending by absolute values]
    Sort --> Loop{debtors & creditors remain?}
    Loop -- Yes --> Calc[Amount = min Debtor_Debt, Creditor_Receivable]
    Calc --> Record[Record Settlement debtor -> creditor]
    Record --> Deduct[Deduct Amount from both balances]
    Deduct --> CheckPointer[Move pointer if balance is settled <= 0.01]
    CheckPointer --> Loop
    Loop -- No --> End[Return Minimum Settlements List]
```

> [!NOTE]
> This greedy balance reduction mathematically guarantees that the total transfer transactions count is reduced to at most $N-1$ where $N$ is the number of participants, minimizing interpersonal transaction friction.

---

## 📱 4. Responsive Design Approach

Group travelers access expenses on a range of screens, from low-end smartphones to high-end tablets and web browsers. TripNest maintains a premium, unified visual experience using three core paradigms:

### Universal Mobile-Aspect Desktop Constraint
For wide desktop displays and web builds (width $> 600px$), the application main view dynamically shifts. In `lib/app.dart`, a layout check contains the interface within a simulated native mobile device frame:
```dart
final screenWidth = MediaQuery.of(context).size.width;
final isWide = screenWidth > 600;

if (isWide) {
  body = Center(
    child: Container(
      constraints: const BoxConstraints(maxWidth: 480),
      child: body,
    ),
  );
}
```
This guarantees that visual layouts, charts, and interactive components are presented in their optimized mobile aspect ratios, avoiding stretched screens on desktop viewports.

### Prevention of Keyboard Layout Overflows
Inputting new expenses or activities on small screens often leads to pixel-overflow bugs because virtual keyboards consume layout height. TripNest fixes this comprehensively:
1. Bottom sheets are configured with `isScrollControlled: true`.
2. Sheet structures are wrapped inside a `SingleChildScrollView`.
3. View offsets are applied via context insets:
   ```dart
   Padding(
     padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
     child: const _CreateTripSheet(),
   )
   ```
   This dynamically adjusts sheet heights to move form fields and action buttons above the virtual keyboard.

### Fluid Layouts & Sliver Grids
Avoids hardcoded sizing constants. The app scales dynamically by using flexible widgets (`Flexible`, `Expanded`), layout builders, and scrolling list components (`CustomScrollView` with sliver delegates).

---

## 🎓 5. Concepts Learned

1. **Robust Local-First Sync Architecture**:
   Migrating from cloud-only Firestore databases to local-first NoSQL database mechanisms using Hive. Mastered serializing hierarchical entities (nested lists of split structures, activity feeds) to JSON and loading them securely on startup.
2. **CanvasKit vs HTML Web Rendering Tradeoffs**:
   Understood how Flutter builds compile for web. CanvasKit provides exact, performant animations and custom vector charts (`fl_chart`), whereas the HTML renderer is faster on initial download but may exhibit rendering glitches.
3. **Advanced Floating-Point Arithmetic Handling**:
   Working with floating-point calculations during currency splits (e.g. $100$ divided by $3$ leads to recurring decimals) requires precise rounding algorithms (`double.parse(val.toStringAsFixed(2))`) to prevent round-off leakages where total splits don't match total expense values.
4. **Interactive Premium UI Animations**:
   Learned to utilize `flutter_animate` to create beautiful visual entry points (fade-in, slide-down, spring back scales) that give the interface an incredibly high-end, responsive feel.
5. **Decoupled Business Services**:
   Decoupling computational calculation scripts (like settlement matching engines) from UI views, facilitating easier unit testing and debugging.

---

## 🚀 How to Run the App

1. Ensure Flutter is installed on your local computer (`flutter doctor`).
2. Clone or locate the project workspace.
3. Fetch app dependencies:
   ```bash
   flutter pub get
   ```
4. Run the code analyzer to verify structure:
   ```bash
   flutter analyze
   ```
5. Launch the app on a connected emulator or real test device:
   ```bash
   flutter run
   ```

---

## 🌐 Web Deployment & Performance Guidelines

To deploy the TripNest web app to production:
1. **Compilation Command**:
   ```bash
   flutter build web --release --web-renderer canvaskit
   ```
   * **CanvasKit** (recommended) delivers rich pixel-perfect custom graphics, charts, and flawless animations across all browsers.
   * **HTML Renderer** is lighter and faster to load initially but lacks visual fidelity for complex animations and fl_chart layers.
