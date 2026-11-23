import 'package:flutter/material.dart';

import 'design.dart';
import 'stock_catalog.dart';

/// The film / paper picker, as an iOS grouped list.
///
/// A sheet is its own screen: a centred title with Done on the right, a
/// segmented control for the two shelves, and inset cards for the rows. It
/// lives here rather than inside the editor so the list can be built — and
/// looked at — without the engine behind it.
class StockSheet extends StatefulWidget {
  const StockSheet({
    super.key,
    required this.stocks,
    required this.selectedId,
    required this.showFilm,
    required this.printLuts,
    required this.nameOf,
    required this.glyphOf,
  });

  final List<Stock> stocks;
  final String selectedId;
  final bool showFilm;
  final Map<String, Object?> printLuts;
  final String Function(String id) nameOf;
  final Widget Function(Stock stock, double width) glyphOf;

  static Future<String?> show(
    BuildContext context, {
    required List<Stock> stocks,
    required String selectedId,
    required bool showFilm,
    required Map<String, Object?> printLuts,
    required String Function(String id) nameOf,
    required Widget Function(Stock stock, double width) glyphOf,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Spk.sheet,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => StockSheet(
        stocks: stocks,
        selectedId: selectedId,
        showFilm: showFilm,
        printLuts: printLuts,
        nameOf: nameOf,
        glyphOf: glyphOf,
      ),
    );
  }

  @override
  State<StockSheet> createState() => _StockSheetState();
}

class _StockSheetState extends State<StockSheet> {
  late bool _showFilm = widget.showFilm;

  @override
  Widget build(BuildContext context) {
    final grouped = groupStocks(
      widget.stocks.where(
        (stock) => _showFilm ? stock.isFilm : stock.isPrintStock,
      ),
    );
    // One flat list of captions and cards, so only the rows on screen are
    // built while the captions stay in reading order.
    final items = <Object>[];
    for (final entry in grouped.entries) {
      items.add(entry.key);
      items.addAll(entry.value);
    }

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      maxChildSize: 0.94,
      builder: (context, controller) => Column(
        children: [
          _titleBar(),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Spk.inset,
              0,
              Spk.inset,
              4,
            ),
            child: _shelfSwitch(),
          ),
          Expanded(
            child: ListView.builder(
              controller: controller,
              padding: const EdgeInsets.only(bottom: 28),
              itemCount: _blockCount(items),
              itemBuilder: (context, index) => _buildBlock(items, index),
            ),
          ),
        ],
      ),
    );
  }

  /// The flat row list is turned into blocks here: a caption owns the rows
  /// that follow it, and those rows are drawn as one card. Counting blocks up
  /// front keeps the builder lazy.
  List<Widget> _blocks(List<Object> items) {
    final blocks = <Widget>[];
    var index = 0;
    while (index < items.length) {
      final item = items[index];
      if (item is StockCategory) {
        blocks.add(_caption(item));
        index++;
        final rows = <Stock>[];
        while (index < items.length && items[index] is Stock) {
          rows.add(items[index] as Stock);
          index++;
        }
        if (rows.isNotEmpty) blocks.add(_card(rows));
        continue;
      }
      index++;
    }
    return blocks;
  }

  int _blockCount(List<Object> items) => _blocks(items).length;
  Widget _buildBlock(List<Object> items, int index) => _blocks(items)[index];

  Widget _titleBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Spk.inset, 0, 8, 6),
      child: Row(
        children: [
          const SizedBox(width: 52),
          Expanded(
            child: Text(
              _showFilm ? '选择胶片' : '选择相纸',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: Spk.titleSize,
                fontWeight: FontWeight.w600,
                color: Spk.label,
                letterSpacing: -0.2,
              ),
            ),
          ),
          SizedBox(
            width: 52,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).pop(),
              child: const Center(
                child: Text(
                  '完成',
                  style: TextStyle(
                    fontSize: Spk.titleSize,
                    fontWeight: FontWeight.w600,
                    color: Spk.tint,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _shelfSwitch() {
    const labels = ['胶片', '相纸'];
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Spk.segmentedTrack,
        borderRadius: BorderRadius.circular(Spk.controlRadius),
      ),
      child: Row(
        children: [
          for (var index = 0; index < labels.length; index++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _showFilm = index == 0),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  curve: Curves.easeOut,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: (_showFilm ? 0 : 1) == index
                        ? Spk.segmentedSelected
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    labels[index],
                    style: TextStyle(
                      fontSize: Spk.footnoteSize,
                      fontWeight: (_showFilm ? 0 : 1) == index
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: (_showFilm ? 0 : 1) == index
                          ? Spk.label
                          : Spk.label.withValues(alpha: 0.66),
                      letterSpacing: -0.1,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _caption(StockCategory category) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 18, 32, 7),
      child: Text(
        category.label,
        style: const TextStyle(
          fontSize: Spk.footnoteSize,
          color: Spk.secondaryLabel,
          letterSpacing: -0.1,
        ),
      ),
    );
  }

  Widget _card(List<Stock> rows) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: Spk.inset),
      decoration: BoxDecoration(
        color: Spk.cell,
        borderRadius: BorderRadius.circular(Spk.cardRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              const Divider(
                height: 0.5,
                thickness: 0.5,
                indent: 62,
                color: Spk.separator,
              ),
            _row(rows[i]),
          ],
        ],
      ),
    );
  }

  Widget _row(Stock stock) {
    final selected = stock.id == widget.selectedId;
    final lut = widget.printLuts[stock.id];
    final paired = lut is Map
        ? widget.nameOf(lut['paired_film'] as String? ?? '')
        : null;
    // A LUT note replaces the type line: the shelf is already named, so
    // "相纸 · LUT 配 …" would say the same thing twice.
    final meta = paired == null || paired.isEmpty
        ? stock.metaLabel
        : '印片 LUT · 配 $paired';

    return InkWell(
      onTap: () => Navigator.of(context).pop(stock.id),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
        child: Row(
          children: [
            widget.glyphOf(stock, 34),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stock.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: Spk.subheadlineSize,
                      color: Spk.label,
                      letterSpacing: -0.1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: Spk.captionSize,
                      color: Spk.secondaryLabel,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 20,
              child: selected
                  ? const Icon(Icons.check_rounded, size: 18, color: Spk.tint)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
