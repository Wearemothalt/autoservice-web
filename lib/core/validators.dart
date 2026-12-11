typedef Validator = String? Function(String?);

class V {
  static Validator required([String message = 'Поле обязательно']) {
    return (value) =>
        (value == null || value.trim().isEmpty) ? message : null;
  }

  static Validator length({int min = 0, int max = 255}) {
    return (value) {
      final text = value?.trim() ?? '';
      if (text.length < min) return 'Не короче $min символов';
      if (text.length > max) return 'Не длиннее $max символов';
      return null;
    };
  }

  static Validator integer({int? min, int? max}) {
    return (value) {
      final n = int.tryParse(value?.trim() ?? '');
      if (n == null) return 'Введите целое число';
      if (min != null && n < min) return 'Не меньше $min';
      if (max != null && n > max) return 'Не больше $max';
      return null;
    };
  }

  static Validator number({double? min, double? max}) {
    return (value) {
      final n = double.tryParse((value ?? '').replaceAll(',', '.'));
      if (n == null) return 'Введите число';
      if (min != null && n < min) return 'Не меньше $min';
      if (max != null && n > max) return 'Не больше $max';
      return null;
    };
  }

  static Validator email() {
    final re = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
    return (value) =>
        re.hasMatch(value?.trim() ?? '') ? null : 'Некорректный email';
  }

  static Validator phone() {
    final re = RegExp(r'^[\d\s+\-()]{7,20}$');
    return (value) =>
        re.hasMatch(value?.trim() ?? '') ? null : 'Некорректный телефон';
  }

  static Validator vin() {
    return (value) {
      final v = (value ?? '').trim().toUpperCase();
      if (v.length != 17) return 'VIN должен быть 17 символов';
      if (RegExp(r'[IOQ]').hasMatch(v)) return 'VIN не содержит I, O, Q';
      return null;
    };
  }

  static Validator passwordStrong() {
    return (value) {
      final v = value ?? '';
      if (v.length < 8) return 'Не менее 8 символов';
      if (!RegExp(r'\d').hasMatch(v)) return 'Нужна цифра';
      if (!RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-+=]').hasMatch(v)) {
        return 'Нужен спецсимвол';
      }
      return null;
    };
  }

  static Validator combine(List<Validator> list) {
    return (value) {
      for (final v in list) {
        final err = v(value);
        if (err != null) return err;
      }
      return null;
    };
  }
}
