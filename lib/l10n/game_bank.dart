import '../services/app_state.dart';

class GameBank {
  static String get _lang => AppState.instance.uiLanguage;

  static List<Map<String, Object>> quizQuestions() {
    switch (_lang) {
      case 'en':
        return _quizEn;
      case 'pt':
        return _quizPt;
      case 'fr':
        return _quizFr;
      default:
        return _quizEs;
    }
  }

  static List<Map<String, Object>> trueFalseItems() {
    switch (_lang) {
      case 'en':
        return _tfEn;
      case 'pt':
        return _tfPt;
      case 'fr':
        return _tfFr;
      default:
        return _tfEs;
    }
  }

  static List<Map<String, Object>> whoAmICharacters() {
    switch (_lang) {
      case 'en':
        return _whoEn;
      case 'pt':
        return _whoPt;
      case 'fr':
        return _whoFr;
      default:
        return _whoEs;
    }
  }

  static const List<Map<String, Object>> _quizEs = [
    {'d': 'easy', 'q': '¿Quién construyó el arca?', 'a': ['Noé', 'Moisés', 'Abraham', 'David'], 'ref': 'Génesis 6:14', 'exp': 'Dios mandó a Noé construir el arca para salvar a su familia del diluvio.'},
    {'d': 'easy', 'q': '¿En qué libro comienza la Biblia?', 'a': ['Génesis', 'Éxodo', 'Salmos', 'Mateo'], 'ref': 'Génesis 1:1', 'exp': 'Génesis relata la creación del mundo y los inicios del pueblo de Israel.'},
    {'d': 'easy', 'q': '¿Quién derrotó a Goliat?', 'a': ['David', 'Saúl', 'Sansón', 'Josué'], 'ref': '1 Samuel 17:50', 'exp': 'David venció al filisteo Goliat con una honda y una piedra confiando en Dios.'},
    {'d': 'easy', 'q': '¿Dónde nació Jesús?', 'a': ['Belén', 'Nazaret', 'Jerusalén', 'Egipto'], 'ref': 'Mateo 2:1', 'exp': 'Jesús nació en Belén de Judea en días del rey Herodes.'},
    {'d': 'easy', 'q': '¿Cuál es el último libro de la Biblia?', 'a': ['Apocalipsis', 'Judas', 'Hebreos', 'Malaquías'], 'ref': 'Apocalipsis 22:21', 'exp': 'Apocalipsis es el libro profético final del Nuevo Testamento.'},
    {'d': 'normal', 'q': '¿Cuántos días y noches llovió en el diluvio?', 'a': ['40', '7', '12', '100'], 'ref': 'Génesis 7:12', 'exp': 'Hubo lluvia sobre la tierra cuarenta días y cuarenta noches.'},
    {'d': 'normal', 'q': '¿Quién fue lanzado al foso de los leones?', 'a': ['Daniel', 'Jeremías', 'Elías', 'José'], 'ref': 'Daniel 6:16', 'exp': 'Daniel fue librado milagrosamente por Dios en el foso de los leones.'},
    {'d': 'normal', 'q': '¿Quién negó a Jesús tres veces?', 'a': ['Pedro', 'Juan', 'Judas', 'Tomás'], 'ref': 'Lucas 22:61-62', 'exp': 'Pedro negó a Jesús tres veces antes que cantara el gallo.'},
    {'d': 'normal', 'q': '¿Cuántos libros tiene la Biblia (RVR1960)?', 'a': ['66', '73', '39', '27'], 'ref': 'Canon bíblico', 'exp': '39 libros en el Antiguo Testamento y 27 en el Nuevo Testamento.'},
    {'d': 'hard', 'q': '¿Quién sucedió a Moisés como líder de Israel?', 'a': ['Josué', 'Caleb', 'Aarón', 'Gedeón'], 'ref': 'Josué 1:1-2', 'exp': 'Josué hijo de Nun fue comisionado para cruzar el Jordán.'},
    {'d': 'hard', 'q': '¿Qué profeta fue arrebatado en un torbellino con carro de fuego?', 'a': ['Elías', 'Eliseo', 'Isaías', 'Ezequiel'], 'ref': '2 Reyes 2:11', 'exp': 'Elías subió al cielo en un torbellino ante Eliseo.'},
    {'d': 'expert', 'q': '¿Quién fue el primer rey de Israel?', 'a': ['Saúl', 'David', 'Salomón', 'Samuel'], 'ref': '1 Samuel 10:1', 'exp': 'Samuel ungió a Saúl hijo de Cis como primer rey de Israel.'},
    {'d': 'expert', 'q': '¿En qué isla estuvo desterrado el apóstol Juan?', 'a': ['Patmos', 'Chipre', 'Creta', 'Malta'], 'ref': 'Apocalipsis 1:9', 'exp': 'Juan estaba en la isla llamada Patmos por causa de la palabra de Dios.'},
  ];

