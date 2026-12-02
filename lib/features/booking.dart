import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/ui.dart';
import '../core/workfit_state.dart';
import 'details.dart';

const _subtotal = 'IDR 589,000.00';
const _discounted = 'IDR 412,300.00';
const _validCode = 'GYMTODAY';

enum _Payment {
  paypal('PayPal', Icons.paypal_rounded, Color(0xff16478b)),
  mastercard('Master Card', Icons.credit_card_rounded, Color(0xffef664d)),
  visa('Visa Card', Icons.credit_card_rounded, Color(0xff243e91));

  const _Payment(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;
}

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key, required this.selection});
  final ClassSelection selection;

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  _Payment _payment = _Payment.mastercard;
  bool _discount = false;
  bool _booked = false;

  String get _total => _discount ? _discounted : _subtotal;

  Future<void> _choosePayment() async {
    final selected = await showWorkFitSheet<_Payment>(
      context,
      _PaymentSheet(current: _payment),
    );
    if (mounted && selected != null) setState(() => _payment = selected);
  }

  Future<void> _editVoucher({bool useOffer = false}) async {
    final applied = await showWorkFitSheet<bool>(
      context,
      _VoucherSheet(initialCode: useOffer || _discount ? _validCode : ''),
    );
    if (mounted && applied == true) setState(() => _discount = true);
  }

  Future<void> _reserve() async {
    final confirm = await showWorkFitSheet<bool>(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Confirm reservation',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Text(
            'Reserve this class in the demo using ${_payment.label}. No payment will be taken.',
            style: TextStyle(color: context.muted, height: 1.4),
          ),
          const SizedBox(height: 18),
          ActionButton(
            'Confirm booking',
            () => Navigator.of(context, rootNavigator: true).pop(true),
          ),
        ],
      ),
    );
    if (!mounted || confirm != true) return;
    context.workFit.book(widget.selection.workout.title);
    setState(() => _booked = true);
    showNotice(context, 'Demo class reserved.');
  }

  @override
  Widget build(BuildContext context) {
    final workout = widget.selection.workout;
    final venue = widget.selection.venue;
    final date = MaterialLocalizations.of(context)
        .formatShortDate(context.workFit.selectedDate);
    return PageShell(
      title: 'Checkout',
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          if (!_booked)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 11),
              color: context.blush,
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: coral,
                    child: Icon(
                      Icons.local_offer_rounded,
                      color: ink,
                      size: 17,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Special 30% OFF',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          'You have a 30% discount code',
                          style: TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => _editVoucher(useOffer: true),
                    style: TextButton.styleFrom(
                      backgroundColor: context.action,
                      foregroundColor: context.onAction,
                    ),
                    child: const Text(
                      'Use Code',
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              color: context.blush,
              padding: const EdgeInsets.all(18),
              child: const Center(
                child: Text(
                  'Reservation confirmed',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 19, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 75,
                      height: 65,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: Photo(venue.image),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            workout.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            venue.name,
                            style: TextStyle(
                              color: context.muted,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            '$date · ${workout.time}',
                            style: TextStyle(
                              color: context.muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 29),
                const _PriceRow('25 Credits', _subtotal, accent: true),
                const Divider(height: 31),
                const SectionTitle('Payment Method'),
                const SizedBox(height: 4),
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: _PaymentIcon(_payment),
                  title: Text(_payment.label),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _booked ? null : _choosePayment,
                ),
                const Divider(height: 24),
                const SectionTitle('Fee and Tax Details'),
                const SizedBox(height: 10),
                const _PriceRow('Subtotal', _subtotal),
                if (_discount)
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: _PriceRow(
                      'Voucher · 30% off',
                      '− IDR 176,700.00',
                      accent: true,
                    ),
                  ),
                const Divider(height: 28),
                OutlinedButton.icon(
                  onPressed: _booked ? null : () => _editVoucher(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.inkColor,
                    minimumSize: const Size.fromHeight(46),
                    side: BorderSide(color: context.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                    alignment: Alignment.centerLeft,
                  ),
                  icon: Icon(
                    _discount
                        ? Icons.check_rounded
                        : Icons.local_offer_outlined,
                    size: 18,
                  ),
                  label: Text(_discount ? _validCode : 'Enter Your Promo Code'),
                ),
              ],
            ),
          ),
        ],
      ),
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PriceRow('Total', _total, bold: true),
            const SizedBox(height: 9),
            ActionButton(
              _booked ? 'View schedule' : 'Confirm reservation',
              _booked ? () => context.selectTab(Screen.calendar) : _reserve,
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow(
    this.label,
    this.price, {
    this.accent = false,
    this.bold = false,
  });
  final String label;
  final String price;
  final bool accent;
  final bool bold;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: TextStyle(
            color: accent
                ? context.accent
                : bold
                ? context.inkColor
                : context.muted,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
      Text(
        price,
        style: TextStyle(fontWeight: bold ? FontWeight.w700 : FontWeight.w500),
      ),
    ],
  );
}

