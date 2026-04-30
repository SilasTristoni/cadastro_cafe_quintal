import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

import '../validators/form_validators.dart';

class CadastroScreen extends StatefulWidget {
  const CadastroScreen({super.key});

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _cpfController = TextEditingController();
  final _telefoneController = TextEditingController();
  final _nascimentoController = TextEditingController();
  final _senhaController = TextEditingController();
  final _confirmarSenhaController = TextEditingController();

  final _nomeFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _cpfFocus = FocusNode();
  final _telefoneFocus = FocusNode();
  final _nascimentoFocus = FocusNode();
  final _senhaFocus = FocusNode();
  final _confirmarSenhaFocus = FocusNode();

  final _cpfMask = MaskTextInputFormatter(
    mask: '###.###.###-##',
    filter: {'#': RegExp(r'[0-9]')},
    type: MaskAutoCompletionType.lazy,
  );

  final _telefoneMask = MaskTextInputFormatter(
    mask: '(##) #####-####',
    filter: {'#': RegExp(r'[0-9]')},
    type: MaskAutoCompletionType.lazy,
  );

  final _dataMask = MaskTextInputFormatter(
    mask: '##/##/####',
    filter: {'#': RegExp(r'[0-9]')},
    type: MaskAutoCompletionType.lazy,
  );

  final List<String> _emailsJaCadastrados = const [
    'ana@quintal.com',
    'teste@senac.com',
    'cafe@demo.com',
  ];

  bool _aceitouTermos = false;
  bool _enviando = false;
  bool _validandoEmail = false;
  bool _emailJaExiste = false;
  String? _erroEmailAsync;
  String? _ultimaConsultaEmail;

  @override
  void initState() {
    super.initState();

    _emailFocus.addListener(() {
      if (!_emailFocus.hasFocus) {
        _verificarEmailDisponivel(_emailController.text.trim());
      }
    });
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _cpfController.dispose();
    _telefoneController.dispose();
    _nascimentoController.dispose();
    _senhaController.dispose();
    _confirmarSenhaController.dispose();

    _nomeFocus.dispose();
    _emailFocus.dispose();
    _cpfFocus.dispose();
    _telefoneFocus.dispose();
    _nascimentoFocus.dispose();
    _senhaFocus.dispose();
    _confirmarSenhaFocus.dispose();

    super.dispose();
  }

  void _proximoCampo(FocusNode focusNode) {
    FocusScope.of(context).requestFocus(focusNode);
  }

  Future<void> _verificarEmailDisponivel(String email, {bool forcar = false}) async {
    final emailTratado = email.toLowerCase();
    final erroFormato = FormValidators.email(emailTratado);

    if (emailTratado.isEmpty || erroFormato != null) {
      setState(() {
        _validandoEmail = false;
        _emailJaExiste = false;
        _erroEmailAsync = null;
      });
      return;
    }

    if (!forcar && _ultimaConsultaEmail == emailTratado && !_emailJaExiste) {
      return;
    }

    _ultimaConsultaEmail = emailTratado;

    setState(() {
      _validandoEmail = true;
      _erroEmailAsync = null;
      _emailJaExiste = false;
    });

    await Future.delayed(const Duration(milliseconds: 850));

    if (!mounted || _ultimaConsultaEmail != emailTratado) {
      return;
    }

    final existe = _emailsJaCadastrados.contains(emailTratado);

    setState(() {
      _validandoEmail = false;
      _emailJaExiste = existe;
      _erroEmailAsync = existe
          ? 'Este e-mail já está cadastrado. Tente outro endereço.'
          : null;
    });
  }

  Future<void> _enviarFormulario() async {
    FocusScope.of(context).unfocus();

    await _verificarEmailDisponivel(_emailController.text.trim(), forcar: true);

    final formularioValido = _formKey.currentState!.validate();

    if (!formularioValido) {
      _mostrarSnackBar(
        'Revise os campos destacados antes de continuar.',
        const Color(0xFFB3261E),
      );
      return;
    }

    setState(() {
      _enviando = true;
    });

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    setState(() {
      _enviando = false;
    });

    _mostrarSnackBar(
      'Cadastro enviado com sucesso!',
      const Color(0xFF2E7D32),
    );

    await _mostrarDialogoConfirmacao();
  }

