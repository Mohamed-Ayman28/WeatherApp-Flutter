import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/weather.dart';
import '../models/weather_condition.dart';
import '../services/weather_service.dart';
import '../widgets/city_search_bar.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/hourly_forecast_list.dart';
import '../widgets/daily_forecast_list.dart';
import '../widgets/status_views.dart';

enum _ViewState { empty, loading, error, loaded }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _service = WeatherService();
  _ViewState _state = _ViewState.empty;
  WeatherData? _weather;
  CityResult? _selectedCity;
  String _errorMessage = '';

  static const _lastLatKey = 'last_lat';
  static const _lastLonKey = 'last_lon';
  static const _lastNameKey = 'last_name';
  static const _lastAdminKey = 'last_admin';

  @override
  void initState() {
    super.initState();
    _restoreLastCity();
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  Future<void> _restoreLastCity() async {
    final prefs = await SharedPreferences.getInstance();
    final lat = prefs.getDouble(_lastLatKey);
    final lon = prefs.getDouble(_lastLonKey);
    final name = prefs.getString(_lastNameKey);
    final admin = prefs.getString(_lastAdminKey);

    if (lat != null && lon != null && name != null) {
      final city = CityResult(
        name: name,
        admin1: admin,
        country: '',
        latitude: lat,
        longitude: lon,
      );
      _loadWeather(city, persist: false);
    }
  }

  Future<void> _persistCity(CityResult city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_lastLatKey, city.latitude);
    await prefs.setDouble(_lastLonKey, city.longitude);
    await prefs.setString(_lastNameKey, city.name);
    await prefs.setString(_lastAdminKey, city.subtitle);
  }

  Future<void> _loadWeather(CityResult city, {bool persist = true}) async {
    setState(() {
      _selectedCity = city;
      _state = _ViewState.loading;
    });
    try {
      final data = await _service.getWeather(city);
      if (!mounted) return;
      setState(() {
        _weather = data;
        _state = _ViewState.loaded;
      });
      if (persist) await _persistCity(city);
    } on WeatherApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _state = _ViewState.error;
      });
    }
  }

  Future<void> _refresh() async {
    if (_selectedCity != null) {
      await _loadWeather(_selectedCity!, persist: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final condition = _weather != null
        ? WeatherCondition.fromCode(_weather!.weatherCode, isDay: _weather!.isDay)
        : const WeatherCondition(
            description: '',
            icon: Icons.cloud_outlined,
            gradient: [Color(0xFF4FACFE), Color(0xFF00F2FE)],
          );

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: condition.gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return RefreshIndicator(
                onRefresh: _refresh,
                color: Colors.white,
                backgroundColor: Colors.black26,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics()),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CitySearchBar(
                            service: _service,
                            onCitySelected: (city) => _loadWeather(city),
                          ),
                          const SizedBox(height: 16),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: _buildBody(constraints),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BoxConstraints constraints) {
    final bodyHeight = (constraints.maxHeight - 100).clamp(200.0, double.infinity);

    switch (_state) {
      case _ViewState.empty:
        return SizedBox(
          key: const ValueKey('empty'),
          height: bodyHeight,
          child: const Center(child: EmptyStateView()),
        );
      case _ViewState.loading:
        return SizedBox(
          key: const ValueKey('loading'),
          height: bodyHeight,
          child: const Center(child: LoadingView()),
        );
      case _ViewState.error:
        return SizedBox(
          key: const ValueKey('error'),
          height: bodyHeight,
          child: Center(
            child: ErrorView(
              message: _errorMessage,
              onRetry: () {
                if (_selectedCity != null) _loadWeather(_selectedCity!);
              },
            ),
          ),
        );
      case _ViewState.loaded:
        final data = _weather!;
        return Column(
          key: const ValueKey('loaded'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CurrentWeatherCard(data: data),
            const SizedBox(height: 22),
            HourlyForecastList(hourly: data.hourly),
            const SizedBox(height: 16),
            DailyForecastList(daily: data.daily),
          ],
        );
    }
  }
}
