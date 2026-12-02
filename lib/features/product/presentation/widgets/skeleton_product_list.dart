import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Skeleton placeholder shown while the first page loads.
class SkeletonProductList extends StatelessWidget {
  const SkeletonProductList({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: 8,
        itemBuilder: (context, index) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Bone.square(
                  size: 56,
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Bone.text(width: 180, fontSize: 16),
                      SizedBox(height: 10),
                      Bone.text(width: 110, fontSize: 12),
                      SizedBox(height: 10),
                      Bone.text(width: 70, fontSize: 14),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
