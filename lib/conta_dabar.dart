/// Login único do Dabar: ao entrar no app pela primeira vez ele
/// cria a conta (ou entra na que já tem) e a sessão fica salva
/// neste celular, com renovação automática. Depois disso o app
/// abre direto e a ficha nunca pede login de novo.
library;

import 'package:material_ui/material_ui.dart';

import 'ficha_ia.dart';
import 'theme.dart';

class ContaDabarScreen extends StatefulWidget {
  const ContaDabarScreen({super.key, required this.aoEntrar, this.cliente});

  final VoidCallback aoEntrar;

  /// Só para teste e print.
  final ClienteIaFicha? cliente;

  @override
  State<ContaDabarScreen> createState() => _ContaDabarScreenState();
}

class _ContaDabarScreenState extends State<ContaDabarScreen> {
  final _email = TextEditingController();
  final _senha = TextEditingController();
  bool _criar = true;
  bool _ocupado = false;
  bool _mostrarSenha = false;
  String _erro = '';

  ClienteIaFicha get _cliente => widget.cliente ?? ClienteIaFicha();

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (_ocupado) return;
    setState(() {
      _ocupado = true;
      _erro = '';
    });
    try {
      if (_criar) {
        await _cliente.criarConta(_email.text, _senha.text);
      } else {
        await _cliente.entrar(_email.text, _senha.text);
      }
      if (mounted) widget.aoEntrar();
    } on FormatException catch (e) {
      if (mounted) {
        setState(() {
          _ocupado = false;
          _erro = e.message;
          // Conta criada aguardando confirmação: volta para entrar.
          if (e.message.contains('Confirma')) _criar = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Vidro(
                cor: Color.lerp(
                  ShemaColors.superficieLimpa,
                  ShemaColors.dourado,
                  0.07,
                )!,
                raio: BorderRadius.circular(30),
                alphaTopo: 0.98,
                alphaBase: 0.94,
                elevacao: 1.5,
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 66,
                        height: 66,
                        decoration: decoracaoVidro(
                          cor: ShemaColors.dourado,
                          raio: BorderRadius.circular(999),
                          alphaTopo: .97,
                          alphaBase: .88,
                          elevacao: .8,
                        ),
                        child: const Icon(
                          Icons.auto_awesome,
                          size: 33,
                          color: ShemaColors.tinta,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      _criar ? 'Criar tua conta' : 'Entrar no Dabar',
                      textAlign: TextAlign.center,
                      style: estiloTitulo(28),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Uma vez só: o login fica salvo neste celular '
                      'e o Dabar abre direto das próximas vezes.',
                      textAlign: TextAlign.justify,
                      style: TextStyle(
                        fontSize: 15.5,
                        height: 1.45,
                        color: ShemaColors.areia,
                      ),
                    ),
                    const SizedBox(height: 24),
                    CampoDabar(
                      rotulo: 'E-mail',
                      controller: _email,
                      dica: 'seu e-mail',
                      icone: Icons.mail_outline,
                      teclado: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                    ),
                    const SizedBox(height: 16),
                    CampoDabar(
                      rotulo: 'Senha',
                      controller: _senha,
                      dica: _criar ? 'inventa uma senha' : 'tua senha',
                      icone: Icons.lock_outline,
                      obscuro: !_mostrarSenha,
                      autofillHints: const [AutofillHints.password],
                      aoEnviar: (_) => _enviar(),
                      acaoFinal: IconButton(
                        tooltip: _mostrarSenha ? 'Esconder senha' : 'Ver senha',
                        onPressed: () =>
                            setState(() => _mostrarSenha = !_mostrarSenha),
                        icon: Icon(
                          _mostrarSenha
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: ShemaColors.areia,
                        ),
                      ),
                    ),
                    if (_erro.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          color: ShemaColors.tijolo.withValues(alpha: .16),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          _erro,
                          textAlign: TextAlign.justify,
                          style: const TextStyle(
                            fontSize: 14.5,
                            height: 1.4,
                            fontWeight: FontWeight.w700,
                            color: ShemaColors.marfim,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    BotaoPrincipal(
                      texto: _ocupado
                          ? 'Entrando…'
                          : (_criar ? 'Criar conta e entrar' : 'Entrar'),
                      icone: _criar ? Icons.person_add_alt_1 : Icons.login,
                      altura: 58,
                      cor: ShemaColors.dourado,
                      onPressed: _ocupado ? null : _enviar,
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: BotaoModalTexto(
                        texto: _criar
                            ? 'Já tenho conta'
                            : 'Ainda não tenho conta',
                        onPressed: _ocupado
                            ? null
                            : () => setState(() {
                                _criar = !_criar;
                                _erro = '';
                              }),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
