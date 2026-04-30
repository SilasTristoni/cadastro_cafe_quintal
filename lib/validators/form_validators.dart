class FormValidators {
  static String somenteDigitos(String value) {
    return value.replaceAll(RegExp(r'[^0-9]'), '');
  }

  static String? nomeCompleto(String? value) {
    final texto = value?.trim() ?? '';

    if (texto.isEmpty) {
      return 'Informe seu nome completo.';
    }

    if (texto.length < 3) {
      return 'O nome precisa ter pelo menos 3 caracteres.';
    }

    if (!texto.contains(' ')) {
      return 'Digite nome e sobrenome.';
    }

    return null;
  }

  static String? email(String? value, {String? erroAssincrono}) {
    final texto = value?.trim() ?? '';

    if (texto.isEmpty) {
      return 'Informe seu e-mail.';
    }

    if (!texto.contains('@') || !texto.contains('.')) {
      return 'Digite um e-mail válido, por exemplo: nome@email.com.';
    }

    final partes = texto.split('@');
    if (partes.length != 2 || partes.first.isEmpty || partes.last.length < 3) {
      return 'Confira o e-mail informado.';
    }

    if (erroAssincrono != null && erroAssincrono.isNotEmpty) {
      return erroAssincrono;
    }

    return null;
  }

  static String? cpf(String? value) {
    final texto = value?.trim() ?? '';
    final digitos = somenteDigitos(texto);

    if (texto.isEmpty) {
      return 'Informe seu CPF.';
    }

    if (digitos.length != 11) {
      return 'O CPF precisa ter 11 dígitos.';
    }

    if (RegExp(r'^(\d)\1{10}$').hasMatch(digitos)) {
      return 'CPF com todos os dígitos iguais não é aceito.';
    }

    return null;
  }

  static String? telefone(String? value) {
    final texto = value?.trim() ?? '';
    final digitos = somenteDigitos(texto);

    if (texto.isEmpty) {
      return 'Informe seu telefone.';
    }

    if (digitos.length != 11) {
      return 'Use o formato (XX) XXXXX-XXXX.';
    }

    return null;
  }

  static String? dataNascimento(String? value) {
    final texto = value?.trim() ?? '';

    if (texto.isEmpty) {
      return 'Informe sua data de nascimento.';
    }

    final regexData = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$');
    final match = regexData.firstMatch(texto);

    if (match == null) {
      return 'Use o formato DD/MM/AAAA.';
    }

    final dia = int.tryParse(match.group(1)!);
    final mes = int.tryParse(match.group(2)!);
    final ano = int.tryParse(match.group(3)!);

    if (dia == null || mes == null || ano == null) {
      return 'Data inválida.';
    }

    final data = DateTime.tryParse(
      '${ano.toString().padLeft(4, '0')}-${mes.toString().padLeft(2, '0')}-${dia.toString().padLeft(2, '0')}',
    );

    if (data == null || data.day != dia || data.month != mes || data.year != ano) {
      return 'Informe uma data real.';
    }

    if (data.isAfter(DateTime.now())) {
      return 'A data não pode ser futura.';
    }

    return null;
  }

  static String? senha(String? value) {
    final texto = value ?? '';

    if (texto.isEmpty) {
      return 'Crie uma senha.';
    }

    if (texto.length < 6) {
      return 'A senha precisa ter pelo menos 6 caracteres.';
    }

    return null;
  }

  static String? confirmarSenha(String? value, String senhaOriginal) {
    final texto = value ?? '';

    if (texto.isEmpty) {
      return 'Confirme sua senha.';
    }

    if (texto != senhaOriginal) {
      return 'As senhas precisam ser iguais.';
    }

    return null;
  }
}
