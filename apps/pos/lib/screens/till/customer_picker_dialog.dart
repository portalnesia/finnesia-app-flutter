/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pn_pos/src/pos_transaction_detail.dart';
import 'package:pn_types/src/master_data.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pn_ui/src/widgets/state_view.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/screens/common/busy_guard.dart';
import 'package:pos/screens/common/large_text.dart';
import 'package:pos/screens/till/customer_attribute_fields.dart';
import 'package:pos/shift/submit_problem.dart';
import 'package:pos/state/loadable.dart';
import 'package:pos/till/customer_attributes_form.dart';
import 'package:pos/till/quick_create.dart';
import 'package:pos/till/transaction_detail_controller.dart';

/// Picks the customer for the sale, in a dialog of its own.
///
/// The web app uses a combobox because a browser has no other shape for a choice from a long list.
/// A till does: the list is a separate, fixed-size surface with the search on top and rows that
/// are built as they scroll, and choosing one row is the whole interaction. Drawn inside the
/// transaction sheet instead, every customer it listed pushed the fields below it further down,
/// and a shop with hundreds of customers made those fields unreachable.
///
/// Choosing a customer, or adding one, closes the dialog; the sale already holds the result. Closing
/// it any other way leaves the customer as it was.
Future<void> showCustomerPickerDialog(
  BuildContext context, {
  required TransactionDetailController controller,
}) async {
  await showDialog<void>(
    context: context,
    builder: (context) => CustomerPickerDialog(controller: controller),
  );
  // The next opening lists everyone, not whatever the last one was searching for.
  if (controller.search.isNotEmpty) controller.setSearch('');
}

class CustomerPickerDialog extends StatefulWidget {
  const CustomerPickerDialog({super.key, required this.controller});

  final TransactionDetailController controller;

  @override
  State<CustomerPickerDialog> createState() => _CustomerPickerDialogState();
}

class _CustomerPickerDialogState extends State<CustomerPickerDialog> {
  late final _search = TextEditingController(text: widget.controller.search);

