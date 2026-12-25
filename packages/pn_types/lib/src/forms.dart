/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

// ignore_for_file: invalid_annotation_target (freezed reads json_serializable's options from the factory constructor, which is the pattern its docs prescribe)

import 'package:freezed_annotation/freezed_annotation.dart';

part 'forms.freezed.dart';
part 'forms.g.dart';

/// The kinds of field a form template can hold.
///
/// Ported from `FormFieldType` in `finnesia-monorepo/packages/types/src/forms.ts`.
@JsonEnum(valueField: 'wire')
enum FormFieldType {
  /// A heading; it holds no answer.
  section('section'),
  text('text'),
  textarea('textarea'),
  number('number'),
  date('date'),
  time('time'),
  select('select'),
  multiselect('multiselect'),
  checkbox('checkbox'),
  file('file'),
  catalog('catalog'),
  table('table'),

  /// Never a contact attribute: the server refuses a template that has one. On a shift form the
  /// till says it is filled on the web.
  diagram('diagram');

  const FormFieldType(this.wire);

  final String wire;
}

@freezed
abstract class FormFieldOption with _$FormFieldOption {
  const factory FormFieldOption({
    required String value,
    required String label,
  }) = _FormFieldOption;

  factory FormFieldOption.fromJson(Map<String, dynamic> json) =>
      _$FormFieldOptionFromJson(json);
}

/// The settings of the field types that have some.
///
/// Partial: the drawing of a diagram field is left out, since the till never draws one.
@freezed
abstract class FormFieldConfig with _$FormFieldConfig {
  @JsonSerializable(explicitToJson: true)
  const factory FormFieldConfig({
    num? min,
    num? max,

    /// Null is any precision.
    int? decimals,
    @Default('') String unit,

    /// A select that also takes a typed answer, sent as `{value, other}`.
    @JsonKey(name: 'allow_other') @Default(false) bool allowOther,
    @JsonKey(name: 'catalog_id') @Default('') String catalogId,
    @Default(false) bool multiple,

    /// The columns of a table field.
    @Default(<FormFieldDef>[]) List<FormFieldDef> columns,
  }) = _FormFieldConfig;

  factory FormFieldConfig.fromJson(Map<String, dynamic> json) =>
      _$FormFieldConfigFromJson(json);
}

/// One field of a form template. `FormFieldDef` in `apps/api/internal/model/forms.go`.
@freezed
abstract class FormFieldDef with _$FormFieldDef {
  @JsonSerializable(explicitToJson: true)
  const factory FormFieldDef({
    required String key,
    required String label,

    /// A type this build does not know reads as `null`.
    @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
    FormFieldType? type,
    @Default(false) bool required,
    @Default('') String help,
    @Default(<FormFieldOption>[]) List<FormFieldOption> options,
    @Default(FormFieldConfig()) FormFieldConfig config,
  }) = _FormFieldDef;

  factory FormFieldDef.fromJson(Map<String, dynamic> json) =>
      _$FormFieldDefFromJson(json);
}

/// A row of a reference catalog, as a `catalog` field offers and stores it.
///
/// Partial: `ReferenceCatalogItem` in `apps/api/internal/model/forms.go`.
@freezed
abstract class FormCatalogItem with _$FormCatalogItem {
  const factory FormCatalogItem({
    required String id,
    @Default('') String code,
    @Default('') String name,
  }) = _FormCatalogItem;

  factory FormCatalogItem.fromJson(Map<String, dynamic> json) =>
      _$FormCatalogItemFromJson(json);
}

/// The company's active contact attributes template, from `GET /pos/customers/attributes`.
///
/// `ContactAttributesDefinition` in `apps/api/internal/service/forms/contact_attributes.go`. The
/// endpoint answers `null` instead when there is no template or the Forms add-on is off.
@freezed
abstract class ContactAttributesDefinition with _$ContactAttributesDefinition {
  @JsonSerializable(explicitToJson: true)
  const factory ContactAttributesDefinition({
    @JsonKey(name: 'template_id') required String templateId,
    @JsonKey(name: 'template_version_id') required String templateVersionId,
    required String name,
    @Default(<FormFieldDef>[]) List<FormFieldDef> fields,

    /// The fields (`<key>`, or `<table>.<column>`) whose add-on is off, with the add-on: the
    /// server takes no answer for them.
    @JsonKey(name: 'fields_off')
    @Default(<String, String>{})
    Map<String, String> fieldsOff,
  }) = _ContactAttributesDefinition;

  factory ContactAttributesDefinition.fromJson(Map<String, dynamic> json) =>
      _$ContactAttributesDefinitionFromJson(json);
}
