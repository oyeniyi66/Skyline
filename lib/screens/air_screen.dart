import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/air_quality.dart';
import '../models/weather.dart';
import '../providers/settings_provider.dart';
import '../providers/weather_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_panel.dart';
import '../widgets/gradient_background.dart';
import '../widgets/painters/aqi_gauge.dart';
import '../widgets/painters/uv_gauge.dart';
import '../widgets/quick_tile.dart';
import '../widgets/status_views.dart';

class AirScreen extends StatelessWidget {
  const AirScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wx = context.watch<WeatherProvider>();

    Widget body;
    switch (wx.status) {
      case LoadStatus.idle:
      case LoadStatus.loading:
        body = const LoadingView();
        break;
      case LoadStatus.error:
        body = ErrorView(
          message: wx.error ?? 'Something went wrong.',
          offline: wx.isOffline,
          onRetry: wx.refresh,
        );
        break;
      case LoadStatus.ready:
        body = _AirContent(current: wx.data!.current, air: wx.airQuality);
        break;
    }

    return GradientBackground(
      gradient: AppGradients.air,
      glow: AppAccents.air,
      child: RefreshIndicator(
        color: AppColors.sunAmber,
        backgroundColor: AppColors.ink,
        onRefresh: wx.refresh,
        child: body,
      ),
    );
  }
}

class _AirContent extends StatelessWidget {
  const _AirContent({required this.current, required this.air});
  final CurrentWeather current;
  final AirQuality? air;

  String _aqiAdvice(int aqi) {
    if (aqi <= 50) return 'Air is clean today. Perfect for getting outside.';
    if (aqi <= 100) return 'Acceptable air. Unusually sensitive people should take it easy.';
    if (aqi <= 150) return 'Sensitive groups should limit long or intense time outdoors.';
    if (aqi <= 200) return 'Unhealthy air. Everyone should ease up on hard outdoor effort.';
    return 'Very unhealthy air. Stay indoors and keep your windows closed.';
  }

  String _uvAdvice(double uv) {
    if (uv < 3) {
      return 'Low UV today. No protection needed for most people.';
    } else if (uv < 6) {
      return 'Moderate UV. Wear SPF 30+ and sunglasses around midday.';
    } else if (uv < 8) {
      return 'Peak between 11 AM and 3 PM. Wear SPF 30+ and sunglasses, '
          'and look for shade at midday.';
    } else {
      return 'High UV. Avoid the sun 11 AM–3 PM, cover up, and use SPF 50+.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final uv = current.uv;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSizes.pad, AppSizes.pad, AppSizes.pad, AppSizes.pad + 8),
      children: [
        Text('Air & UV', style: AppText.label(28)),
        const SizedBox(height: 16),

        // UV panel (the bold element on this screen)
        GlassPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('UV index', style: AppText.label(16)),
                  Text('${current.uvIndex} · ${current.uvLevel}',
                      style: AppText.label(16, color: AppColors.sunAmber)),
                ],
              ),
              const SizedBox(height: 16),
              UvGauge(uv: uv),
              const SizedBox(height: 16),
              Text(_uvAdvice(uv), style: AppText.body(14)),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.gap),

        // Air quality gauge panel
        if (air != null) ...[
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Air quality (US AQI)', style: AppText.label(16)),
                    Text('${air!.usAqi} · ${air!.label}',
                        style: AppText.label(16, color: AppColors.rose)),
                  ],
                ),
                const SizedBox(height: 16),
                AqiGauge(aqi: air!.usAqi),
                const SizedBox(height: 14),
                Text(_aqiAdvice(air!.usAqi), style: AppText.body(14)),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.gap),
        ],

        // Tiles grid (2 columns)
        _tileRow(
          QuickTile(
            accent: AppColors.rose,
            value: air != null ? air!.pm25.toStringAsFixed(0) : '—',
            label: 'PM2.5 µg/m³',
          ),
          QuickTile(
            accent: AppColors.tealLight,
            value: '${current.humidity}%',
            label: 'Humidity',
          ),
        ),
        const SizedBox(height: 12),
        _tileRow(
          QuickTile(
            accent: AppColors.teal,
            value: '${current.windSpeed.round()} km/h',
            label: 'Wind · ${current.windCompass}',
          ),
          QuickTile(
            accent: AppColors.tealLight,
            value: '${current.pressure.round()} hPa',
            label: 'Pressure',
          ),
        ),
        const SizedBox(height: 12),
        _tileRow(
          QuickTile(
            accent: AppColors.teal,
            value: '${(current.visibility / 1000).round()} km',
            label: 'Visibility',
          ),
          QuickTile(
            accent: AppColors.tealLight,
            value: settings.temp(current.dewPoint),
            label: 'Dew point',
          ),
        ),
      ],
    );
  }

  Widget _tileRow(Widget a, Widget b) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: a),
            const SizedBox(width: 12),
            Expanded(child: b),
          ],
        ),
      );
}
