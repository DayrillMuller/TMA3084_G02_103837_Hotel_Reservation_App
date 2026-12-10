import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../services/ai_service.dart';
import '../services/with_backoff.dart';

enum AiStatus { empty, loading, success, error }

class AiConciergeScreen extends StatefulWidget {
  const AiConciergeScreen({
    super.key,
    required this.service,
  });

  final AiService service;

  @override
  State<AiConciergeScreen> createState() => _AiConciergeScreenState();
}

class _AiConciergeScreenState extends State<AiConciergeScreen> {
  final _promptController = TextEditingController();
  AiStatus _status = AiStatus.empty;
  String _answer = '';
  String _error = '';

  static const _suggestions = [
    'Which room type suits a family of 4 at Aurelia Grand?',
    'Suggest a 1-day Kuching waterfront itinerary near UNIMAS.',
    'What is included with the buffet breakfast add-on?',
  ];

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _ask([String? preset]) async {
    if (preset != null) {
      _promptController.text = preset;
    }
    final question = _promptController.text.trim();
    if (question.isEmpty) {
      _fail('Please enter a question for the AI Concierge.');
      return;
    }

    setState(() {
      _status = AiStatus.loading;
      _error = '';
    });

    try {
      final answer = await withBackoff(
        () => widget.service.ask(question),
        retries: 2,
        initialDelay: const Duration(milliseconds: 400),
      );
      if (!mounted) return;
      setState(() {
        _answer = answer;
        _status = AiStatus.success;
      });
    } on AiException catch (e) {
      _fail(e.message);
    } catch (_) {
      _fail('Something went wrong. Please try again.');
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _error = message;
      _status = AiStatus.error;
    });
  }

  Widget _buildResultArea() {
    return switch (_status) {
      AiStatus.empty => Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  size: 36,
                  color: HotelReservationApp.goldAccent.withValues(alpha: 0.9),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Ask a question to begin.',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: HotelReservationApp.navyPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Powered by Firebase AI Logic (Gemini). Tap a suggestion above or type your own hotel question.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: Colors.black54),
                ),
              ],
            ),
          ),
        ),
      AiStatus.loading => const Card(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 12),
                Text(
                  'Thinking...',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: HotelReservationApp.navyPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      AiStatus.success => Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: 18,
                      color: HotelReservationApp.goldAccent,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Gemini Concierge Answer',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: HotelReservationApp.navyPrimary,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),
                SelectableText(
                  _answer,
                  style: const TextStyle(fontSize: 14, height: 1.5),
                ),
              ],
            ),
          ),
        ),
      AiStatus.error => Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _error,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _ask,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = _status == AiStatus.loading;
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(
              Icons.auto_awesome_rounded,
              color: HotelReservationApp.goldAccent,
            ),
            SizedBox(width: 10),
            Text('AI Concierge'),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Ask Gemini about rooms, rates & Kuching',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: HotelReservationApp.navyPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const ValueKey('ai_prompt_field'),
                      controller: _promptController,
                      minLines: 2,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Your question',
                        hintText: 'e.g. Recommend a room near FCSIT UNIMAS',
                        prefixIcon: Icon(Icons.chat_bubble_outline_rounded),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _suggestions
                          .map(
                            (q) => ActionChip(
                              label: Text(
                                q,
                                style: const TextStyle(fontSize: 11.5),
                              ),
                              onPressed: isLoading ? null : () => _ask(q),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      key: const ValueKey('ai_ask_button'),
                      onPressed: isLoading ? null : _ask,
                      icon: const Icon(Icons.send_rounded),
                      label: Text(isLoading ? 'Asking...' : 'Ask'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            _buildResultArea(),
          ],
        ),
      ),
    );
  }
}
