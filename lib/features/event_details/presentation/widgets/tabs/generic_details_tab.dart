import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
// import 'package:url_launcher/url_launcher.dart'; // Uncomment for URL launching
import 'package:eventshop_cursor/features/event_details/data/models/event_detail_models.dart';

/// A generic details tab for events that are not trips (e.g., concerts, other).
class GenericDetailsTab extends StatelessWidget {
  /// The full event detail model.
  final FullEventDetailModel eventDetail;

  /// Creates a [GenericDetailsTab].
  const GenericDetailsTab({Key? key, required this.eventDetail}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Event Details', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 24.0),
          
          if (eventDetail.locationName != null && eventDetail.locationName!.isNotEmpty) ...[
            _buildDetailItem(
              context,
              icon: Icons.place_outlined,
              label: 'Venue / Location',
              value: eventDetail.locationName!,
            ),
          ],
          if (eventDetail.locationAddressStreet != null && eventDetail.locationAddressStreet!.isNotEmpty) ...[
            _buildDetailItem(
              context,
              icon: Icons.map_outlined,
              label: 'Address',
              value: '${eventDetail.locationAddressStreet ?? ''}${eventDetail.locationAddressCity != null ? ', ${eventDetail.locationAddressCity}' : ''}${eventDetail.locationAddressPostalCode != null ? ', ${eventDetail.locationAddressPostalCode}' : ''}${eventDetail.locationAddressCountryCode != null ? ', ${eventDetail.locationAddressCountryCode}' : ''}'.trim().replaceAll(RegExp(r'^, | ,$'), ''),
            ),
          ],
          if (eventDetail.startDatetime != null) ...[
             _buildDetailItem(
              context,
              icon: Icons.calendar_today_outlined,
              label: 'Date & Time',
              value: '${DateFormat.yMMMMd(Localizations.localeOf(context).toString()).add_jm().format(eventDetail.startDatetime!.toLocal())}${eventDetail.timezone != null ? ' (${eventDetail.timezone})' : ''}',
            ),
          ],
           if (eventDetail.endDatetime != null && eventDetail.endDatetime!.isAfter(eventDetail.startDatetime!)) ...[
             _buildDetailItem(
              context,
              icon: Icons.timelapse_outlined,
              label: 'Ends',
              value: '${DateFormat.yMMMMd(Localizations.localeOf(context).toString()).add_jm().format(eventDetail.endDatetime!.toLocal())}${eventDetail.timezone != null ? ' (${eventDetail.timezone})' : ''}',
            ),
          ],
          if (eventDetail.isOnlineEvent == true) ...[
            _buildDetailItem(
              context,
              icon: Icons.videocam_outlined,
              label: 'Online Event',
              value: eventDetail.onlineEventUrl ?? 'Details will be provided by the organizer.',
              isUrl: eventDetail.onlineEventUrl != null && eventDetail.onlineEventUrl!.isNotEmpty,
            ),
          ],
          if (eventDetail.capacity != null && eventDetail.capacity! > 0) ...[
            _buildDetailItem(
              context,
              icon: Icons.people_alt_outlined,
              label: 'Capacity',
              value: '${eventDetail.capacity} attendees',
            ),
          ],

          const SizedBox(height: 16.0),
          const Divider(),
          const SizedBox(height: 16.0),

          if (eventDetail.descriptionHtml != null && eventDetail.descriptionHtml!.isNotEmpty) ...[
            Text('Additional Information', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8.0),
            Text(eventDetail.descriptionHtml!, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5)),
          ] else if (eventDetail.shortSummary != null && eventDetail.shortSummary!.isNotEmpty) ...[
            Text('Summary', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8.0),
            Text(eventDetail.shortSummary!, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5)),
          ]
          else ...[
            const Center(child: Padding(
              padding: EdgeInsets.symmetric(vertical: 20.0),
              child: Text('More details for this event will be shown here.'),
            )),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailItem(BuildContext context, {required IconData icon, required String label, required String value, bool isUrl = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 16.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                const SizedBox(height: 4.0),
                if (isUrl)
                  InkWell(
                    child: Text(
                      value,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.primary, decoration: TextDecoration.underline, decorationColor: Theme.of(context).colorScheme.primary)
                    ),
                    onTap: () async {
                       ScaffoldMessenger.of(context).showSnackBar(
                         SnackBar(content: Text('URL launching not implemented yet: $value')),
                       );
                      // final Uri url = Uri.parse(value);
                      // if (await canLaunchUrl(url)) { await launchUrl(url); }
                    },
                  )
                else
                  Text(value, style: Theme.of(context).textTheme.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
