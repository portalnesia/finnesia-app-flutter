/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/foundation.dart';
import 'package:pn_pos/src/pos_promotion.dart' as rules;
import 'package:pos/state/granted_permissions.dart';

/// What the cashier may do to the promotions and pricing of a sale: take a promotion off
/// (`promotion.override`), change or remove a starting discount (`sales.initial_discount.override`)
/// and sell on a channel other than the outlet's default (`sales.sales_channel.override`).
///
/// Read each time a control is drawn, and [changes] says when to draw again: a dialog already open
/// follows permissions that arrive while it is open, as the web draws its dialogs again from props.
class PromotionPermissions {
  /// Rights that do not change, for a caller that has no answer to wait for.
  const PromotionPermissions.fixed({
    bool canOverridePromotion = false,
    bool canOverrideInitialDiscount = false,
    bool canOverrideSalesChannel = false,
  }) : _granted = null,
       _promotion = canOverridePromotion,
       _initialDiscount = canOverrideInitialDiscount,
       _salesChannel = canOverrideSalesChannel;

  /// Rights read from the cashier's permissions, the same read the phone sheet draws from.
  const PromotionPermissions.live(GrantedPermissions granted)
    : _granted = granted,
      _promotion = false,
      _initialDiscount = false,
      _salesChannel = false;

  /// No right at all.
  static const none = PromotionPermissions.fixed();

  final GrantedPermissions? _granted;
  final bool _promotion;
  final bool _initialDiscount;
  final bool _salesChannel;

  /// Fires when the rights may have changed; null when they cannot.
  Listenable? get changes => _granted;

  bool get canOverridePromotion => switch (_granted) {
    final granted? => rules.canOverridePromotion(granted.permissions),
    null => _promotion,
  };

  bool get canOverrideInitialDiscount => switch (_granted) {
    final granted? => rules.canOverrideInitialDiscount(granted.permissions),
    null => _initialDiscount,
  };

  bool get canOverrideSalesChannel => switch (_granted) {
    final granted? => rules.canOverrideSalesChannel(granted.permissions),
    null => _salesChannel,
  };
}
