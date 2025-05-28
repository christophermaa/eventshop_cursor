import 'package:flutter/material.dart';
import 'package:eventshop_cursor/features/event_details/data/models/event_detail_models.dart';

/// A tab to display frequently asked questions for an event.
class FaqTab extends StatefulWidget {
  /// The full event detail model.
  final FullEventDetailModel eventDetail;

  /// Creates an [FaqTab].
  const FaqTab({Key? key, required this.eventDetail}) : super(key: key);

  @override
  State<FaqTab> createState() => _FaqTabState();
}

class _FaqTabState extends State<FaqTab> {
  // TODO: Fetch FAQ data from eventDetail or a repository
  final List<Map<String, String>> _faqs = [
    {'question': 'What is the cancellation policy?', 'answer': 'Details about the cancellation policy will be provided here. Typically, cancellations made X days prior receive a full refund.'},
    {'question': 'Are meals included for trip events?', 'answer': 'Please check the "Trip Info" tab for details on what is included. Some trips include meals, others may not.'},
    {'question': 'Is there an age restriction?', 'answer': 'Age restrictions, if any, will be mentioned in the event overview or details. Please check carefully.'},
    {'question': 'What should I bring?', 'answer': 'For trips, a recommended packing list might be available. For other events, check specific requirements.'},
  ];

  late List<bool> _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = List<bool>.filled(_faqs.length, false);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Frequently Asked Questions', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16.0),
          if (_faqs.isEmpty)
            const Center(child: Padding(
              padding: EdgeInsets.symmetric(vertical: 20.0),
              child: Text('No FAQs available for this event yet.'),
            ))
          else
            ExpansionPanelList(
              elevation: 1,
              expansionCallback: (int index, bool isExpanded) {
                setState(() {
                  _isExpanded[index] = !isExpanded;
                });
              },
              children: _faqs.asMap().entries.map<ExpansionPanel>((entry) {
                int idx = entry.key;
                Map<String, String> faqItem = entry.value;
                return ExpansionPanel(
                  canTapOnHeader: true,
                  headerBuilder: (BuildContext context, bool isExpanded) {
                    return ListTile(
                      title: Text(faqItem['question']!, style: Theme.of(context).textTheme.titleMedium),
                    );
                  },
                  body: Padding(
                    padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 16.0),
                    child: Text(faqItem['answer']!, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5)),
                  ),
                  isExpanded: _isExpanded[idx],
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
