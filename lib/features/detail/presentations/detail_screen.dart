import 'package:flutter/material.dart';
import 'package:food_rush_tasj/core/utils/toast_utils.dart';
import 'package:food_rush_tasj/features/cart/presentations/cart_screen.dart';
import 'package:food_rush_tasj/features/cart/providers/cart_provider.dart';
import 'package:food_rush_tasj/features/category/providers/category_provider.dart';
import 'package:food_rush_tasj/features/detail/presentations/widgets/circle_button.dart';
import 'package:food_rush_tasj/features/detail/providers/detail_provider.dart';
import 'package:food_rush_tasj/features/home/providers/home_provider.dart';
import 'package:provider/provider.dart';
import '../../../core/constant/app_colors.dart';
import '../../category/models/category_model.dart';
class DetailScreen extends StatelessWidget {
  final Items items;
  const DetailScreen({super.key,required this.items});
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(create: (context) => DetailProvider(items: items),
      child: DetailView(),
    );
  }
}
class DetailView extends StatelessWidget {
   DetailView({super.key});
  @override
  Widget build(BuildContext context) {
    final detailProvider =context.watch<DetailProvider>();
    final categoryProvider= context.watch<CategoryProvider>();
    final items= detailProvider.items;
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor:  AppColors.white,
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
Container(
  height: 52,
  padding:const EdgeInsets.symmetric(horizontal: 18),
  decoration: BoxDecoration(
    color: AppColors.primary,
    boxShadow: [
      BoxShadow(
        color: AppColors.primary.withOpacity(0.35),
        blurRadius: 12,
        offset:const Offset(0, 5),
      ),
    ],
    borderRadius: BorderRadius.circular(16),
  ),
  child: Center(
    child: Text("\$${detailProvider.totalPrice.toStringAsFixed(2)}",style: TextStyle(
      color: AppColors.white,
      fontSize: 15,
      fontWeight: FontWeight.w700,
    ),),
  ),
),
      const SizedBox(width: 15,),
          Expanded(
            child: SizedBox(
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                  const Color(0xFF302B2B),
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: (){
                  final cartProvider= context.read<CartProvider>();
                  cartProvider.addItem(detailProvider.items, qty: detailProvider.quantity);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => CartScreen(),),);
                  ToastUtils.show(context, "${detailProvider.items.name} added to order");
                }, child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_bag_outlined,size: 18,),
                  SizedBox(width: 8,),
                  Text("ORDER NOW",style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),),
                ],
              ),),
            ),
          ),
        ],),
      ),
      /* bottomNavigationBar end here*/
      body: SafeArea(
        child: Column(children: [
          /*first portion start here*/
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14,vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
CircleButton(icon: Icons.arrow_back,onTap: (){
  Navigator.pop(context);
  categoryProvider.clearSearch();
},),
              CircleButton(icon: Icons.search),
            ],),
          ),
          /*first portion end here*/
          /*second portion start here*/
          SizedBox(
            height: size.height*0.28,
              width: double.infinity,
              child: items.image!.isNotEmpty&&items.image!=null?Image.network(items.image??"",fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F6FA),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child:const Icon(Icons.fastfood,size: 100,color: Colors.grey,),
                ),
              ):Icon(Icons.fastfood,size: 100,color: Colors.grey,),),
          /*second portion end here*/
          /*third portion start here*/
          Padding(
            padding: const EdgeInsets.fromLTRB(18,16 ,18, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              Text(
                items.name ?? 'Food Item',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),),
              const SizedBox(height: 6),
              Text(
                items.description ?? 'No Description',
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF777777),
                  fontWeight: FontWeight.w400,
                  height: 1.5,
                ),),
                const SizedBox(height: 10,),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                  Text(
                    '\$${items.price?.toStringAsFixed(2)??"0.0"}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),),
                  Text(
                    '/ item',
                    style:  TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade500,
                    ),),
                ],),
            ],),
          ),
          /*third portion end here*/
          const SizedBox(height: 20),
          Divider(
            color: Colors.grey.shade100,
            thickness: 1.5,
            indent: 18,
            endIndent: 18,
          ),
          const SizedBox(height: 14),
          /*four portion start here*/
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Expanded(child: _spicySection(context, detailProvider),),
            const SizedBox(width: 16,),
            portionSection(detailProvider),
          ],),
          /*four portion end here*/
        ],),
      ),
    );
  }
