/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

// ignore_for_file: invalid_annotation_target (freezed reads json_serializable's options from the factory constructor, which is the pattern its docs prescribe)

import 'package:freezed_annotation/freezed_annotation.dart';

part 'booking.freezed.dart';
part 'booking.g.dart';

/// Where an online booking of the inbox stands: waiting for an answer, or on the schedule.
@JsonEnum(valueField: 'wire')
enum BookingStatus {
  requested('requested'),
  planned('planned');

  const BookingStatus(this.wire);

  final String wire;
}

/// One online booking the outlet has to know about.
///
/// Ported from `BookingInboxRow` in `finnesia-monorepo/packages/types/src/public-booking.ts`.
@freezed
abstract class BookingInboxRow with _$BookingInboxRow {
  const BookingInboxRow._();

  const factory BookingInboxRow({
    required String id,
    @JsonKey(name: 'type_id') required String typeId,
    @JsonKey(name: 'type_name') required String typeName,
    @JsonKey(name: 'branch_id') required String branchId,
    @JsonKey(name: 'branch_name') required String branchName,

    /// Null when the booking is not tied to one outlet of the branch.
    @JsonKey(name: 'outlet_id') String? outletId,
    @JsonKey(name: 'outlet_name') String? outletName,

    /// A status this build does not know reads as `null`.
    @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
    BookingStatus? status,
    @JsonKey(name: 'auto_confirmed') @Default(false) bool autoConfirmed,

    /// As the visitor typed them.
    @Default('') String name,
    @Default('') String phone,
    String? note,
    @JsonKey(name: 'staff_name') String? staffName,

    /// False: the visitor did not pick, the server assigned the staff.
    @JsonKey(name: 'staff_chosen') @Default(false) bool staffChosen,

    /// `YYYY-MM-DD`, and `HH:MM` below, all in [timezone].
    required String date,
    required String start,
    String? end,

    /// The zone in effect for the branch.
    @Default('') String timezone,
    @JsonKey(name: 'created_at') @Default('') String createdAt,

    /// The waiting booking's start has passed.
    @Default(false) bool overdue,

    /// The cashier signed in may confirm or reject it.
    @JsonKey(name: 'can_answer') @Default(false) bool canAnswer,
  }) = _BookingInboxRow;

  bool get isWaiting => status == BookingStatus.requested;

  factory BookingInboxRow.fromJson(Map<String, dynamic> json) =>
      _$BookingInboxRowFromJson(json);
}

/// The online bookings of the outlet's branch (`GET /pos/booking-inbox`).
@freezed
abstract class BookingInbox with _$BookingInbox {
  @JsonSerializable(explicitToJson: true)
  const factory BookingInbox({
    /// False: the company takes no online bookings or the add-on is off, and nothing is waiting.
    @Default(false) bool enabled,

    /// At most 100, waiting ones first.
    @Default(<BookingInboxRow>[]) List<BookingInboxRow> items,

    /// Right even when more are waiting than [items] holds.
    @JsonKey(name: 'waiting_count') @Default(0) int waitingCount,
  }) = _BookingInbox;

  factory BookingInbox.fromJson(Map<String, dynamic> json) =>
      _$BookingInboxFromJson(json);
}
