import '../../core/constants/app_assets.dart';
import '../../models/customer.dart';

class CustomerRepository {
  CustomerRepository._();

  static final List<Customer> customers = [
    Customer(
      id: 1,
      name: "Brown Bear",
      idleFrames: [AppAssets.brownBear1, AppAssets.brownBear2],
    ),

    Customer(
      id: 2,
      name: "Panda",
      idleFrames: [AppAssets.panda1, AppAssets.panda2],
    ),

    Customer(
      id: 3,
      name: "Pink Bear",
      idleFrames: [AppAssets.pinkBear1, AppAssets.pinkBear2],
    ),

    Customer(
      id: 4,
      name: "Red Bear",
      idleFrames: [AppAssets.redBear1, AppAssets.redBear2],
    ),

    Customer(
      id: 5,
      name: "White Bear",
      idleFrames: [AppAssets.whiteBear1, AppAssets.whiteBear2],
    ),
  ];
}
