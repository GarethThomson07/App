class AppConfig {
  static const appName = 'Aquarium Club';
  static const clubName = '[CLUB_NAME]';
  static const discordInviteUrl = '[DISCORD_INVITE_URL_HERE]';

  static const defaultAwards = [
    {
      'id': 'first_breeding_approved',
      'name': 'First Breeding Approved',
      'description': 'First approved breeding claim.',
      'type': 'breeding',
      'threshold': 1,
    },
    {
      'id': 'first_plant_approved',
      'name': 'First Plant Approved',
      'description': 'First approved plant claim.',
      'type': 'plant',
      'threshold': 1,
    },
    {
      'id': 'breeder_100',
      'name': 'Breeder 100',
      'description': 'Reached 100 breeder points.',
      'type': 'breeding',
      'threshold': 100,
    },
    {
      'id': 'plant_100',
      'name': 'Plant 100',
      'description': 'Reached 100 plant points.',
      'type': 'plant',
      'threshold': 100,
    },
    {
      'id': 'overall_250',
      'name': 'Overall 250',
      'description': 'Reached 250 total points.',
      'type': 'general',
      'threshold': 250,
    },
  ];
}
