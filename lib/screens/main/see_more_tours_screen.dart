import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/tour_service.dart';
import '../../models/tour_model.dart';
import '../../widgets/shared_cards.dart';

class SeeMoreToursScreen extends StatefulWidget {
  const SeeMoreToursScreen({super.key});

  @override
  State<SeeMoreToursScreen> createState() => _SeeMoreToursScreenState();
}

class _SeeMoreToursScreenState extends State<SeeMoreToursScreen> {
  List<TourModel> _tours = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchTours();
  }

  Future<void> _fetchTours() async {
    final tours = await TourService().getTours();
    if (mounted) {
      setState(() {
        _tours = tours;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimaryColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Featured Tours',
          style: TextStyle(color: AppTheme.textPrimaryColor, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : ListView.builder(
            padding: const EdgeInsets.all(24.0),
            itemCount: _tours.length,
            itemBuilder: (context, index) {
              final tour = _tours[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: SharedCards.buildTourItem(
                  context,
                  tour.title,
                  tour.duration,
                  '\$${tour.price}',
                  tour.imagePath,
                ),
              );
            },
          ),
    );
  }
}
