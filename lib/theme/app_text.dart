// СГЕНЕРИРОВАНО из design/tokens.json. Руками не править — правится токен и файл пересобирается.
// Шрифты тянутся через google_fonts: ttf в репозитории не нужны.
// Армянский не покрыт Oswald/Manrope — Noto Sans Armenian стоит фолбэком в каждом стиле.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

List<String> get _hy => [GoogleFonts.notoSansArmenian().fontFamily!];

abstract class AppText {
  /// Баланс бонусов, заголовок экрана успеха, онбординг
  static TextStyle get headingXl => GoogleFonts.oswald(
    fontSize: 34.0,
    fontWeight: FontWeight.w600,
    height: 36 / 34.0,
    letterSpacing: 34.0 * 0.01,
  ).copyWith(fontFamilyFallback: _hy);

  /// Заголовок крупного экрана
  static TextStyle get headingLg => GoogleFonts.oswald(
    fontSize: 26.0,
    fontWeight: FontWeight.w600,
    height: 30 / 26.0,
    letterSpacing: 26.0 * 0.01,
  ).copyWith(fontFamilyFallback: _hy);

  /// Малый заголовок (шапка навигации)
  static TextStyle get headingSm => GoogleFonts.oswald(
    fontSize: 16.0,
    fontWeight: FontWeight.w500,
    height: 20 / 16.0,
    letterSpacing: 16.0 * 0.04,
  ).copyWith(fontFamilyFallback: _hy);

  /// Заголовок в шапке и название секции
  static TextStyle get headingMd => GoogleFonts.oswald(
    fontSize: 19.0,
    fontWeight: FontWeight.w500,
    height: 24 / 19.0,
    letterSpacing: 19.0 * 0.04,
  ).copyWith(fontFamilyFallback: _hy);

  /// Название услуги, товара, имя мастера, заголовок строки списка
  static TextStyle get bodyLg => GoogleFonts.manrope(
    fontSize: 17.0,
    fontWeight: FontWeight.w700,
    height: 22 / 17.0,
  ).copyWith(fontFamilyFallback: _hy);

  /// Основной текст, описания, значения полей
  static TextStyle get bodyMd => GoogleFonts.manrope(
    fontSize: 15.0,
    fontWeight: FontWeight.w400,
    height: 22 / 15.0,
  ).copyWith(fontFamilyFallback: _hy);

  /// Мета-данные: длительность, адрес, дата
  static TextStyle get bodySm => GoogleFonts.manrope(
    fontSize: 13.0,
    fontWeight: FontWeight.w500,
    height: 18 / 13.0,
  ).copyWith(fontFamilyFallback: _hy);

  /// Подписи кнопок
  static TextStyle get label => GoogleFonts.manrope(
    fontSize: 15.0,
    fontWeight: FontWeight.w700,
    height: 20 / 15.0,
    letterSpacing: 15.0 * 0.04,
  ).copyWith(fontFamilyFallback: _hy);

  /// Метки полей, рубрикаторы, подписи вкладок
  static TextStyle get caption => GoogleFonts.manrope(
    fontSize: 11.0,
    fontWeight: FontWeight.w600,
    height: 14 / 11.0,
    letterSpacing: 11.0 * 0.08,
  ).copyWith(fontFamilyFallback: _hy);

  /// Баланс бонусов на карте лояльности, итог заказа
  static TextStyle get amountXl => GoogleFonts.jetBrainsMono(
    fontSize: 34.0,
    fontWeight: FontWeight.w500,
    height: 36 / 34.0,
  ).copyWith(fontFamilyFallback: _hy);

  /// Цена услуги и товара, начисление в истории
  static TextStyle get amountMd => GoogleFonts.jetBrainsMono(
    fontSize: 18.0,
    fontWeight: FontWeight.w500,
    height: 22 / 18.0,
  ).copyWith(fontFamilyFallback: _hy);

  /// Время слотов, даты, телефоны, номера заказов, счётчики
  static TextStyle get tabular => GoogleFonts.jetBrainsMono(
    fontSize: 13.0,
    fontWeight: FontWeight.w400,
    height: 18 / 13.0,
  ).copyWith(fontFamilyFallback: _hy);
}