  static const List<Map<String, Object>> _quizEn = [
    {'d': 'easy', 'q': 'Who built the ark?', 'a': ['Noah', 'Moses', 'Abraham', 'David'], 'ref': 'Genesis 6:14', 'exp': 'God commanded Noah to build an ark to save his family from the flood.'},
    {'d': 'easy', 'q': 'Which book begins the Bible?', 'a': ['Genesis', 'Exodus', 'Psalms', 'Matthew'], 'ref': 'Genesis 1:1', 'exp': 'Genesis tells of the creation of the world and the beginnings of Israel.'},
    {'d': 'easy', 'q': 'Who defeated Goliath?', 'a': ['David', 'Saul', 'Samson', 'Joshua'], 'ref': '1 Samuel 17:50', 'exp': 'David prevailed over Goliath with a sling and a stone, trusting in God.'},
    {'d': 'easy', 'q': 'Where was Jesus born?', 'a': ['Bethlehem', 'Nazareth', 'Jerusalem', 'Egypt'], 'ref': 'Matthew 2:1', 'exp': 'Jesus was born in Bethlehem of Judea in the days of Herod the king.'},
    {'d': 'easy', 'q': 'What is the last book of the Bible?', 'a': ['Revelation', 'Jude', 'Hebrews', 'Malachi'], 'ref': 'Revelation 22:21', 'exp': 'Revelation is the final prophetic book of the New Testament.'},
    {'d': 'normal', 'q': 'How many days and nights did it rain during the flood?', 'a': ['40', '7', '12', '100'], 'ref': 'Genesis 7:12', 'exp': 'The rain was upon the earth forty days and forty nights.'},
    {'d': 'normal', 'q': 'Who was cast into the den of lions?', 'a': ['Daniel', 'Jeremiah', 'Elijah', 'Joseph'], 'ref': 'Daniel 6:16', 'exp': 'God miraculously delivered Daniel from the lions.'},
    {'d': 'normal', 'q': 'Who denied Jesus three times?', 'a': ['Peter', 'John', 'Judas', 'Thomas'], 'ref': 'Luke 22:61-62', 'exp': 'Peter denied Jesus three times before the rooster crowed.'},
    {'d': 'normal', 'q': 'How many books are in the Protestant Bible?', 'a': ['66', '73', '39', '27'], 'ref': 'Biblical Canon', 'exp': '39 books in the Old Testament and 27 in the New Testament.'},
    {'d': 'hard', 'q': 'Who succeeded Moses as leader of Israel?', 'a': ['Joshua', 'Caleb', 'Aaron', 'Gideon'], 'ref': 'Joshua 1:1-2', 'exp': 'Joshua the son of Nun was commissioned to cross the Jordan.'},
    {'d': 'hard', 'q': 'Which prophet was taken up by a whirlwind with a chariot of fire?', 'a': ['Elijah', 'Elisha', 'Isaiah', 'Ezekiel'], 'ref': '2 Kings 2:11', 'exp': 'Elijah went up by a whirlwind into heaven before Elisha.'},
    {'d': 'expert', 'q': 'Who was the first king of Israel?', 'a': ['Saul', 'David', 'Solomon', 'Samuel'], 'ref': '1 Samuel 10:1', 'exp': 'Samuel anointed Saul the son of Kish as the first king of Israel.'},
    {'d': 'expert', 'q': 'On which island was the apostle John exiled?', 'a': ['Patmos', 'Cyprus', 'Crete', 'Malta'], 'ref': 'Revelation 1:9', 'exp': 'John was on the isle called Patmos for the word of God.'},
  ];

