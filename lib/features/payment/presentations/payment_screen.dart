import 'package:food_rush_tasj/core/utils/snackbar_utils.dart';
import 'package:food_rush_tasj/features/payment/providers/payment_provider.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';

import '../../../core/constant/app_colors.dart';
import '../../../core/constant/app_images.dart';
import '../../cart/providers/cart_provider.dart';
class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(create: (context) => PaymentProvider(cartProvider: context.read<CartProvider>(),),
      child: CheckOutScreen(),
    );
  }
}
class CheckOutScreen extends StatefulWidget {
  const CheckOutScreen({super.key});

  @override
  State<CheckOutScreen> createState() => _CheckOutScreenState();
}

class _CheckOutScreenState extends State<CheckOutScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer2<PaymentProvider,CartProvider>(builder:(context, checkout, cart, child) {
      return Scaffold(
        /* bottomNavigationBar start here*/
        bottomNavigationBar: Container(
          padding: EdgeInsets.fromLTRB(14, 14, 14, MediaQuery.of(context).padding.bottom+14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Row(children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              Text(
                'Total',
                style: const TextStyle(
                  color: AppColors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
                Text(
                  "\$${cart.totalPrice.toStringAsFixed(2)}",
                  style: const TextStyle(
                    color: AppColors.black,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],),
            const SizedBox(width: 15,),
            Expanded(
              child: SizedBox(
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                    AppColors.primary,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: checkout.isLoading?null:  (){
                    _onMainButtonPressed(checkout, cart);

                  }, child: checkout.isLoading?SizedBox(height: 21,width: 21,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                ): Text("Pay Now",style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),),),
              ),
            ),
          ],),
        ),
        /* bottomNavigationBar end here*/
        backgroundColor:  Colors.white,
        appBar: AppBar(
          backgroundColor: const Color(0xFFF5F5F5),
          foregroundColor: Colors.black,
          elevation: 0,
          centerTitle: true,
          title: const Text(
            'Checkout',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          leading: IconButton(onPressed: (){}, icon: Icon(Icons.arrow_back),),
          actions: [
            IconButton(onPressed: (){}, icon: const Icon(Icons.search),),
          ],
        ),
        body:SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              /*first portion*/
              const Text(
                'Order summary',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              /*first portion*/
                const SizedBox(height: 20),
                /*second portion*/
                _buildSummaryRow(label: "Order", value: "\$ ${cart.subTotal.toStringAsFixed(2)}"),
                /*second portion*/
                const SizedBox(height: 20),
                /*third portion*/
                _buildSummaryRow(label: "Taxes", value: "\$ ${cart.taxes.toStringAsFixed(2)}"),
                /*third portion*/
                const SizedBox(height: 20),
                /*four portion*/
                _buildSummaryRow(label: "Delivery fees", value: cart.deliveryFee==0?"FREE": "\$ ${cart.deliveryFee.toStringAsFixed(2)}", valueColor: cart.deliveryFee==0?Colors.green:null,),
                /*four portion*/
                const SizedBox(height: 16),
                Divider(color: Colors.grey.shade300),
                const SizedBox(height: 12),
                /*five portion*/
                _buildSummaryRow(label: "Total", value: "\$ ${cart.totalPrice.toStringAsFixed(2)}",isTotal: true),
                /*five portion*/
                const SizedBox(height: 14),
                /*six portion*/
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Estimated delivery time:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '15 - 30mins',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                /*six portion*/
                const SizedBox(height: 40),
                /*seven portion*/
                const Text(
                  'Payment methods',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                /*seven portion*/
                const SizedBox(height: 20),
                /*seven portion*/
                _buildPaymentMethodCard(checkout: checkout, id: PaymentProvider.credit,img: AppImages.masterCard,name: "Credit Card",
                    description:"Pay securely with Stripe" ),
                /*seven portion*/
                const SizedBox(height: 20,),
                /*eight portion*/
                _buildPaymentMethodCard(checkout: checkout, id: PaymentProvider.cod,img: AppImages.visa,name: "Cash on Delivery",
                    description:"Pay With Cash Upon delivery" ),
                /*eight portion*/
                const SizedBox(height: 20,),
                /*last portion*/
                Row(children: [
                  InkWell(
                    onTap: (){
                      checkout.toggleSaveCard();
                    },
                    child: AnimatedContainer(
                      height: 18,
                      width: 18,
                      decoration: BoxDecoration(
                        color: checkout.saveCard?Colors.red:Colors.transparent,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: checkout.saveCard?Colors.red:Colors.grey.shade400,
                        ),
                      ),
                      duration: const Duration(milliseconds: 150),
                      child: checkout.saveCard?const Icon(Icons.check,size:13,color: Colors.white,):null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Save card details for future payments',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],),
                /*last portion*/
            ],),
          ),
        ),
      );
    }, );
  }
/*_buildSummaryRow*/
Widget  _buildSummaryRow({required String label, required String value,bool isTotal=false, Color? valueColor}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
    Text(label,style: TextStyle(
fontSize: isTotal?18:16,
      color: Colors.grey.shade700,
      fontWeight: isTotal?FontWeight.bold:FontWeight.w500,
    ),),
    Text(value,style: TextStyle(
      fontSize: isTotal?20:16,
      color: valueColor??(isTotal?AppColors.primary: Colors.grey.shade800),
      fontWeight: isTotal?FontWeight.w500:FontWeight.normal,
    ),),
  ],);
}
/*_buildSummaryRow*/
/*_buildPaymentMethodCard*/
Widget _buildPaymentMethodCard({required PaymentProvider checkout, required String id,required String img,
  required String name,required String description
}){
  final isSelected=checkout.isSelected(id);
  return GestureDetector(onTap: (){
    checkout.selectPaymentMethod(id);
  },
    child: AnimatedContainer(
      padding: const EdgeInsets.symmetric(vertical: 16,horizontal: 10),
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: isSelected?Color(0xFF3C2F2F):Color(0xFFF3F4F6),
        border: Border.all(
          color: isSelected?Color(0xFF3C2F2F):Color(0xFFF3F4F6),
          width: 1.5,
        ),
        boxShadow: isSelected?[
  BoxShadow(
  color: Colors.black.withOpacity(0.18),
  blurRadius: 20,
  offset: const Offset(0, 2),
  ),]:null,
      ),
      child: Row(children: [
Image.asset(img,height: 60,width: 60,),
        const SizedBox(width: 15,),
 Expanded(
   child: Column(
     crossAxisAlignment: CrossAxisAlignment.start,
     children: [
     Text(name,style: TextStyle(
       fontSize: 16,
       fontWeight: FontWeight.bold,
       color: isSelected?Colors.white:Colors.grey.shade800,
     ),),
     Text(description,style: TextStyle(
       fontSize: 14,
       fontWeight: FontWeight.bold,
       color: isSelected?Colors.white.withOpacity(0.8):Colors.grey.shade600,
     ),),
   ],),
 ),
        const SizedBox(width: 2,),
        Container(height: 20,width: 20,
          decoration: BoxDecoration(
            border: Border.all(
              color:  AppColors.white,
            ),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isSelected?Container(
              height: 10,
              width: 10,
              decoration: BoxDecoration(
color: Colors.white,
shape: BoxShape.circle,
              ),
            ):null,
          ),
        ),
      ],),
    ),
  );
}
/*_buildPaymentMethodCard*/
  /*_onMainButtonPressed*/
 Future <void> _onMainButtonPressed(PaymentProvider payment, CartProvider cart) async {
if(cart.items.isEmpty){
  SnackBarUtils.showMessage(context, payment.errorMessage.isNotEmpty?payment.errorMessage:"Your cart is empty.",isError: true);
}
   // Opens the Stripe payment sheet for credit/debit.
 final paid= await payment.processPayment(amount:cart.totalPrice ) ;
if(!mounted) return;
if(!paid){
  SnackBarUtils.showMessage(context, payment.errorMessage.isNotEmpty?payment.errorMessage:"Payment failed. Please try again.",isError: true);
  return;
}
final order= await payment.completeOrder(cartProvider: cart);
if(!mounted) return;
if(order==null){
  SnackBarUtils.showMessage(context, payment.errorMessage.isNotEmpty?payment.errorMessage:"Failed To Order Complete",isError: true);
  return;
}
else{
  _showOrderProcessingDialog();
}
  }
/*_onMainButtonPressed*/
  /*_showOrderProcessingDialog*/
  Future <void> _showOrderProcessingDialog() async {
    return showDialog(context: context, builder: (context) => AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
Container(
  decoration: BoxDecoration(
    shape: BoxShape.circle,
    color: Colors.green.withOpacity(0.1),
  ),
  child:const Icon(Icons.check_circle_rounded,color: Colors.green,size: 60,),
),
          const SizedBox(height: 16),
          const Text(
            'Order placed!',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          const Text(
            'Thank you for ordering with FoodRush.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: (){
              Navigator.pop(context);
              Navigator.pop(context);
              Navigator.pop(context);
              Navigator.pop(context);
            }, child: Text("Continue Shopping"),),
          ),
        ],),
    ),);
  }
/*_showOrderProcessingDialog*/
}
