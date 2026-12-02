class Workout {
  const Workout(
    this.id,
    this.title,
    this.trainer,
    this.time,
    this.image,
    this.category,
  );
  final String id;
  final String title;
  final String trainer;
  final String time;
  final String image;
  final String category;
}

const bootcamp = Workout(
  'bootcamp',
  'Bootcamp Strength',
  'Jan Coper',
  '7:00',
  'class_hero',
  'Strength',
);
const coreKiller = Workout(
  'core',
  'Core Killer',
  'Jan Coper',
  '12:00',
  'core',
  'Strength',
);
const rhythmic = Workout(
  'rhythmic',
  'Rhythmic Strength',
  'Jan Coper',
  '20:00',
  'live',
  'Strength',
);

const classes = [
  bootcamp,
  Workout(
    'barre',
    'Cardio Barreless',
    'Guy Hawkins',
    '8:30',
    'studio',
    'Barre',
  ),
  Workout(
    'pilates',
    'Pilates Suspension Method',
    'Kristin Watson',
    '9:00',
    'pilates',
    'Pilates',
  ),
  Workout('box', 'Boxsync', 'Ester Howard', '13:00', 'box', 'HIIT'),
  Workout('yoga', 'Yoga', 'Leslie Alexander', '16:00', 'yoga', 'Yoga'),
];

const liveWorkouts = [
  rhythmic,
  Workout(
    'the-park',
    'The Park Gym',
    'Joe Abrams',
    '19:00',
    'live_park',
    'HIIT',
  ),
  Workout('eden', 'The Park Gym', 'Eden Haz', '18:00', 'live_eden', 'Yoga'),
];

const newWorkouts = [
  Workout('shift', 'Shift Lates', 'Robert Son', '7:30', 'shift', 'HIIT'),
  coreKiller,
  Workout(
    'full-body',
    'Full Body',
    'Joy Wilson',
    '13:00',
    'profile_second',
    'Strength',
  ),
];

class Venue {
  const Venue(
    this.name,
    this.image,
    this.score,
    this.reviews,
    this.hours, {
    required this.category,
    required this.credits,
    required this.distance,
    this.online = false,
  });
  final String name;
  final String image;
  final String score;
  final String reviews;
  final String hours;
  final String category;
  final int credits;
  final int distance;
  final bool online;
}

const davina = Venue(
  'Athletic Club Davina',
  'studio',
  '4.6',
  '930+',
  '7:00–17:10',
  category: 'Strength',
  credits: 8,
  distance: 2,
);
const gate = Venue(
  'Golden Gate',
  'strength',
  '4.5',
  '500+',
  '7:00–15:40',
  category: 'Stretching',
  credits: 6,
  distance: 5,
);
const venues = [
  davina,
  gate,
  Venue(
    'The Park Gym',
    'live_park',
    '4.8',
    '240+',
    '10:00–20:00',
    category: 'Strength',
    credits: 9,
    distance: 0,
    online: true,
  ),
];

const venueSuggestions = [
  ('Ubud Centre', '542.6 mi', davina),
  ('Titi Batu Ubud Club', '543.3 mi', gate),
  ('Odyssey MVMT Studio', '549.6 mi', davina),
];

const studioAddress = 'Jl. Soekarno Hatta No.9 A, Jatimulyo, Kec. Lowokwaru';
const workoutAbout =
    'Strength | Full Body is a total body workout. Using light weights, we take out the impact.';
const safetyNote =
    'Safety guidelines are provided by The Pilates Work Plus and were last updated 2/25/2021.';
const demoCode = '2108';

class Contact {
  const Contact(this.name, this.image, this.message, this.time);
  final String name;
  final String image;
  final String message;
  final String time;
}

const contacts = [
  Contact('Floyd Miles', 'contact_floyd', 'Ok, thank you', '19:40'),
  Contact(
    'Esther Howard',
    'contact_esther',
    'Thanks for good review and enjoy your workout!',
    '18:30',
  ),
  Contact('Ralph Edwards', 'contact_other', 'Thanks, see you again!', '15:20'),
  Contact(
    'Darrell Jeremaine',
    'contact_darrell',
    'Ok, I will process your book now',
    '14:23',
  ),
  Contact(
    'Martin Kante',
    'contact_martin',
    'Thanks, we are waiting for your next visit',
    '08:24',
  ),
];
