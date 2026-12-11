import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '/flutter_flow/flutter_flow_theme.dart';

/// O iPhone tem layout próprio. Android, web e Windows seguem o Material.
bool usaLayoutIos(BuildContext context) =>
    !kIsWeb && Theme.of(context).platform == TargetPlatform.iOS;

/// Ação do cabeçalho: círculo claro no iPhone, ícone solto no Android.
/// Com [mostrarProgresso], gira até [aoTocar] terminar e ignora novos toques.
class BotaoCabecalho extends StatefulWidget {
  const BotaoCabecalho({
    super.key,
    required this.icone,
    required this.rotulo,
    required this.aoTocar,
    this.mostrarProgresso = false,
  });

  final IconData icone;
  final String rotulo;
  final FutureOr<void> Function() aoTocar;
  final bool mostrarProgresso;

  @override
  State<BotaoCabecalho> createState() => _BotaoCabecalhoState();
}

class _BotaoCabecalhoState extends State<BotaoCabecalho> {
  bool _ocupado = false;

  Future<void> _tocar() async {
    if (!widget.mostrarProgresso) {
      await widget.aoTocar();
      return;
    }
    if (_ocupado) return;
    setState(() => _ocupado = true);
    try {
      await widget.aoTocar();
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = FlutterFlowTheme.of(context);
    final ios = usaLayoutIos(context);
    final cor = ios ? tema.primary : Colors.white;
    final conteudo = _ocupado
        ? SizedBox.square(
            dimension: 18.0,
            child: CircularProgressIndicator(strokeWidth: 2.0, color: cor),
          )
        : Icon(widget.icone, size: 22.0, color: cor);

    if (!ios) {
      return IconButton(
        onPressed: _tocar,
        tooltip: widget.rotulo,
        icon: conteudo,
      );
    }
    return Semantics(
      button: true,
      label: widget.rotulo,
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        minimumSize: const Size.square(44.0),
        onPressed: _tocar,
        child: Container(
          width: 38.0,
          height: 38.0,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tema.secondaryBackground,
            shape: BoxShape.circle,
            border: Border.all(color: tema.alternate),
          ),
          child: conteudo,
        ),
      ),
    );
  }
}

/// Cabeçalho das telas: título centralizado sobre o fundo no iPhone,
/// barra azul com título à esquerda no Android.
PreferredSizeWidget cabecalho(
  BuildContext context, {
  required String titulo,
  VoidCallback? aoVoltar,
  VoidCallback? aoTocarTitulo,
  List<Widget> acoes = const [],
}) {
  final tema = FlutterFlowTheme.of(context);
  final ios = usaLayoutIos(context);
  final cor = ios ? tema.primaryText : Colors.white;

  final texto = Text(
    titulo,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: ios
        ? tema.titleMedium.override(color: cor, fontWeight: FontWeight.w700)
        : tema.titleLarge.override(color: cor, fontWeight: FontWeight.w500),
  );

  return AppBar(
    automaticallyImplyLeading: !ios && aoVoltar == null,
    backgroundColor: ios ? tema.primaryBackground : tema.primary,
    foregroundColor: cor,
    iconTheme: IconThemeData(color: cor),
    surfaceTintColor: Colors.transparent,
    elevation: 0.0,
    scrolledUnderElevation: 0.0,
    centerTitle: ios,
    systemOverlayStyle: ios
        ? SystemUiOverlayStyle.dark
        : SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.transparent,
          ),
    leadingWidth: ios ? 60.0 : null,
    leading: aoVoltar == null
        ? null
        : Center(
            child: BotaoCabecalho(
              icone: ios ? CupertinoIcons.chevron_back : Icons.arrow_back,
              rotulo: 'Voltar',
              aoTocar: aoVoltar,
            ),
          ),
    title: aoTocarTitulo == null
        ? texto
        : GestureDetector(onTap: aoTocarTitulo, child: texto),
    actions: [...acoes, const SizedBox(width: 8.0)],
  );
}
