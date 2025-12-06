import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  static const Color darkPrimary = Color(0xFF241935);
  static const Color darkAccent = Color(0xFFE91E63);
  static const Color darkCard = Color(0xFF332A47);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kalkulator BMI - Dark Theme',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: darkPrimary,
        scaffoldBackgroundColor: darkPrimary,
        brightness: Brightness.dark,
        appBarTheme: const AppBarTheme(
          backgroundColor: darkPrimary,
          foregroundColor: Colors.white,
          elevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
          ),
        ),
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: Colors.pink,
          brightness: Brightness.dark,
          cardColor: darkCard,
        ).copyWith(secondary: darkAccent),
        textTheme: Theme.of(
          context,
        ).textTheme.apply(bodyColor: Colors.white, displayColor: Colors.white),
      ),
      home: const BMICalculator(),
    );
  }
}

class BMICalculator extends StatefulWidget {
  const BMICalculator({super.key});

  @override
  State<BMICalculator> createState() => _BMICalculatorState();
}

class _BMICalculatorState extends State<BMICalculator> {
  final TextEditingController _beratController = TextEditingController();
  final TextEditingController _tinggiController = TextEditingController();
  String _result = '';
  String _category = '';
  String _description = '';
  Color _categoryColor = Colors.grey;
  String _selectedGender = 'Pria';

  // DATA KATEGORI BMI Terpusat (Disarankan di review sebelumnya)
  static const Map<String, List<Map<String, dynamic>>> _bmiCategories = {
    'Pria': [
      {
        'min': 0.0,
        'max': 18.5,
        'category': 'Kurus',
        'color': Colors.red,
        'desc':
            'Berat badan Anda kurang dari normal. Tingkatkan asupan nutrisi.',
        'rangeDisplay': '< 18.5',
      },
      {
        'min': 18.5,
        'max': 25.0,
        'category': 'Normal',
        'color': Colors.green,
        'desc': 'Berat badan Anda ideal. Pertahankan pola hidup sehat.',
        'rangeDisplay': '18.5 - 24.9',
      },
      {
        'min': 25.0,
        'max': 27.0,
        'category': 'Kelebihan BB',
        'color': Colors.orange,
        'desc': 'Berat badan sedikit berlebih. Perbaiki pola makan.',
        'rangeDisplay': '25.0 - 26.9',
      },
      {
        'min': 27.0,
        'max': 30.0,
        'category': 'Obesitas I',
        'color': Colors.red,
        'desc': 'Disarankan untuk diet sehat dan olahraga rutin.',
        'rangeDisplay': '27.0 - 29.9',
      },
      {
        'min': 30.0,
        'max': double.infinity,
        'category': 'Obesitas II',
        'color': Colors.red,
        'desc': 'Segera konsultasikan ke dokter.',
        'rangeDisplay': '≥ 30.0',
      },
    ],
    'Wanita': [
      {
        'min': 0.0,
        'max': 17.0,
        'category': 'Sangat Kurus',
        'color': Colors.red,
        'desc': 'Berat badan sangat kurang. Konsultasikan ke dokter.',
        'rangeDisplay': '< 17.0',
      },
      {
        'min': 17.0,
        'max': 18.5,
        'category': 'Kurus',
        'color': Colors.red,
        'desc': 'Berat badan kurang. Tingkatkan asupan nutrisi.',
        'rangeDisplay': '17.0 - 18.4',
      },
      {
        'min': 18.5,
        'max': 24.0,
        'category': 'Normal',
        'color': Colors.green,
        'desc': 'Berat badan ideal. Pertahankan pola hidup sehat.',
        'rangeDisplay': '18.5 - 23.9',
      },
      {
        'min': 24.0,
        'max': 27.0,
        'category': 'Kelebihan BB',
        'color': Colors.orange,
        'desc': 'Berat badan sedikit berlebih. Atur pola makan.',
        'rangeDisplay': '24.0 - 26.9',
      },
      {
        'min': 27.0,
        'max': 30.0,
        'category': 'Obesitas I',
        'color': Colors.red,
        'desc': 'Disarankan diet sehat dan olahraga rutin.',
        'rangeDisplay': '27.0 - 29.9',
      },
      {
        'min': 30.0,
        'max': double.infinity,
        'category': 'Obesitas II',
        'color': Colors.red,
        'desc': 'Segera konsultasikan ke dokter.',
        'rangeDisplay': '≥ 30.0',
      },
    ],
  };

