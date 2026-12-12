import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';
import '../../models/fund.dart';
import '../fund_detail/fund_detail_screen.dart';

class FundExplorerScreen extends StatefulWidget {
  const FundExplorerScreen({super.key});

  @override
  State<FundExplorerScreen> createState() => _FundExplorerScreenState();
}

class _FundExplorerScreenState extends State<FundExplorerScreen> {
  final _api = ApiService();
  List<Fund> _allFunds = [];
  List<Fund> _filteredFunds = [];
  bool _loading = true;
  String _selectedCategory = 'Tumuu';
  String _sortBy = 'portfolio';
  String _searchQuery = '';

  final _currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 4);

  final _categories = [
    {'key': 'Tumuu', 'label': 'Tumuu'},
    {'key': 'para_piyasasi', 'label': 'Para Piyasasi'},
    {'key': 'altin', 'label': 'Altin'},
    {'key': 'hisse', 'label': 'Hisse'},
    {'key': 'borclanma', 'label': 'Borclanma'},
    {'key': 'doviz', 'label': 'Doviz'},
    {'key': 'karma', 'label': 'Karma'},
    {'key': 'yabanci', 'label': 'Yabanci'},
  ];

  final _sortOptions = [
    {'key': 'portfolio', 'label': 'Portfoy Buyuklugu'},
    {'key': 'name', 'label': 'Isim'},
    {'key': 'price', 'label': 'Fiyat'},
  ];

  @override
  void initState() {
    super.initState();
    _loadFunds();
  }

  Future<void> _loadFunds() async {
    setState(() => _loading = true);
    final resp = await _api.getKatilimFunds();
    setState(() {
      if (resp.containsKey('funds')) {
        _allFunds = (resp['funds'] as List)
            .map((e) => Fund.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      _applyFilters();
      _loading = false;
    });
  }

  void _applyFilters() {
    _filteredFunds = _allFunds.where((f) {
      if (_selectedCategory != 'Tumuu' && f.category != _selectedCategory) return false;
      if (_searchQuery.isNotEmpty &&
          !f.name.toLowerCase().contains(_searchQuery.toLowerCase()) &&
          !f.code.toLowerCase().contains(_searchQuery.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();

    _filteredFunds.sort((a, b) {
      switch (_sortBy) {
        case 'name':
          return a.name.compareTo(b.name);
        case 'price':
          return b.price.compareTo(a.price);
        default:
          return b.portfolioSize.compareTo(a.portfolioSize);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fon Kesfet'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadFunds,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildCategoryChips(),
          _buildSortBar(),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _filteredFunds.isEmpty
                    ? const Center(child: Text('Fon bulunamadi'))
                    : ListView.builder(
                        itemCount: _filteredFunds.length,
                        itemBuilder: (context, index) => _buildFundTile(_filteredFunds[index]),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Fon kodu veya ismi ara...',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        onChanged: (val) {
          setState(() {
            _searchQuery = val;
            _applyFilters();
          });
        },
      ),
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isSelected = _selectedCategory == cat['key'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(cat['label']!),
              selected: isSelected,
              onSelected: (_) {
                setState(() {
                  _selectedCategory = cat['key']!;
                  _applyFilters();
                });
              },
              selectedColor: const Color(0xFF0A7C5A),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[700],
                fontSize: 13,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSortBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${_filteredFunds.length} fon',
            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
          ),
          DropdownButton<String>(
            value: _sortBy,
            underline: const SizedBox(),
            isDense: true,
            items: _sortOptions
                .map((s) => DropdownMenuItem(
                      value: s['key'],
                      child: Text(s['label']!, style: const TextStyle(fontSize: 13)),
                    ))
                .toList(),
            onChanged: (val) {
              setState(() {
                _sortBy = val!;
                _applyFilters();
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFundTile(Fund fund) {
    return ListTile(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FundDetailScreen(fundCode: fund.code),
          ),
        );
      },
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFF0A7C5A).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            fund.code,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF0A7C5A),
              fontSize: 12,
            ),
          ),
        ),
      ),
      title: Text(
        fund.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        fund.categoryLabel,
        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
      ),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _currencyFormat.format(fund.price),
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          Text(
            _formatSize(fund.portfolioSize),
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  String _formatSize(double size) {
    if (size >= 1e9) return '${(size / 1e9).toStringAsFixed(1)} Mr TL';
    if (size >= 1e6) return '${(size / 1e6).toStringAsFixed(1)} Mn TL';
    if (size >= 1e3) return '${(size / 1e3).toStringAsFixed(0)} B TL';
    return '${size.toStringAsFixed(0)} TL';
  }
}
