import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/adaptativo/barra_abas_ios.dart';
import '/components/adaptativo/cabecalho.dart';
import '/components/adaptativo/navegacao.dart';
import '/components/drawer/drawer_widget.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'usuarios_page_model.dart';
export 'usuarios_page_model.dart';

class UsuariosPageWidget extends StatefulWidget {
  const UsuariosPageWidget({super.key});

  static String routeName = 'UsuariosPage';
  static String routePath = '/usuariosPage';

  @override
  State<UsuariosPageWidget> createState() => _UsuariosPageWidgetState();
}

class _UsuariosPageWidgetState extends State<UsuariosPageWidget> {
  late UsuariosPageModel _model;

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => UsuariosPageModel());
    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  void _novoUsuario() =>
      context.pushNamed(GerenciarUsuarioPageWidget.routeName);

  Widget _linha(BuildContext context, UserRecord usuario, bool ios) {
    final theme = FlutterFlowTheme.of(context);
    final nome = usuario.displayName.isEmpty ? usuario.email : usuario.displayName;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16.0),
      leading: CircleAvatar(
        backgroundColor: theme.primary.withValues(alpha: 0.12),
        child: Text(
          nome.isEmpty ? '?' : nome.characters.first.toUpperCase(),
          style: theme.titleSmall.override(color: theme.secondary),
        ),
      ),
      title: Text(
        nome,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.titleSmall,
      ),
      subtitle: Text(
        [
          usuario.email,
          if (usuario.createdTime != null)
            dateTimeFormat(
              'd/M/y',
              usuario.createdTime!,
              locale: FFLocalizations.of(context).languageCode,
            ),
        ].join(' · '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: theme.bodySmall.override(color: theme.secondaryText),
      ),
      trailing: ios
          ? Icon(
              CupertinoIcons.chevron_forward,
              size: 16.0,
              color: theme.secondaryText,
            )
          : null,
      onTap: () => context.pushNamed(
        GerenciarUsuarioPageWidget.routeName,
        queryParameters: {
          'usuario': serializeParam(
            usuario,
            ParamType.Document,
          ),
        }.withoutNulls,
        extra: <String, dynamic>{
          'usuario': usuario,
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);
    final ios = usaLayoutIos(context);

    return Scaffold(
      backgroundColor:
          ios ? theme.primaryBackground : theme.secondaryBackground,
      extendBody: ios,
      drawer: ios
          ? null
          : Drawer(
              child: wrapWithModel(
                model: _model.drawerModel,
                updateCallback: () => safeSetState(() {}),
                child: const DrawerWidget(atual: 'usuarios'),
              ),
            ),
      appBar: cabecalho(context, titulo: 'Usuários'),
      floatingActionButton: ios
          ? null
          : FloatingActionButton.extended(
              onPressed: _novoUsuario,
              backgroundColor: theme.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Novo usuário'),
            ),
      bottomNavigationBar: ios
          ? barraAbasDoUsuario(
              context,
              AbaPrincipal.usuarios,
              aoNovo: _novoUsuario,
              rotuloNovo: 'Novo usuário',
            )
          : null,
      body: StreamBuilder<List<UserRecord>>(
        stream: queryUserRecord(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }
          final usuarios =
              snapshot.data!.where((u) => u.uid != currentUserUid).toList();
          final margem = MediaQuery.paddingOf(context).bottom;

          if (!ios) {
            return ListView.separated(
              padding: EdgeInsets.only(bottom: 96.0 + margem),
              itemCount: usuarios.length,
              separatorBuilder: (_, __) =>
                  Divider(height: 1.0, color: theme.alternate),
              itemBuilder: (context, i) => _linha(context, usuarios[i], false),
            );
          }
          return ListView(
            padding: EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 16.0 + margem),
            children: [
              if (usuarios.isNotEmpty)
                Material(
                  color: theme.secondaryBackground,
                  borderRadius: BorderRadius.circular(22.0),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (var i = 0; i < usuarios.length; i++) ...[
                        if (i > 0)
                          Divider(
                            height: 1.0,
                            indent: 72.0,
                            color: theme.alternate,
                          ),
                        _linha(context, usuarios[i], true),
                      ],
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