  void _calculateBMI() {
    FocusScope.of(context).unfocus(); // Sembunyikan keyboard

    final double? berat = double.tryParse(_beratController.text);
    final double? tinggi = double.tryParse(_tinggiController.text);

    if (berat == null || tinggi == null || berat <= 0 || tinggi <= 0) {
      setState(() {
        _result = 'Masukkan nilai yang valid';
        _category = 'Input Error';
        _description = 'Berat (kg) dan Tinggi (cm) harus berupa angka positif.';
        _categoryColor = Colors.pink; // Gunakan aksen warna untuk error
      });
      return;
    }

    final double tinggiMeter = tinggi / 100;
    final double bmi = berat / (tinggiMeter * tinggiMeter);

    setState(() {
      _result = bmi.toStringAsFixed(1);
      _determineBMICategory(bmi);
      // Pindah ke halaman hasil setelah perhitungan
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => BMIResultPage(
            bmiValue: _result,
            category: _category,
            description: _description,
            categoryColor: _categoryColor,
            selectedGender: _selectedGender,
          ),
        ),
      );
    });
  }

  void _determineBMICategory(double bmi) {
    final List<Map<String, dynamic>> categories =
        _bmiCategories[_selectedGender] ?? [];

    final categoryData = categories.firstWhere(
      (cat) => bmi >= cat['min'] && bmi < cat['max'],
      orElse: () => {
        'category': 'Tidak Terdefinisi',
        'desc': 'BMI di luar rentang yang ditentukan.',
        'color': Colors.grey,
      },
    );

    _category = categoryData['category'];
    _description = categoryData['desc'];
    _categoryColor = categoryData['color'];
  }

  void _reset() {
    setState(() {
      _beratController.clear();
      _tinggiController.clear();
      _selectedGender = 'Pria';
      _result = '';
      _category = '';
      _description = '';
      _categoryColor = Colors.grey;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const Icon(Icons.chevron_left), // Sesuai desain
        title: const Text(
          'Kalkulator BMI',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        actions: [
          IconButton(onPressed: _reset, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              // Header Profil (Diadaptasi menjadi Gender Selector)
              _buildGenderHeader(context),

              const SizedBox(height: 30),

              // Input Fields (Diadaptasi menjadi Recent Uploads/Detail)
              _buildInputFields(),

              const SizedBox(height: 30),

              // Tombol Hitung
              _buildCalculateButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGenderHeader(BuildContext context) {
    return Column(
      children: [
        // Avatar (Diganti dengan Icon Gender)
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: MainApp.darkCard,
            shape: BoxShape.circle,
            border: Border.all(color: MainApp.darkAccent, width: 3),
          ),
          child: Icon(
            _selectedGender == 'Pria' ? Icons.male : Icons.female,
            size: 60,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 15),
        Text(
          'Input Data $_selectedGender',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 5),
        // Deskripsi (Diganti dengan Keterangan)
        const Text(
          'Lengkapi data untuk menghitung Indeks Massa Tubuh Anda.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70),
        ),
        const SizedBox(height: 20),
        // Shots Taken dan Followers (Diganti dengan Gender Selector & Tombol)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildStatItem('Gender', _selectedGender, Colors.white70),
            const SizedBox(width: 30),
            Container(
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: MainApp.darkAccent,
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedGender,
                  icon: const Icon(
                    Icons.keyboard_arrow_down,
                    color: Colors.white,
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  dropdownColor: MainApp.darkCard,
                  onChanged: (value) {
                    setState(() {
                      _selectedGender = value!;
                    });
                  },
                  items: ['Pria', 'Wanita']
                      .map(
                        (e) => DropdownMenuItem(
                          value: e,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(e),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInputFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'DATA UTAMA',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white70,
          ),
        ),
        const Divider(color: MainApp.darkCard, thickness: 1.5),
        const SizedBox(height: 10),
        // Berat Badan Input
        TextField(
          controller: _beratController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}$')),
          ],
          decoration: _inputDecoration(
            label: 'Berat Badan',
            hint: 'Contoh: 65.5',
            icon: Icons.monitor_weight,
            suffix: 'KG',
          ),
        ),
        const SizedBox(height: 20),
        // Tinggi Badan Input
        TextField(
          controller: _tinggiController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}$')),
          ],
          decoration: _inputDecoration(
            label: 'Tinggi Badan',
            hint: 'Contoh: 170.5',
            icon: Icons.height,
            suffix: 'CM',
          ),
        ),
      ],
    );
  }

  Widget _buildCalculateButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: ElevatedButton(
        onPressed: _calculateBMI,
        style: ElevatedButton.styleFrom(
          backgroundColor: MainApp.darkAccent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        child: const Text('🎯 HITUNG BMI'),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
    required String suffix,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: MainApp.darkAccent),
      suffixText: suffix,
      filled: true,
      fillColor: MainApp.darkCard,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none, // Hilangkan border default
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: MainApp.darkAccent, width: 2),
      ),
      labelStyle: const TextStyle(color: Colors.white70),
      hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.white70),
        ),
      ],
    );
  }
}

// =================================================================
// 3. BMI RESULT PAGE (ADAPTASI DARI HALAMAN STATS)
// =================================================================

class BMIResultPage extends StatelessWidget {
  final String bmiValue;
  final String category;
  final String description;
  final Color categoryColor;
  final String selectedGender;

  const BMIResultPage({
    super.key,
    required this.bmiValue,
    required this.category,
    required this.description,
    required this.categoryColor,
    required this.selectedGender,
  });

