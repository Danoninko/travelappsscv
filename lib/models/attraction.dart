class Attraction {
  final String id;
  final String city;
  final String title;
  final String fullTitle;
  final String typeLabel;
  final String shortDescription;
  final String fullDescription;
  final String imagePath;
  final List<String> galleryImages;
  final String category;
  final bool isFeatured;
  final String address;
  final String distanceLabel;
  final String heritage;
  final double rating;
  final double latitude;
  final double longitude;
  final bool showOnMapOverview;

  const Attraction({
    required this.id,
    required this.city,
    required this.title,
    required this.fullTitle,
    required this.typeLabel,
    required this.shortDescription,
    required this.fullDescription,
    required this.imagePath,
    required this.galleryImages,
    required this.category,
    this.isFeatured = false,
    required this.address,
    required this.distanceLabel,
    required this.heritage,
    required this.rating,
    required this.latitude,
    required this.longitude,
    this.showOnMapOverview = false,
  });
}

const List<String> kAttractionCategories = [
  'Sve',
  'Historija',
  'Priroda',
  'Kultura',
  'Avantura',
];

const List<Attraction> kAttractions = [
  Attraction(
    id: 'stari_most',
    city: 'MOSTAR',
    title: 'Stari most',
    fullTitle: 'Stari most, Mostar',
    typeLabel: 'Historijski spomenik',
    shortDescription:
        'Otkrijte kucajuće srce Hercegovine i zakoračite na kamen koji već stoljećima spaja obale, kulture i ljude.',
    fullDescription:
        'Stari Most je čuveni kameni most preko rijeke Neretve u Mostaru, izgrađen u 16. vijeku po nalogu Sulejmana Veličanstvenog. Predstavlja jedan od najprepoznatljivijih simbola Bosne i Hercegovine i remek-djelo osmanske arhitekture na Balkanu.',
    imagePath: 'lib/assets/stari_most.jpg',
    galleryImages: [
      'lib/assets/stari_most.jpg',
      'lib/assets/images.jpg',
      'lib/assets/kravica.jpg',
      'lib/assets/stari_most.jpg',
    ],
    category: 'Historija',
    isFeatured: true,
    address: 'Stari grad, 88000 Mostar',
    distanceLabel: '55 km',
    heritage: 'UNESCO Svjetska baština',
    rating: 4.9,
    latitude: 43.3373,
    longitude: 17.8150,
  ),
  Attraction(
    id: 'bascarsija',
    city: 'SARAJEVO',
    title: 'Baščaršija',
    fullTitle: 'Baščaršija, Sarajevo',
    typeLabel: 'Kulturno-historijska jezgra',
    shortDescription:
        'Prepoznatljiva drvena fontana u osmanskom stilu, smještena na Središnjem trgu. Legenda kaže: tko se jednom napije vode sa Sebilja...',
    fullDescription:
        'Baščaršija je stara sarajevska čaršija i historijsko-kulturno središte grada, osnovana u 15. vijeku. Poznata je po Sebilju, tradicionalnim zanatskim radnjama, mirisu bosanske kahve i spoju osmanske i austrougarske arhitekture.',
    imagePath: 'lib/assets/images.jpg',
    galleryImages: [
      'lib/assets/images.jpg',
      'lib/assets/stari_most.jpg',
      'lib/assets/kravica.jpg',
      'lib/assets/images.jpg',
    ],
    category: 'Kultura',
    address: 'Baščaršija, 71000 Sarajevo',
    distanceLabel: '2 km',
    heritage: 'Nacionalni spomenik BiH',
    rating: 4.8,
    latitude: 43.8598,
    longitude: 18.4313,
  ),
  Attraction(
    id: 'vodopad_kravica',
    city: 'LJUBUŠKI',
    title: 'Vodopad Kravica',
    fullTitle: 'Vodopad Kravica, Ljubuški',
    typeLabel: 'Prirodni spomenik',
    shortDescription:
        'Vodopad Kravica, smješten na rijeci Trebižat u blizini Ljubuškog, prirodni je amfiteatar od sedre koji stvara bajkovit prizor i pruža...',
    fullDescription:
        'Vodopad Kravica je jedan od najljepših prirodnih dragulja Hercegovine. Smješten na rijeci Trebižat, visok oko 25 metara i širok više od 120 metara, okružen je bujnom vegetacijom i smaragdnom vodom idealnom za ljetni predah.',
    imagePath: 'lib/assets/kravica.jpg',
    galleryImages: [
      'lib/assets/kravica.jpg',
      'lib/assets/stari_most.jpg',
      'lib/assets/images.jpg',
      'lib/assets/kravica.jpg',
    ],
    category: 'Priroda',
    address: 'Studenci, 88320 Ljubuški',
    distanceLabel: '140 km',
    heritage: 'Zaštićeni prirodni lokalitet',
    rating: 4.8,
    latitude: 43.1561,
    longitude: 17.6080,
  ),
  Attraction(
    id: 'vodopad_skakavac',
    city: 'SARAJEVO',
    title: 'Vodopad Skakavac',
    fullTitle: 'Vodopad Skakavac, Sarajevo',
    typeLabel: 'Spomenik prirode',
    shortDescription:
        'Impresivan vodopad visok 98 metara skriven u gustoj šumi sjeverno od Sarajeva, okružen planinarskim stazama i vidikovcima.',
    fullDescription:
        'Vodopad Skakavac nalazi se dvanaest kilometara sjeverno od Sarajeva i jedan je od najviših vodopada u Bosni i Hercegovini. Sa svojih 98 metara visine i zaštićenom bukovom šumom, omiljena je destinacija planinara i ljubitelja prirode.',
    imagePath: 'lib/assets/kravica.jpg',
    galleryImages: [
      'lib/assets/kravica.jpg',
      'lib/assets/stari_most.jpg',
      'lib/assets/images.jpg',
      'lib/assets/kravica.jpg',
    ],
    category: 'Priroda',
    address: 'Nahorevo, 71000 Sarajevo',
    distanceLabel: '15 km',
    heritage: 'Spomenik prirode Skakavac',
    rating: 4.4,
    latitude: 43.9486,
    longitude: 18.4481,
    showOnMapOverview: true,
  ),
  Attraction(
    id: 'vrelo_bosne',
    city: 'SARAJEVO',
    title: 'Vrelo Bosne',
    fullTitle: 'Vrelo Bosne, Ilidža',
    typeLabel: 'Spomenik prirode',
    shortDescription:
        'Čarobni park izvora rijeke Bosne u podnožju Igmana, poznat po drvenim mostovima, labudovima i mirnoj Velikoj aleji.',
    fullDescription:
        'Vrelo Bosne je zaštićeni spomenik prirode na periferiji Sarajeva gdje ispod planine Igman izbijaju kristalno čisti izvori rijeke Bosne. Park je povezan s Ilidžom čuvenom Velikom alejom platana i kestena.',
    imagePath: 'lib/assets/images.jpg',
    galleryImages: [
      'lib/assets/kravica.jpg',
      'lib/assets/images.jpg',
      'lib/assets/stari_most.jpg',
      'lib/assets/kravica.jpg',
    ],
    category: 'Priroda',
    address: 'Velika aleja, 71210 Ilidža',
    distanceLabel: '43 km',
    heritage: 'Spomenik prirode Vrelo Bosne',
    rating: 4.7,
    latitude: 43.8186,
    longitude: 18.2694,
    showOnMapOverview: true,
  ),
  Attraction(
    id: 'trebevic',
    city: 'SARAJEVO',
    title: 'Trebević',
    fullTitle: 'Trebević, Sarajevo',
    typeLabel: 'Zaštićeni pejzaž',
    shortDescription:
        'Olimpijska planina iznad Sarajeva dostupna žičarom, idealna za šetnju, vidikovce i obilazak čuvene bob staze.',
    fullDescription:
        'Trebević je jedna od najbližih planina centru Sarajeva. Poznata je po panoramskim pogledima na grad, gustim borovim šumama, napuštenoj olimpijskoj bob stazi iz 1984. godine i modernoj Trebevićkoj žičari.',
    imagePath: 'lib/assets/stari_most.jpg',
    galleryImages: [
      'lib/assets/stari_most.jpg',
      'lib/assets/kravica.jpg',
      'lib/assets/images.jpg',
      'lib/assets/stari_most.jpg',
    ],
    category: 'Avantura',
    address: 'Trebević, 71000 Sarajevo',
    distanceLabel: '12 km',
    heritage: 'Zaštićeni pejzaž Trebević',
    rating: 4.7,
    latitude: 43.8211,
    longitude: 18.4586,
    showOnMapOverview: true,
  ),
  Attraction(
    id: 'bjelasnica',
    city: 'TRNOVO',
    title: 'Bjelašnica',
    fullTitle: 'Bjelašnica, Trnovo',
    typeLabel: 'Olimpijska planina',
    shortDescription:
        'Visoka dinarska planina poznata po zimskim sportovima, planinskim selima poput Lukomira i netaknutim grebenima.',
    fullDescription:
        'Bjelašnica je olimpijska planina južno od Sarajeva koja nudi spektakularne alpske pejzaže tokom cijele godine — od skijanja zimi do planinarenja i obilaska tradicionalnih sela ljeti.',
    imagePath: 'lib/assets/kravica.jpg',
    galleryImages: [
      'lib/assets/stari_most.jpg',
      'lib/assets/kravica.jpg',
      'lib/assets/images.jpg',
      'lib/assets/kravica.jpg',
    ],
    category: 'Avantura',
    address: 'Babin Do, 71220 Trnovo',
    distanceLabel: '32 km',
    heritage: 'Olimpijsko naslijeđe 1984.',
    rating: 4.7,
    latitude: 43.7042,
    longitude: 18.2564,
    showOnMapOverview: true,
  ),
];
