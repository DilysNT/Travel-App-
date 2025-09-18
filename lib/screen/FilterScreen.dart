import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FilterScreen extends StatefulWidget {
  final double initialMinPrice;
  final double initialMaxPrice;
  final DateTime? initialStartDate;
  final DateTime? initialEndDate;
  final String? initialDestination;
  final String? initialDeparture; // New parameter
  final List<String> destinations;
  final List<String> departures; // New parameter

  const FilterScreen({
    super.key,
    required this.initialMinPrice,
    required this.initialMaxPrice,
    this.initialStartDate,
    this.initialEndDate,
    this.initialDestination,
    this.initialDeparture, // Added
    required this.destinations,
    required this.departures, // Added
  });

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  late RangeValues _priceRange;
  late DateTime _startDate;
  late DateTime _endDate;
  late String _selectedDestination;
  late String _selectedDeparture; // New state variable

  @override
  void initState() {
    super.initState();
    double minValue = 0;
    double maxValue = 10000000;

    double safeMin = widget.initialMinPrice < minValue ? minValue : widget.initialMinPrice;
    double safeMax = widget.initialMaxPrice > maxValue ? maxValue : widget.initialMaxPrice;

    if (safeMin > safeMax) {
      final temp = safeMin;
      safeMin = safeMax;
      safeMax = temp;
    }

    _priceRange = RangeValues(safeMin, safeMax);
    _startDate = widget.initialStartDate ?? DateTime.now();
    _endDate = widget.initialEndDate ?? DateTime.now().add(const Duration(days: 7));
    if (widget.destinations.contains(widget.initialDestination) || widget.initialDestination == "All") {
      _selectedDestination = widget.initialDestination ?? "All";
    } else {
      _selectedDestination = "All";
    }
    // Initialize departure filter
    if (widget.departures.contains(widget.initialDeparture) || widget.initialDeparture == "All") {
      _selectedDeparture = widget.initialDeparture ?? "All";
    } else {
      _selectedDeparture = "All";
    }
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _startDate : _endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != (isStartDate ? _startDate : _endDate)) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
          if (_endDate.isBefore(_startDate)) _endDate = _startDate;
        } else {
          _endDate = picked;
          if (_endDate.isBefore(_startDate)) _startDate = _endDate;
        }
      });
    }
  }

  void _applyFilters(BuildContext context) {
    final duration = _endDate.difference(_startDate).inDays;
    Navigator.pop(context, {
      'minPrice': _priceRange.start,
      'maxPrice': _priceRange.end,
      'startDate': _startDate,
      'endDate': _endDate,
      'duration': duration,
      'selectedDestination': _selectedDestination == "All" ? null : _selectedDestination,
      'selectedDeparture': _selectedDeparture == "All" ? null : _selectedDeparture, // Added
    });
  }

  String _formatCurrency(double value) {
    return value.toInt().toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',');
  }

  @override
  Widget build(BuildContext context) {
    final destinations = ["All", ...widget.destinations.toSet()];
    final departures = ["All", ...widget.departures.toSet()]; // Added for departure options

    return Scaffold(
      appBar: AppBar(
        title: const Text("Bộ lọc", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Khoảng giá (VNĐ)", style: GoogleFonts.notoSans(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            RangeSlider(
              values: _priceRange,
              min: 0,
              max: 10000000,
              divisions: 200,
              labels: RangeLabels(
                "${_formatCurrency(_priceRange.start)} VNĐ",
                "${_formatCurrency(_priceRange.end)} VNĐ",
              ),
              onChanged: (RangeValues values) {
                setState(() {
                  _priceRange = values;
                });
              },
            ),
            Center(
              child: Text(
                "Từ ${_formatCurrency(_priceRange.start)} đến ${_formatCurrency(_priceRange.end)} VNĐ",
                style: GoogleFonts.notoSans(fontSize: 14, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 16),
            Text("Khoảng thời gian (ngày)", style: GoogleFonts.notoSans(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _selectDate(context, true),
                    child: Text(
                      "Ngày bắt đầu: ${_startDate.toLocal().toString().split(' ')[0]}",
                      style: GoogleFonts.notoSans(fontSize: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _selectDate(context, false),
                    child: Text(
                      "Ngày kết thúc: ${_endDate.toLocal().toString().split(' ')[0]}",
                      style: GoogleFonts.notoSans(fontSize: 14),
                    ),
                  ),
                ),
              ],
            ),
            Center(
              child: Text(
                "Thời gian: ${_endDate.difference(_startDate).inDays} ngày",
                style: GoogleFonts.notoSans(fontSize: 14, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 16),
            Text("Điểm đến", style: GoogleFonts.notoSans(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Column(
              children: destinations.map((destination) {
                return ListTile(
                  title: Text(destination == "All" ? "Tất cả" : destination,
                      style: GoogleFonts.notoSans(fontSize: 14)),
                  leading: Radio<String>(
                    value: destination,
                    groupValue: _selectedDestination,
                    onChanged: (value) => setState(() {
                      _selectedDestination = value!;
                    }),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16), // Added section for departure filter
            Text("Điểm khởi hành", style: GoogleFonts.notoSans(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Column(
              children: departures.map((departure) {
                return ListTile(
                  title: Text(departure == "All" ? "Tất cả" : departure,
                      style: GoogleFonts.notoSans(fontSize: 14)),
                  leading: Radio<String>(
                    value: departure,
                    groupValue: _selectedDeparture,
                    onChanged: (value) => setState(() {
                      _selectedDeparture = value!;
                    }),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => _applyFilters(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                minimumSize: const Size(double.infinity, 40),
              ),
              child: const Text("Áp dụng", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}