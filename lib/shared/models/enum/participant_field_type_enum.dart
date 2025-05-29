
/// Field types for participant custom forms.
/// Corresponds to the PostgreSQL ENUM type `participant_field_type_enum`.
enum ParticipantFieldTypeEnum {
  textShort,
  textLong,
  email,
  phone,
  date,
  selectSingle,
  selectMultiple,
  checkbox,
  number,
  fileUpload;

  static ParticipantFieldTypeEnum? fromString(String? value) {
    if (value == null) return null;
    switch (value.toLowerCase()) {
      case 'text_short': return ParticipantFieldTypeEnum.textShort;
      case 'text_long': return ParticipantFieldTypeEnum.textLong;
      case 'email': return ParticipantFieldTypeEnum.email;
      case 'phone': return ParticipantFieldTypeEnum.phone;
      case 'date': return ParticipantFieldTypeEnum.date;
      case 'select_single': return ParticipantFieldTypeEnum.selectSingle;
      case 'select_multiple': return ParticipantFieldTypeEnum.selectMultiple;
      case 'checkbox': return ParticipantFieldTypeEnum.checkbox;
      case 'number': return ParticipantFieldTypeEnum.number;
      case 'file_upload': return ParticipantFieldTypeEnum.fileUpload;
      default: return null;
    }
  }

  String toJson() {
    switch (this) {
      case ParticipantFieldTypeEnum.textShort: return 'text_short';
      case ParticipantFieldTypeEnum.textLong: return 'text_long';
      case ParticipantFieldTypeEnum.selectSingle: return 'select_single';
      case ParticipantFieldTypeEnum.selectMultiple: return 'select_multiple';
      case ParticipantFieldTypeEnum.fileUpload: return 'file_upload';
      default: return name;
    }
  }
}
