class FinanceCategory {
  final String id;
  final String label;
  final String assetPath;

  const FinanceCategory({
    required this.id,
    required this.label,
    required this.assetPath,
  });

  static FinanceCategory? fromId(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final category in kFinanceCategories) {
      if (category.id == id) return category;
    }
    return null;
  }
}

const List<FinanceCategory> kFinanceCategories = [
  FinanceCategory(
    id: 'accounting',
    label: 'Accounting',
    assetPath: 'assets/finance_categories/accounting.svg',
  ),
  FinanceCategory(
    id: 'alcohol',
    label: 'Alcohol',
    assetPath: 'assets/finance_categories/alcohol.svg',
  ),
  FinanceCategory(
    id: 'analysis',
    label: 'Analysis',
    assetPath: 'assets/finance_categories/analysis.svg',
  ),
  FinanceCategory(
    id: 'budget',
    label: 'Budget',
    assetPath: 'assets/finance_categories/budget.svg',
  ),
  FinanceCategory(
    id: 'clothing',
    label: 'Clothing',
    assetPath: 'assets/finance_categories/clothing.svg',
  ),
  FinanceCategory(
    id: 'coffee',
    label: 'Coffee',
    assetPath: 'assets/finance_categories/coffee.svg',
  ),
  FinanceCategory(
    id: 'creditcard',
    label: 'Credit Card',
    assetPath: 'assets/finance_categories/creditcard.svg',
  ),
  FinanceCategory(
    id: 'education',
    label: 'Education',
    assetPath: 'assets/finance_categories/education.svg',
  ),
  FinanceCategory(
    id: 'electricity',
    label: 'Electricity',
    assetPath: 'assets/finance_categories/electricity.svg',
  ),
  FinanceCategory(
    id: 'entertainment',
    label: 'Entertainment',
    assetPath: 'assets/finance_categories/entertainment.svg',
  ),
  FinanceCategory(
    id: 'fastfood',
    label: 'Fast Food',
    assetPath: 'assets/finance_categories/fastfood.svg',
  ),
  FinanceCategory(
    id: 'fruit',
    label: 'Fruit',
    assetPath: 'assets/finance_categories/fruit.svg',
  ),
  FinanceCategory(
    id: 'fuel',
    label: 'Fuel',
    assetPath: 'assets/finance_categories/fuel.svg',
  ),
  FinanceCategory(
    id: 'gift',
    label: 'Gift',
    assetPath: 'assets/finance_categories/gift.svg',
  ),
  FinanceCategory(
    id: 'groceries',
    label: 'Groceries',
    assetPath: 'assets/finance_categories/groceries.svg',
  ),
  FinanceCategory(
    id: 'gym',
    label: 'Gym',
    assetPath: 'assets/finance_categories/gym.svg',
  ),
  FinanceCategory(
    id: 'hobby',
    label: 'Hobby',
    assetPath: 'assets/finance_categories/hobby.svg',
  ),
  FinanceCategory(
    id: 'income',
    label: 'Income',
    assetPath: 'assets/finance_categories/income.svg',
  ),
  FinanceCategory(
    id: 'insurance',
    label: 'Insurance',
    assetPath: 'assets/finance_categories/insurance.svg',
  ),
  FinanceCategory(
    id: 'investments',
    label: 'Investments',
    assetPath: 'assets/finance_categories/investments.svg',
  ),
  FinanceCategory(
    id: 'laundry',
    label: 'Laundry',
    assetPath: 'assets/finance_categories/laundry.svg',
  ),
  FinanceCategory(
    id: 'magazine',
    label: 'Magazine',
    assetPath: 'assets/finance_categories/magazine.svg',
  ),
  FinanceCategory(
    id: 'meat',
    label: 'Meat',
    assetPath: 'assets/finance_categories/meat.svg',
  ),
  FinanceCategory(
    id: 'medical',
    label: 'Medical',
    assetPath: 'assets/finance_categories/medical.svg',
  ),
  FinanceCategory(
    id: 'mortgage',
    label: 'Mortgage',
    assetPath: 'assets/finance_categories/mortgage.svg',
  ),
  FinanceCategory(
    id: 'movie',
    label: 'Movie',
    assetPath: 'assets/finance_categories/movie.svg',
  ),
  FinanceCategory(
    id: 'music',
    label: 'Music',
    assetPath: 'assets/finance_categories/music.svg',
  ),
  FinanceCategory(
    id: 'parking',
    label: 'Parking',
    assetPath: 'assets/finance_categories/parking.svg',
  ),
  FinanceCategory(
    id: 'salon',
    label: 'Salon',
    assetPath: 'assets/finance_categories/salon.svg',
  ),
  FinanceCategory(
    id: 'shopping',
    label: 'Shopping',
    assetPath: 'assets/finance_categories/shopping.svg',
  ),
  FinanceCategory(
    id: 'snacks',
    label: 'Snacks',
    assetPath: 'assets/finance_categories/snacks.svg',
  ),
  FinanceCategory(
    id: 'spa',
    label: 'Spa',
    assetPath: 'assets/finance_categories/spa.svg',
  ),
  FinanceCategory(
    id: 'toys',
    label: 'Toys',
    assetPath: 'assets/finance_categories/toys.svg',
  ),
  FinanceCategory(
    id: 'transport',
    label: 'Transport',
    assetPath: 'assets/finance_categories/transport.svg',
  ),
  FinanceCategory(
    id: 'travel',
    label: 'Travel',
    assetPath: 'assets/finance_categories/travel.svg',
  ),
  FinanceCategory(
    id: 'wallet',
    label: 'Wallet',
    assetPath: 'assets/finance_categories/wallet.svg',
  ),
];
