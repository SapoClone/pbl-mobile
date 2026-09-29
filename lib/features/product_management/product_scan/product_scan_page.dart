import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../common/resources/app_theme.dart';

const _blue = Color(0xFF0B6EF3);
const _fontFamily = AppTheme.fontFamily;

class ProductScanPage extends StatelessWidget {
  const ProductScanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF161D28),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111722),
        foregroundColor: Colors.white,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text(
          'Quét mã sản phẩm',
          style: TextStyle(
            fontFamily: _fontFamily,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF263344), Color(0xFF10151D)],
                ),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 290,
                  height: 180,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: _blue, width: 3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.view_week_rounded,
                    size: 130,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Đưa mã vạch vào khung hình',
                  style: TextStyle(
                    fontFamily: _fontFamily,
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
