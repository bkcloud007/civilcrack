import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_theme.dart';
import '../core/services/payment_service.dart';
import '../widgets/glass_card.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.deepSpaceBlue,
      appBar: AppBar(
        backgroundColor: AppTheme.cardDark,
        title: Text(
          'Choose Your Plan',
          style: GoogleFonts.outfit(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              'Unlock Your Full Potential',
              style: GoogleFonts.outfit(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 8),
            
            Text(
              'Choose the perfect plan for your learning journey',
              style: GoogleFonts.dmSans(
                fontSize: 16,
                color: Colors.white60,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 32),
            
            // Pro Plan
            _buildPlanCard(
              context,
              tier: SubscriptionTier.pro,
              name: 'Pro',
              price: '₹299',
              period: '/month',
              features: PaymentService.getFeatures(SubscriptionTier.pro),
              color: AppTheme.neonEmerald,
              popular: false,
            ),
            
            const SizedBox(height: 16),
            
            // Premium Plan (Most Popular)
            _buildPlanCard(
              context,
              tier: SubscriptionTier.premium,
              name: 'Premium',
              price: '₹999',
              period: '/month',
              features: PaymentService.getFeatures(SubscriptionTier.premium),
              color: AppTheme.electricPurple,
              popular: true,
            ),
            
            const SizedBox(height: 16),
            
            // Practice Pack
            _buildPlanCard(
              context,
              tier: SubscriptionTier.practicePack,
              name: 'Practice Pack',
              price: '₹499',
              period: '/3 months',
              features: PaymentService.getFeatures(SubscriptionTier.practicePack),
              color: Colors.orange,
              popular: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanCard(
    BuildContext context, {
    required SubscriptionTier tier,
    required String name,
    required String price,
    required String period,
    required List<String> features,
    required Color color,
    required bool popular,
  }) {
    final paymentService = PaymentService();

    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (popular)
          Positioned(
            top: -12,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.neonEmerald, AppTheme.electricPurple],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '⭐ MOST POPULAR',
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.deepSpaceBlue,
                  ),
                ),
              ),
            ),
          ),
        
        GlassCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Plan Name
              Text(
                name,
                style: GoogleFonts.outfit(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              
              const SizedBox(height: 8),
              
              // Price
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    price,
                    style: GoogleFonts.outfit(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      period,
                      style: GoogleFonts.dmSans(
                        fontSize: 16,
                        color: Colors.white60,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Features
              ...features.map((feature) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: color,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            feature,
                            style: GoogleFonts.dmSans(
                              fontSize: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )),
              
              const SizedBox(height: 24),
              
              // Subscribe Button
              ElevatedButton(
                onPressed: () {
                  paymentService.createSubscription(
                    tier: tier,
                    context: context,
                    onSuccess: (response) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Subscription activated! 🎉'),
                          backgroundColor: AppTheme.neonEmerald,
                        ),
                      );
                      Navigator.pop(context);
                    },
                    onFailure: (response) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Payment failed: ${response.message}'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    },
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  minimumSize: const Size.fromHeight(50),
                ),
                child: Text(
                  'Subscribe Now',
                  style: GoogleFonts.dmSans(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.deepSpaceBlue,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
