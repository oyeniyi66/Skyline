import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/popular_places.dart';
import '../models/place.dart';
import '../models/weather_code.dart';
import '../providers/nav_provider.dart';
import '../providers/search_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/weather_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_panel.dart';
import '../widgets/gradient_background.dart';
import '../widgets/status_views.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  bool _locating = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openPlace(Place place) {
    context.read<SearchProvider>().remember(place);
    context.read<WeatherProvider>().load(place);
    context.read<NavProvider>().goTo(0);
  }

  Future<void> _useMyLocation() async {
    setState(() => _locating = true);
    final ok = await context.read<WeatherProvider>().loadFromGps();
    if (!mounted) return;
    setState(() => _locating = false);
    if (ok) {
      context.read<NavProvider>().goTo(0);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Couldn't get your location. Allow access and try again.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final search = context.watch<SearchProvider>();

    return GradientBackground(
      glow: AppAccents.search,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSizes.pad, AppSizes.pad, AppSizes.pad, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Explore', style: AppText.label(28)),
            const SizedBox(height: 4),
            Text('Search any city or country', style: AppText.small(13)),
            const SizedBox(height: 16),
            _SearchField(controller: _controller, onChanged: search.onQueryChanged),
            const SizedBox(height: 18),
            Expanded(child: _buildBody(context, search)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SearchProvider search) {
    switch (search.status) {
      case SearchStatus.idle:
        return _IdleView(
          locating: _locating,
          onUseLocation: _useMyLocation,
          onOpen: _openPlace,
        );
      case SearchStatus.loading:
        return const LoadingView(message: 'Finding places…');
      case SearchStatus.empty:
        return _emptyState('No places found for "${search.query}".');
      case SearchStatus.error:
        return ErrorView(
          message: search.error ?? 'Search failed.',
          onRetry: () => search.search(search.query),
        );
      case SearchStatus.ready:
        return _ResultsList(
          title: 'Results for "${search.query}"',
          results: search.results,
          onTap: _openPlace,
        );
    }
  }

  Widget _emptyState(String message) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(message, textAlign: TextAlign.center, style: AppText.body(15)),
        ),
      );
}

/// The rich "nothing typed yet" view: current place, location button,
/// popular cities and recents.
class _IdleView extends StatelessWidget {
  const _IdleView({
    required this.locating,
    required this.onUseLocation,
    required this.onOpen,
  });

  final bool locating;
  final VoidCallback onUseLocation;
  final ValueChanged<Place> onOpen;

  @override
  Widget build(BuildContext context) {
    final wx = context.watch<WeatherProvider>();
    final settings = context.watch<SettingsProvider>();
    final search = context.watch<SearchProvider>();
    final current = wx.place;
    final temp = wx.data?.current.temp;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        // Current location card
        if (current != null)
          GlassPanel(
            padding: const EdgeInsets.all(16),
            child: InkWell(
              onTap: () => context.read<NavProvider>().goTo(0),
              borderRadius: BorderRadius.circular(16),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.azure.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.my_location, color: AppColors.azure, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Current', style: AppText.small(11)),
                        const SizedBox(height: 2),
                        Text(current.label,
                            style: AppText.label(16), overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  if (temp != null) Text(settings.temp(temp), style: AppText.temp(28)),
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),

        // Use my location button
        _LocationButton(locating: locating, onTap: onUseLocation),
        const SizedBox(height: 22),

        // Popular
        _sectionLabel('Popular cities'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: kPopularPlaces
              .map((p) => _CityChip(place: p, onTap: () => onOpen(p)))
              .toList(),
        ),

        // Recent
        if (search.recents.isNotEmpty) ...[
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _sectionLabel('Recent'),
              TextButton(
                onPressed: search.clearRecents,
                child: Text('Clear', style: AppText.small(12)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          GlassPanel(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (var i = 0; i < search.recents.length; i++) ...[
                  _RecentRow(place: search.recents[i], onTap: () => onOpen(search.recents[i])),
                  if (i != search.recents.length - 1) const _RowDivider(),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _LocationButton extends StatelessWidget {
  const _LocationButton({required this.locating, required this.onTap});
  final bool locating;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: locating ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSizes.radius),
          gradient: LinearGradient(colors: [
            AppColors.azure.withValues(alpha: 0.9),
            AppColors.azure.withValues(alpha: 0.6),
          ]),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (locating)
              const SizedBox(
                width: 18, height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.ink),
              )
            else
              const Icon(Icons.near_me_rounded, color: AppColors.ink, size: 20),
            const SizedBox(width: 10),
            Text(locating ? 'Locating…' : 'Use my current location',
                style: AppText.label(15, color: AppColors.ink)),
          ],
        ),
      ),
    );
  }
}

class _CityChip extends StatelessWidget {
  const _CityChip({required this.place, required this.onTap});
  final Place place;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        decoration: BoxDecoration(
          color: AppColors.glassFill,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.place_outlined, size: 15, color: AppColors.azure),
            const SizedBox(width: 7),
            Text(place.name, style: AppText.label(14)),
          ],
        ),
      ),
    );
  }
}

class _ResultsList extends StatelessWidget {
  const _ResultsList({required this.title, required this.results, required this.onTap});
  final String title;
  final List<SearchResult> results;
  final ValueChanged<Place> onTap;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        _sectionLabel(title),
        const SizedBox(height: 8),
        GlassPanel(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              for (var i = 0; i < results.length; i++) ...[
                _PlaceRow(
                  place: results[i].place,
                  tempC: results[i].tempC,
                  condition: results[i].condition,
                  onTap: () => onTap(results[i].place),
                ),
                if (i != results.length - 1) const _RowDivider(),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _RecentRow extends StatelessWidget {
  const _RecentRow({required this.place, required this.onTap});
  final Place place;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final search = context.read<SearchProvider>();
    return FutureBuilder<({double temp, int code})?>(
      future: search.briefFor(place),
      builder: (context, snap) {
        final brief = snap.data;
        return _PlaceRow(
          place: place,
          tempC: brief?.temp,
          condition: brief == null ? null : WeatherCondition.fromCode(brief.code),
          onTap: onTap,
        );
      },
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: AppText.body(16, color: AppColors.white),
      cursorColor: AppColors.azure,
      decoration: InputDecoration(
        hintText: 'Search city or country',
        hintStyle: AppText.body(16),
        prefixIcon: const Icon(Icons.search, color: AppColors.azure),
        filled: true,
        fillColor: AppColors.glassFill,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radius),
          borderSide: BorderSide(color: AppColors.glassBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radius),
          borderSide: const BorderSide(color: AppColors.azure, width: 1.4),
        ),
      ),
    );
  }
}

class _PlaceRow extends StatelessWidget {
  const _PlaceRow({
    required this.place,
    required this.onTap,
    this.tempC,
    this.condition,
  });

  final Place place;
  final double? tempC;
  final WeatherCondition? condition;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final subtitle = condition == null
        ? place.country
        : '${place.country} · ${condition!.label}';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            if (condition != null) ...[
              Icon(condition!.dayIcon, size: 22, color: condition!.color),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(place.name, style: AppText.label(16), overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppText.small(12), overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              tempC != null ? settings.temp(tempC!) : '',
              style: AppText.temp(26),
            ),
          ],
        ),
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();
  @override
  Widget build(BuildContext context) => Divider(
        height: 1,
        thickness: 1,
        indent: 14,
        endIndent: 14,
        color: AppColors.white.withValues(alpha: 0.07),
      );
}

Widget _sectionLabel(String text) => Text(text, style: AppText.small(13));