  static const List<Map<String, Object>> _quizPt = [
    {'d': 'easy', 'q': 'Quem construiu a arca?', 'a': ['Noé', 'Moisés', 'Abraão', 'Davi'], 'ref': 'Gênesis 6:14', 'exp': 'Deus ordenou a Noé que construísse a arca para salvar sua família do dilúvio.'},
    {'d': 'easy', 'q': 'Em qual livro começa a Bíblia?', 'a': ['Gênesis', 'Êxodo', 'Salmos', 'Mateus'], 'ref': 'Gênesis 1:1', 'exp': 'Gênesis relata a criação do mundo e os primórdios de Israel.'},
    {'d': 'easy', 'q': 'Quem derrotou Golias?', 'a': ['Davi', 'Saul', 'Sansão', 'Josué'], 'ref': '1 Samuel 17:50', 'exp': 'Davi venceu Golias com uma funda e uma pedra confiando em Deus.'},
    {'d': 'easy', 'q': 'Onde Jesus nasceu?', 'a': ['Belém', 'Nazaré', 'Jerusalém', 'Egito'], 'ref': 'Mateus 2:1', 'exp': 'Jesus nasceu em Belém da Judeia nos dias do rei Herodes.'},
    {'d': 'easy', 'q': 'Qual é o último livro da Bíblia?', 'a': ['Apocalipse', 'Judas', 'Hebreus', 'Malaquias'], 'ref': 'Apocalipse 22:21', 'exp': 'Apocalipse é o livro profético final do Novo Testamento.'},
    {'d': 'normal', 'q': 'Quantos dias e noites choveu no dilúvio?', 'a': ['40', '7', '12', '100'], 'ref': 'Gênesis 7:12', 'exp': 'Houve chuva sobre a terra quarenta dias e quarenta noites.'},
    {'d': 'normal', 'q': 'Quem foi lançado na cova dos leões?', 'a': ['Daniel', 'Jeremias', 'Elias', 'José'], 'ref': 'Daniel 6:16', 'exp': 'Deus livrou milagrosamente Daniel na cova dos leões.'},
    {'d': 'normal', 'q': 'Quem negou a Jesus três vezes?', 'a': ['Pedro', 'João', 'Judas', 'Tomé'], 'ref': 'Lucas 22:61-62', 'exp': 'Pedro negou a Jesus três vezes antes que o galo cantasse.'},
    {'d': 'normal', 'q': 'Quantos livros tem a Bíblia?', 'a': ['66', '73', '39', '27'], 'ref': 'Cânon bíblico', 'exp': '39 livros no Antigo Testamento e 27 no Novo Testamento.'},
    {'d': 'hard', 'q': 'Quem sucedeu Moisés como líder de Israel?', 'a': ['Josué', 'Calebe', 'Arão', 'Gideão'], 'ref': 'Josué 1:1-2', 'exp': 'Josué, filho de Num, foi comissionado para atravessar o Jordão.'},
    {'d': 'hard', 'q': 'Qual profeta foi arrebatado num redemoinho com carro de fogo?', 'a': ['Elias', 'Eliseu', 'Isaías', 'Ezequiel'], 'ref': '2 Reis 2:11', 'exp': 'Elias subiu ao céu num redemoinho diante de Eliseu.'},
    {'d': 'expert', 'q': 'Quem foi o primeiro rei de Israel?', 'a': ['Saul', 'Davi', 'Salomão', 'Samuel'], 'ref': '1 Samuel 10:1', 'exp': 'Samuel ungiu Saul, filho de Quis, como primeiro rei de Israel.'},
    {'d': 'expert', 'q': 'Em qual ilha o apóstolo João foi exilado?', 'a': ['Patmos', 'Chipre', 'Creta', 'Malta'], 'ref': 'Apocalipse 1:9', 'exp': 'João estava na ilha chamada Patmos por causa da palavra de Deus.'},
  ];

