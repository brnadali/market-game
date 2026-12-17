import '../../models/product.dart';
import '../constants/app_assets.dart';

class ProductRepository {
  ProductRepository._();

  static final List<Product> products = [
    // ============================================================
    // FREE MODE - BAŞLANGIÇ
    // ============================================================
    //
    // Free Mode ilk açıldığında sadece bu 5 ürün kullanılabilir.
    //
    // completedOrders = 0
    //
    // Bacon
    // Bell Pepper
    // Cereal
    // Coffee
    // Cookies
    //
    // ============================================================
    Product(
      id: 1,
      name: "Bacon",
      imagePath: AppAssets.bacon,
      score: 1,
      unlockLevel: 1,
      freeUnlockOrder: 0,
    ),

    Product(
      id: 2,
      name: "Bell Pepper",
      imagePath: AppAssets.bellPepper,
      score: 1,
      unlockLevel: 1,
      freeUnlockOrder: 0,
    ),

    Product(
      id: 3,
      name: "Cereal",
      imagePath: AppAssets.cereal,
      score: 1,
      unlockLevel: 1,
      freeUnlockOrder: 0,
    ),

    Product(
      id: 4,
      name: "Coffee",
      imagePath: AppAssets.coffee,
      score: 1,
      unlockLevel: 1,
      freeUnlockOrder: 0,
    ),

    Product(
      id: 5,
      name: "Cookies",
      imagePath: AppAssets.cookies,
      score: 1,
      unlockLevel: 1,
      freeUnlockOrder: 0,
    ),

    // ============================================================
    // LEVEL 2
    // FREE MODE -> 5 SİPARİŞ
    // ============================================================
    Product(
      id: 6,
      name: "Detergent",
      imagePath: AppAssets.detergent,
      score: 1,
      unlockLevel: 2,
      freeUnlockOrder: 5,
    ),

    Product(
      id: 7,
      name: "Egg Box",
      imagePath: AppAssets.eggBox,
      score: 1,
      unlockLevel: 2,
      freeUnlockOrder: 5,
    ),

    // ============================================================
    // LEVEL 3
    // FREE MODE -> 10 SİPARİŞ
    // ============================================================
    Product(
      id: 8,
      name: "Fish",
      imagePath: AppAssets.fish,
      score: 1,
      unlockLevel: 3,
      freeUnlockOrder: 10,
    ),

    Product(
      id: 9,
      name: "American Cheese",
      imagePath: AppAssets.americanCheese,
      score: 1,
      unlockLevel: 3,
      freeUnlockOrder: 10,
    ),

    // ============================================================
    // LEVEL 4
    // FREE MODE -> 15 SİPARİŞ
    // ============================================================
    Product(
      id: 10,
      name: "Banana",
      imagePath: AppAssets.banana,
      score: 1,
      unlockLevel: 4,
      freeUnlockOrder: 15,
    ),

    Product(
      id: 11,
      name: "Cabbage",
      imagePath: AppAssets.cabbage,
      score: 1,
      unlockLevel: 4,
      freeUnlockOrder: 15,
    ),

    // ============================================================
    // LEVEL 5
    // FREE MODE -> 20 SİPARİŞ
    // ============================================================
    Product(
      id: 12,
      name: "Cooking Oil",
      imagePath: AppAssets.cookingOil,
      score: 1,
      unlockLevel: 5,
      freeUnlockOrder: 20,
    ),

    Product(
      id: 13,
      name: "Flour",
      imagePath: AppAssets.flour,
      score: 1,
      unlockLevel: 5,
      freeUnlockOrder: 20,
    ),

    // ============================================================
    // LEVEL 6
    // FREE MODE -> 25 SİPARİŞ
    // ============================================================
    Product(
      id: 14,
      name: "Fruit Cocktail",
      imagePath: AppAssets.fruitCocktailCan,
      score: 1,
      unlockLevel: 6,
      freeUnlockOrder: 25,
    ),

    Product(
      id: 15,
      name: "Grape Soda",
      imagePath: AppAssets.grapeSoda,
      score: 1,
      unlockLevel: 6,
      freeUnlockOrder: 25,
    ),

    // ============================================================
    // LEVEL 7
    // FREE MODE -> 30 SİPARİŞ
    // ============================================================
    Product(
      id: 16,
      name: "Green Apple",
      imagePath: AppAssets.greenApple,
      score: 1,
      unlockLevel: 7,
      freeUnlockOrder: 30,
    ),

    Product(
      id: 17,
      name: "Strawberry Jam",
      imagePath: AppAssets.jamStrawberry,
      score: 1,
      unlockLevel: 7,
      freeUnlockOrder: 30,
    ),

    Product(
      id: 18,
      name: "Ketchup",
      imagePath: AppAssets.ketchup,
      score: 1,
      unlockLevel: 7,
      freeUnlockOrder: 30,
    ),

    // ============================================================
    // LEVEL 8
    // FREE MODE -> 35 SİPARİŞ
    // ============================================================
    Product(
      id: 19,
      name: "Light Bulb",
      imagePath: AppAssets.lightBulb,
      score: 1,
      unlockLevel: 8,
      freeUnlockOrder: 35,
    ),

    Product(
      id: 20,
      name: "Marshmallows",
      imagePath: AppAssets.marshmallows,
      score: 1,
      unlockLevel: 8,
      freeUnlockOrder: 35,
    ),

    // ============================================================
    // LEVEL 9
    // FREE MODE -> 40 SİPARİŞ
    // ============================================================
    Product(
      id: 21,
      name: "Milk Bottle",
      imagePath: AppAssets.milkBottle,
      score: 1,
      unlockLevel: 9,
      freeUnlockOrder: 40,
    ),

    Product(
      id: 22,
      name: "Milk Chocolate",
      imagePath: AppAssets.milkChocolate,
      score: 1,
      unlockLevel: 9,
      freeUnlockOrder: 40,
    ),

    Product(
      id: 23,
      name: "Mustard",
      imagePath: AppAssets.mustard,
      score: 1,
      unlockLevel: 9,
      freeUnlockOrder: 40,
    ),

    // ============================================================
    // LEVEL 10
    // FREE MODE -> 45 SİPARİŞ
    // ============================================================
    Product(
      id: 24,
      name: "Orange Juice",
      imagePath: AppAssets.orangeJuice,
      score: 1,
      unlockLevel: 10,
      freeUnlockOrder: 45,
    ),

    Product(
      id: 25,
      name: "Peanut Butter",
      imagePath: AppAssets.peanutButter,
      score: 1,
      unlockLevel: 10,
      freeUnlockOrder: 45,
    ),

    Product(
      id: 26,
      name: "Plain Yogurt",
      imagePath: AppAssets.plainYogurt,
      score: 1,
      unlockLevel: 10,
      freeUnlockOrder: 45,
    ),

    Product(
      id: 27,
      name: "Potato",
      imagePath: AppAssets.potato,
      score: 1,
      unlockLevel: 10,
      freeUnlockOrder: 45,
    ),

    Product(
      id: 28,
      name: "Potato Chips",
      imagePath: AppAssets.potatoChips,
      score: 1,
      unlockLevel: 10,
      freeUnlockOrder: 45,
    ),

    Product(
      id: 29,
      name: "Red Apple",
      imagePath: AppAssets.redApple,
      score: 1,
      unlockLevel: 10,
      freeUnlockOrder: 45,
    ),

    Product(
      id: 30,
      name: "White Cheese",
      imagePath: AppAssets.whiteCheese,
      score: 1,
      unlockLevel: 10,
      freeUnlockOrder: 45,
    ),
  ];
}
