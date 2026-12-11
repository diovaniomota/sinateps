import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '/flutter_flow/flutter_flow_theme.dart';

enum AbaPrincipal { contratos, usuarios, perfil }

/// Barra de abas flutuante do iPhone, com o botão de criar ao lado.
class BarraAbasIos extends StatelessWidget {
  const BarraAbasIos({
    super.key,
    required this.atual,
    required this.admin,
    required this.aoSelecionar,
    this.aoNovo,
    this.rotuloNovo = 'Novo contrato',
  });

  final AbaPrincipal atual;
  final bool admin;
  final ValueChanged<AbaPrincipal> aoSelecionar;
  final VoidCallback? aoNovo;
  final String rotuloNovo;

  @override
  Widget build(BuildContext context) {
    final tema = FlutterFlowTheme.of(context);

    Widget aba(
      AbaPrincipal destino,
      IconData icone,
      IconData iconeAtivo,
      String nome,
    ) {
      final ativa = destino == atual;
      final cor = ativa ? tema.primary : tema.secondaryText;
      return Expanded(
        child: Semantics(
          button: true,
          selected: ativa,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: ativa ? null : () => aoSelecionar(destino),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 6.0),
              decoration: BoxDecoration(
                color: ativa
                    ? tema.primary.withValues(alpha: 0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(26.0),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(ativa ? iconeAtivo : icone, size: 22.0, color: cor),
                  const SizedBox(height: 2.0),
                  Text(
                    nome,
                    maxLines: 1,
                    textScaler: MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.3),
                    style: tema.labelSmall.override(
                      color: cor,
                      fontWeight: ativa ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 12.0),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 0.0),
        child: Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32.0),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 22.0, sigmaY: 22.0),
                  child: Container(
                    padding: const EdgeInsets.all(5.0),
                    decoration: BoxDecoration(
                      color: tema.secondaryBackground.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(32.0),
                      border: Border.all(color: tema.alternate),
                    ),
                    child: Row(
                      children: [
                        aba(
                          AbaPrincipal.contratos,
                          CupertinoIcons.doc_text,
                          CupertinoIcons.doc_text_fill,
                          'Contratos',
                        ),
                        if (admin)
                          aba(
                            AbaPrincipal.usuarios,
                            CupertinoIcons.person_2,
                            CupertinoIcons.person_2_fill,
                            'Usuários',
                          ),
                        aba(
                          AbaPrincipal.perfil,
                          CupertinoIcons.person_crop_circle,
                          CupertinoIcons.person_crop_circle_fill,
                          'Perfil',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (aoNovo != null) ...[
              const SizedBox(width: 10.0),
              Semantics(
                button: true,
                label: rotuloNovo,
                child: CupertinoButton(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size.square(58.0),
                  onPressed: aoNovo,
                  child: Container(
                    width: 58.0,
                    height: 58.0,
                    decoration: BoxDecoration(
                      color: tema.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      CupertinoIcons.add,
                      color: Colors.white,
                      size: 28.0,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
