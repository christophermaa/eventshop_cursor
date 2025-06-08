import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eventshop_cursor/features/booking/data/models/client_cart_item_model.dart';
import 'package:eventshop_cursor/features/booking/presentation/bloc/ticket_config_bloc/ticket_config_bloc.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing

class AttendeeNameStepViewWidget extends StatefulWidget {
  final ClientCartItem currentTicket;

  const AttendeeNameStepViewWidget({super.key, required this.currentTicket});

  @override
  State<AttendeeNameStepViewWidget> createState() => _AttendeeNameStepViewWidgetState();
}

class _AttendeeNameStepViewWidgetState extends State<AttendeeNameStepViewWidget> {
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentTicket.attendeeName ?? '');
  }

  @override
  void didUpdateWidget(covariant AttendeeNameStepViewWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentTicket.attendeeName != oldWidget.currentTicket.attendeeName &&
        widget.currentTicket.attendeeName != _nameController.text) {
      _nameController.text = widget.currentTicket.attendeeName ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppSpacing spacing = Theme.of(context).extension<AppSpacing>()!;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: spacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Attendee Name',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: spacing.s),
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              hintText: 'Enter attendee\'s full name',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.name,
            textCapitalization: TextCapitalization.words,
            onChanged: (name) {
              context.read<TicketConfigBloc>().add(AttendeeNameChanged(name: name));
            },
            // Add validator if needed
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
}