  static const List<Map<String, Object>> _quizFr = [
    {'d': 'easy', 'q': 'Qui a construit l’arche ?', 'a': ['Noé', 'Moïse', 'Abraham', 'David'], 'ref': 'Genèse 6:14', 'exp': 'Dieu ordonna à Noé de construire l’arche pour sauver sa famille du déluge.'},
    {'d': 'easy', 'q': 'Par quel livre commence la Bible ?', 'a': ['Genèse', 'Exode', 'Psaumes', 'Matthieu'], 'ref': 'Genèse 1:1', 'exp': 'La Genèse relate la création du monde et les débuts d’Israël.'},
    {'d': 'easy', 'q': 'Qui a vaincu Goliath ?', 'a': ['David', 'Saül', 'Samson', 'Josué'], 'ref': '1 Samuel 17:50', 'exp': 'David a vaincu Goliath avec une fronde et une pierre en ayant foi en Dieu.'},
    {'d': 'easy', 'q': 'Où Jésus est-il né ?', 'a': ['Bethléem', 'Nazareth', 'Jérusalem', 'Égypte'], 'ref': 'Matthieu 2:1', 'exp': 'Jésus est né à Bethléem en Judée au temps du roi Hérode.'},
    {'d': 'easy', 'q': 'Quel est le dernier livre de la Bible ?', 'a': ['Apocalypse', 'Jude', 'Hébreux', 'Malachie'], 'ref': 'Apocalypse 22:21', 'exp': 'L’Apocalypse est le dernier livre prophétique du Nouveau Testament.'},
    {'d': 'normal', 'q': 'Combien de jours et de nuits a-t-il plu pendant le déluge ?', 'a': ['40', '7', '12', '100'], 'ref': 'Genèse 7:12', 'exp': 'La pluie tomba sur la terre quarante jours et quarante nuits.'},
    {'d': 'normal', 'q': 'Qui fut jeté dans la fosse aux lions ?', 'a': ['Daniel', 'Jérémie', 'Élie', 'Joseph'], 'ref': 'Daniel 6:16', 'exp': 'Dieu délivra miraculeusement Daniel de la fosse aux lions.'},
    {'d': 'normal', 'q': 'Qui a renié Jésus trois fois ?', 'a': ['Pierre', 'Jean', 'Judas', 'Thomas'], 'ref': 'Luc 22:61-62', 'exp': 'Pierre a renié Jésus trois fois avant que le coq chante.'},
    {'d': 'normal', 'q': 'Combien de livres compte la Bible ?', 'a': ['66', '73', '39', '27'], 'ref': 'Canon biblique', 'exp': '39 livres dans l’Ancien Testament et 27 dans le Nouveau Testament.'},
    {'d': 'hard', 'q': 'Qui succéda à Moïse à la tête d’Israël ?', 'a': ['Josué', 'Caleb', 'Aaron', 'Gédéon'], 'ref': 'Josué 1:1-2', 'exp': 'Josué, fils de Nun, fut chargé de traverser le Jourdain.'},
    {'d': 'hard', 'q': 'Quel prophète fut enlevé au ciel dans un tourbillon avec un char de feu ?', 'a': ['Élie', 'Élisée', 'Ésaïe', 'Ézéchiel'], 'ref': '2 Rois 2:11', 'exp': 'Élie monta au ciel dans un tourbillon devant Élisée.'},
    {'d': 'expert', 'q': 'Qui fut le premier roi d’Israël ?', 'a': ['Saül', 'David', 'Salomon', 'Samuel'], 'ref': '1 Samuel 10:1', 'exp': 'Samuel oignit Saül, fils de Kis, comme premier roi d’Israël.'},
    {'d': 'expert', 'q': 'Sur quelle île l’apôtre Jean fut-il exilé ?', 'a': ['Patmos', 'Chypre', 'Crète', 'Malte'], 'ref': 'Apocalypse 1:9', 'exp': 'Jean était dans l’île appelée Patmos à cause de la parole de Dieu.'},
  ];

