import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:food_rush_tasj/core/constant/stripe_appearce.dart';
import 'package:food_rush_tasj/features/cart/providers/cart_provider.dart';

import '../../category/models/category_model.dart';
class PaymentProvider extends ChangeNotifier{
  PaymentProvider({CartProvider? cartProvider}):_cartProvider=cartProvider;
  final CartProvider? _cartProvider;
// ---------------------------------------------------------------------------
// Payment methods
// ---------------------------------------------------------------------------
static const String cod="cod";
  static const String credit="credit";
  String? _selectedPaymentMethod=credit;
  String? get selectedPaymentMethod=>_selectedPaymentMethod;
  final List<Map<String,String>> _paymentMethods=[
    {'id': credit, 'name': 'Credit card'},
    {'id': cod, 'name': 'Cash on Delivery'},
  ];
  List<Map<String,String>> get paymentMethods=>List.unmodifiable(_paymentMethods);
  bool isSelected(String method)=>_selectedPaymentMethod==method;
  String _errorMessage="";
  String get errorMessage=>_errorMessage;
  String _successMessage="";
  String get successMessage=>_successMessage;
  String _orderId = '';
  String get orderId=>_orderId;
/* selectPaymentMethod start here*/
void selectPaymentMethod(String method){
  if(!_paymentMethods.any((item) => item["id"]==method)) return;
  _selectedPaymentMethod=method;
  _errorMessage="";
  notifyListeners();
}
/* selectPaymentMethod end here*/
/*selectMethod start here*/
void selectMethod(String method)=>selectPaymentMethod(method);
/*selectMethod end here*/
  bool _saveCard = false;
  bool get saveCard=>_saveCard;
/*toggleSaveCard start here*/
void toggleSaveCard(){
  _saveCard=!_saveCard;
  notifyListeners();
}
/*toggleSaveCard end here*/
// ---------------------------------------------------------------------------
// Shipping details
// ---------------------------------------------------------------------------
  String _name = '';
  String _email = '';
  String _phone = '';
  String _address = '';
  String _city = '';
  String _state = '';
  String _postalCode = '';
  String _country = '';
  String get name=>_name;
  String get email=>_email;
  String get phone=>_phone;
  String get address=>_address;
  String get city=>_city;
  String get state=>_state;
  String get postalCode=>_postalCode;
  String get country=>_country;
  bool _paymentReadyForCompletion = false;
  bool _isLoading=false;
  bool get isLoading=>_isLoading;
  static get _secretKey=>dotenv.env["STRIPE_SECRET_KEY"]??"";
  static Map<String,String> get  _header=>{
    'Authorization': 'Bearer $_secretKey',
    'Content-Type': 'application/x-www-form-urlencoded',
  };
  static const String paymentApiUrl = 'https://api.stripe.com/v1/payment_intents';
/*createPaymentIntent start here*/
static Future<Map<String,dynamic>> createPaymentIntent({required double amount, required String currency, int adminFee=0,}
    )async{
  if(_secretKey.isEmpty){
    throw Exception('STRIPE_SECRET_KEY is missing in your .env file.');
  }
  try{
    final int amountInCent = (amount * 100).round();
    final int adminFeeInCent = adminFee * 100;
    final int totalAmountInCent = amountInCent + adminFeeInCent;
    final Map<String,String> body={
      "amount":totalAmountInCent.toString(),
      "currency":currency.toLowerCase(),
      'payment_method_types[]': 'card',
    };
    final Dio _dio=Dio();
    final response=  await _dio.post(paymentApiUrl,data: body,options: Options(
      headers: _header,
      contentType: Headers.formUrlEncodedContentType,
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      connectTimeout: const Duration(seconds: 30),
    ),
    );
    if(response.statusCode!=200){
      throw Exception("Stripe Error: ${response.data}");
    }
    final data=response.data;
    if(data is !Map<String,dynamic>){
      throw Exception('Invalid response from Stripe.');
    }
    return data;
  }
  on DioException catch(e){
    throw Exception("Dio Error:${e.response?.data??e.message}");
  }
  catch(e){
    throw Exception('Error creating payment intent: $e');
  }
}
/*createPaymentIntent end here*/
/*processPayment start here*/
 Future<bool> processPayment({required double amount}) async{
   if(_isLoading) return false;
if(_selectedPaymentMethod==null){
  _errorMessage = 'Please select a payment method.';
  notifyListeners();
  return false;
}
if(amount<=0||!amount.isFinite){
  _errorMessage = 'Your order total must be greater than zero.';
  notifyListeners();
  return false;
}
_isLoading=true;
_errorMessage="";
_successMessage="";
_paymentReadyForCompletion=false;
_orderId = 'ORD-${DateTime.now().millisecondsSinceEpoch}';
notifyListeners();
try{
  if(_selectedPaymentMethod==cod){
    await Future.delayed(const Duration(seconds: 1));
    _paymentReadyForCompletion=true;
    _successMessage = 'Order placed. Payment is due on delivery.';
    return true;
  }
  if(_selectedPaymentMethod==credit){
final success= await _processPaymentSheet(amount:amount);
if(success){
  _paymentReadyForCompletion=true;
  _successMessage = 'Payment successful.';
}
else{
  _orderId="";
}
return success;
  }
  _orderId="";
  _successMessage = 'Payment successful.';
  return false;
}
    catch(e,stackTrace){
      debugPrint('Payment error: $e');
      debugPrintStack(stackTrace: stackTrace);
      _orderId = '';
      _errorMessage = 'Payment failed. Please try again.';
      return false;
    }
    finally{
  _isLoading=false;
  notifyListeners();
    }
  }
/*processPayment end here*/
  /*_processPaymentSheet start here*/
 Future<bool> _processPaymentSheet({required double amount})async {
   try{
     if(Stripe.publishableKey.isEmpty){
       throw Exception('Stripe publishable key is not configured.');
     }
     final paymentIntentData= await createPaymentIntent(amount: amount, currency: "usd",adminFee: 0);
     if(!paymentIntentData.containsKey("client_secret") || paymentIntentData["client_secret"]==null){
       throw Exception('Error creating payment intent');
     }
     await Stripe.instance.initPaymentSheet(

       paymentSheetParameters: SetupPaymentSheetParameters(
         appearance: StripeAppearance.foodRush,
         primaryButtonLabel: "Pay \$${amount.toStringAsFixed(2)}",
         paymentIntentClientSecret:
         paymentIntentData['client_secret'] as String,
         style: ThemeMode.light,
         merchantDisplayName: 'FoodRush',
         billingDetails: BillingDetails(
           name: _name.trim(),
           email: _email.trim(),
           phone: _phone.trim(),
           address: Address(
             line1: _address.trim(),
             line2: '',
             city: _city.trim(),
             state: _state.trim(),
             postalCode: _postalCode.trim(),
             country: _country.trim().toUpperCase(),
           ),
         ),
       ),
     );
   await Stripe.instance.presentPaymentSheet();
     return true;
   }
   on StripeException  catch(e){
     if(e.error.code==FailureCode.Canceled){
       _errorMessage = 'Payment cancelled.';
     }
     else{
       _errorMessage =
       'Payment failed: ${e.error.localizedMessage ?? 'Unknown error'}';
     }
     return false;
   }
   catch(e,stackTrace){
     debugPrint('Stripe payment error: $e');
     debugPrintStack(stackTrace: stackTrace);
     _errorMessage = 'An error occurred: $e';
     return false;
   }
 }
/*_processPaymentSheet end here*/
  // ---------------------------------------------------------------------------
// Complete order
// ---------------------------------------------------------------------------
  Future<Map<String,dynamic>?> completeOrder({CartProvider? cartProvider})async{
    final cart=cartProvider?? _cartProvider;
    if(cart==null){
      _errorMessage = 'CartProvider was not provided.';
      notifyListeners();
      return null;
    }
    if(!_paymentReadyForCompletion||_orderId.isEmpty){
  _errorMessage = 'Please complete checkout before placing the order.';
  notifyListeners();
  return null;
}
    try{
      final orderData = <String, dynamic>{
        'order_id': _orderId,
        'customer': {
          'name': _name,
          'email': _email,
          'phone': _phone,
        },
        'shipping': {
          'address': _address,
          'city': _city,
          'state': _state,
          'postalCode': _postalCode,
          'country': _country.toUpperCase(),
        },
        'payment': {
          'method': _selectedPaymentMethod,
          'amount': cart.totalPrice,
          'currency': 'usd',
          'saveCardPreference': _saveCard,
        },
        'items': cart.items.map((Items item) {
          final price = item.price ?? 0.0;
          return <String, dynamic>{
            'product_name': item.name,
            'quantity': item.qty,
            'price': price,
            'total': price * item.qty,
          };
        }).toList(),
        'subtotal': cart.subTotal,
        'taxes': cart.taxes,
        'delivery_fee': cart.deliveryFee,
        'total': cart.totalPrice,
        'orderDate': DateTime.now().toIso8601String(),
      };
      await Future.delayed(const Duration(seconds: 2));
      debugPrint('Order Completed: $orderData');
      cart.clearCart();
      _successMessage = 'Order completed successfully.';
      _paymentReadyForCompletion=false;
      _resetForm(notify: false);
      notifyListeners();
    return orderData;
    }
    catch(e, stackTrace){
      debugPrint('Order completion error: $e');
      debugPrintStack(stackTrace: stackTrace);
      _errorMessage = 'Failed to complete the order.';
      notifyListeners();
      return null;
    }
  }
  // ---------------------------------------------------------------------------
// Complete order
// ---------------------------------------------------------------------------
/*_resetForm start here*/
void _resetForm({bool notify=true}){
  _name = '';
  _email = '';
  _phone = '';
  _address = '';
  _city = '';
  _state = '';
  _postalCode = '';
  _country = '';
  _saveCard = false;
  _selectedPaymentMethod=credit;
  _orderId="";
  _errorMessage="";
  _paymentReadyForCompletion=false;
  if(notify) notifyListeners();
}
/*_resetForm end here*/
}