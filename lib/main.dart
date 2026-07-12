import 'package:flutter/material.dart';
import 'ai_service.dart';
import 'nutrition_model.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // Premium Dark Cybernetic Theme
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color.fromARGB(255, 0, 0, 0), // Deep Slate Blue
        colorScheme: const ColorScheme.dark(
          primary: Color.fromARGB(255, 0, 0, 0), // Emerald Neon Green
          secondary: Color.fromARGB(255, 204, 9, 9), // Electric Cyber Blue
          surface: Color.fromARGB(255, 0, 0, 0), // Card Slate
        ),
        useMaterial3: true,
      ),
      home: const NutritionScreen(),
    );
  }
}

class NutritionScreen extends StatefulWidget {
  const NutritionScreen({super.key});

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  final TextEditingController _searchController = TextEditingController();
  final AIService _service = AIService();
  
  NutritionInfo? _infoResult;
  bool _isLoading = false;
  String? _errorMessage;

  void _processAnalysis() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _isLoading = true;
      _infoResult = null;
      _errorMessage = null;
    });

    try {
      final output = await _service.fetchNutrition(query);
      setState(() {
        _infoResult = output;
        _isLoading = false;
      });
    } catch (error) {
      setState(() {
        _errorMessage = error.toString().replaceAll("Exception: ", "");
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(0, 14, 54, 72),
        elevation: 0,
        title: const Text(
          '⌊Nʋʈʀɪ_BOT⌉',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            letterSpacing: 2.0,
            color: Color.fromARGB(255, 225, 255, 0),
            shadows: [
              Shadow(color: Color.fromARGB(255, 117, 116, 116), blurRadius: 12), // FIXED: Changed emerald to green
            ],
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
        child: Column(
          children: [
            const SizedBox(height: 10),
            // Premium Floating Search Bar
            Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  )
                ],
              ),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.white, fontSize: 16),
                decoration: InputDecoration(
                  labelText: 'let me know name of food ?',
                  labelStyle: TextStyle(color: const Color.fromARGB(255, 255, 0, 0)),
                  hintText: 'e.g., 2 boiled eggs, 100g chicken rice',
                  hintStyle: TextStyle(color: const Color.fromARGB(255, 255, 255, 255)),
                  prefixIcon: const Icon(Icons.blur_on, color: Color.fromARGB(255, 255, 0, 0)),
                  filled: true,
                  fillColor: const Color.fromARGB(255, 0, 0, 0),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: Color.fromARGB(255, 255, 255, 255), width: 2), // FIXED: Explicit Color hex instead of slate
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: Color.fromARGB(255, 255, 255, 255), width: 2),
                  ),
                  suffixIcon: Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Color.fromARGB(255, 255, 0, 0),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.bolt, color: Colors.white),
                        onPressed: _processAnalysis,
                      ),
                    ),
                  ),
                ),
                onSubmitted: (_) => _processAnalysis(),
              ),
            ),
            const SizedBox(height: 40),
            
            // Content State Handling
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.only(top: 60.0),
                  child: CircularProgressIndicator(strokeWidth: 5),
                ),
              )
            else if (_errorMessage != null)
              _buildErrorDisplay()
            else if (_infoResult != null)
              _buildMacroDashboard(_infoResult!)
            else
              _buildEmptyState(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center( // FIXED: Added const modifier
      child: Padding(
        padding: EdgeInsets.only(top: 80.0),
        child: Column(
          children: [
            Icon(Icons.fastfood_outlined, size: 80, color: Color.fromARGB(255, 255, 0, 0)), // FIXED: Hex color for slate decoration
            SizedBox(height: 16),
            Text(
              'Awaiting Input Engine...',
              style: TextStyle(color: Color.fromARGB(255, 255, 255, 255), fontSize: 16, fontWeight: FontWeight.bold), // FIXED: Hex color
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorDisplay() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 255, 17, 0).withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Text(
        _errorMessage!,
        style: const TextStyle(color: Color.fromARGB(255, 255, 0, 0), fontWeight: FontWeight.bold),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildMacroDashboard(NutritionInfo data) {
    return Column(
      children: [
        // Food Header Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 14, 14, 14),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color.fromARGB(255, 250, 0, 0)), // FIXED: Hex color
          ),
          child: Text(
            data.foodName.toUpperCase(),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 35),
        
        // Total Calories Glowing Neon Ring
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color.fromARGB(255, 166, 160, 160).withOpacity(0.15),
                    blurRadius: 30,
                    spreadRadius: 10,
                  )
                ],
              ),
            ),
            SizedBox(
              width: 160,
              height: 160,
              child: CircularProgressIndicator(
                value: (data.calories / 2000).clamp(0.0, 1.0),
                strokeWidth: 14,
                backgroundColor: const Color.fromARGB(255, 0, 0, 0), // FIXED: Hex color
                color: const Color.fromARGB(255, 255, 0, 0),
                strokeCap: StrokeCap.round,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${data.calories}',
                  style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: Colors.white),
                ),
                const Text(
                  'TOTAL KCAL',
                  style: TextStyle(color: Color.fromARGB(255, 255, 255, 255), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
              ],
            )
          ],
        ),
        const SizedBox(height: 40),
        
        // Modern Grid Rows for Macronutrients
        _buildMacroCard('PROTEIN', data.protein, const Color.fromARGB(255, 26, 255, 0), 'g', Icons.fitness_center),
        _buildMacroCard('CARBS', data.carbs, const Color.fromARGB(255, 255, 242, 0), 'g', Icons.grain),
        _buildMacroCard('FATS', data.fat, const Color.fromARGB(255, 1, 255, 247), 'g', Icons.opacity), // FIXED: Changed Colors.redAccent to standard argument mapping below
      ],
    );
  }

  Widget _buildMacroCard(String title, double value, Color accentColor, String unit, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 0, 0, 0),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color.fromARGB(255, 255, 255, 255)), // FIXED: Hex color
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, color: accentColor, size: 20),
                  const SizedBox(width: 10),
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 0.5, color: Colors.grey),
                  ),
                ],
              ),
              Text(
                '${value.toStringAsFixed(1)}$unit',
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (value / 100).clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: const Color.fromARGB(255, 105, 6, 6), // FIXED: Hex color
              color: accentColor,
            ),
          ),
        ],
      ),
    );
  }
}