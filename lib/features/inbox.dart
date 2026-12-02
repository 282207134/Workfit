import 'package:flutter/material.dart';

import '../core/ui.dart';
import '../core/workfit_state.dart';
import '../data/catalog.dart';

class InboxPage extends StatefulWidget {
  const InboxPage({super.key, required this.messages});
  final bool messages;

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  bool? _messages;

  @override
  Widget build(BuildContext context) {
    final messages = _messages ?? widget.messages;
    return PageShell(
      title: messages ? 'Message' : 'Notification',
      background: context.panel,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 17, 24, 22),
        children: [
          SegmentBar(
            const ['Notification', 'Message'],
            messages ? 1 : 0,
            (index) => setState(() => _messages = index == 1),
          ),
          const SizedBox(height: 18),
          if (messages) ...[
            for (var index = 0; index < contacts.length; index++) ...[
              _ContactTile(
                contacts[index],
                unread: index == 0,
                onOpen: () => _openContact(contacts[index]),
              ),
              const Divider(height: 1),
            ],
            const SizedBox(height: 63),
          ] else
            const _Notifications(),
        ],
      ),
      floatingAction: messages
          ? FloatingActionButton(
              tooltip: 'New message',
              backgroundColor: context.action,
              foregroundColor: context.onAction,
              shape: const CircleBorder(),
              onPressed: _compose,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  void _openContact(Contact contact) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (context) => _Conversation(contact)));

  Future<void> _compose() async {
    final contact = await showWorkFitSheet<Contact>(
      context,
      Builder(
        builder: (sheetContext) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle('New message'),
            const SizedBox(height: 7),
            for (final contact in contacts)
              _ContactTile(
                contact,
                onOpen: () => Navigator.pop(sheetContext, contact),
              ),
          ],
        ),
      ),
    );
    if (mounted && contact != null) _openContact(contact);
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile(this.contact, {required this.onOpen, this.unread = false});
  final Contact contact;
  final bool unread;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final reply = context.workFit.replies[contact.name]?.lastOrNull;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 5),
      leading: Avatar(contact.image, size: 46),
      title: Text(
        contact.name,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      subtitle: Text(
        reply ?? contact.message,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: context.muted, fontSize: 13),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            contact.time,
            style: TextStyle(color: context.muted, fontSize: 11),
          ),
          if (unread && reply == null)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Badge(
                label: Text('1'),
                backgroundColor: coral,
                textColor: ink,
              ),
            ),
        ],
      ),
      onTap: onOpen,
    );
  }
}

class _Conversation extends StatefulWidget {
  const _Conversation(this.contact);
  final Contact contact;

  @override
  State<_Conversation> createState() => _ConversationState();
}

class _ConversationState extends State<_Conversation> {
  final _message = TextEditingController();

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  void _send() {
    final message = _message.text.trim();
    if (message.isEmpty) return;
    context.workFit.reply(widget.contact.name, message);
    _message.clear();
  }

  @override
  Widget build(BuildContext context) {
    final messages = context.workFit.replies[widget.contact.name] ?? const [];
    return PageShell(
      title: widget.contact.name,
      body: ListView(
        reverse: true,
        padding: const EdgeInsets.all(24),
        children: [
          for (final reply in messages.reversed) _bubble(reply, outgoing: true),
          _bubble(widget.contact.message, outgoing: false),
        ],
      ),
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
        child: Row(
          children: [
            Expanded(
              child: WorkFitField(
                '',
                _message,
                hint: 'Message',
                action: TextInputAction.send,
                onSubmitted: (_) => _send(),
              ),
            ),
            IconButton(
              tooltip: 'Send message',
              onPressed: _send,
              icon: Icon(Icons.send_rounded, color: context.accent),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bubble(String message, {required bool outgoing}) => Align(
    alignment: outgoing ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(13),
        color: outgoing ? context.blush : context.panel,
      ),
      child: Text(message),
    ),
  );
}

class _Notifications extends StatelessWidget {
  const _Notifications();

  @override
  Widget build(BuildContext context) {
    final state = context.workFit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!state.todayCleared) ...[
          _heading(
            context,
            'Today',
            () => state.clearNotifications(today: true),
          ),
          _notice(
            context,
            'Discount',
            '15:17',
            'Special 30% OFF',
            '30% discount for Athletic Club new members',
            Icons.local_offer_outlined,
            () => context.open(Screen.checkout),
          ),
          const SizedBox(height: 10),
          _notice(
            context,
            'Payment',
            '15:01',
            state.bookings.isEmpty
                ? 'Payment Success'
                : 'Reservation confirmed',
            state.bookings.isEmpty
                ? 'Your payment for Strength Class was successful'
                : state.bookings.last,
            Icons.credit_card_rounded,
            () => context.open(Screen.calendar),
          ),
        ],
        if (!state.historyCleared) ...[
          const SizedBox(height: 12),
          _heading(
            context,
            'Last Week',
            () => state.clearNotifications(today: false),
          ),
          _InboxCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Studio booking on Jun 22, 2021 at 14:34',
                  style: TextStyle(color: context.muted, fontSize: 11),
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    const SizedBox(
                      width: 66,
                      height: 49,
                      child: ClipRRect(
                        borderRadius: BorderRadius.all(Radius.circular(7)),
                        child: Photo('studio'),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Athletic Club Davina',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            studioAddress,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: context.muted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () =>
                        context.open(Screen.studio, arguments: davina),
                    child: const Text('Booking again'),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (state.todayCleared && state.historyCleared)
          const Padding(
            padding: EdgeInsets.all(25),
            child: Center(child: Text('You’re all caught up.')),
          ),
      ],
    );
  }

  Widget _heading(BuildContext context, String title, VoidCallback clear) =>
      Row(
        children: [
          Expanded(child: SectionTitle(title)),
          TextButton(
            onPressed: clear,
            child: Text('Clear', style: TextStyle(color: context.accent)),
          ),
        ],
      );

  Widget _notice(
    BuildContext context,
    String type,
    String time,
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) => _InboxCard(
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                type,
                style: TextStyle(color: context.muted, fontSize: 11),
              ),
            ),
            Text(time, style: TextStyle(color: context.muted, fontSize: 11)),
          ],
        ),
        const Divider(height: 15),
        Row(
          children: [
            CircleAvatar(
              radius: 17,
              backgroundColor: context.blush,
              child: Icon(icon, color: context.accent, size: 17),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(color: context.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _InboxCard extends StatelessWidget {
  const _InboxCard({required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: context.canvas,
    elevation: 2,
    shadowColor: Colors.black26,
    borderRadius: BorderRadius.circular(12),
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(padding: const EdgeInsets.all(12), child: child),
    ),
  );
}
