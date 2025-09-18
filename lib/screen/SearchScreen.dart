import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/app_bloc.dart';
import '../bloc/app_event.dart';
import '../bloc/app_state.dart';
import '../model/tour.dart';
import '../service/listtour.dart';
import 'DestinationScreen.dart';
import 'FilterScreen.dart';

class SearchScreen extends StatefulWidget {
  final bool showBottomNav;

  const SearchScreen({super.key, this.showBottomNav = true});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  late Future<List<Tour>> _toursFuture;
  List<Tour> _allTours = [];
  List<Tour> _searchResults = [];
  double _minPrice = 0.0;
  double _maxPrice = double.infinity;
  DateTime? _startDate;
  DateTime? _endDate;
  String? _selectedDestination;
  String? _selectedDeparture;

  @override
  void initState() {
    super.initState();
    _toursFuture = TourRepository().fetchTours();
    _searchController.addListener(_handleSearchChange);
    _toursFuture.then((tours) {
      setState(() {
        _allTours = tours;
        _searchResults = List.from(_allTours);
        print('Fetched tours: $_allTours'); // Debug all tours
      });
    }).catchError((e) {
      print('Error fetching tours: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không thể tải danh sách tour: $e')),
      );
    });
  }

  String removeDiacritics(String str) {
    const withDiacritics =
        'àáạảãââââââăăăăăèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũừứựửữỳýỵỷỹđ';
    const withoutDiacritics =
        'aaaaaâêâêâêâêăăăăăeeeeeêêêêêiiiiioooooôôôôôơơơơơuuuuuưưưưưyyyyyd';

    if (str.isEmpty) return str;

    str = str.replaceAll(RegExp(r'[^\x00-\x7Fàáạảãâăèéẹẻẽêìíịỉĩòóọỏõôơùúụủũưỳýỵỷỹđ]'), '');
    String result = str.toLowerCase().trim(); // Trim to remove extra spaces

    if (withDiacritics.length != withoutDiacritics.length) {
      print('Error: Mismatch in diacritic replacement strings lengths');
      return result;
    }

    for (int i = 0; i < withDiacritics.length; i++) {
      result = result.replaceAll(withDiacritics[i], withoutDiacritics[i]);
    }

    return result;
  }

  int levenshteinDistance(String s1, String s2) {
    final m = s1.length;
    final n = s2.length;
    List<List<int>> dp =
    List.generate(m + 1, (_) => List<int>.filled(n + 1, 0));
    for (int i = 0; i <= m; i++) dp[i][0] = i;
    for (int j = 0; j <= n; j++) dp[0][j] = j;
    for (int i = 1; i <= m; i++) {
      for (int j = 1; j <= n; j++) {
        if (s1[i - 1] == s2[j - 1]) {
          dp[i][j] = dp[i - 1][j - 1];
        } else {
          dp[i][j] = 1 +
              [dp[i - 1][j], dp[i][j - 1], dp[i - 1][j - 1]]
                  .reduce((a, b) => a < b ? a : b);
        }
      }
    }
    return dp[m][n];
  }

  double similarity(String s1, String s2) {
    if (s1.isEmpty || s2.isEmpty) return 0.0;
    final distance = levenshteinDistance(s1, s2);
    final maxLength = s1.length > s2.length ? s1.length : s2.length;
    return 1.0 - (distance / maxLength);
  }

  void _handleSearchChange() {
    if (_searchController.text.isEmpty) {
      if (mounted) {
        setState(() {
          _searchResults = List.from(_allTours);
        });
      }
    } else {
      _performSearch(_searchController.text, _allTours);
    }
  }

  void _performSearch(String query, List<Tour> tours) {
    if (mounted) {
      final normalizedQuery = removeDiacritics(query);
      print('Normalized query: $normalizedQuery'); // Debug

      setState(() {
        _searchResults = tours.where((tour) {
          final price = tour.gia ?? 0.0;
          final startDate = tour.ngayKhoiHanh != null && tour.ngayKhoiHanh!.isNotEmpty
              ? tour.ngayKhoiHanh!.first.ngayKhoiHanh
              : DateTime.now();
          final endDate = tour.ngayKetThuc ?? DateTime.now().add(const Duration(days: 7));
          final tourDuration = endDate.difference(startDate).inDays;

          final normalizedTourName = removeDiacritics(tour.tenTour ?? '');
          final normalizedDestination = removeDiacritics(tour.diemDen ?? '');
          final normalizedDeparture = removeDiacritics(tour.diemKhoiHanh ?? '');
          print('Tour: ${tour.tenTour}, Normalized Name: $normalizedTourName, Dest: $normalizedDestination, Dep: $normalizedDeparture'); // Enhanced debug

          final nameSimilarity = similarity(normalizedQuery, normalizedTourName);
          final destSimilarity = similarity(normalizedQuery, normalizedDestination);
          final depSimilarity = similarity(normalizedQuery, normalizedDeparture);

          bool isFullMatch = normalizedTourName == normalizedQuery ||
              normalizedDestination == normalizedQuery ||
              normalizedDeparture == normalizedQuery;
          bool isStartMatch = normalizedTourName.startsWith(normalizedQuery) ||
              normalizedDestination.startsWith(normalizedQuery) ||
              normalizedDeparture.startsWith(normalizedQuery);

          // Broaden matching to include all fields with lower threshold
          bool matchesText = query.isEmpty ||
              isFullMatch ||
              isStartMatch ||
              (nameSimilarity >= 0.4 || destSimilarity >= 0.4 || depSimilarity >= 0.4);

          bool matchesDestination = _selectedDestination == null ||
              tour.diemDen == _selectedDestination;
          bool matchesDeparture = _selectedDeparture == null ||
              tour.diemKhoiHanh == _selectedDeparture;

          bool matchesPrice = price >= _minPrice && price <= _maxPrice;

          bool matchesDuration = true;
          if (_startDate != null && _endDate != null) {
            final filterDuration = _endDate!.difference(_startDate!).inDays;
            matchesDuration = tourDuration >= filterDuration - 1 &&
                tourDuration <= filterDuration + 1;
          }

          return matchesText &&
              matchesDestination &&
              matchesDeparture &&
              matchesPrice &&
              matchesDuration;
        }).toList();
      });
    }
  }

  void _openFilterScreen(List<String> destinations, List<String> departures) async {
    try {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => FilterScreen(
            initialMinPrice: _minPrice,
            initialMaxPrice: _maxPrice,
            initialStartDate: _startDate,
            initialEndDate: _endDate,
            initialDestination: _selectedDestination,
            initialDeparture: _selectedDeparture,
            destinations: destinations,
            departures: departures,
          ),
        ),
      );
      print('Filter result: $result'); // Debug

      if (result != null) {
        setState(() {
          _minPrice = result['minPrice'] ?? _minPrice;
          _maxPrice = result['maxPrice'] ?? _maxPrice;
          _startDate = result['startDate'];
          _endDate = result['endDate'];
          _selectedDestination = result['selectedDestination'] ?? _selectedDestination;
          _selectedDeparture = result['selectedDeparture'] ?? _selectedDeparture;
          _performSearch(_searchController.text, _allTours);
        });
      }
    } catch (e) {
      print('Error in _openFilterScreen: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi khi mở bộ lọc: $e')),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: Row(
                children: [
                  if (widget.showBottomNav)
                    CircleAvatar(
                      backgroundColor: Colors.white,
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.black),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  SizedBox(width: widget.showBottomNav ? 10 : 0),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(50),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 5,
                            offset: Offset(0, 2),
                          )
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          hintText: "Tìm kiếm tour theo tên, địa điểm",
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () {
                      _performSearch(_searchController.text, _allTours);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(7),
                    ),
                    child: const Icon(Icons.search, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 10),
                  CircleAvatar(
                    backgroundColor: Colors.blue,
                    child: IconButton(
                      icon: const Icon(Icons.tune, color: Colors.white, size: 24),
                      onPressed: () => _openFilterScreen(
                        _allTours.map((tour) => tour.diemDen ?? '').toSet().toList(),
                        _allTours.map((tour) => tour.diemKhoiHanh ?? '').toSet().toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 80.0),
              child: FutureBuilder<List<Tour>>(
                future: _toursFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(
                        child: Text('Không có tour nào khả dụng'));
                  }
                  return _searchResults.isEmpty
                      ? const Center(child: Text('Không tìm thấy tour nào'))
                      : ListView.builder(
                    itemCount: _searchResults.length,
                    itemBuilder: (context, index) {
                      final tour = _searchResults[index];
                      final dateFormat = DateFormat('dd/MM/yyyy');
                      final departureDate = tour.ngayKhoiHanh != null &&
                          tour.ngayKhoiHanh!.isNotEmpty
                          ? dateFormat.format(tour.ngayKhoiHanh!.first.ngayKhoiHanh)
                          : 'Chưa xác định';
                      return ListTile(
                        leading: const Icon(Icons.location_city),
                        title: Text(tour.tenTour ?? ''),
                        subtitle: Text(
                            '${tour.diemDen ?? ''} - ${tour.diemKhoiHanh ?? ''} - $departureDate'),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  DestinationScreen(tour: tour),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}