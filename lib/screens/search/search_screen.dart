import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_cards.dart';
import '../../widgets/filter_bottom_sheet.dart';
import '../../services/tour_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _hasSearched = false;
  bool _isLoading = false;
  List<dynamic> _searchResultsTours = [];
  List<dynamic> _searchResultsTrips = [];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {});
    });
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _hasSearched = true;
    });

    try {
      final results = await TourService().searchData(query);
      if (mounted) {
        setState(() {
          _searchResultsTours = results['tours'] ?? [];
          _searchResultsTrips = results['trips'] ?? [];
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Lỗi search: $e');
      if (mounted) setState(() => _isLoading = false);
    }
    
    if (mounted) FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppTheme.textPrimaryColor),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.borderLightColor),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onSubmitted: _performSearch,
                            textInputAction: TextInputAction.search,
                            decoration: const InputDecoration(
                              hintText: 'Where you want to guide',
                              hintStyle: TextStyle(color: AppTheme.textSecondaryColor, fontSize: 14),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              isDense: true,
                            ),
                          ),
                        ),
                        if (_searchController.text.isNotEmpty)
                          IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.cancel, color: AppTheme.textSecondaryColor, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _hasSearched = false;
                                _searchResultsTours = [];
                                _searchResultsTrips = [];
                              });
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                if (_hasSearched) ...[
                  const SizedBox(width: 12),
                  InkWell(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => const FilterBottomSheet(),
                      );
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      height: 44,
                      width: 44,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppTheme.borderLightColor),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.filter_list, color: AppTheme.textSecondaryColor, size: 20),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: _isLoading 
              ? const Center(child: CircularProgressIndicator())
              : _hasSearched
                ? _buildSearchResults()
                : _buildPopularDestinations(),
          ),
        ],
      ),
    );
  }

  Widget _buildPopularDestinations() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Popular destinations', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12, runSpacing: 12,
            children: [
              _buildLocationTag('Danang, Vietnam'),
              _buildLocationTag('Sydney'),
              _buildLocationTag('Ha Long Bay'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLocationTag(String title) {
    return GestureDetector(
      onTap: () {
        _searchController.text = title;
        _performSearch(title);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppTheme.borderLightColor)),
        child: Text(title, style: const TextStyle(color: AppTheme.textPrimaryColor, fontSize: 13)),
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_searchResultsTours.isEmpty && _searchResultsTrips.isEmpty) {
      return const Center(child: Text('No results found.'));
    }

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_searchResultsTrips.isNotEmpty) ...[
              _buildSectionHeader('Finding a Guide', 'SEE MORE'),
              const SizedBox(height: 12),
              ..._searchResultsTrips.map((trip) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SharedCards.buildFindingGuideItem(
                  trip['personName'] ?? '', trip['from'] ?? '', trip['date'] ?? '', trip['location'] ?? '', trip['imagePath'] ?? ''
                ),
              )).toList(),
              const SizedBox(height: 24),
            ],
            if (_searchResultsTours.isNotEmpty) ...[
              _buildSectionHeader('Tours Found', 'SEE MORE'),
              const SizedBox(height: 12),
              ..._searchResultsTours.map((tour) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: SharedCards.buildTourItem(
                  context, tour['title'] ?? '', tour['duration'] ?? '3 days', '\$${tour['price']}', tour['imagePath'] ?? ''
                ),
              )).toList(),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String actionText) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimaryColor)),
        Text(actionText, style: const TextStyle(fontSize: 12, color: AppTheme.primaryColor, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
