import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTextStyles {
  // Poppins Font Family
  static TextStyle get poppinsRegular => GoogleFonts.poppins(
        fontWeight: FontWeight.w400,
      );

  static TextStyle get poppinsMedium => GoogleFonts.poppins(
        fontWeight: FontWeight.w500,
      );

  static TextStyle get poppinsSemiBold => GoogleFonts.poppins(
        fontWeight: FontWeight.w600,
      );

  static TextStyle get poppinsBold => GoogleFonts.poppins(
        fontWeight: FontWeight.w700,
      );

  // Syne Font Family (for headings)
  static TextStyle get syneRegular => GoogleFonts.syne(
        fontWeight: FontWeight.w400,
      );

  static TextStyle get syneMedium => GoogleFonts.syne(
        fontWeight: FontWeight.w500,
      );

  static TextStyle get syneSemiBold => GoogleFonts.syne(
        fontWeight: FontWeight.w600,
      );

  static TextStyle get syneBold => GoogleFonts.syne(
        fontWeight: FontWeight.w700,
      );

  // Heading Styles (using Syne)
  static TextStyle get h1 => syneBold.copyWith(
        fontSize: 32,
        color: AppColors.gray900,
      );

  static TextStyle get h2 => syneBold.copyWith(
        fontSize: 28,
        color: AppColors.gray900,
      );

  static TextStyle get h3 => syneBold.copyWith(
        fontSize: 24,
        color: AppColors.gray900,
      );

  static TextStyle get h4 => syneSemiBold.copyWith(
        fontSize: 20,
        color: AppColors.gray900,
      );

  static TextStyle get h5 => syneSemiBold.copyWith(
        fontSize: 18,
        color: AppColors.gray900,
      );

  // Body Styles (using Poppins)
  static TextStyle get bodyLarge => poppinsRegular.copyWith(
        fontSize: 16,
        color: AppColors.gray700,
      );

  static TextStyle get bodyMedium => poppinsRegular.copyWith(
        fontSize: 14,
        color: AppColors.gray700,
      );

  static TextStyle get bodySmall => poppinsRegular.copyWith(
        fontSize: 12,
        color: AppColors.gray600,
      );

  // Button Styles
  static TextStyle get buttonLarge => poppinsSemiBold.copyWith(
        fontSize: 16,
        color: AppColors.white,
      );

  static TextStyle get buttonMedium => poppinsSemiBold.copyWith(
        fontSize: 14,
        color: AppColors.white,
      );

  // Special Styles
  static TextStyle get priceText => poppinsBold.copyWith(
        fontSize: 18,
        color: AppColors.gray900,
      );

  static TextStyle get categoryLabel => poppinsRegular.copyWith(
        fontSize: 12,
        color: AppColors.gray500,
        letterSpacing: 1.2,
      );
}
