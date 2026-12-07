import 'package:flutter/material.dart';
import '../repositories/review_repository.dart';
import '../services/session_manager.dart';
import '../widgets/tabzivo_logo.dart';

class ReviewScreen extends StatefulWidget {
  final String orderId;
  final String branchId;

  const ReviewScreen({
    super.key,
    required this.orderId,
    this.branchId = '11fa80f5-c3a1-41d5-9f6c-d4cd123fe851',
  });

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  int _foodRating = 5;
  final TextEditingController _commentController = TextEditingController();
  bool _isPublic = true;
  bool _isSubmitting = false;

  Future<void> _submitReview() async {
    if (_commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please write your comments before submitting.')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final user = await SessionManager().getUserSession();
      final customerId = user?.id ?? '70877e25-1447-41f7-8c54-8c9e8d1f8f66';
      final email = user?.email ?? 'developer@gmail.com';

      await ReviewRepositoryImpl().submitReview(
        orderId: widget.orderId,
        branchId: widget.branchId,
        customerId: customerId,
        customerEmail: email,
        foodRating: _foodRating,
        comments: _commentController.text.trim(),
        isPublic: _isPublic,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Thank you! Review submitted successfully.'),
          backgroundColor: Color(0xFF27AE60),
        ),
      );

      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Submission failed: ${e.toString()}'),
            backgroundColor: Colors.redAccent),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF09202D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const TabzivoLogoHeader(
          isHeaderSmall: true,
          subtitle: 'Rate & Review Order',
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'How was your food & experience?',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF09202D),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Your feedback helps us maintain top quality dining.',
                  style: TextStyle(fontSize: 13, color: Color(0xFF667085)),
                ),
                const SizedBox(height: 24),

                // Star Rating Picker
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(5, (index) {
                      final starVal = index + 1;
                      return IconButton(
                        iconSize: 36,
                        icon: Icon(
                          starVal <= _foodRating
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: Colors.amber,
                        ),
                        onPressed: () {
                          setState(() {
                            _foodRating = starVal;
                          });
                        },
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 20),

                // Comments Field
                TextField(
                  controller: _commentController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText:
                        'Write your comments here... (e.g. Great masala papad and quick service!)',
                    hintStyle:
                        const TextStyle(fontSize: 13, color: Color(0xFF98A2B3)),
                    filled: true,
                    fillColor: const Color(0xFFF9FAFB),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFEAECF0)),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Public Switch
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Post as public community review',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF09202D)),
                    ),
                    Switch(
                      value: _isPublic,
                      activeColor: const Color(0xFFFF7A00),
                      onChanged: (val) {
                        setState(() {
                          _isPublic = val;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitReview,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF7A00),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isSubmitting
                        ? const CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2)
                        : const Text(
                            'Submit Review',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
