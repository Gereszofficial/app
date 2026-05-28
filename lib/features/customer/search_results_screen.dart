import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/mock_professionals.dart';
import '../../models/professional.dart';
import '../../providers/location_provider.dart';
import '../../theme/colors.dart';
import '../../theme/text_styles.dart';
import '../../widgets/professional_card.dart';

class SearchResultsScreen extends ConsumerStatefulWidget {
  final String categoryId;
  final String query;

  const SearchResultsScreen({
    super.key,
    required this.categoryId,
    required this.query,
  });

  @override
  ConsumerState<SearchResultsScreen> createState() =>
      _SearchResultsScreenState();
}

class _SearchResultsScreenState extends ConsumerState<SearchResultsScreen> {
  late final TextEditingController _searchCtrl;
  String _sortBy = 'rating';

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.query);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Professional> get _filtered {
    var list = widget.categoryId.isNotEmpty && widget.categoryId != 'all'
        ? mockProfessionals.where((p) => p.categoryId == widget.categoryId).toList()
        : List<Professional>.from(mockProfessionals);

    if (_searchCtrl.text.isNotEmpty) {
      final q = _searchCtrl.text.toLowerCase();
      list = list
          .where((p) =>
              p.name.toLowerCase().contains(q) ||
              p.categoryName.toLowerCase().contains(q) ||
              p.bio.toLowerCase().contains(q))
          .toList();
    }

    switch (_sortBy) {
      case 'rating':
        list.sort((a, b) => b.rating.compareTo(a.rating));
      case 'reviews':
        list.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
      case 'distance':
        list.sort((a, b) => a.distanceKm(47.4979, 19.0402)
            .compareTo(b.distanceKm(47.4979, 19.0402)));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final location = ref.watch(locationProvider);
    final results = _filtered;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: TextField(
          controller: _searchCtrl,
          autofocus: _searchCtrl.text.isEmpty,
          decoration: const InputDecoration(
            hintText: 'Szakember keresése...',
            border: InputBorder.none,
            filled: false,
            contentPadding: EdgeInsets.zero,
          ),
          style: AppTextStyles.bodyLarge,
          onChanged: (_) => setState(() {}),
        ),
        actions: [
          if (_searchCtrl.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _searchCtrl.clear();
                setState(() {});
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // Sort chips
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              children: [
                _SortChip(
                  label: 'Legjobb értékelés',
                  value: 'rating',
                  selected: _sortBy,
                  onTap: (v) => setState(() => _sortBy = v),
                ),
                const SizedBox(width: 8),
                _SortChip(
                  label: 'Legtöbb értékelés',
                  value: 'reviews',
                  selected: _sortBy,
                  onTap: (v) => setState(() => _sortBy = v),
                ),
                const SizedBox(width: 8),
                _SortChip(
                  label: 'Legközelebb',
                  value: 'distance',
                  selected: _sortBy,
                  onTap: (v) => setState(() => _sortBy = v),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: results.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.search_off,
                            size: 56, color: AppColors.textMuted),
                        const SizedBox(height: 16),
                        Text('Nincs találat',
                            style: AppTextStyles.h5
                                .copyWith(color: AppColors.textSecondary)),
                        const SizedBox(height: 8),
                        Text('Próbálj más kulcsszót',
                            style: AppTextStyles.body
                                .copyWith(color: AppColors.textMuted)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: results.length,
                    itemBuilder: (_, i) => ProfessionalListTile(
                      professional: results[i],
                      userLat: location.currentLocation.latitude,
                      userLng: location.currentLocation.longitude,
                      onTap: () =>
                          context.push('/customer/professional/${results[i].id}'),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _SortChip extends StatelessWidget {
  final String label;
  final String value;
  final String selected;
  final ValueChanged<String> onTap;

  const _SortChip({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = value == selected;
    return GestureDetector(
      onTap: () => onTap(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
