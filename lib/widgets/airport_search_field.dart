import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/airport.dart';
import '../models/app_settings.dart';
import '../data/airports.dart';

class AirportSearchField extends StatefulWidget {
  final String label;
  final Airport? selected;
  final Color accentColor;
  final void Function(Airport) onSelected;

  const AirportSearchField({
    super.key,
    required this.label,
    required this.onSelected,
    required this.accentColor,
    this.selected,
  });

  @override
  State<AirportSearchField> createState() => _AirportSearchFieldState();
}

class _AirportSearchFieldState extends State<AirportSearchField> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  List<Airport> _results = [];
  bool _showDropdown = false;

  @override
  void initState() {
    super.initState();
    if (widget.selected != null) {
      _controller.text = '${widget.selected!.code} — ${widget.selected!.city}';
    }
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) {
        Future.delayed(const Duration(milliseconds: 150), () {
          if (mounted) setState(() => _showDropdown = false);
        });
      }
    });
  }

  @override
  void didUpdateWidget(AirportSearchField old) {
    super.didUpdateWidget(old);
    if (widget.selected != old.selected) {
      if (widget.selected != null) {
        _controller.text = '${widget.selected!.code} — ${widget.selected!.city}';
      } else {
        _controller.clear();
      }
    }
  }

  void _onChanged(String query) {
    final q = query.toLowerCase().trim();
    if (q.isEmpty) {
      setState(() { _results = []; _showDropdown = false; });
      return;
    }
    final matches = kAirports.where((a) =>
      a.code.toLowerCase().contains(q) ||
      a.city.toLowerCase().contains(q) ||
      a.name.toLowerCase().contains(q) ||
      a.country.toLowerCase().contains(q)
    ).take(8).toList();
    setState(() { _results = matches; _showDropdown = matches.isNotEmpty; });
  }

  void _select(Airport ap) {
    _controller.text = '${ap.code} — ${ap.city}';
    setState(() => _showDropdown = false);
    _focusNode.unfocus();
    widget.onSelected(ap);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final isDark = settings.mapTheme != MapTheme.light;
    final textColor = settings.textColor;
    final borderColor = isDark ? const Color(0xFF1A2D4A) : const Color(0xFFCCDDEE);
    final fillColor = isDark ? const Color(0xFF0D1E35) : const Color(0xFFF0F5FA);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label,
          style: TextStyle(fontSize: 10, color: textColor.withOpacity(0.4),
            letterSpacing: 1.5)),
        const SizedBox(height: 5),
        TextField(
          controller: _controller,
          focusNode: _focusNode,
          onChanged: _onChanged,
          style: TextStyle(color: textColor, fontSize: 13),
          decoration: InputDecoration(
            hintText: 'Search city or IATA…',
            hintStyle: TextStyle(color: textColor.withOpacity(0.3), fontSize: 13),
            filled: true,
            fillColor: fillColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: widget.accentColor, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            prefixIcon: Icon(Icons.search, color: widget.accentColor, size: 17),
            suffixIcon: widget.selected != null
              ? Icon(Icons.check_circle, color: widget.accentColor, size: 17)
              : null,
          ),
        ),
        if (_showDropdown)
          Container(
            margin: const EdgeInsets.only(top: 2),
            constraints: const BoxConstraints(maxHeight: 180),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0B1A2E) : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderColor),
              boxShadow: [BoxShadow(color: Colors.black38, blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              itemCount: _results.length,
              separatorBuilder: (_, _) => Divider(height: 1, color: borderColor),
              itemBuilder: (_, i) {
                final ap = _results[i];
                return InkWell(
                  onTap: () => _select(ap),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    child: Row(
                      children: [
                        Text(ap.code,
                          style: TextStyle(color: widget.accentColor, fontSize: 13,
                            fontFamily: 'monospace', fontWeight: FontWeight.bold)),
                        const SizedBox(width: 10),
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(ap.city, style: TextStyle(color: textColor, fontSize: 12)),
                            Text(ap.country, style: TextStyle(color: textColor.withOpacity(0.4), fontSize: 10)),
                          ],
                        )),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }
}
