# Café Quintal - Formulário de Cadastro

Projeto Flutter desenvolvido para a atividade prática de formulário completo.

O app simula o cadastro de associados do **Café Quintal**, usando um tema visual próprio, com cores terrosas, layout em cartões e uma aparência diferente do padrão do Flutter.

## Funcionalidades

- Formulário com `Form` e `GlobalKey<FormState>`.
- Campos usando `TextFormField`.
- Validação geral com `_formKey.currentState!.validate()`.
- 8 campos obrigatórios:
  - Nome completo;
  - E-mail;
  - CPF;
  - Telefone;
  - Data de nascimento;
  - Senha;
  - Confirmar senha;
  - Aceite dos termos de uso.
- Validações customizadas.
- Navegação entre campos com `FocusNode`, `TextInputAction.next` e `requestFocus()`.
- Uso correto de `dispose()` nos controllers e FocusNodes.
- SnackBar verde para sucesso.
- SnackBar vermelho para erro.
- Loading no botão durante o envio.
- Botão desabilitado enquanto o formulário está sendo enviado.
- Simulação de envio com `Future.delayed`.

## Bônus implementados

- Validação assíncrona de e-mail já cadastrado.
- Indicador de carregamento no campo de e-mail durante a verificação.
- Máscaras automáticas para CPF, telefone e data de nascimento.
- Dialog de confirmação com resumo dos dados cadastrados.

## E-mails já cadastrados para teste

Use estes e-mails para testar a validação assíncrona:

```txt
ana@quintal.com
teste@senac.com
cafe@demo.com