  static const List<Map<String, Object>> _tfEs = [
    {'s': 'Moisés recibió las tablas de la ley en el monte Sinaí.', 'v': true, 'ref': 'Éxodo 31:18', 'exp': 'Dios entregó a Moisés dos tablas de piedra escritas en el monte Sinaí.'},
    {'s': 'El libro de Salmos está en el Nuevo Testamento.', 'v': false, 'ref': 'Antiguo Testamento', 'exp': 'Salmos pertenece al Antiguo Testamento.'},
    {'s': 'Jonás estuvo tres días y tres noches en el vientre de un gran pez.', 'v': true, 'ref': 'Jonás 1:17', 'exp': 'Jehová preparó un gran pez que tragó a Jonás por tres días y tres noches.'},
    {'s': 'David fue el hermano mayor de todos los hijos de Isaí.', 'v': false, 'ref': '1 Samuel 16:11', 'exp': 'David era el menor de los hijos de Isaí.'},
    {'s': 'Jesús alimentó a cinco mil hombres con cinco panes y dos peces.', 'v': true, 'ref': 'Mateo 14:17-21', 'exp': 'Todos comieron y se saciaron, y recogieron doce cestas.'},
    {'s': 'Pablo escribió la epístola a los Romanos.', 'v': true, 'ref': 'Romanos 1:1', 'exp': 'El apóstol Pablo dirigió esta carta a los creyentes de Roma.'},
    {'s': 'El libro de Hechos fue escrito por el apóstol Pedro.', 'v': false, 'ref': 'Hechos 1:1', 'exp': 'Hechos de los Apóstoles fue escrito por Lucas, dirigido a Teófilo.'},
    {'s': 'Rut era originaria de Moab.', 'v': true, 'ref': 'Rut 1:4', 'exp': 'Rut era una mujer moabita que acompañó a su suegra Noemí a Belén.'},
  ];

  static const List<Map<String, Object>> _tfEn = [
    {'s': 'Moses received the tablets of the law on Mount Sinai.', 'v': true, 'ref': 'Exodus 31:18', 'exp': 'God gave Moses two tables of stone written on Mount Sinai.'},
    {'s': 'The book of Psalms is in the New Testament.', 'v': false, 'ref': 'Old Testament', 'exp': 'Psalms belongs to the Old Testament.'},
    {'s': 'Jonah spent three days and three nights in the belly of a great fish.', 'v': true, 'ref': 'Jonah 1:17', 'exp': 'The Lord prepared a great fish to swallow Jonah for three days and three nights.'},
    {'s': 'David was the oldest of all Jesse’s sons.', 'v': false, 'ref': '1 Samuel 16:11', 'exp': 'David was the youngest of Jesse’s sons.'},
    {'s': 'Jesus fed five thousand men with five loaves and two fishes.', 'v': true, 'ref': 'Matthew 14:17-21', 'exp': 'They all ate and were filled, and took up twelve baskets.'},
    {'s': 'Paul wrote the epistle to the Romans.', 'v': true, 'ref': 'Romans 1:1', 'exp': 'The apostle Paul addressed this letter to the believers in Rome.'},
    {'s': 'The book of Acts was written by the apostle Peter.', 'v': false, 'ref': 'Acts 1:1', 'exp': 'Acts of the Apostles was written by Luke, addressed to Theophilus.'},
    {'s': 'Ruth was originally from Moab.', 'v': true, 'ref': 'Ruth 1:4', 'exp': 'Ruth was a Moabitess who accompanied her mother-in-law Naomi to Bethlehem.'},
  ];

  static const List<Map<String, Object>> _tfPt = [
    {'s': 'Moisés recebeu as tábuas da lei no monte Sinai.', 'v': true, 'ref': 'Êxodo 31:18', 'exp': 'Deus entregou a Moisés duas tábuas de pedra no monte Sinai.'},
    {'s': 'O livro de Salmos está no Novo Testamento.', 'v': false, 'ref': 'Antigo Testamento', 'exp': 'Salmos pertence ao Antigo Testamento.'},
    {'s': 'Jonas ficou três dias e três noites no ventre de um grande peixe.', 'v': true, 'ref': 'Jonas 1:17', 'exp': 'O Senhor preparou um grande peixe que engoliu a Jonas.'},
    {'s': 'Davi era o filho mais velho de Jessé.', 'v': false, 'ref': '1 Samuel 16:11', 'exp': 'Davi era o filho mais novo de Jessé.'},
    {'s': 'Jesus alimentou cinco mil homens com cinco pães e dois peixes.', 'v': true, 'ref': 'Mateus 14:17-21', 'exp': 'Todos comeram e se fartaram, recolhendo doze cestos.'},
    {'s': 'Paulo escreveu a epístola aos Romanos.', 'v': true, 'ref': 'Romanos 1:1', 'exp': 'O apóstolo Paulo escreveu esta carta aos cristãos em Roma.'},
    {'s': 'O livro de Atos foi escrito pelo apóstolo Pedro.', 'v': false, 'ref': 'Atos 1:1', 'exp': 'Atos dos Apóstolos foi escrito por Lucas, dirigido a Teófilo.'},
    {'s': 'Rute era natural de Moabe.', 'v': true, 'ref': 'Rute 1:4', 'exp': 'Rute era moabita e acompanhou sua sogra Noemi até Belém.'},
  ];

