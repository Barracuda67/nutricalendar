import 'package:flutter/material.dart';
import 'package:date_picker_timeline/date_picker_timeline.dart' as timeline;
import 'package:date_picker_plus/date_picker_plus.dart' as plus;

enum UserType { weightLossMen, weightLossWomen, weightGainMen, weightGainWomen }

class MealItem {
  String name;
  Map<String, double> nutritionImpact;

  MealItem({required this.name, required this.nutritionImpact});
}

// Meal plans (percentages of daily goal)
final mealPlans = {
  UserType.weightLossMen: {
    "Breakfast": [
      MealItem(name: "2 boiled eggs", nutritionImpact: {"proteins": 0.30, "fats": 0.35, "salt": 0.4}),
      MealItem(name: "1 seasonal fruit", nutritionImpact: {"carbs": 0.2, "vitamins": 0.45}),
      MealItem(name: "Handful of soaked chickpeas", nutritionImpact: {"carbs": 0.2, "proteins": 0.05}),
    ],
    "Lunch": [
      MealItem(name: "1.5–2 cups rice", nutritionImpact: {"carbs": 0.25}),
      MealItem(name: "1 cup dal", nutritionImpact: {"proteins": 0.15, "carbs": 0.15, "salt": 0.15}),
      MealItem(name: "100g fish or chicken", nutritionImpact: {"proteins": 0.2, "fats": 0.3, "salt": 0.15}),
      MealItem(name: "Seasonal mixed vegetables", nutritionImpact: {"carbs": 0.05, "vitamins": 0.45}),
    ],
    "Dinner": [
      MealItem(name: "1–2 cups rice", nutritionImpact: {"carbs": 0.15}),
      MealItem(name: "Dal & mixed vegetables", nutritionImpact: {"proteins": 0.15, "vitamins": 0.1}),
      MealItem(name: "1 piece fish or chicken", nutritionImpact: {"proteins": 0.15, "fats": 0.35, "salt": 0.30}),
    ],
  },
  UserType.weightGainMen: {
    "Breakfast": [
      MealItem(name: "2 eggs brown bread sandwich", nutritionImpact: {"carbs": 0.15, "proteins": 0.25, "fats": 0.2, "salt": 0.2}),
      MealItem(name: "1 cup milk", nutritionImpact: {"proteins": 0.1, "fats": 0.05, "carbs": 0.05}),
      MealItem(name: "3 cashews + 4 almonds + 2 walnuts", nutritionImpact: {"fats": 0.15, "vitamins": 0.1}),
    ],
    "Lunch": [
      MealItem(name: "1 cup arhar dal", nutritionImpact: {"proteins": 0.15, "carbs": 0.1, "salt": 0.15}),
      MealItem(name: "1 cup potato curry", nutritionImpact: {"carbs": 0.2, "fats": 0.15, "salt": 0.15}),
      MealItem(name: "3 chapatti", nutritionImpact: {"carbs": 0.15}),
      MealItem(name: "½ cup rice", nutritionImpact: {"carbs": 0.05}),
      MealItem(name: "½ cup curd", nutritionImpact: {"proteins": 0.05, "fats": 0.05}),
      MealItem(name: "Salad", nutritionImpact: {"vitamins": 0.1}),
    ],
    "Dinner": [
      MealItem(name: "1.5 cup chicken curry", nutritionImpact: {"proteins": 0.2, "fats": 0.15, "salt": 0.2}),
      MealItem(name: "3 chapatti", nutritionImpact: {"carbs": 0.15}),
      MealItem(name: "Salad", nutritionImpact: {"vitamins": 0.1}),
    ],
  },
};

