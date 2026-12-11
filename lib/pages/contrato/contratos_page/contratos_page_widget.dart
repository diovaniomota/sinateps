import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/adaptativo/barra_abas_ios.dart';
import '/components/adaptativo/navegacao.dart';
import '/components/drawer/drawer_widget.dart';
import '/custom_code/contrato_consulta.dart';
import '/custom_code/contrato_validacao.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'contratos_page_model.dart';
import 'contratos_visao.dart';
export 'contratos_page_model.dart';

class ContratosPageWidget extends StatefulWidget {
  const ContratosPageWidget({super.key, this.filtroInicial = 'todos'});

  final String filtroInicial;

  static String routeName = 'ContratosPage';
  static String routePath = '/contratosPage';

  @override
  State<ContratosPageWidget> createState() => _ContratosPageWidgetState();
}

class _ContratosPageWidgetState extends State<ContratosPageWidget> {
  late ContratosPageModel _model;

  final _cidadeController = TextEditingController();

  String _filtro = 'todos';
  int _limite = 40;

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ContratosPageModel());
    _filtro = widget.filtroInicial;

    _model.pesquisarPorCidadeTextController ??= TextEditingController();
    _model.pesquisarPorCidadeFocusNode ??= FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void didUpdateWidget(ContratosPageWidget anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.filtroInicial != widget.filtroInicial) {
      _filtro = widget.filtroInicial;
      _limite = 40;
    }
  }

  @override
  void dispose() {
    _cidadeController.dispose();
    _model.dispose();

    super.dispose();
  }

  void _atualizarBusca() {
    EasyDebounce.debounce(
      'busca-contratos',
      const Duration(milliseconds: 350),
      () {
        if (mounted) safeSetState(() => _limite = 40);
      },
    );
  }

  Query _consulta(Query contratoRecord) {
    final consulta = montarConsulta(
      admin: currentUserDocument?.isAdmin == true,
      filtro: _filtro,
      termo: _model.pesquisarPorCidadeTextController?.text ?? '',
      cidade: _cidadeController.text,
    );
    var query = contratoRecord;
    if (consulta.restringeCriador) {
      query = query.where('criador', isEqualTo: currentUserReference);
    }
    for (final igualdade in consulta.igualdades) {
      query = query.where(igualdade.campo, isEqualTo: igualdade.valor);
    }
    final prefixo = consulta.prefixo;
    if (consulta.prefixoCampo != null && prefixo != null && prefixo.isNotEmpty) {
      query = query
          .where(consulta.prefixoCampo!, isGreaterThanOrEqualTo: prefixo)
          .where(consulta.prefixoCampo!, isLessThanOrEqualTo: '$prefixo\uf8ff');
    }
    if (consulta.ordenar) {
      query = query.orderBy(consulta.ordenarPor, descending: consulta.descendente);
    }
    return query;
  }

  bool _mostrar(ContratoRecord contrato) {
    final consulta = montarConsulta(
      admin: currentUserDocument?.isAdmin == true,
      filtro: _filtro,
      termo: _model.pesquisarPorCidadeTextController?.text ?? '',
      cidade: _cidadeController.text,
    );
    return passaFiltroLocal(
      filtro: consulta.filtroLocal,
      assinado: contrato.contratoAssinado,
      enviado: contrato.autentiqueId.isNotEmpty ||
          contrato.autentiqueStatus == 'enviado',
      cidadeContrato: contrato.cidade,
      cidadeBusca: _cidadeController.text,
      filtrarCidadeLocal: consulta.filtrarCidadeLocal,
    );
  }

  void _novoContrato() =>
      context.pushNamed(RegistrarContratoPageWidget.routeName);

  ItemContrato _item(ContratoRecord contrato) {
    final theme = FlutterFlowTheme.of(context);
    final enviado = contrato.autentiqueId.isNotEmpty ||
        contrato.autentiqueStatus == 'enviado';

    return ItemContrato(
      nome: contrato.contratante,
      detalhe: [
        if (contrato.numeroDoc > 0) 'Nº ${contrato.numeroDoc}',
        if (contrato.cidade.isNotEmpty) contrato.cidade,
        if (contrato.documento.isNotEmpty) contrato.documento,
      ].join(' · '),
      data: contrato.criadoEm == null
          ? ''
          : dateTimeFormat(
              'd/M/y',
              contrato.criadoEm!,
              locale: FFLocalizations.of(context).languageCode,
            ),
      situacao: seloSituacao(
        assinado: contrato.contratoAssinado,
        testemunha: contrato.contratoTestemunha,
        enviado: enviado,
        temPdf: contrato.pdf.isNotEmpty || contrato.signedUrl.isNotEmpty,
      ),
      corSituacao: contrato.contratoAssinado
          ? theme.success
          : contrato.autentiqueStatus == 'enviado'
              ? theme.primary
              : theme.warning,
      foto: contrato.fotoCliente,
      aoAbrir: () => context.pushNamed(
        VerContratoPageWidget.routeName,
        queryParameters: {
          'contrato': serializeParam(
            contrato,
            ParamType.Document,
          ),
          'contratoAssinado': serializeParam(
            contrato.contratoAssinado,
            ParamType.bool,
          ),
          'contratoTestemunha': serializeParam(
            contrato.contratoTestemunha,
            ParamType.bool,
          ),
          'nomeTxt': serializeParam(
            contrato.contratante,
            ParamType.String,
          ),
        }.withoutNulls,
        extra: <String, dynamic>{
          'contrato': contrato,
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthUserStreamWidget(
      builder: (context) => StreamBuilder<List<ContratoRecord>>(
        stream: queryContratoRecord(
          queryBuilder: _consulta,
          limit: _limite,
        ),
        builder: (context, snapshot) {
          final contratos = snapshot.data;

          return ContratosVisao(
            itens: contratos?.where(_mostrar).map(_item).toList(),
            filtro: _filtro,
            aoFiltrar: (filtro) => safeSetState(() {
              _filtro = filtro;
              _limite = 40;
            }),
            busca: _model.pesquisarPorCidadeTextController!,
            buscaFoco: _model.pesquisarPorCidadeFocusNode,
            cidade: _cidadeController,
            aoBuscar: _atualizarBusca,
            aoNovo: _novoContrato,
            aoCarregarMais: (contratos?.length ?? 0) >= _limite
                ? () => safeSetState(() => _limite += 40)
                : null,
            menuLateral: wrapWithModel(
              model: _model.drawerModel,
              updateCallback: () => safeSetState(() {}),
              child: DrawerWidget(
                atual: _filtro == 'assinados' ? 'assinados' : 'contratos',
              ),
            ),
            barraAbas: barraAbasDoUsuario(
              context,
              AbaPrincipal.contratos,
              aoNovo: _novoContrato,
            ),
          );
        },
      ),
    );
  }
}
