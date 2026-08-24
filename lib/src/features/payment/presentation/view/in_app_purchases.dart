import 'dart:async';
import 'dart:io';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:general/src/core/index.dart';
import 'package:general/src/features/payment/presentation/bloc/goole_pay_bloc/goole_pay_bloc.dart';
import 'package:general/src/features/payment/presentation/bloc/goole_pay_bloc/goole_pay_event.dart';

class PurchaseService {
  final InAppPurchase connection = InAppPurchase.instance;

  ProductDetailsResponse? result;

  Future<void> handlePurchaseUpdates(List<PurchaseDetails> detailsList) async {
    for (PurchaseDetails purchaseDetails in detailsList) {
      if (purchaseDetails.status == PurchaseStatus.pending) {
        Methods.showToast(navKey.currentState!.context, isLoading: true);
      } else {
        // Navigator.pop(navKey.currentState!.context);
      }
      if (purchaseDetails.status == PurchaseStatus.purchased) {
        await acknowledgePurchase(purchaseDetails).then((value) {
          if (Platform.isAndroid) {
            di<GooglePayBloc>().add(GooglePayEvent(
                purchaseToken:
                    purchaseDetails.verificationData.serverVerificationData,
                productId: purchaseDetails.productID));
          } else {
            // di<PayBloc>(
            //         getIt<NavigationService>().navigatorKey.currentContext!)
            //     .add(ApplePayNow(
            //         data: purchaseDetails
            //             .verificationData.serverVerificationData
            //             .toString()));
          }
        });
      } else if (purchaseDetails.status == PurchaseStatus.error) {
        Methods.printLog("status error: ${purchaseDetails.error?.message}");
      }
    }
  }

  Future<void> acknowledgePurchase(PurchaseDetails purchaseDetails) async {
    try {
      if (purchaseDetails.pendingCompletePurchase) {
        await InAppPurchase.instance.completePurchase(purchaseDetails);
      }
    } catch (e) {
      Methods.printLog("acknowledge_purchase error $e");
    }
  }

  Future<void> buyProduct(ProductDetails? product) async {
    final PurchaseParam purchaseParam = PurchaseParam(productDetails: product!);
    try {
      await connection.buyConsumable(purchaseParam: purchaseParam);
    } catch (e) {
      Methods.showToast(
        navKey.currentState!.context,
        message: '$e',
        isError: true,
      );
    }
  }
}
