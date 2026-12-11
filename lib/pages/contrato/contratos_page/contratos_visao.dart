import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '/components/adaptativo/cabecalho.dart';
import '/flutter_flow/flutter_flow_theme.dart';

const filtrosDeContrato = <String, String>{
  'todos': 'Todos',
  'pendentes': 'Pendentes',
  'enviados': 'Enviados',
  'assinados': 'Assinados',
};

/// Um contrato como a lista o mostra.
class ItemContrato {
  const ItemContrato({
    required this.nome,
    required this.detalhe,
    required this.data,
    required this.situacao,
    required this.corSituacao,
    required this.foto,
    required this.aoAbrir,
  });

  final String nome;
  final String detalhe;
  final String data;
  final String situacao;
  final Color corSituacao;
  final String foto;
  final VoidCallback aoAbrir;
}

/// Só o desenho da lista de contratos; a consulta fica na página.
class ContratosVisao extends StatefulWidget {
  const ContratosVisao({
    super.key,
    required this.itens,
    required this.filtro,
    required this.aoFiltrar,
    required this.busca,
    this.buscaFoco,
    required this.cidade,
    required this.aoBuscar,
    required this.aoNovo,
    this.aoCarregarMais,
    this.menuLateral,
    this.barraAbas,
  });

  /// Nulo enquanto a consulta carrega.
  final List<ItemContrato>? itens;
  final String filtro;
  final ValueChanged<String> aoFiltrar;
  final TextEditingController busca;
  final FocusNode? buscaFoco;
  final TextEditingController cidade;
  final VoidCallback aoBuscar;
  final VoidCallback aoNovo;
  final VoidCallback? aoCarregarMais;
  final Widget? menuLateral;
  final Widget? barraAbas;

  @override
  State<ContratosVisao> createState() => _ContratosVisaoState();
}

