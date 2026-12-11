import '/auth/firebase_auth/auth_util.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'drawer_model.dart';
export 'drawer_model.dart';

/// Menu lateral do Android (e da web). O iPhone usa a barra de abas.
class DrawerWidget extends StatefulWidget {
  const DrawerWidget({super.key, this.atual = ''});

  /// 'contratos', 'assinados', 'usuarios' ou 'perfil'.
  final String atual;

  @override
  State<DrawerWidget> createState() => _DrawerWidgetState();
}

class _DrawerWidgetState extends State<DrawerWidget> {
  late DrawerModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => DrawerModel());
  }

  @override
  void dispose() {
    _model.maybeDispose();
    super.dispose();
  }

  Future<void> _abrir(String route, {Map<String, String>? queryParameters}) async {
    if (Navigator.of(context).canPop()) {
      context.pop();
    }
    context.goNamed(route, queryParameters: queryParameters ?? const {});
  }

  Widget _item({
    required IconData icon,
    required String title,
    required Future<void> Function() onTap,
    String destino = '',
    Color? color,
  }) {
    final theme = FlutterFlowTheme.of(context);
    final selecionado = destino.isNotEmpty && destino == widget.atual;
    final tinta = color ?? (selecionado ? theme.secondary : theme.primaryText);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 2.0),
      child: ListTile(
        leading: Icon(icon, color: color ?? tinta, size: 24.0),
        title: Text(
          title,
          style: theme.titleSmall.override(
            color: tinta,
            fontWeight: selecionado ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        selected: selecionado,
        selectedTileColor: theme.primary.withValues(alpha: 0.14),
        shape: const StadiumBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16.0),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);
    final displayName = valueOrDefault<String>(currentUserDisplayName, 'Usuário');
    final email = currentUserEmail;

    return Material(
      color: theme.secondaryBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: theme.primary,
            padding: EdgeInsets.fromLTRB(
              20.0,
              MediaQuery.paddingOf(context).top + 20.0,
              20.0,
              18.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 26.0,
                  backgroundColor: Colors.white,
                  child: Text(
                    displayName.characters.first.toUpperCase(),
                    style: theme.titleLarge.override(color: theme.secondary),
                  ),
                ),
                const SizedBox(height: 12.0),
                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.titleMedium.override(color: Colors.white),
                ),
                if (email.isNotEmpty)
                  Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.bodySmall.override(color: Colors.white70),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              children: [
                _item(
                  icon: Icons.description_outlined,
                  title: 'Contratos',
                  destino: 'contratos',
                  onTap: () => _abrir(ContratosPageWidget.routeName),
                ),
                _item(
                  icon: Icons.draw_outlined,
                  title: 'Assinados',
                  destino: 'assinados',
                  onTap: () => _abrir(
                    ContratosPageWidget.routeName,
                    queryParameters: const {'filtro': 'assinados'},
                  ),
                ),
                if (valueOrDefault<bool>(currentUserDocument?.isAdmin, false))
                  AuthUserStreamWidget(
                    builder: (context) => _item(
                      icon: Icons.people_outline,
                      title: 'Usuários',
                      destino: 'usuarios',
                      onTap: () => _abrir(UsuariosPageWidget.routeName),
                    ),
                  ),
                _item(
                  icon: Icons.account_circle_outlined,
                  title: 'Perfil',
                  destino: 'perfil',
                  onTap: () => _abrir(PerfilPageWidget.routeName),
                ),
              ],
            ),
          ),
          const Divider(height: 1.0),
          SafeArea(
            top: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _item(
                  icon: Icons.logout,
                  title: 'Sair',
                  color: theme.error,
                  onTap: () async {
                    GoRouter.of(context).prepareAuthEvent();
                    await authManager.signOut();
                    GoRouter.of(context).clearRedirectLocation();
                    context.goNamedAuth(
                      LoginPageWidget.routeName,
                      context.mounted,
                    );
                  },
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28.0, 0.0, 16.0, 12.0),
                  child: Text(
                    'Versão 1.2.12',
                    style:
                        theme.labelSmall.override(color: theme.secondaryText),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