  static const List<Map<String, Object>> _tfFr = [
    {'s': 'Moïse a reçu les tables de la loi sur le mont Sinaï.', 'v': true, 'ref': 'Exode 31:18', 'exp': 'Dieu donna à Moïse deux tables de pierre sur le mont Sinaï.'},
    {'s': 'Le livre des Psaumes se trouve dans le Nouveau Testament.', 'v': false, 'ref': 'Ancien Testament', 'exp': 'Les Psaumes appartiennent à l’Ancien Testament.'},
    {'s': 'Jonas passa trois jours et trois nuits dans le ventre d’un grand poisson.', 'v': true, 'ref': 'Jonas 1:17', 'exp': 'L’Éternel fit venir un grand poisson pour engloutir Jonas.'},
    {'s': 'David était l’aîné de tous les fils d’Isaï.', 'v': false, 'ref': '1 Samuel 16:11', 'exp': 'David était le plus jeune des fils d’Isaï.'},
    {'s': 'Jésus nourrit cinq mille hommes avec cinq pains et deux poissons.', 'v': true, 'ref': 'Matthieu 14:17-21', 'exp': 'Tous mangèrent et furent rassasiés, et l’on remplit douze paniers.'},
    {'s': 'Paul a écrit l’épître aux Romains.', 'v': true, 'ref': 'Romains 1:1', 'exp': 'L’apôtre Paul adressa cette lettre aux croyants de Rome.'},
    {'s': 'Le livre des Actes a été écrit par l’apôtre Pierre.', 'v': false, 'ref': 'Actes 1:1', 'exp': 'Les Actes des Apôtres ont été écrits par Luc, adressés à Théophile.'},
    {'s': 'Ruth était originaire de Moab.', 'v': true, 'ref': 'Ruth 1:4', 'exp': 'Ruth était une Moabite qui accompagna sa belle-mère Naomi à Bethléem.'},
  ];

  static const List<Map<String, Object>> _whoEs = [
    {
      'name': 'Noé',
      'opts': ['Noé', 'Abraham', 'Moisés', 'Lot'],
      'clues': ['Fui llamado por Dios para construir un arca.', 'Mi familia entró conmigo en el arca.', 'Sobreviví al diluvio y vi el arco iris como señal del pacto.'],
      'ref': 'Génesis 6-9',
      'exp': 'Noé halló gracia ante los ojos de Jehová y construyó el arca.',
    },
    {
      'name': 'Moisés',
      'opts': ['Moisés', 'Josué', 'Aarón', 'Elías'],
      'clues': ['Fui puesto en una arquilla de juncos en el río.', 'Vi una zarza que ardía sin consumirse.', 'Guié a Israel fuera de Egipto y recibí la ley en el Sinaí.'],
      'ref': 'Éxodo 2-20',
      'exp': 'Dios llamó a Moisés para liberar al pueblo de Israel.',
    },
    {
      'name': 'David',
      'opts': ['David', 'Saúl', 'Salomón', 'Jonatán'],
      'clues': ['Cuidaba las ovejas de mi padre en Belén.', 'Tocaba el arpa y derroté a un gigante con una honda.', 'Fui rey de Israel y escribí muchos salmos.'],
      'ref': '1 Samuel 16-17',
      'exp': 'David fue ungido por Samuel y llegó a ser rey de Israel.',
    },
    {
      'name': 'Daniel',
      'opts': ['Daniel', 'José', 'Ezequiel', 'Jeremías'],
      'clues': ['Fui llevado cautivo a Babilonia siendo joven.', 'Interpreté sueños e inscripciones reales.', 'Oraba tres veces al día y fui librado del foso de los leones.'],
      'ref': 'Daniel 1-6',
      'exp': 'Dios protegió a Daniel por su fidelidad.',
    },
    {
      'name': 'Ester',
      'opts': ['Ester', 'Rut', 'Débora', 'María'],
      'clues': ['Fui criada por mi primo Mardoqueo.', 'Llegué a ser reina en Susa.', 'Arriesgué mi vida ante el rey para salvar a mi pueblo.'],
      'ref': 'Ester 2-7',
      'exp': 'La reina Ester intercedió por el pueblo judío.',
    },
    {
      'name': 'Pablo',
      'opts': ['Pablo', 'Pedro', 'Bernabé', 'Esteban'],
      'clues': ['Antes de mi conversión perseguía a la iglesia.', 'Tuve un encuentro con Jesús camino a Damasco.', 'Escribí muchas epístolas y viajé como apóstol a los gentiles.'],
      'ref': 'Hechos 9',
      'exp': 'Saulo de Tarso se convirtió en el apóstol Pablo.',
    },
  ];