/*_spicySection start here*/
 Widget _spicySection(BuildContext context, DetailProvider detailProvider) {
   return Column(
     crossAxisAlignment: CrossAxisAlignment.start,
     children: [
     Padding(
       padding: const EdgeInsets.only(left: 15),
       child: Text(
       "Spicy Level",
       style: const TextStyle(
         fontSize: 14,
         color:   AppColors.black,
         fontWeight: FontWeight.w600,),),
     ),
   SliderTheme(
     data: SliderTheme.of(context).copyWith(
       thumbShape: RoundSliderThumbShape(
         enabledThumbRadius: 8,
       ),
       overlayColor:
       Colors.transparent,
       activeTrackColor: AppColors.primary,
       inactiveTrackColor: AppColors.primary.withOpacity(0.15),
       thumbColor: AppColors.primary,
       trackHeight: 4,
     ),
     child: Slider(
       min: 0,
       max: 1,
         value: detailProvider.spicyLevel, onChanged: detailProvider.changeSpicyLevel),
   ),
   Padding(
     padding: const EdgeInsets.only(left: 15),
     child: Row(
       mainAxisAlignment: MainAxisAlignment.spaceBetween,
       children: [
       Text(
         "Mild 🌿",
         style: const TextStyle(
           fontSize: 12,
           color:   AppColors.greenColor,
           fontWeight: FontWeight.w500,),),
       Container(
         padding: EdgeInsets.symmetric(
           horizontal: 10,
           vertical: 3,
         ),
         decoration: BoxDecoration(
           color: AppColors.primary.withOpacity(0.1),
           borderRadius: BorderRadius.circular(20),
         ),
         child: Text(detailProvider.spicyText,style: const TextStyle(
           color: AppColors.primary,
           fontSize: 11,
           fontWeight: FontWeight.w600,
         ),),
       ),
       Text(
         "🌶 Hot",
         style: const TextStyle(
           fontSize: 12,
           color:   AppColors.primary,
           fontWeight: FontWeight.w500,),),
     ],),
   ),
   ],);
 }
/*_spicySection end here*/
/*quantityButton start here*/
  Widget quantityButton({
    required IconData icon,
    required VoidCallback onPressed}
      ) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap:onPressed,
        child: SizedBox(
          height: 30,
          width: 30,
          child: Icon(icon,size: 17,color: AppColors.white ),),
      ),
    );
  }
/*quantityButton end here*/
/*portionSection start here*/
 Widget portionSection(DetailProvider detailProvider) {
   return Padding(
     padding: const EdgeInsets.only(right: 10),
     child: Column(
       crossAxisAlignment: CrossAxisAlignment.start,
       children: [
       Text(
         "Portion",
         style: const TextStyle(
           fontSize: 13,
           fontWeight: FontWeight.w600,
           color: AppColors.black,
         ),),
         const SizedBox(height: 10),
      Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6,vertical: 6),
          child: Row(children: [
            quantityButton(
              icon: Icons.remove,
              onPressed: (){
                detailProvider.decreaseQty();
              },
            ),
            SizedBox(
              width: 38,
              child: Center(
                child: Text(detailProvider.quantity.toString(),style:const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),),
              ),
            ),
            quantityButton(
              icon: Icons.add,
              onPressed: (){
                detailProvider.increaseQty();
              },
            ),
          ],),
        ),
      ),
     ],),
   );
 }
/*portionSection end here*/
}