  /// True while the cashier is filling in a new customer instead of picking an existing one.
  var _creating = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _pick(TransactionDetail picked) {
    widget.controller.pickCustomer(picked);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final pn = context.pn;
    final controller = widget.controller;

    return Dialog(
      key: const Key('customer-picker'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: PnDialog.width,
          maxHeight: 640,
        ),
        child: _creating
            ? _NewCustomer(
                controller: controller,
                onCancel: () => setState(() => _creating = false),
                onCreated: Navigator.of(context).pop,
              )
            : ListenableBuilder(
                listenable: controller,
                builder: (context, _) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Title(
                      text: l10n.posCustomer,
                      closeKey: const Key('customer-picker-close'),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: TextField(
                        key: const Key('customer-search'),
                        controller: _search,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: l10n.posSearchCustomer,
                          prefixIcon: const Icon(Icons.search),
                        ),
                        onChanged: controller.setSearch,
                      ),
                    ),
                    Expanded(
                      child: _Results(controller: controller, onPick: _pick),
                    ),
                    if (controller.canCreateContact)
                      DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border(top: BorderSide(color: pn.border)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              key: const Key('add-customer'),
                              onPressed: () => setState(() => _creating = true),
                              icon: const Icon(Icons.person_add_alt),
                              // The text the cashier typed is carried over, so they retype
                              // nothing. It is also what the source does with `onCreateOption`.
                              label: Text(
                                _search.text.trim().isEmpty
                                    ? l10n.quickCustomerAdd
                                    : l10n.quickCustomerAddNamed(
                                        _search.text.trim(),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

/// The dialog's title bar, with the way out on it.
class _Title extends StatelessWidget {
  const _Title({required this.text, this.closeKey});

  final String text;
  final Key? closeKey;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: PnTouch.primary),
      child: Row(
        children: [
          const SizedBox(width: 16),
          Expanded(
            child: Semantics(
              header: true,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  text,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
          ),
          IconButton(
            key: closeKey,
            onPressed: () => Navigator.of(context).pop(),
            tooltip: l10n.commonClose,
            icon: const Icon(Icons.close),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}

/// What the picker's read is showing: the customers, still loading, or why there are none.
class _Results extends StatelessWidget {
  const _Results({required this.controller, required this.onPick});

  final TransactionDetailController controller;
  final ValueChanged<TransactionDetail> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final pn = context.pn;

    return switch (controller.state) {
      Loading() => StateView.loading(label: l10n.commonLoading),
      Failed(:final error) => StateView(
        title: failedReadText(error, l10n.tillDetailCustomerFailed),
        actionLabel: l10n.commonRetry,
        onAction: controller.retryContacts,
      ),
      Ready(:final data) when data.isEmpty => Center(
        child: Text(
          l10n.tillDetailCustomerNone,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium!
              .copyWith(color: pn.inkMuted),
        ),
      ),
      // Built as it scrolls: a page is up to fifty rows, and a tablet draws a dozen of them.
      Ready(:final data) => ListView.separated(
        key: const Key('customer-list'),
        itemCount: data.length,
        separatorBuilder: (_, _) => Divider(height: 1, color: pn.border),
        itemBuilder: (context, index) {
          final row = data[index];
          final isCurrent = row.customerId == controller.detail.customerId;
          final code = controller.codeOf(row.customerId);
          return ListTile(
            key: ValueKey('customer-${row.customerId}'),
            title: Text(row.customerName ?? ''),
            subtitle: code == null ? null : Text(code),
            selected: isCurrent,
            trailing: isCurrent ? const Icon(Icons.check) : null,
            onTap: () => onPick(row),
          );
        },
      ),
    };
  }
}

/// Adding a customer without leaving the till: the things a cashier can ask across the counter,
/// plus the required contact attributes (`POST /pos/customers`). Terms, accounts and addresses
/// stay on the contact page, where the people who manage them work.
///
/// Drawn in place of the list, inside the same dialog: the customer is picked the moment it is
/// saved, so there is nothing to come back to.
class _NewCustomer extends StatefulWidget {
  const _NewCustomer({
    required this.controller,
    required this.onCancel,
    required this.onCreated,
  });

  final TransactionDetailController controller;
  final VoidCallback onCancel;
  final VoidCallback onCreated;

  @override
  State<_NewCustomer> createState() => _NewCustomerState();
}

class _NewCustomerState extends State<_NewCustomer> {
  late final _form = _NewCustomerController(widget.controller);
  // What the cashier typed into the picker, so they retype nothing.
  late final _name = TextEditingController(text: _form.name);
  final _phone = TextEditingController();
  final _email = TextEditingController();

  @override
  void dispose() {
    _form.dispose();
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final outcome = await _form.submit();
    if (!mounted) return;
    if (outcome case QuickCreateOk(:final created)) {
      // Picked straight away: the cashier made this customer to use them, and making them find
      // the name they just typed would be a strange way to finish.
      widget.controller.pickCustomer(TransactionDetail.fromContact(created));
      widget.onCreated();
    }
  }

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: _form, builder: _build);

  Widget _build(BuildContext context, Widget? _) {
    final l10n = L10n.of(context);
    final form = _form;
    final problem = form.problem;
    final saving = form.isSaving;
    return BusyGuard(
      busy: saving,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Title(text: l10n.quickCustomerTitle),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Not when every part of a refusal is already under a field.
                  if (problem != null && problem.showsMessage) ...[
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        problem.mayHaveSucceeded
                            ? l10n.tillDetailCreateNoAnswer
                            : (problem.message ??
                                  l10n.tillDetailCreateNoAnswer),
                        style: Theme.of(context).textTheme.bodyMedium!
                            .copyWith(color: context.pn.errorText),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    key: const Key('new-customer-name'),
                    enabled: !saving,
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: l10n.quickCustomerNameRequired,
                      hintText: l10n.quickCustomerNamePh,
                      errorText:
                          form.fieldErrors['name'] ??
                          (form.nameMissing ? l10n.quickNameRequired : null),
                      errorMaxLines: 3,
                    ),
                    onChanged: form.setName,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('new-customer-phone'),
                    enabled: !saving,
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    autofillHints: const [AutofillHints.telephoneNumber],
                    decoration: InputDecoration(
                      labelText: l10n.quickCustomerPhone,
                      hintText: l10n.quickCustomerPhonePh,
                      errorText: form.fieldErrors['phone'],
                      errorMaxLines: 3,
                    ),
                    onChanged: form.setPhone,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('new-customer-email'),
                    enabled: !saving,
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: InputDecoration(
                      labelText: l10n.quickCustomerEmail,
                      hintText: l10n.quickCustomerEmailPh,
                      errorText: form.fieldErrors['email'],
                      errorMaxLines: 3,
                    ),
                    onChanged: form.setEmail,
                  ),
                  CustomerAttributeFields(form: form.attributes),
                  const SizedBox(height: 16),
                  ButtonPair(
                    labels: [
                      l10n.commonCancel,
                      l10n.quickCustomerSave,
                      l10n.commonSaving,
                    ],
                    height: PnTouch.min,
                    first: OutlinedButton(
                      onPressed: saving ? null : widget.onCancel,
                      child: ButtonText(l10n.commonCancel),
                    ),
                    second: FilledButton(
                      key: const Key('save-customer'),
                      onPressed: saving ? null : _save,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, PnTouch.min),
                      ),
                      child: ButtonText(
                        saving ? l10n.commonSaving : l10n.quickCustomerSave,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The new-customer form's state, in the shape every form keeps it: the values, what is missing
/// once a save was tried, and what the server said, per field where it named one.
///
/// The create itself is [TransactionDetailController.create]: it offers the customer at the top of
/// the list, which this form cannot do.
class _NewCustomerController extends ChangeNotifier {
  _NewCustomerController(this._detail) : name = _detail.search.trim() {
    unawaited(attributes.load());
  }

  final TransactionDetailController _detail;

  /// Read each time the form opens, so a changed template is asked at once.
  late final attributes = CustomerAttributesForm(_detail.client);

  String name;
  String phone = '';
  String email = '';

  void setName(String value) {
    name = value;
    _edited('name');
  }

  void setPhone(String value) {
    phone = value;
    _edited('phone');
  }

  void setEmail(String value) {
    email = value;
    _edited('email');
  }

  void _edited(String field) {
    problem = problem?.withoutField(field);
    notifyListeners();
  }

  /// Whether a save has been tried: the name is called missing only from then on.
  bool showErrors = false;

  /// The name is empty once trimmed, after a save was tried.
  bool get nameMissing => showErrors && name.trim().isEmpty;

  bool isSaving = false;

  /// Why the last save did not work. Null when there is nothing to say.
  SubmitProblem? problem;

  /// The server's message for each field it refused, by its JSON name.
  Map<String, String> get fieldErrors => problem?.fieldErrors ?? const {};

  bool _disposed = false;

  Future<QuickCreateOutcome<Contact>> submit() async {
    // A second press while one is out gets the same answer and sends nothing (QuickCreateRunner).
    isSaving = true;
    problem = null;
    if (!attributes.check()) {
      showErrors = true;
      isSaving = false;
      notifyListeners();
      return const QuickCreateInvalid<Contact>();
    }
    notifyListeners();
    final outcome = await _detail.create(
      name: name,
      phone: phone,
      email: email,
      attributes: attributes.payload,
      attributeFields: attributes.paths,
    );
    // The dialog closes on a customer, and a closed dialog has disposed this.
    if (_disposed) return outcome;
    isSaving = false;
    if (outcome is QuickCreateInvalid<Contact>) showErrors = true;
    problem = submitProblemOf(outcome);
    attributes.showRefused(problem?.fieldErrors ?? const {});
    notifyListeners();
    return outcome;
  }

  @override
  void dispose() {
    _disposed = true;
    attributes.dispose();
    super.dispose();
  }
}
