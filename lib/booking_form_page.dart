import 'package:material_ui/material_ui.dart';

import 'main.dart';
import 'models/reservation.dart';
import 'room_list_page.dart';
import 'room_type.dart';
import 'services/auth_service.dart';
import 'services/hotel_repository.dart';
import 'validators.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({
    super.key,
    this.repository,
    this.currentUser,
    this.onSignOut,
  });

  final HotelRepository? repository;
  final AppUser? currentUser;
  final Future<void> Function()? onSignOut;

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  static const int _breakfastRatePerGuest = 25;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  DateTime? _checkIn;
  double _guests = 2;
  RoomPreference _room = RoomPreference.double;
  bool _breakfast = false;
  bool _accepted = false;
  String? _dateError;
  String? _policyError;

  int get _estimatedTotal {
    final base = roomBaseRate(_room);
    final breakfastAddon = _breakfast ? _guests.round() * _breakfastRatePerGuest : 0;
    return base + breakfastAddon;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _checkIn ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (!mounted || picked == null) return;
    setState(() {
      _checkIn = picked;
      _dateError = null;
    });
  }

  void _submit() {
    final formIsValid = _formKey.currentState!.validate();
    final dateError = validateCheckIn(_checkIn);
    final policyError = validateAgreement(_accepted);
    setState(() {
      _dateError = dateError;
      _policyError = policyError;
    });
    if (!formIsValid || dateError != null || policyError != null) return;

    final guest = _nameController.text.trim();
    final checkInText =
        MaterialLocalizations.of(context).formatShortDate(_checkIn!);

    final repo = widget.repository;
    if (repo != null) {
      repo
          .addReservation(
            Reservation(
              id: '',
              guestName: guest,
              phone: _phoneController.text.trim(),
              checkIn: checkInText,
              guests: _guests.round(),
              roomType: _room.name,
              includeBreakfast: _breakfast,
              estimatedTotal: _estimatedTotal,
              userId: widget.currentUser?.uid ?? '',
              userEmail: widget.currentUser?.email ?? '',
            ),
          )
          .catchError((_) {});
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: HotelReservationApp.navyPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: HotelReservationApp.goldAccent,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text('Booking saved for $guest')),
          ],
        ),
      ),
    );
    Navigator.push(
      context,
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 380),
        reverseTransitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (_, _, _) => RoomListPage(
          preferred: _room,
          guests: _guests.round(),
          checkIn: checkInText,
          includeBreakfast: _breakfast,
        ),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.08, 0),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: HotelReservationApp.goldAccent.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 18,
            color: HotelReservationApp.navyPrimary,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: HotelReservationApp.navyPrimary,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    final errorStyle = TextStyle(
      color: errorColor,
      fontSize: 12,
      fontWeight: FontWeight.w500,
    );
    final checkIn = _checkIn;
    final dateError = _dateError;
    final policyError = _policyError;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(
              Icons.hotel_class_rounded,
              color: HotelReservationApp.goldAccent,
            ),
            SizedBox(width: 10),
            Text('Book a Room'),
          ],
        ),
        actions: [
          if (widget.onSignOut != null)
            IconButton(
              tooltip: 'Sign out',
              icon: const Icon(Icons.logout_rounded),
              onPressed: () => widget.onSignOut!.call(),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Animated entrance luxury hotel hero banner
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: 1),
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, 14 * (1 - value)),
                      child: child,
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF1B2A4A),
                        Color(0xFF2B426E),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: HotelReservationApp.navyPrimary
                            .withValues(alpha: 0.22),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: List.generate(
                                5,
                                (_) => const Icon(
                                  Icons.star_rounded,
                                  size: 14,
                                  color: HotelReservationApp.goldAccent,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Aurelia Grand Hotel',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Boutique waterfront suites in Kuching',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.80),
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: HotelReservationApp.goldAccent
                              .withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: HotelReservationApp.goldAccent
                                .withValues(alpha: 0.55),
                          ),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'EST. NIGHTLY',
                              style: TextStyle(
                                color: HotelReservationApp.goldAccent,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 2),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 260),
                              transitionBuilder: (child, animation) =>
                                  ScaleTransition(
                                scale: animation,
                                child: FadeTransition(
                                  opacity: animation,
                                  child: child,
                                ),
                              ),
                              child: Text(
                                'RM $_estimatedTotal',
                                key: ValueKey<int>(_estimatedTotal),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Section 1: Guest Details Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildSectionTitle(
                        Icons.person_outline_rounded,
                        'Guest Details',
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Guest name',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                        validator: validateName,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Phone number',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        validator: validatePhone,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Section 2: Stay Preferences Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildSectionTitle(
                        Icons.king_bed_outlined,
                        'Stay Preferences',
                      ),
                      const SizedBox(height: 14),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeInOut,
                        decoration: BoxDecoration(
                          color: dateError != null
                              ? errorColor.withValues(alpha: 0.06)
                              : checkIn != null
                                  ? HotelReservationApp.goldAccent
                                      .withValues(alpha: 0.12)
                                  : const Color(0xFFFAF9F6),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: dateError != null
                                ? errorColor
                                : checkIn != null
                                    ? HotelReservationApp.goldAccent
                                    : HotelReservationApp.navyPrimary
                                        .withValues(alpha: 0.20),
                            width: checkIn != null || dateError != null
                                ? 1.6
                                : 1.0,
                          ),
                        ),
                        child: OutlinedButton.icon(
                          onPressed: _pickDate,
                          style: OutlinedButton.styleFrom(
                            side: BorderSide.none,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            foregroundColor: HotelReservationApp.navyPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: Icon(
                            Icons.calendar_month,
                            color: checkIn != null
                                ? HotelReservationApp.goldAccent
                                : HotelReservationApp.navyPrimary,
                          ),
                          label: Text(
                            checkIn == null
                                ? 'Choose check-in date'
                                : MaterialLocalizations.of(context)
                                    .formatShortDate(checkIn),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      if (dateError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6, left: 12),
                          child: Text(dateError, style: errorStyle),
                        ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Guests: ${_guests.round()}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: HotelReservationApp.navyPrimary,
                            ),
                          ),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            transitionBuilder: (child, animation) =>
                                ScaleTransition(
                              scale: animation,
                              child: child,
                            ),
                            child: Container(
                              key: ValueKey<int>(_guests.round()),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: HotelReservationApp.navyPrimary,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${_guests.round()} ${_guests.round() == 1 ? 'Adult' : 'Guests'}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: HotelReservationApp.goldAccent,
                          thumbColor: HotelReservationApp.navyPrimary,
                          overlayColor: HotelReservationApp.goldAccent
                              .withValues(alpha: 0.2),
                        ),
                        child: Slider(
                          value: _guests,
                          min: 1,
                          max: 6,
                          divisions: 5,
                          label: _guests.round().toString(),
                          onChanged: (double value) =>
                              setState(() => _guests = value),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<RoomPreference>(
                        segments: const [
                          ButtonSegment(
                            value: RoomPreference.single,
                            label: Text('Single'),
                            icon: Icon(Icons.single_bed),
                          ),
                          ButtonSegment(
                            value: RoomPreference.double,
                            label: Text('Double'),
                            icon: Icon(Icons.bed),
                          ),
                          ButtonSegment(
                            value: RoomPreference.family,
                            label: Text('Family'),
                            icon: Icon(Icons.family_restroom),
                          ),
                        ],
                        selected: {_room},
                        onSelectionChanged: (Set<RoomPreference> next) {
                          setState(() => _room = next.first);
                        },
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Include breakfast',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: const Text(
                          'Buffet dining (+RM 25 / guest)',
                          style: TextStyle(fontSize: 12),
                        ),
                        activeThumbColor: HotelReservationApp.goldAccent,
                        value: _breakfast,
                        onChanged: (bool value) =>
                            setState(() => _breakfast = value),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Section 3: Policy Confirmation Card with animated border/tint
              AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeInOut,
                decoration: BoxDecoration(
                  color: policyError != null
                      ? errorColor.withValues(alpha: 0.06)
                      : _accepted
                          ? const Color(0xFFEFF6F0)
                          : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: policyError != null
                        ? errorColor
                        : _accepted
                            ? const Color(0xFF2E7D32)
                            : HotelReservationApp.navyPrimary
                                .withValues(alpha: 0.10),
                    width: _accepted || policyError != null ? 1.6 : 1.0,
                  ),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  borderRadius: BorderRadius.circular(16),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CheckboxListTile(
                        title: const Text(
                          'I accept the hotel policy',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: const Text(
                          'Free cancellation up to 24 hours before check-in',
                          style: TextStyle(fontSize: 12),
                        ),
                        value: _accepted,
                        activeColor: HotelReservationApp.navyPrimary,
                        controlAffinity: ListTileControlAffinity.leading,
                        onChanged: (bool? value) {
                          setState(() {
                            _accepted = value ?? false;
                            _policyError = null;
                          });
                        },
                      ),
                      if (policyError != null)
                        Padding(
                          padding: const EdgeInsets.only(
                            left: 16,
                            bottom: 12,
                          ),
                          child: Text(policyError, style: errorStyle),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              FilledButton(
                onPressed: _submit,
                child: const Text('Reserve'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