  static const List<Map<String, Object>> _whoEn = [
    {
      'name': 'Noah',
      'opts': ['Noah', 'Abraham', 'Moses', 'Lot'],
      'clues': ['God called me to build an ark.', 'My family entered the ark with me.', 'I survived the flood and saw the rainbow as a covenant sign.'],
      'ref': 'Genesis 6-9',
      'exp': 'Noah found grace in the eyes of the Lord and built the ark.',
    },
    {
      'name': 'Moses',
      'opts': ['Moses', 'Joshua', 'Aaron', 'Elijah'],
      'clues': ['I was placed in a basket of bulrushes in the river.', 'I saw a bush that burned without being consumed.', 'I led Israel out of Egypt and received the law at Sinai.'],
      'ref': 'Exodus 2-20',
      'exp': 'God called Moses to deliver the people of Israel.',
    },
    {
      'name': 'David',
      'opts': ['David', 'Saul', 'Solomon', 'Jonathan'],
      'clues': ['I tended my father’s sheep in Bethlehem.', 'I played the harp and defeated a giant with a sling.', 'I became king of Israel and wrote many psalms.'],
      'ref': '1 Samuel 16-17',
      'exp': 'David was anointed by Samuel and became king of Israel.',
    },
    {
      'name': 'Daniel',
      'opts': ['Daniel', 'Joseph', 'Ezekiel', 'Jeremiah'],
      'clues': ['I was taken captive to Babylon in my youth.', 'I interpreted royal dreams and mysterious writing.', 'I prayed three times a day and was saved from the lions’ den.'],
      'ref': 'Daniel 1-6',
      'exp': 'God protected Daniel because of his faithfulness.',
    },
    {
      'name': 'Esther',
      'opts': ['Esther', 'Ruth', 'Deborah', 'Mary'],
      'clues': ['I was raised by my cousin Mordecai.', 'I became queen in Susa.', 'I risked my life before the king to save my people.'],
      'ref': 'Esther 2-7',
      'exp': 'Queen Esther interceded for the Jewish people.',
    },
    {
      'name': 'Paul',
      'opts': ['Paul', 'Peter', 'Barnabas', 'Stephen'],
      'clues': ['Before my conversion I persecuted the church.', 'I encountered Jesus on the road to Damascus.', 'I wrote many epistles and traveled as apostle to the Gentiles.'],
      'ref': 'Acts 9',
      'exp': 'Saul of Tarsus became the apostle Paul.',
    },
  ];

  static const List<Map<String, Object>> _whoPt = [
    {
      'name': 'Noé',
      'opts': ['Noé', 'Abraão', 'Moisés', 'Ló'],
      'clues': ['Fui chamado por Deus para construir uma arca.', 'Minha família entrou comigo na arca.', 'Sobrevivi ao dilúvio e vi o arco-íris como sinal da aliança.'],
      'ref': 'Gênesis 6-9',
      'exp': 'Noé achou graça aos olhos do Senhor e construiu a arca.',
    },
    {
      'name': 'Moisés',
      'opts': ['Moisés', 'Josué', 'Arão', 'Elias'],
      'clues': ['Fui colocado em um cesto de juncos no rio.', 'Vi uma sarça que ardia sem se consumir.', 'Guiei Israel para fora do Egito e recebi a lei no Sinai.'],
      'ref': 'Êxodo 2-20',
      'exp': 'Deus chamou Moisés para libertar o povo de Israel.',
    },
    {
      'name': 'Davi',
      'opts': ['Davi', 'Saul', 'Salomão', 'Jônatas'],
      'clues': ['Cuidava das ovelhas de meu pai em Belém.', 'Tocava harpa e derrotei um gigante com uma funda.', 'Fui rei de Israel e escrevi muitos salmos.'],
      'ref': '1 Samuel 16-17',
      'exp': 'Davi foi ungido por Samuel e tornou-se rei de Israel.',
    },
    {
      'name': 'Daniel',
      'opts': ['Daniel', 'José', 'Ezequiel', 'Jeremias'],
      'clues': ['Fui levado cativo para a Babilônia quando jovem.', 'Interpretei sonhos e escrituras reais.', 'Orava três vezes ao dia e fui livrado da cova dos leões.'],
      'ref': 'Daniel 1-6',
      'exp': 'Deus protegeu Daniel por sua fidelidade.',
    },
    {
      'name': 'Ester',
      'opts': ['Ester', 'Rute', 'Débora', 'Maria'],
      'clues': ['Fui criada por meu primo Mardoqueu.', 'Tornei-me rainha em Susã.', 'Arrisquei minha vida diante do rei para salvar meu povo.'],
      'ref': 'Ester 2-7',
      'exp': 'A rainha Ester intercedeu pelo povo judeu.',
    },
    {
      'name': 'Paulo',
      'opts': ['Paulo', 'Pedro', 'Barnabé', 'Estêvão'],
      'clues': ['Antes da minha conversão eu perseguia a igreja.', 'Tive um encontro com Jesus a caminho de Damasco.', 'Escrevi muitas epístolas e viajei como apóstolo aos gentios.'],
      'ref': 'Atos 9',
      'exp': 'Saulo de Tarso tornou-se o apóstolo Paulo.',
    },
  ];

