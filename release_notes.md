## Hotel Reservation App v0.2.0-prototype

Milestone M2: Design and Prototype (Week 9)

### What works
- Booking form with validation for guest name, phone number, check-in date, and hotel policy
- Date picker, guest slider, room type segmented buttons, and breakfast switch with live nightly rate calculation
- Customized boutique Navy & Gold UI with hero banner, grouped section cards, amenity chips, and smooth animations (`AnimatedSwitcher`, `AnimatedContainer`, `TweenAnimationBuilder`, and `PageRouteBuilder`)
- Room list screen with an expansion panel for each room type (pre-expanding the preferred room)
- Floating snack bar confirmation message after a valid booking

### Quality
- `flutter analyze` reports **No issues found**
- 22 automated tests passing: 15 validator unit tests, 5 booking form widget tests (AC1–AC5), and 2 room list widget tests
- 88.7% total line coverage (exceeding the 60% minimum CI coverage gate)
- GitHub Actions CI runs analyze and tests on every push and pull request and uploads the `coverage-report` artifact

### Known gaps
- Bookings are not persisted to a backend database yet
- Only two screens exist in this lab prototype
