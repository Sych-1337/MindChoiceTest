import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

abstract class HeroineAiService {
  Future<GeneratedHeroineContent> generateHeroine(HeroineCreationInput input);
}

class HeroineAiException implements Exception {
  const HeroineAiException(this.message, {this.statusCode, this.code});

  final String message;
  final int? statusCode;
  final String? code;

  @override
  String toString() => message;
}
