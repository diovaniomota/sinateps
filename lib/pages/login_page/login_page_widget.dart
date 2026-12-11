import '/auth/firebase_auth/auth_util.dart';
import '/components/adaptativo/cabecalho.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'login_page_model.dart';
export 'login_page_model.dart';

class LoginPageWidget extends StatefulWidget {
  const LoginPageWidget({super.key});

  static String routeName = 'LoginPage';
  static String routePath = '/loginPage';

  @override
  State<LoginPageWidget> createState() => _LoginPageWidgetState();
}

class _LoginPageWidgetState extends State<LoginPageWidget> {
  late LoginPageModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => LoginPageModel());

    _model.emailTextController ??= TextEditingController();
    _model.emailFocusNode ??= FocusNode();

    _model.passwordTextController ??= TextEditingController();
    _model.passwordFocusNode ??= FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  /// iPhone: campos agrupados num cartão. Android: campo contornado.
  InputDecoration _inputDecoration(
    BuildContext context,
    String label, {
    required bool ios,
  }) {
    final theme = FlutterFlowTheme.of(context);
    if (ios) {
      return InputDecoration(
        hintText: label,
        hintStyle: theme.bodyLarge.override(color: theme.secondaryText),
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18.0, vertical: 16.0),
      );
    }
    OutlineInputBorder borda(Color cor, double largura) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(4.0),
          borderSide: BorderSide(color: cor, width: largura),
        );
    return InputDecoration(
      labelText: label,
      labelStyle: theme.bodyLarge.override(color: theme.secondaryText),
      filled: false,
      enabledBorder: borda(theme.secondaryText, 1.0),
      focusedBorder: borda(theme.primary, 2.0),
      errorBorder: borda(theme.error, 1.0),
      focusedErrorBorder: borda(theme.error, 2.0),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16.0, vertical: 18.0),
    );
  }

  Future<void> _entrar() async {
    if (_model.formKey.currentState == null ||
        !_model.formKey.currentState!.validate()) {
      return;
    }
    GoRouter.of(context).prepareAuthEvent();

    final user = await authManager.signInWithEmail(
      context,
      _model.emailTextController.text,
      _model.passwordTextController.text,
    );
    if (user == null) {
      return;
    }

    context.goNamedAuth(
      ContratosPageWidget.routeName,
      context.mounted,
    );
  }

  Widget _campoEmail(BuildContext context, {required bool ios}) =>
      TextFormField(
        controller: _model.emailTextController,
        focusNode: _model.emailFocusNode,
        autofocus: true,
        autofillHints: const [AutofillHints.email],
        textInputAction: TextInputAction.next,
        keyboardType: TextInputType.emailAddress,
        decoration: _inputDecoration(context, 'E-mail', ios: ios),
        style: FlutterFlowTheme.of(context).bodyLarge,
        validator: _model.emailTextControllerValidator.asValidator(context),
      );

  Widget _campoSenha(BuildContext context, {required bool ios}) {
    final theme = FlutterFlowTheme.of(context);
    return TextFormField(
      controller: _model.passwordTextController,
      focusNode: _model.passwordFocusNode,
      autofillHints: const [AutofillHints.password],
      textInputAction: TextInputAction.done,
      obscureText: !_model.passwordVisibility,
      onFieldSubmitted: (_) => _entrar(),
      decoration: _inputDecoration(context, 'Senha', ios: ios).copyWith(
        suffixIcon: IconButton(
          onPressed: () => safeSetState(
            () => _model.passwordVisibility = !_model.passwordVisibility,
          ),
          tooltip: _model.passwordVisibility ? 'Ocultar senha' : 'Mostrar senha',
          icon: Icon(
            _model.passwordVisibility
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            color: theme.secondaryText,
            size: 20.0,
          ),
        ),
      ),
      style: theme.bodyLarge,
      validator: _model.passwordTextControllerValidator.asValidator(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);
    final ios = usaLayoutIos(context);

    final campos = ios
        ? Material(
            color: theme.secondaryBackground,
            borderRadius: BorderRadius.circular(22.0),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _campoEmail(context, ios: true),
                Divider(height: 1.0, indent: 18.0, color: theme.alternate),
                _campoSenha(context, ios: true),
              ],
            ),
          )
        : Column(
            children: [
              _campoEmail(context, ios: false),
              const SizedBox(height: 16.0),
              _campoSenha(context, ios: false),
            ],
          );

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor:
            ios ? theme.primaryBackground : theme.secondaryBackground,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24.0, vertical: 28.0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Image.asset(
                      'assets/images/sinatep_logo_color.png',
                      height: 58.0,
                      fit: BoxFit.contain,
                      alignment:
                          ios ? Alignment.center : Alignment.centerLeft,
                    ),
                    const SizedBox(height: 36.0),
                    Text(
                      'Entrar',
                      textAlign: ios ? TextAlign.center : TextAlign.start,
                      style: ios
                          ? theme.headlineLarge
                              .override(fontWeight: FontWeight.w700)
                          : theme.headlineMedium
                              .override(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      'Use o e-mail cadastrado da equipe.',
                      textAlign: ios ? TextAlign.center : TextAlign.start,
                      style: theme.bodyMedium
                          .override(color: theme.secondaryText),
                    ),
                    const SizedBox(height: 24.0),
                    Form(
                      key: _model.formKey,
                      autovalidateMode: AutovalidateMode.disabled,
                      child: campos,
                    ),
                    const SizedBox(height: 20.0),
                    SizedBox(
                      height: ios ? 52.0 : 48.0,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: theme.primary,
                          foregroundColor: Colors.white,
                          shape: ios
                              ? RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16.0),
                                )
                              : const StadiumBorder(),
                        ),
                        onPressed: _entrar,
                        child: Text(
                          'Entrar',
                          style: theme.titleSmall.override(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Align(
                      alignment:
                          ios ? Alignment.center : Alignment.centerRight,
                      child: TextButton(
                        onPressed: () async {
                          context.pushNamed(EsqueceuSenhaPageWidget.routeName);
                        },
                        child: Text(
                          'Esqueci a senha',
                          style: theme.bodyMedium
                              .override(color: theme.secondary),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      'Versão 1.2.12',
                      textAlign: TextAlign.center,
                      style: theme.labelSmall
                          .override(color: theme.secondaryText),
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