  static const List<Map<String, Object>> _whoFr = [
    {
      'name': 'Noé',
      'opts': ['Noé', 'Abraham', 'Moïse', 'Lot'],
      'clues': ['J’ai été appelé par Dieu pour construire une arche.', 'Ma famille est entrée avec moi dans l’arche.', 'J’ai survécu au déluge et vu l’arc-en-ciel comme signe d’alliance.'],
      'ref': 'Genèse 6-9',
      'exp': 'Noé trouva grâce aux yeux de l’Éternel et bâtit l’arche.',
    },
    {
      'name': 'Moïse',
      'opts': ['Moïse', 'Josué', 'Aaron', 'Élie'],
      'clues': ['J’ai été déposé dans un coffret de jonc sur le fleuve.', 'J’ai vu un buisson qui brûlait sans se consumer.', 'J’ai conduit Israël hors d’Égypte et reçu la loi au Sinaï.'],
      'ref': 'Exode 2-20',
      'exp': 'Dieu appela Moïse pour délivrer le peuple d’Israël.',
    },
    {
      'name': 'David',
      'opts': ['David', 'Saül', 'Salomon', 'Jonathan'],
      'clues': ['Je gardais les brebis de mon père à Bethléem.', 'Je jouais de la harpe et j’ai vaincu un géant avec une fronde.', 'Je suis devenu roi d’Israël et j’ai écrit de nombreux psaumes.'],
      'ref': '1 Samuel 16-17',
      'exp': 'David fut oint par Samuel et devint roi d’Israël.',
    },
    {
      'name': 'Daniel',
      'opts': ['Daniel', 'Joseph', 'Ézéchiel', 'Jérémie'],
      'clues': ['J’ai été emmené captif à Babylone dans ma jeunesse.', 'J’ai interprété des songes et une écriture mystérieuse.', 'Je priais trois fois par jour et fus sauvé de la fosse aux lions.'],
      'ref': 'Daniel 1-6',
      'exp': 'Dieu protégea Daniel à cause de sa fidélité.',
    },
    {
      'name': 'Esther',
      'opts': ['Esther', 'Ruth', 'Débora', 'Marie'],
      'clues': ['J’ai été élevée par mon cousin Mardochée.', 'Je suis devenue reine à Suse.', 'J’ai risqué ma vie devant le roi pour sauver mon peuple.'],
      'ref': 'Esther 2-7',
      'exp': 'La reine Esther intercéda pour le peuple juif.',
    },
    {
      'name': 'Paul',
      'opts': ['Paul', 'Pierre', 'Barnabas', 'Étienne'],
      'clues': ['Avant ma conversion, je persécutais l’Église.', 'J’ai rencontré Jésus sur le chemin de Damas.', 'J’ai écrit de nombreuses épîtres et voyagé comme apôtre des nations.'],
      'ref': 'Actes 9',
      'exp': 'Saul de Tarse devint l’apôtre Paul.',
    },
  ];
}