  // Data Kategori BMI (Diambil dari main class agar konsisten)
  static const Map<String, List<Map<String, dynamic>>> _bmiCategories = {
    // Data Kategori Pria
    'Pria': [
      {
        'min': 0.0,
        'max': 18.5,
        'category': 'Kurus',
        'color': Colors.red,
        'desc':
            'Berat badan Anda kurang dari normal. Tingkatkan asupan nutrisi.',
        'rangeDisplay': '< 18.5',
      },
      {
        'min': 18.5,
        'max': 25.0,
        'category': 'Normal',
        'color': Colors.green,
        'desc': 'Berat badan Anda ideal. Pertahankan pola hidup sehat.',
        'rangeDisplay': '18.5 - 24.9',
      },
      {
        'min': 25.0,
        'max': 27.0,
        'category': 'Kelebihan BB',
        'color': Colors.orange,
        'desc': 'Berat badan sedikit berlebih. Perbaiki pola makan.',
        'rangeDisplay': '25.0 - 26.9',
      },
      {
        'min': 27.0,
        'max': 30.0,
        'category': 'Obesitas I',
        'color': Colors.red,
        'desc': 'Disarankan untuk diet sehat dan olahraga rutin.',
        'rangeDisplay': '27.0 - 29.9',
      },
      {
        'min': 30.0,
        'max': double.infinity,
        'category': 'Obesitas II',
        'color': Colors.red,
        'desc': 'Segera konsultasikan ke dokter.',
        'rangeDisplay': '≥ 30.0',
      },
    ],
    // Data Kategori Wanita
    'Wanita': [
      {
        'min': 0.0,
        'max': 17.0,
        'category': 'Sangat Kurus',
        'color': Colors.red,
        'desc': 'Berat badan sangat kurang. Konsultasikan ke dokter.',
        'rangeDisplay': '< 17.0',
      },
      {
        'min': 17.0,
        'max': 18.5,
        'category': 'Kurus',
        'color': Colors.red,
        'desc': 'Berat badan kurang. Tingkatkan asupan nutrisi.',
        'rangeDisplay': '17.0 - 18.4',
      },
      {
        'min': 18.5,
        'max': 24.0,
        'category': 'Normal',
        'color': Colors.green,
        'desc': 'Berat badan ideal. Pertahankan pola hidup sehat.',
        'rangeDisplay': '18.5 - 23.9',
      },
      {
        'min': 24.0,
        'max': 27.0,
        'category': 'Kelebihan BB',
        'color': Colors.orange,
        'desc': 'Berat badan sedikit berlebih. Atur pola makan.',
        'rangeDisplay': '24.0 - 26.9',
      },
      {
        'min': 27.0,
        'max': 30.0,
        'category': 'Obesitas I',
        'color': Colors.red,
        'desc': 'Disarankan diet sehat dan olahraga rutin.',
        'rangeDisplay': '27.0 - 29.9',
      },
      {
        'min': 30.0,
        'max': double.infinity,
        'category': 'Obesitas II',
        'color': Colors.red,
        'desc': 'Segera konsultasikan ke dokter.',
        'rangeDisplay': '≥ 30.0',
      },
    ],
  };

  @override
  Widget build(BuildContext context) {
    // Warna untuk desain gelap
    const Color darkCard = Color(0xFF332A47);
    const Color darkAccent = Color(0xFFE91E63);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => Navigator.pop(context), // Kembali ke halaman input
        ),
        title: Text(
          '${selectedGender}\'s BMI Stats',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Statistik Header (Diadaptasi menjadi Hasil BMI)
            _buildResultHeader(darkCard, darkAccent),

            const SizedBox(height: 20),

            // Tab View (Diadaptasi menjadi Deskripsi & Kategori)
            _buildResultDetail(darkCard),

            const SizedBox(height: 30),

            // Grafik (Diadaptasi menjadi Info Kategori BMI)
            _buildCategoryInfo(darkCard),
          ],
        ),
      ),
    );
  }

  Widget _buildResultHeader(Color darkCard, Color darkAccent) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: darkCard,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('BMI Anda', bmiValue, Colors.white),
              _buildStatItem('Kategori', category, categoryColor),
            ],
          ),
          const SizedBox(height: 20),
          Divider(color: darkAccent.withOpacity(0.5), thickness: 1),
          const SizedBox(height: 10),
          Text(
            'Hasil Perhitungan Anda adalah **$category**. Ini menunjukkan bahwa Anda berada dalam kategori $category.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildResultDetail(Color darkCard) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: darkCard,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rekomendasi Kami',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: const TextStyle(fontSize: 14, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryInfo(Color darkCard) {
    final List<Map<String, dynamic>> categories =
        _bmiCategories[selectedGender] ?? [];

    List<Widget> infoRows = categories.map((cat) {
      return _buildCategoryRow(
        cat['category'] as String,
        cat['rangeDisplay'] as String,
        cat['color'] as Color,
      );
    }).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: darkCard,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rentang BMI $selectedGender',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 15),
          ...infoRows,
        ],
      ),
    );
  }

  Widget _buildCategoryRow(String category, String range, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              category,
              style: const TextStyle(fontSize: 14, color: Colors.white),
            ),
          ),
          Text(
            range,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: Colors.white70),
        ),
      ],
    );
  }
}