  void _mostrarSnackBar(String mensagem, Color cor) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: cor,
          content: Text(mensagem),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  Future<void> _mostrarDialogoConfirmacao() async {
    final confirmar = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Row(
            children: [
              Icon(Icons.local_cafe_rounded, color: Color(0xFF6D4C41)),
              SizedBox(width: 10),
              Expanded(child: Text('Conferir cadastro')),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Antes de finalizar, confira o resumo da sua ficha do Café Quintal:',
                ),
                const SizedBox(height: 16),
                _linhaResumo('Nome', _nomeController.text.trim()),
                _linhaResumo('E-mail', _emailController.text.trim()),
                _linhaResumo('CPF', _cpfController.text.trim()),
                _linhaResumo('Telefone', _telefoneController.text.trim()),
                _linhaResumo('Nascimento', _nascimentoController.text.trim()),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Editar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Confirmar'),
            ),
          ],
        );
      },
    );

    if (confirmar == true) {
      _limparFormulario();
    }
  }

  Widget _linhaResumo(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Color(0xFF3F2B22), height: 1.35),
          children: [
            TextSpan(
              text: '$titulo: ',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(text: valor),
          ],
        ),
      ),
    );
  }

  void _limparFormulario() {
    _formKey.currentState?.reset();
    _nomeController.clear();
    _emailController.clear();
    _cpfController.clear();
    _telefoneController.clear();
    _nascimentoController.clear();
    _senhaController.clear();
    _confirmarSenhaController.clear();
    _cpfMask.clear();
    _telefoneMask.clear();
    _dataMask.clear();

    setState(() {
      _aceitouTermos = false;
      _validandoEmail = false;
      _emailJaExiste = false;
      _erroEmailAsync = null;
      _ultimaConsultaEmail = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF704B38),
              Color(0xFFF3E7D7),
            ],
            stops: [0.0, 0.42],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _cabecalho(),
                      const SizedBox(height: 18),
                      _cardSecao(
                        titulo: 'Dados da carteirinha',
                        subtitulo: 'Informações básicas para identificar o associado.',
                        icone: Icons.badge_outlined,
                        filhos: [
                          _gradeCampos([
                            _campoTexto(
                              controller: _nomeController,
                              focusNode: _nomeFocus,
                              label: 'Nome completo',
                              hint: 'Ex.: Marina Costa Almeida',
                              prefixIcon: Icons.person_outline,
                              keyboardType: TextInputType.name,
                              textInputAction: TextInputAction.next,
                              validator: FormValidators.nomeCompleto,
                              onSubmitted: (_) => _proximoCampo(_emailFocus),
                            ),
                            _campoTexto(
                              controller: _emailController,
                              focusNode: _emailFocus,
                              label: 'E-mail',
                              hint: 'nome@email.com',
                              prefixIcon: Icons.alternate_email,
                              suffixIcon: _iconeStatusEmail(),
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              validator: (value) => FormValidators.email(
                                value,
                                erroAssincrono: _erroEmailAsync,
                              ),
                              onChanged: (_) {
                                if (_erroEmailAsync != null || _emailJaExiste) {
                                  setState(() {
                                    _erroEmailAsync = null;
                                    _emailJaExiste = false;
                                  });
                                }
                              },
                              onSubmitted: (_) => _proximoCampo(_cpfFocus),
                            ),
                            _campoTexto(
                              controller: _cpfController,
                              focusNode: _cpfFocus,
                              label: 'CPF',
                              hint: '000.000.000-00',
                              prefixIcon: Icons.assignment_ind_outlined,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [_cpfMask],
                              validator: FormValidators.cpf,
                              onSubmitted: (_) => _proximoCampo(_telefoneFocus),
                            ),
                            _campoTexto(
                              controller: _telefoneController,
                              focusNode: _telefoneFocus,
                              label: 'Telefone',
                              hint: '(47) 99999-9999',
                              prefixIcon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [_telefoneMask],
                              validator: FormValidators.telefone,
                              onSubmitted: (_) => _proximoCampo(_nascimentoFocus),
                            ),
                          ]),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _cardSecao(
                        titulo: 'Acesso e segurança',
                        subtitulo: 'Dados usados para entrar no aplicativo do clube.',
                        icone: Icons.lock_outline,
                        filhos: [
                          _gradeCampos([
                            _campoTexto(
                              controller: _nascimentoController,
                              focusNode: _nascimentoFocus,
                              label: 'Data de nascimento',
                              hint: 'DD/MM/AAAA',
                              prefixIcon: Icons.calendar_today_outlined,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [_dataMask],
                              validator: FormValidators.dataNascimento,
                              onSubmitted: (_) => _proximoCampo(_senhaFocus),
                            ),
                            _campoTexto(
                              controller: _senhaController,
                              focusNode: _senhaFocus,
                              label: 'Senha',
                              hint: 'Mínimo 6 caracteres',
                              prefixIcon: Icons.key_outlined,
                              keyboardType: TextInputType.visiblePassword,
                              textInputAction: TextInputAction.next,
                              obscureText: true,
                              validator: FormValidators.senha,
                              onSubmitted: (_) => _proximoCampo(_confirmarSenhaFocus),
                            ),
                            _campoTexto(
                              controller: _confirmarSenhaController,
                              focusNode: _confirmarSenhaFocus,
                              label: 'Confirmar senha',
                              hint: 'Repita a senha criada',
                              prefixIcon: Icons.verified_user_outlined,
                              keyboardType: TextInputType.visiblePassword,
                              textInputAction: TextInputAction.done,
                              obscureText: true,
                              validator: (value) => FormValidators.confirmarSenha(
                                value,
                                _senhaController.text,
                              ),
                              onSubmitted: (_) => _enviarFormulario(),
                            ),
                          ]),
                          const SizedBox(height: 14),
                          _termosDeUso(),
                        ],
                      ),
                      const SizedBox(height: 18),
                      _botaoEnviar(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _cabecalho() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.94),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x24000000),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 56,
            width: 56,
            decoration: BoxDecoration(
              color: const Color(0xFF6D4C41),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.local_cafe_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Café Quintal',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF8A5A42),
                    letterSpacing: 0.4,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Cadastro de associado',
                  style: TextStyle(
                    fontSize: 28,
                    height: 1.05,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF3F2B22),
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Preencha sua ficha para receber novidades, reservas de mesa e convites para eventos pequenos da casa.',
                  style: TextStyle(
                    fontSize: 14.5,
                    height: 1.35,
                    color: Color(0xFF6E5A4C),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardSecao({
    required String titulo,
    required String subtitulo,
    required IconData icone,
    required List<Widget> filhos,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF6),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFE7D5C2)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFFF1E0CE),
                foregroundColor: const Color(0xFF6D4C41),
                child: Icon(icone),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF3F2B22),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitulo,
                      style: const TextStyle(
                        color: Color(0xFF806D5D),
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ...filhos,
        ],
      ),
    );
  }

  Widget _gradeCampos(List<Widget> campos) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final usarDuasColunas = constraints.maxWidth >= 680;
        final largura = usarDuasColunas
            ? (constraints.maxWidth - 14) / 2
            : constraints.maxWidth;

        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: campos
              .map(
                (campo) => SizedBox(
                  width: largura,
                  child: campo,
                ),
              )
              .toList(),
        );
      },
    );
  }

  Widget _campoTexto({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String label,
    required String hint,
    required IconData prefixIcon,
    required TextInputType keyboardType,
    required TextInputAction textInputAction,
    required String? Function(String?) validator,
    required void Function(String) onSubmitted,
    List<TextInputFormatter>? inputFormatters,
    Widget? suffixIcon,
    bool obscureText = false,
    void Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      enabled: !_enviando,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      inputFormatters: inputFormatters,
      obscureText: obscureText,
      validator: validator,
      onFieldSubmitted: onSubmitted,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(prefixIcon),
        suffixIcon: suffixIcon,
      ),
    );
  }

  Widget? _iconeStatusEmail() {
    if (_validandoEmail) {
      return const Padding(
        padding: EdgeInsets.all(14),
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2.2),
        ),
      );
    }

    final email = _emailController.text.trim();
    final formatoValido = FormValidators.email(email) == null;

    if (email.isNotEmpty && formatoValido && !_emailJaExiste && _erroEmailAsync == null) {
      return const Icon(Icons.check_circle_outline, color: Color(0xFF2E7D32));
    }

    if (_emailJaExiste) {
      return const Icon(Icons.error_outline, color: Color(0xFFB3261E));
    }

    return null;
  }

  Widget _termosDeUso() {
    return FormField<bool>(
      initialValue: _aceitouTermos,
      validator: (value) {
        if (value != true) {
          return 'Você precisa aceitar os termos para continuar.';
        }
        return null;
      },
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF8EFE6),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: field.hasError
                      ? const Color(0xFFB3261E)
                      : const Color(0xFFE1CDBA),
                ),
              ),
              child: CheckboxListTile(
                value: _aceitouTermos,
                onChanged: _enviando
                    ? null
                    : (value) {
                        setState(() {
                          _aceitouTermos = value ?? false;
                        });
                        field.didChange(value ?? false);
                      },
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: const Color(0xFF6D4C41),
                title: const Text(
                  'Aceito os termos de uso e autorizo o contato do Café Quintal.',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(
                  'Você poderá editar seus dados depois na recepção.',
                ),
              ),
            ),
            if (field.hasError)
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 8),
                child: Text(
                  field.errorText!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _botaoEnviar() {
    return SizedBox(
      height: 56,
      child: FilledButton.icon(
        onPressed: _enviando ? null : _enviarFormulario,
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF6D4C41),
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFB9A99C),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        icon: _enviando
            ? const SizedBox(
                height: 19,
                width: 19,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.4,
                ),
              )
            : const Icon(Icons.send_rounded),
        label: Text(
          _enviando ? 'Enviando cadastro...' : 'Enviar cadastro',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
