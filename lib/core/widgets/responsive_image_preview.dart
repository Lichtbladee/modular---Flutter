import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

class ResponsiveImagePreview extends StatelessWidget {
  final File file;
  final double height;
  final double? width;
  final BoxFit fit;
  final BorderRadius borderRadius;

  const ResponsiveImagePreview({
    super.key,
    required this.file,
    this.height = 160,
    this.width,
    this.fit = BoxFit.cover,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
  });

  bool get _isPdf => file.path.toLowerCase().endsWith('.pdf');

  @override
  Widget build(BuildContext context) {
    if (_isPdf) {
      return _buildPdfPreview(context);
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: kIsWeb
          ? Image.network(
              file.path, // sa web, path = blob/local URL
              height: height,
              width: width ?? double.infinity,
              fit: fit,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return Container(
                  height: height,
                  width: width ?? double.infinity,
                  color: Colors.grey.shade200,
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return _buildErrorBox();
              },
            )
          : Image.file(
              file,
              height: height,
              width: width ?? double.infinity,
              fit: fit,
              errorBuilder: (context, error, stackTrace) {
                return _buildErrorBox();
              },
            ),
    );
  }

  Widget _buildPdfPreview(BuildContext context) {
    return Container(
      height: height,
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        color: Colors.grey.shade100,
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.picture_as_pdf, color: Colors.red, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                file.path.split('/').last,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorBox() {
    return Container(
      height: height,
      width: width ?? double.infinity,
      color: Colors.grey.shade300,
      child: const Center(
        child: Icon(Icons.broken_image, size: 40, color: Colors.red),
      ),
    );
  }
}