class _ContratosVisaoState extends State<ContratosVisao>
    with SingleTickerProviderStateMixin {
  late bool _buscando = widget.busca.text.isNotEmpty;
  late final TabController _abas = TabController(
    length: filtrosDeContrato.length,
    initialIndex: _indice(widget.filtro),
    vsync: this,
  );

  int _indice(String filtro) {
    final posicao = filtrosDeContrato.keys.toList().indexOf(filtro);
    return posicao < 0 ? 0 : posicao;
  }

  @override
  void didUpdateWidget(ContratosVisao anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.filtro != widget.filtro) {
      _abas.index = _indice(widget.filtro);
    }
  }

  @override
  void dispose() {
    _abas.dispose();
    super.dispose();
  }

  void _alternarBusca() {
    setState(() => _buscando = !_buscando);
    if (!_buscando && widget.busca.text.isNotEmpty) {
      widget.busca.clear();
      widget.aoBuscar();
    }
  }

  void _limparCidade() {
    widget.cidade.clear();
    widget.aoBuscar();
    setState(() {});
  }

  Future<void> _filtrarCidade() async {
    final tema = FlutterFlowTheme.of(context);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: tema.secondaryBackground,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
          20.0,
          0.0,
          20.0,
          20.0 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Filtrar por cidade', style: tema.titleMedium),
              const SizedBox(height: 12.0),
              TextField(
                controller: widget.cidade,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(labelText: 'Cidade'),
                onChanged: (_) => widget.aoBuscar(),
                onSubmitted: (_) => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 12.0),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: tema.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48.0),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Aplicar'),
              ),
            ],
          ),
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: usaLayoutIos(context) ? _iphone(context) : _android(context),
    );
  }

  Widget _chipCidade(BuildContext context) {
    final tema = FlutterFlowTheme.of(context);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: InputChip(
        label: Text('Cidade: ${widget.cidade.text}'),
        labelStyle: tema.labelMedium.override(color: tema.primaryText),
        onPressed: _filtrarCidade,
        onDeleted: _limparCidade,
        deleteButtonTooltipMessage: 'Limpar cidade',
      ),
    );
  }

  Widget _semResultado(BuildContext context) {
    final tema = FlutterFlowTheme.of(context);
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Center(
        child: widget.itens == null
            ? const CircularProgressIndicator.adaptive()
            : Text(
                'Nenhum contrato encontrado.',
                style: tema.bodyMedium.override(color: tema.secondaryText),
              ),
      ),
    );
  }

  Widget _foto(BuildContext context, ItemContrato item) {
    final tema = FlutterFlowTheme.of(context);
    final partes = item.nome.trim().split(RegExp(r'\s+'));
    final iniciais = [
      if (partes.first.isNotEmpty) partes.first.characters.first,
      if (partes.length > 1) partes.last.characters.first,
    ].join().toUpperCase();
    final reserva = ColoredBox(
      color: tema.primary.withValues(alpha: 0.12),
      child: Center(
        child: Text(
          iniciais,
          style: tema.labelMedium.override(
            color: tema.secondary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
    return ClipOval(
      child: SizedBox.square(
        dimension: 42.0,
        child: item.foto.isEmpty
            ? reserva
            : CachedNetworkImage(
                imageUrl: item.foto,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) => reserva,
              ),
      ),
    );
  }

  Widget _linha(BuildContext context, ItemContrato item, {required bool ios}) {
    final tema = FlutterFlowTheme.of(context);
    final situacao = Text(
      item.situacao,
      style: tema.labelSmall.override(
        color: item.corSituacao,
        fontWeight: FontWeight.w700,
      ),
    );
    final detalhe = [
      if (item.detalhe.isNotEmpty) item.detalhe,
      if (!ios && item.data.isNotEmpty) item.data,
    ].join(' · ');

    return InkWell(
      onTap: item.aoAbrir,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: ios ? 14.0 : 16.0,
          vertical: 12.0,
        ),
        child: Row(
          children: [
            _foto(context, item),
            const SizedBox(width: 12.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.nome,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tema.titleSmall,
                  ),
                  if (detalhe.isNotEmpty)
                    Text(
                      detalhe,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          tema.bodySmall.override(color: tema.secondaryText),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8.0),
            if (ios) ...[
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  situacao,
                  if (item.data.isNotEmpty)
                    Text(
                      item.data,
                      style:
                          tema.labelSmall.override(color: tema.secondaryText),
                    ),
                ],
              ),
              const SizedBox(width: 6.0),
              Icon(
                CupertinoIcons.chevron_forward,
                size: 16.0,
                color: tema.secondaryText.withValues(alpha: 0.6),
              ),
            ] else
              situacao,
          ],
        ),
      ),
    );
  }

  Widget _carregarMais() => Center(
        child: TextButton(
          onPressed: widget.aoCarregarMais,
          child: const Text('Carregar mais'),
        ),
      );

  Widget _iphone(BuildContext context) {
    final tema = FlutterFlowTheme.of(context);
    final itens = widget.itens;

    return Scaffold(
      backgroundColor: tema.primaryBackground,
      extendBody: true,
      bottomNavigationBar: widget.barraAbas,
      body: Builder(
        builder: (context) => CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            CupertinoSliverNavigationBar(
              automaticallyImplyLeading: false,
              transitionBetweenRoutes: false,
              backgroundColor: tema.primaryBackground,
              border: null,
              largeTitle: Text(
                'Contratos',
                style: tema.headlineLarge.override(
                  color: tema.primaryText,
                  fontWeight: FontWeight.w700,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BotaoCabecalho(
                    icone: _buscando
                        ? CupertinoIcons.xmark
                        : CupertinoIcons.search,
                    rotulo: _buscando ? 'Fechar busca' : 'Buscar',
                    aoTocar: _alternarBusca,
                  ),
                  BotaoCabecalho(
                    icone: CupertinoIcons.location,
                    rotulo: 'Filtrar por cidade',
                    aoTocar: _filtrarCidade,
                  ),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16.0, 4.0, 16.0, 12.0),
              sliver: SliverList.list(
                children: [
                  if (_buscando) ...[
                    CupertinoSearchTextField(
                      controller: widget.busca,
                      focusNode: widget.buscaFoco,
                      autofocus: true,
                      placeholder: 'Nome, CPF ou número',
                      onChanged: (_) => widget.aoBuscar(),
                      onSuffixTap: () {
                        widget.busca.clear();
                        widget.aoBuscar();
                      },
                    ),
                    const SizedBox(height: 10.0),
                  ],
                  CupertinoSlidingSegmentedControl<String>(
                    groupValue: widget.filtro,
                    onValueChanged: (valor) {
                      if (valor != null) widget.aoFiltrar(valor);
                    },
                    children: {
                      for (final filtro in filtrosDeContrato.entries)
                        filtro.key: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 7.0),
                          child: Text(
                            filtro.value,
                            maxLines: 1,
                            style: tema.labelSmall.override(
                              color: tema.primaryText,
                              fontWeight: widget.filtro == filtro.key
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                    },
                  ),
                  if (widget.cidade.text.isNotEmpty) _chipCidade(context),
                ],
              ),
            ),
            if (itens == null || itens.isEmpty)
              SliverToBoxAdapter(child: _semResultado(context))
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                sliver: SliverToBoxAdapter(
                  child: Material(
                    color: tema.secondaryBackground,
                    borderRadius: BorderRadius.circular(22.0),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var i = 0; i < itens.length; i++) ...[
                          if (i > 0)
                            Divider(
                              height: 1.0,
                              indent: 68.0,
                              color: tema.alternate,
                            ),
                          _linha(context, itens[i], ios: true),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            if (widget.aoCarregarMais != null)
              SliverToBoxAdapter(child: _carregarMais()),
            SliverToBoxAdapter(
              child: SizedBox(
                height: MediaQuery.paddingOf(context).bottom + 16.0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _android(BuildContext context) {
    final tema = FlutterFlowTheme.of(context);
    final itens = widget.itens;
    final branco = tema.titleLarge.override(
      color: Colors.white,
      fontWeight: FontWeight.w500,
    );

    return Scaffold(
      backgroundColor: tema.secondaryBackground,
      drawer: widget.menuLateral == null
          ? null
          : Drawer(child: widget.menuLateral),
      appBar: AppBar(
        backgroundColor: tema.primary,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: false,
        elevation: 0.0,
        scrolledUnderElevation: 0.0,
        systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
        ),
        title: _buscando
            ? TextField(
                controller: widget.busca,
                focusNode: widget.buscaFoco,
                autofocus: true,
                textInputAction: TextInputAction.search,
                cursorColor: Colors.white,
                style: tema.bodyLarge.override(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Nome, CPF ou número',
                  hintStyle: tema.bodyLarge.override(color: Colors.white70),
                  filled: false,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
                onChanged: (_) => widget.aoBuscar(),
              )
            : Text('Contratos', style: branco),
        actions: [
          BotaoCabecalho(
            icone: _buscando ? Icons.close : Icons.search,
            rotulo: _buscando ? 'Fechar busca' : 'Buscar',
            aoTocar: _alternarBusca,
          ),
          BotaoCabecalho(
            icone: Icons.location_on_outlined,
            rotulo: 'Filtrar por cidade',
            aoTocar: _filtrarCidade,
          ),
          const SizedBox(width: 4.0),
        ],
        bottom: TabBar(
          controller: _abas,
          onTap: (i) =>
              widget.aoFiltrar(filtrosDeContrato.keys.elementAt(i)),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          indicatorWeight: 3.0,
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: Colors.transparent,
          labelPadding: EdgeInsets.zero,
          labelStyle: tema.labelMedium.override(fontWeight: FontWeight.w700),
          unselectedLabelStyle: tema.labelMedium,
          tabs: [
            for (final nome in filtrosDeContrato.values) Tab(text: nome),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.aoNovo,
        backgroundColor: tema.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Novo contrato'),
      ),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.only(
          bottom: 96.0 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          if (widget.cidade.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 0.0),
              child: _chipCidade(context),
            ),
          if (itens == null || itens.isEmpty)
            _semResultado(context)
          else
            for (final item in itens) ...[
              _linha(context, item, ios: false),
              Divider(height: 1.0, color: tema.alternate),
            ],
          if (widget.aoCarregarMais != null) _carregarMais(),
        ],
      ),
    );
  }
}
