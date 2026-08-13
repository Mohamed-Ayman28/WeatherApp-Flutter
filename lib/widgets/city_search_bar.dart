import 'dart:async';
import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';

import 'glass_card.dart';

class CitySearchBar extends StatefulWidget {
  final WeatherService service;
  final ValueChanged<CityResult> onCitySelected;

  const CitySearchBar({
    super.key,
    required this.service,
    required this.onCitySelected,
  });

  @override
  State<CitySearchBar> createState() => _CitySearchBarState();
}

class _CitySearchBarState extends State<CitySearchBar> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _debounce;
  List<CityResult> _results = [];
  bool _loading = false;
  String? _error;
  bool _showDropdown = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    if (value.trim().length < 2) {
      setState(() {
        _results = [];
        _error = null;
        _showDropdown = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      setState(() {
        _loading = true;
        _error = null;
        _showDropdown = true;
      });
      try {
        final results = await widget.service.searchCity(value);
        if (!mounted) return;
        setState(() {
          _results = results;
          _loading = false;
        });
      } on WeatherApiException catch (e) {
        if (!mounted) return;
        setState(() {
          _error = e.message;
          _loading = false;
          _results = [];
        });
      }
    });
  }

  void _select(CityResult city) {
    _controller.clear();
    _focusNode.unfocus();
    setState(() {
      _results = [];
      _showDropdown = false;
    });
    widget.onCitySelected(city);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassCard(
          padding: EdgeInsets.zero,
          radius: 18,
          opacity: 0.22,
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            onChanged: _onChanged,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            cursorColor: Colors.white,
            decoration: InputDecoration(
              hintText: 'Search for a city...',
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.75)),
              prefixIcon: const Icon(Icons.search_rounded, color: Colors.white),
              suffixIcon: _controller.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                      onPressed: () {
                        _controller.clear();
                        setState(() {
                          _results = [];
                          _showDropdown = false;
                        });
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            ),
          ),
        ),
        if (_showDropdown) _buildDropdown(),
      ],
    );
  }

  Widget _buildDropdown() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 260),
      child: GlassCard(
        margin: const EdgeInsets.only(top: 8),
        padding: EdgeInsets.zero,
        radius: 16,
        opacity: 0.85,
      child: _loading
          ? const Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              ),
            )
          : _error != null
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(_error!,
                      style: TextStyle(color: Colors.red.shade700)),
                )
              : _results.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text('No matching cities',
                          style: TextStyle(color: Colors.grey.shade600)),
                    )
                  : SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (int i = 0; i < _results.length; i++) ...[
                            if (i > 0)
                              Divider(height: 1, color: Colors.grey.shade200),
                            ListTile(
                              leading: Icon(Icons.location_on_outlined,
                                  color:
                                      Theme.of(context).colorScheme.primary),
                              title: Text(_results[i].name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              subtitle: Text(_results[i].subtitle),
                              onTap: () => _select(_results[i]),
                            ),
                          ],
                        ],
                      ),
                    ),
      ),
    );
  }
}