class _PaymentIcon extends StatelessWidget {
  const _PaymentIcon(this.payment);
  final _Payment payment;

  @override
  Widget build(BuildContext context) => Container(
    height: 36,
    width: 40,
    decoration: BoxDecoration(
      color: context.panel,
      borderRadius: BorderRadius.circular(7),
    ),
    child: payment == _Payment.mastercard
        ? Center(
            child: SizedBox(
              width: 25,
              height: 14,
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: const BoxDecoration(
                        color: Color(0xffeb001b),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: const BoxDecoration(
                        color: Color(0xddf79e1b),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        : Icon(
            payment.icon,
            color: context.isDark ? context.accent : payment.color,
            size: 20,
          ),
  );
}

class _PaymentSheet extends StatelessWidget {
  const _PaymentSheet({required this.current});
  final _Payment current;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Payment Method',
        style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 6),
      Text(
        'Choose the payment method you use to purchase your preferred class.',
        style: TextStyle(color: context.muted, height: 1.4),
      ),
      const SizedBox(height: 12),
      for (final payment in _Payment.values) ...[
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: _PaymentIcon(payment),
          title: Text(payment.label),
          trailing: current == payment
              ? Icon(Icons.check_circle, color: context.accent)
              : null,
          onTap: () => Navigator.pop(context, payment),
        ),
        const Divider(height: 1),
      ],
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(
          radius: 18,
          backgroundColor: context.blush,
          child: Icon(Icons.add, color: context.accent),
        ),
        title: const Text('Add Payment Card'),
        onTap: () =>
            showNotice(context, 'Card entry is unavailable in the demo.'),
      ),
    ],
  );
}

class _VoucherSheet extends StatefulWidget {
  const _VoucherSheet({required this.initialCode});
  final String initialCode;

  @override
  State<_VoucherSheet> createState() => _VoucherSheetState();
}

class _VoucherSheetState extends State<_VoucherSheet> {
  final _form = GlobalKey<FormState>();
  late final _code = TextEditingController(text: widget.initialCode);

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _redeem() {
    if (_form.currentState!.validate()) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text(
        'Redeem Voucher',
        style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 7),
      Text(
        'Enter your voucher code to get more discount and the best price.',
        style: TextStyle(color: context.muted, height: 1.4),
      ),
      const SizedBox(height: 19),
      Form(
        key: _form,
        child: WorkFitField(
          '',
          _code,
          hint: 'Enter Your Promo Code',
          leading: const Icon(Icons.local_offer_outlined),
          action: TextInputAction.done,
          onSubmitted: (_) => _redeem(),
          validator: (value) => value?.trim().toUpperCase() == _validCode
              ? null
              : 'Try the demo code GYMTODAY.',
          trailing: IconButton(
            tooltip: 'Copy demo code',
            onPressed: () async {
              await Clipboard.setData(const ClipboardData(text: _validCode));
              if (mounted) _code.text = _validCode;
            },
            icon: Icon(Icons.check_circle_rounded, color: context.accent),
          ),
        ),
      ),
      const SizedBox(height: 17),
      ActionButton('Apply voucher', _redeem),
    ],
  );
}
