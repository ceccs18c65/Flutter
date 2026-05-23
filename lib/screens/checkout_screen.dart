import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../models/cart_item.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  Future<void> _placeOrder(BuildContext context) async {
    final cart = Provider.of<CartProvider>(context, listen: false);

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1e2a3a),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Success animation
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFF2ECC71).withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_outline,
                size: 52,
                color: Color(0xFF2ECC71),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Order Successfully Placed!',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your food is being prepared. Enjoy your meal! 🍽️',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: Colors.white54,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(ctx).pop(); // Close dialog
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2ECC71),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Back to Home',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    // After dialog dismissed: clear cart, go home
    cart.clearCart();
    if (context.mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final cartList = cart.cartList;

    // Count totals
    final totalItems = cart.totalCount;
    final totalDishes = cartList.length;

    return Scaffold(
      backgroundColor: const Color(0xFF0f1923),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0f1923),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          'Order Summary',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: cartList.isEmpty
          ? _EmptyCart()
          : Column(
              children: [
                // ── Summary Header ───────────────────────────────────────────
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  padding:
                      const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2ECC71), Color(0xFF27AE60)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.restaurant_menu,
                          color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        '$totalDishes Dish${totalDishes != 1 ? 'es' : ''} — $totalItems Item${totalItems != 1 ? 's' : ''}',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Cart Items List ──────────────────────────────────────────
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: cartList.length,
                    itemBuilder: (ctx, i) =>
                        _CheckoutItem(cartItem: cartList[i]),
                  ),
                ),

                // ── Total + Place Order ──────────────────────────────────────
                _OrderFooter(
                  total: cart.totalPrice,
                  onPlaceOrder: () => _placeOrder(context),
                ),
              ],
            ),
    );
  }
}

// ── Checkout Item ─────────────────────────────────────────────────────────────
class _CheckoutItem extends StatelessWidget {
  final CartItem cartItem;

  const _CheckoutItem({required this.cartItem});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context, listen: false);
    final dish = cartItem.dish;
    final qty = cartItem.quantity;
    final itemTotal =
        (double.tryParse(dish.price) ?? 0) * qty;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1e2a3a),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Veg/Non-veg dot
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: dish.isVeg
                  ? const Color(0xFF2ECC71)
                  : Colors.redAccent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),

          // Name, price, calories
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dish.name,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                Text(
                  'INR ${dish.price}',
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF2ECC71),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '${dish.calories} calories',
                  style: GoogleFonts.poppins(
                    color: Colors.white38,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          // Stepper
          Consumer<CartProvider>(
            builder: (context2, c, child2) {
              final q = c.getQuantity(dish.id);
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _MiniStepper(
                    icon: Icons.remove,
                    onTap: () => cart.removeItem(dish),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      '$q',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  _MiniStepper(
                    icon: Icons.add,
                    onTap: () => cart.addItem(dish),
                    active: true,
                  ),
                ],
              );
            },
          ),

          const SizedBox(width: 12),

          // Item total
          Text(
            'INR ${itemTotal.toStringAsFixed(2)}',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStepper extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool active;

  const _MiniStepper(
      {required this.icon, required this.onTap, this.active = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: active
              ? const Color(0xFF2ECC71)
              : const Color(0xFF2ECC71).withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(
          icon,
          size: 16,
          color: active ? Colors.white : const Color(0xFF2ECC71),
        ),
      ),
    );
  }
}

// ── Order Footer ──────────────────────────────────────────────────────────────
class _OrderFooter extends StatelessWidget {
  final double total;
  final VoidCallback onPlaceOrder;

  const _OrderFooter({required this.total, required this.onPlaceOrder});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(
        color: const Color(0xFF0f1923),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      child: Column(
        children: [
          // Total row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Amount',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'INR ${total.toStringAsFixed(2)}',
                style: GoogleFonts.poppins(
                  color: const Color(0xFF2ECC71),
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Place order button
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: onPlaceOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2ECC71),
                elevation: 6,
                shadowColor: const Color(0xFF2ECC71).withValues(alpha: 0.4),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(
                'Place Order',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty Cart ────────────────────────────────────────────────────────────────
class _EmptyCart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.shopping_cart_outlined,
              size: 80, color: Colors.white24),
          const SizedBox(height: 16),
          Text(
            'Your cart is empty',
            style: GoogleFonts.poppins(color: Colors.white54, fontSize: 16),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Browse Menu',
              style: GoogleFonts.poppins(
                  color: const Color(0xFF2ECC71), fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