// Point women types to men plans for now
final mealPlansFixed = {
  UserType.weightLossMen: mealPlans[UserType.weightLossMen]!,
  UserType.weightLossWomen: mealPlans[UserType.weightLossMen]!,
  UserType.weightGainMen: mealPlans[UserType.weightGainMen]!,
  UserType.weightGainWomen: mealPlans[UserType.weightGainMen]!,
};

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  var selectedDate = DateTime.now();
  var startDate = DateTime.now();
  late UserType currentUserType;

  Map<String, Map<String, double>> dailyProgress = {};
  Map<String, Map<String, List<bool>>> dailyChecked = {};

  Map<String, double> initEmptyProgress() => {
        "carbs": 0,
        "proteins": 0,
        "fats": 0,
        "vitamins": 0,
        "salt": 0,
      };

  @override
  void initState() {
    super.initState();
    currentUserType = UserType.weightLossMen;
  }

  @override
  Widget build(BuildContext context) {
    var cleandate = selectedDate.toString().split(' ').first;

    final mealsToday = mealPlansFixed[currentUserType]!;

    // Initialize daily progress if not exists
    if (!dailyProgress.containsKey(cleandate)) {
      dailyProgress[cleandate] = initEmptyProgress();
    }

    // Initialize daily checked if not exists
    if (!dailyChecked.containsKey(cleandate)) {
      dailyChecked[cleandate] = {};
      mealsToday.forEach((mealType, items) {
        dailyChecked[cleandate]![mealType] = List.filled(items.length, false);
      });
    }

    final progressToday = dailyProgress[cleandate]!;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.white,
          elevation: 3,
          shadowColor: Colors.black26,
          titleSpacing: 0,
          title: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: timeline.DatePicker(
                      startDate,
                      initialSelectedDate: selectedDate,
                      selectionColor: Colors.blueAccent,
                      selectedTextColor: Colors.white,
                      daysCount: 100,
                      dateTextStyle: const TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                      dayTextStyle: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                      monthTextStyle: const TextStyle(
                        color: Colors.black45,
                        fontSize: 12,
                      ),
                      onDateChange: (date) {
                        setState(() {
                          selectedDate = date;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: Colors.blue.shade100,
                    child: IconButton(
                      icon: const Icon(Icons.calendar_today, color: Colors.blueAccent),
                      onPressed: () async {
                        final picked = await showDialog<DateTime>(
                          context: context,
                          builder: (context) {
                            return Dialog(
                              insetPadding: const EdgeInsets.symmetric(horizontal: 16),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: MediaQuery.of(context).size.width * 0.9,
                                  maxHeight: MediaQuery.of(context).size.height * 0.7,
                                ),
                                child: plus.DatePicker(
                                  minDate: DateTime(2020, 1, 1),
                                  maxDate: DateTime(2030, 12, 31),
                                  initialDate: selectedDate,
                                  onDateSelected: (date) {
                                    Navigator.of(context).pop(date);
                                  },
                                ),
                              ),
                            );
                          },
                        );
                        if (picked != null) {
                          setState(() {
                            startDate = picked;
                            selectedDate = picked;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Nutrient Progress
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              margin: const EdgeInsets.only(bottom: 20),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    buildProgressRow(Icons.local_pizza, "Carbs", progressToday["carbs"] ?? 0),
                    buildProgressRow(Icons.fitness_center, "Proteins", progressToday["proteins"] ?? 0),
                    buildProgressRow(Icons.fastfood, "Fat", progressToday["fats"] ?? 0),
                    buildProgressRow(Icons.local_hospital, "Vitamins", progressToday["vitamins"] ?? 0),
                    buildProgressRow(Icons.spa, "Salt", progressToday["salt"] ?? 0),
                  ],
                ),
              ),
            ),

            const Text("Meals", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            ...mealsToday.entries.map(
              (entry) => buildMealExpansionTile(entry.key, entry.value, cleandate),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildProgressRow(IconData icon, String label, double value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.blueAccent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            Text("${(value * 100).toStringAsFixed(0)}%", style: const TextStyle(fontSize: 16)),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: value,
          minHeight: 10,
          backgroundColor: Colors.grey.shade200,
          valueColor: const AlwaysStoppedAnimation(Colors.blueAccent),
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  Widget buildMealExpansionTile(String category, List<MealItem> items, String date) {
    IconData icon;
    switch (category) {
      case "Breakfast":
        icon = Icons.free_breakfast;
        break;
      case "Lunch":
        icon = Icons.lunch_dining;
        break;
      case "Dinner":
        icon = Icons.dinner_dining;
        break;
      default:
        icon = Icons.restaurant;
    }

    final checkedList = dailyChecked[date]![category]!;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ExpansionTile(
        leading: Icon(icon, color: Colors.orangeAccent),
        title: Text(category, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        children: List.generate(items.length, (index) {
          final item = items[index];
          return CheckboxListTile(
            value: checkedList[index],
            title: Text(item.name),
            onChanged: (checked) {
              setState(() {
                checkedList[index] = checked ?? false;
                final progress = dailyProgress[date] ?? initEmptyProgress();

                item.nutritionImpact.forEach((nutrient, impact) {
                  if (checkedList[index]) {
                    progress[nutrient] = (progress[nutrient]! + impact).clamp(0.0, 1.0);
                  } else {
                    progress[nutrient] = (progress[nutrient]! - impact).clamp(0.0, 1.0);
                  }
                });

                dailyProgress[date] = progress;
              });
            },
          );
        }),
      ),
    );
  }
}
