import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rick_morty/domain/entities/rm_character.dart';
import 'package:rick_morty/presentation/widgets/character_card.dart';

void main() {
  testWidgets('CharacterCard renders character info and favorite button', (
    WidgetTester tester,
  ) async {
    const character = RmCharacter(
      id: 1,
      name: 'Rick Sanchez',
      status: 'Alive',
      species: 'Human',
      type: '',
      gender: 'Male',
      origin: 'Earth (C-137)',
      location: 'Citadel of Ricks',
      image: 'https://rickandmortyapi.com/api/character/avatar/1.jpeg',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CharacterCard(
            character: character,
            isFavorite: true,
            onFavoritePressed: () {},
          ),
        ),
      ),
    );

    expect(find.text('Rick Sanchez'), findsOneWidget);
    expect(find.text('Alive'), findsOneWidget);
    expect(find.text('Human'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
  });
}
