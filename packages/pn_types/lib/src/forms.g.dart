// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'forms.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FormFieldOption _$FormFieldOptionFromJson(Map<String, dynamic> json) =>
    _FormFieldOption(
      value: json['value'] as String,
      label: json['label'] as String,
    );

Map<String, dynamic> _$FormFieldOptionToJson(_FormFieldOption instance) =>
    <String, dynamic>{'value': instance.value, 'label': instance.label};

_FormFieldConfig _$FormFieldConfigFromJson(Map<String, dynamic> json) =>
    _FormFieldConfig(
      min: json['min'] as num?,
      max: json['max'] as num?,
      decimals: (json['decimals'] as num?)?.toInt(),
      unit: json['unit'] as String? ?? '',
      allowOther: json['allow_other'] as bool? ?? false,
      catalogId: json['catalog_id'] as String? ?? '',
      multiple: json['multiple'] as bool? ?? false,
      columns:
          (json['columns'] as List<dynamic>?)
              ?.map((e) => FormFieldDef.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <FormFieldDef>[],
    );

Map<String, dynamic> _$FormFieldConfigToJson(_FormFieldConfig instance) =>
    <String, dynamic>{
      'min': instance.min,
      'max': instance.max,
      'decimals': instance.decimals,
      'unit': instance.unit,
      'allow_other': instance.allowOther,
      'catalog_id': instance.catalogId,
      'multiple': instance.multiple,
      'columns': instance.columns.map((e) => e.toJson()).toList(),
    };

_FormFieldDef _$FormFieldDefFromJson(Map<String, dynamic> json) =>
    _FormFieldDef(
      key: json['key'] as String,
      label: json['label'] as String,
      type: $enumDecodeNullable(
        _$FormFieldTypeEnumMap,
        json['type'],
        unknownValue: JsonKey.nullForUndefinedEnumValue,
      ),
      required: json['required'] as bool? ?? false,
      help: json['help'] as String? ?? '',
      options:
          (json['options'] as List<dynamic>?)
              ?.map((e) => FormFieldOption.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <FormFieldOption>[],
      config: json['config'] == null
          ? const FormFieldConfig()
          : FormFieldConfig.fromJson(json['config'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$FormFieldDefToJson(_FormFieldDef instance) =>
    <String, dynamic>{
      'key': instance.key,
      'label': instance.label,
      'type': _$FormFieldTypeEnumMap[instance.type],
      'required': instance.required,
      'help': instance.help,
      'options': instance.options.map((e) => e.toJson()).toList(),
      'config': instance.config.toJson(),
    };

const _$FormFieldTypeEnumMap = {
  FormFieldType.section: 'section',
  FormFieldType.text: 'text',
  FormFieldType.textarea: 'textarea',
  FormFieldType.number: 'number',
  FormFieldType.date: 'date',
  FormFieldType.time: 'time',
  FormFieldType.select: 'select',
  FormFieldType.multiselect: 'multiselect',
  FormFieldType.checkbox: 'checkbox',
  FormFieldType.file: 'file',
  FormFieldType.catalog: 'catalog',
  FormFieldType.table: 'table',
  FormFieldType.diagram: 'diagram',
};

_FormCatalogItem _$FormCatalogItemFromJson(Map<String, dynamic> json) =>
    _FormCatalogItem(
      id: json['id'] as String,
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
    );

Map<String, dynamic> _$FormCatalogItemToJson(_FormCatalogItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'name': instance.name,
    };

_ContactAttributesDefinition _$ContactAttributesDefinitionFromJson(
  Map<String, dynamic> json,
) => _ContactAttributesDefinition(
  templateId: json['template_id'] as String,
  templateVersionId: json['template_version_id'] as String,
  name: json['name'] as String,
  fields:
      (json['fields'] as List<dynamic>?)
          ?.map((e) => FormFieldDef.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <FormFieldDef>[],
  fieldsOff:
      (json['fields_off'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      const <String, String>{},
);

Map<String, dynamic> _$ContactAttributesDefinitionToJson(
  _ContactAttributesDefinition instance,
) => <String, dynamic>{
  'template_id': instance.templateId,
  'template_version_id': instance.templateVersionId,
  'name': instance.name,
  'fields': instance.fields.map((e) => e.toJson()).toList(),
  'fields_off': instance.fieldsOff,
};
