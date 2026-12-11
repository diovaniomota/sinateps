import 'package:flutter/material.dart';

import '/auth/firebase_auth/auth_util.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'barra_abas_ios.dart';

/// Troca de aba sem animação, como nas abas do sistema.
void abrirAba(BuildContext context, AbaPrincipal aba) {
  context.goNamed(
    switch (aba) {
      AbaPrincipal.contratos => ContratosPageWidget.routeName,
      AbaPrincipal.usuarios => UsuariosPageWidget.routeName,
      AbaPrincipal.perfil => PerfilPageWidget.routeName,
    },
    extra: <String, dynamic>{
      kTransitionInfoKey: const TransitionInfo(
        hasTransition: true,
        duration: Duration.zero,
      ),
    },
  );
}

/// Barra de abas ligada ao usuário logado.
Widget barraAbasDoUsuario(
  BuildContext context,
  AbaPrincipal atual, {
  VoidCallback? aoNovo,
  String rotuloNovo = 'Novo contrato',
}) {
  return AuthUserStreamWidget(
    builder: (context) => BarraAbasIos(
      atual: atual,
      admin: valueOrDefault<bool>(currentUserDocument?.isAdmin, false),
      aoSelecionar: (aba) => abrirAba(context, aba),
      aoNovo: aoNovo,
      rotuloNovo: rotuloNovo,
    ),
  );
}
