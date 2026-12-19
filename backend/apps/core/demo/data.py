"""Donnees de demonstration Wladi : boutique algerienne ou les parents achetent pour leurs
enfants de 0 a 18 ans (vetements, ecole, jouets, sport, livres, puericulture...).

Les cles d'images (`img`) renvoient aux fichiers `assets/<cle>.jpg` (photos libres
Openverse, credits dans `assets/CREDITS.md`).

Champs Wladi des produits : `ages` (tranches parmi "0-2", "3-5", "6-9", "10-13", "14-18" ;
liste vide = tous ages) et `audience` ("unisex", "boy" ou "girl").
"""
from decimal import Decimal

DEMO_EMAIL_DOMAIN = "demo.app"

# --- Referentiels --------------------------------------------------------------------

COLORS = [
    ("Bleu marine", "#1F2A44"), ("Bleu ciel", "#A7C7E7"), ("Bleu", "#2AA4E7"),
    ("Noir", "#1A1A1A"), ("Blanc", "#FAFAFA"), ("Gris", "#9E9E9E"), ("Rouge", "#E53935"),
    ("Rose", "#F48FB1"), ("Violet", "#8E6CC0"), ("Vert", "#43A047"), ("Jaune", "#F2C94C"),
    ("Orange", "#FB8C00"), ("Beige", "#D7C4A3"), ("Marron", "#6D4C41"),
]

BRANDS = [
    "LEGO", "Playmobil", "Fisher-Price", "Ravensburger", "Corolle", "Crayola",
    "Faber-Castell", "Maped", "Clairefontaine", "Tann's", "Casio", "Decathlon", "Kiabi",
    "Okaïdi", "Nike Kids", "Adidas Kids", "Chicco", "Usborne", "Play-Doh",
]

# Onglets de l'accueil = categories racines (slugs references par les centres d'interet,
# `apps.kids`) ; grille « Categories » = `featured`.
# (slug, nom, image, featured, [(slug, nom, image, featured), ...])
CATEGORIES = [
    ("clothing", "Vêtements", "robe-fille-1", True, [
        ("clothing-baby", "Bébé", "body-bebe-1", False),
        ("clothing-tshirts", "T-shirts & hauts", "tshirt-enfant-1", False),
        ("clothing-pants", "Pantalons & jeans", "jean-enfant-1", False),
        ("clothing-dresses", "Robes & jupes", "robe-fille-1", False),
        ("clothing-sweats", "Sweats & pulls", "sweat-ado-1", False),
        ("clothing-pyjamas", "Pyjamas", "pyjama-1", False),
        ("clothing-jackets", "Vestes & manteaux", "doudoune-1", False),
    ]),
    ("shoes", "Chaussures", "baskets-enfant-1", True, [
        ("shoes-baby", "Premiers pas", "chaussons-bebe-1", False),
        ("shoes-sneakers", "Baskets", "baskets-ado-1", False),
        ("shoes-sandals", "Sandales", "sandales-1", False),
        ("shoes-boots", "Bottes", "bottes-pluie-1", False),
    ]),
    ("school", "École", "cartable-1", True, [
        ("school-bags", "Cartables & sacs à dos", "sac-college-1", False),
        ("school-pencil-cases", "Trousses", "trousse-1", False),
        ("school-notebooks", "Cahiers & papeterie", "cahiers-1", False),
        ("school-supplies", "Fournitures scolaires", "crayons-couleur-1", False),
    ]),
    ("toys", "Jouets & jeux", "lego-1", True, [
        ("toys-baby", "Éveil bébé", "hochet-1", False),
        ("toys-building", "Construction", "lego-1", False),
        ("toys-figures", "Poupées & figurines", "poupee-1", False),
        ("toys-plush", "Peluches", "peluche-1", False),
        ("toys-games", "Jeux de société & puzzles", "puzzle-1", False),
        ("toys-vehicles", "Véhicules", "voiture-rc-1", False),
    ]),
    ("sports", "Sport", "ballon-foot-1", True, [
        ("sports-football", "Football", "ballon-foot-1", False),
        ("sports-bikes", "Vélos & trottinettes", "velo-enfant-1", False),
        ("sports-martial", "Arts martiaux", "judo-1", False),
    ]),
    ("arts-crafts", "Arts & loisirs créatifs", "peinture-1", True, [
        ("arts-drawing", "Dessin & coloriage", "feutres-1", False),
        ("arts-painting", "Peinture", "peinture-1", False),
        ("arts-modeling", "Pâte à modeler", "pate-modeler-1", False),
    ]),
    ("books", "Livres", "album-jeunesse-1", True, [
        ("books-picture", "Albums & imagiers", "livre-bebe-1", False),
        ("books-comics", "BD & mangas", "bd-1", False),
        ("books-novels", "Romans jeunesse", "romans-1", False),
    ]),
    ("music", "Musique", "ukulele-1", False, [
        ("music-toys", "Jouets musicaux", "xylophone-1", False),
        ("music-instruments", "Instruments", "ukulele-2", False),
    ]),
    ("baby-care", "Puériculture", "poussette-1", True, [
        ("baby-strollers", "Poussettes", "poussette-1", False),
        ("baby-car-seats", "Sièges auto", "siege-auto-1", False),
        ("baby-feeding", "Repas", "biberon-1", False),
    ]),
    ("tech", "High-tech", "tablette-1", True, [
        ("tech-tablets", "Tablettes enfants", "tablette-1", False),
        ("tech-audio", "Casques & audio", "casque-1", False),
    ]),
    ("outdoor", "Plein air", "cerf-volant-1", True, [
        ("outdoor-play", "Jeux d'extérieur", "cerf-volant-2", False),
        ("outdoor-beach", "Plage", "plage-1", False),
        ("outdoor-camping", "Camping", "tente-1", False),
    ]),
]

# Ordre d'affichage de la grille « Categories » de l'accueil (categories `featured`).
FEATURED_ORDER = ["clothing", "shoes", "school", "toys", "sports", "arts-crafts", "books",
                  "baby-care", "tech", "outdoor"]

# Tailles enfants.
BABY = ["Naissance", "3 mois", "6 mois", "12 mois", "18 mois", "24 mois"]
TODDLER = ["2 ans", "3 ans", "4 ans", "5 ans"]
KID = ["4 ans", "6 ans", "8 ans", "10 ans"]
PRETEEN = ["8 ans", "10 ans", "12 ans", "14 ans"]
TEEN = ["12 ans", "14 ans", "16 ans"]

DESC = {
    "clothing": ("Coupe {fit} et coton doux, pensée pour bouger toute la journée. Lavage en "
                 "machine à 30 °C. Conseil taille : prenez la taille correspondant à l'âge "
                 "de votre enfant, ou au-dessus s'il est grand pour son âge."),
    "shoes": ("Semelle souple et antidérapante, fermeture facile pour que votre enfant se "
              "chausse seul. Conseil : mesurez le pied et ajoutez 1 cm de marge."),
    "toys": ("Jouet conforme aux normes de sécurité européennes (CE). Respectez l'âge "
             "conseillé : contient parfois de petites pièces. Piles non incluses."),
    "school": ("Indispensable pour la rentrée. Matériaux résistants pensés pour une utilisation "
               "quotidienne en classe."),
    "baby": ("Sans BPA, conforme aux normes européennes de puériculture. Lire attentivement "
             "la notice avant la première utilisation."),
    "other": ("Sélectionné par Wladi pour vos enfants. Livraison partout en Algérie via "
              "Yalidine, paiement à la livraison ou par reçu CCP."),
}

# slug -> dict(name, category, brand, price, compare, sold, rating, rating_count, images,
#              ages, audience, sizes, colors, stock, attrs, fit, season, desc, backorder)
PRODUCTS = [
    # --- Vetements ------------------------------------------------------------------
    dict(slug="barboteuse-bebe-coton-bio", name="Barboteuse bébé coton bio",
         category="clothing-baby", brand="Kiabi", price=1900, compare=2400, sold=640,
         rating="4.7", rating_count=212, images=["body-bebe-1", "body-bebe-2"],
         ages=["0-2"], audience="unisex", sizes=BABY, colors=["Bleu ciel", "Rose"], stock=8,
         fit="Confort", season="All", desc="clothing",
         attrs=[("Matière", "100 % coton biologique"), ("Fermeture", "Pressions à l'entrejambe")]),
    dict(slug="t-shirt-imprime-manches-courtes", name="T-shirt imprimé manches courtes",
         category="clothing-tshirts", brand="Kiabi", price=1200, compare=None, sold=820,
         rating="4.5", rating_count=264, images=["tshirt-enfant-1", "tshirt-enfant-2"],
         ages=["3-5", "6-9"], audience="boy", sizes=["3 ans", "4 ans", "6 ans", "8 ans"],
         colors=["Blanc", "Bleu marine"], stock=10, fit="Regular", season="Summer",
         desc="clothing"),
    dict(slug="jean-slim-stretch-fille", name="Jean slim stretch fille",
         category="clothing-pants", brand="Kiabi", price=2800, compare=None, sold=380,
         rating="4.4", rating_count=121, images=["jean-enfant-1", "jean-enfant-2"],
         ages=["6-9", "10-13"], audience="girl", sizes=PRETEEN, colors=["Bleu"], stock=5,
         fit="Slim", season="All", desc="clothing"),
    dict(slug="robe-fleurie-a-volants", name="Robe fleurie à volants",
         category="clothing-dresses", brand="Okaïdi", price=3200, compare=3900, sold=290,
         rating="4.8", rating_count=134, images=["robe-fille-1"],
         ages=["3-5", "6-9"], audience="girl", sizes=["3 ans", "4 ans", "6 ans", "8 ans"],
         colors=["Rouge", "Rose"], stock=4, fit="Évasée", season="Summer", desc="clothing"),
    dict(slug="sweat-a-capuche-ado", name="Sweat à capuche ado", category="clothing-sweats",
         brand="Kiabi", price=3500, compare=None, sold=360, rating="4.5", rating_count=118,
         images=["sweat-ado-1", "sweat-ado-2"], ages=["10-13", "14-18"], audience="unisex",
         sizes=TEEN, colors=["Gris", "Noir"], stock=6, fit="Oversize", season="Winter",
         desc="clothing"),
    dict(slug="pyjama-2-pieces-etoiles", name="Pyjama 2 pièces étoiles",
         category="clothing-pyjamas", brand="Kiabi", price=2200, compare=None, sold=270,
         rating="4.6", rating_count=88, images=["pyjama-1", "pyjama-2"],
         ages=["3-5", "6-9"], audience="girl", sizes=["3 ans", "4 ans", "6 ans", "8 ans"],
         colors=["Rose", "Bleu marine"], stock=6, fit="Confort", season="All",
         desc="clothing"),
    dict(slug="doudoune-a-capuche-enfant", name="Doudoune à capuche enfant",
         category="clothing-jackets", brand="Decathlon", price=5900, compare=6900, sold=150,
         rating="4.7", rating_count=61, images=["doudoune-1", "doudoune-2"],
         ages=["6-9", "10-13"], audience="unisex", sizes=PRETEEN, colors=["Blanc", "Rouge"],
         stock=0, backorder=10, fit="Regular", season="Winter", desc="clothing"),
    # --- Chaussures -----------------------------------------------------------------
    dict(slug="chaussons-premiers-pas-cuir-souple", name="Chaussons premiers pas cuir souple",
         category="shoes-baby", brand="Chicco", price=2400, compare=None, sold=210,
         rating="4.6", rating_count=73, images=["chaussons-bebe-1", "chaussons-bebe-2"],
         ages=["0-2"], audience="unisex", sizes=["20", "21", "22", "23"],
         colors=["Beige", "Bleu ciel"], stock=4, desc="shoes"),
    dict(slug="baskets-running-nike-kids", name="Baskets running Nike Kids",
         category="shoes-sneakers", brand="Nike Kids", price=7900, compare=8900, sold=340,
         rating="4.7", rating_count=127, images=["baskets-enfant-1", "baskets-enfant-2"],
         ages=["3-5", "6-9"], audience="boy", sizes=["26", "28", "30", "32"],
         colors=["Bleu marine", "Blanc"], stock=3, desc="shoes"),
    dict(slug="baskets-adidas-kids-superstar", name="Baskets Adidas Kids Superstar",
         category="shoes-sneakers", brand="Adidas Kids", price=9500, compare=None, sold=260,
         rating="4.6", rating_count=95, images=["baskets-ado-1", "baskets-ado-2"],
         ages=["10-13", "14-18"], audience="unisex", sizes=["34", "35", "36", "37", "38"],
         colors=["Blanc", "Bleu marine"], stock=3, desc="shoes"),
    dict(slug="sandales-d-ete-enfant", name="Sandales d'été enfant",
         category="shoes-sandals", brand="Kiabi", price=2300, compare=2900, sold=190,
         rating="4.3", rating_count=58, images=["sandales-1", "sandales-2"], ages=["3-5", "6-9"],
         audience="unisex", sizes=["24", "26", "28", "30"], colors=["Bleu marine", "Rose"], stock=4,
         season="Summer", desc="shoes"),
    dict(slug="bottes-de-pluie-enfant", name="Bottes de pluie enfant", category="shoes-boots",
         brand="Decathlon", price=1900, compare=None, sold=170, rating="4.5", rating_count=49,
         images=["bottes-pluie-1", "bottes-pluie-2"], ages=["3-5", "6-9"],
         audience="unisex", sizes=["22", "24", "26", "28", "30"], colors=["Jaune", "Bleu"],
         stock=4, season="Winter", desc="shoes"),
    # --- Ecole ----------------------------------------------------------------------
    dict(slug="cartable-primaire-2-compartiments", name="Cartable primaire 2 compartiments",
         category="school-bags", brand="Tann's", price=5500, compare=6500, sold=520,
         rating="4.8", rating_count=203, images=["cartable-1", "cartable-2"],
         ages=["6-9"], audience="unisex", colors=["Bleu", "Rose"], stock=8, desc="school",
         attrs=[("Dimensions", "38 × 30 × 14 cm"), ("Poids", "950 g"),
                ("Bretelles", "Rembourrées et réglables")]),
    dict(slug="sac-a-dos-college-ergonomique", name="Sac à dos collège ergonomique",
         category="school-bags", brand="Decathlon", price=4200, compare=None, sold=410,
         rating="4.6", rating_count=144, images=["sac-college-1", "sac-college-2"],
         ages=["10-13", "14-18"], audience="unisex", colors=["Gris", "Noir"],
         stock=7, desc="school", attrs=[("Volume", "25 L"), ("Poche ordinateur", "15 pouces")]),
    dict(slug="trousse-garnie-30-pieces", name="Trousse garnie 30 pièces",
         category="school-pencil-cases", brand="Maped", price=1800, compare=None, sold=600,
         rating="4.5", rating_count=187, images=["trousse-1", "trousse-2"],
         ages=["6-9", "10-13"], audience="unisex", colors=["Bleu", "Violet"], stock=10,
         desc="school",
         attrs=[("Contenu", "Crayons, feutres, gomme, taille-crayon, règle, ciseaux")]),
    dict(slug="lot-10-cahiers-96-pages", name="Lot de 10 cahiers 96 pages",
         category="school-notebooks", brand="Clairefontaine", price=1200, compare=None,
         sold=1500, rating="4.7", rating_count=356, images=["cahiers-1"],
         ages=["6-9", "10-13", "14-18"], audience="unisex", stock=40, desc="school",
         attrs=[("Format", "17 × 22 cm"), ("Réglure", "Seyès"), ("Papier", "90 g")]),
    dict(slug="crayons-de-couleur-faber-castell-x24", name="24 crayons de couleur Faber-Castell",
         category="school-supplies", brand="Faber-Castell", price=950, compare=1200, sold=880,
         rating="4.8", rating_count=290, images=["crayons-couleur-1", "crayons-couleur-2"],
         ages=["3-5", "6-9"], audience="unisex", stock=30, desc="school"),
    dict(slug="calculatrice-scientifique-casio", name="Calculatrice scientifique Casio",
         category="school-supplies", brand="Casio", price=3900, compare=None, sold=330,
         rating="4.8", rating_count=112, images=["calculatrice-1", "calculatrice-2"],
         ages=["10-13", "14-18"], audience="unisex", stock=12, desc="school",
         attrs=[("Fonctions", "Plus de 250"), ("Alimentation", "Pile + solaire")]),
    # --- Jouets & jeux ----------------------------------------------------------------
    dict(slug="lego-classic-boite-de-briques", name="LEGO Classic boîte de briques créatives",
         category="toys-building", brand="LEGO", price=6900, compare=7900, sold=450,
         rating="4.9", rating_count=231, images=["lego-1", "lego-2", "lego-3"],
         ages=["6-9", "10-13"], audience="unisex", stock=9, desc="toys",
         attrs=[("Pièces", "484"), ("Âge", "4 ans et +")]),
    dict(slug="playmobil-figurines-city-life", name="Playmobil City Life figurines",
         category="toys-figures", brand="Playmobil", price=5200, compare=None, sold=210,
         rating="4.7", rating_count=84, images=["playmobil-1", "playmobil-2"],
         ages=["3-5", "6-9"], audience="unisex", stock=6, desc="toys"),
    dict(slug="poupee-et-accessoires", name="Poupée et ses accessoires",
         category="toys-figures", brand="Corolle", price=4500, compare=5200, sold=260,
         rating="4.6", rating_count=97, images=["poupee-1"], ages=["3-5", "6-9"],
         audience="girl", stock=6, desc="toys", attrs=[("Taille", "36 cm")]),
    dict(slug="ours-en-peluche-35-cm", name="Ours en peluche 35 cm", category="toys-plush",
         brand=None, price=2500, compare=None, sold=530, rating="4.9", rating_count=176,
         images=["peluche-1", "peluche-2"], ages=["0-2", "3-5"], audience="unisex",
         colors=["Marron", "Rouge"], stock=8, desc="toys",
         attrs=[("Taille", "35 cm"), ("Entretien", "Lavable en machine à 30 °C")]),
    dict(slug="hochet-d-eveil-bebe", name="Hochet d'éveil bébé", category="toys-baby",
         brand="Fisher-Price", price=1500, compare=None, sold=390, rating="4.6",
         rating_count=110, images=["hochet-1"], ages=["0-2"], audience="unisex",
         stock=14, desc="toys"),
    dict(slug="cubes-empilables-en-bois", name="Cubes empilables en bois", category="toys-baby",
         brand=None, price=2200, compare=2600, sold=240, rating="4.7", rating_count=69,
         images=["cubes-bois-1", "cubes-bois-2"], ages=["0-2", "3-5"], audience="unisex",
         stock=10, desc="toys", attrs=[("Contenu", "20 cubes en bois peint")]),
    dict(slug="puzzle-100-pieces", name="Puzzle 100 pièces", category="toys-games",
         brand="Ravensburger", price=1900, compare=None, sold=310, rating="4.7",
         rating_count=89, images=["puzzle-1", "puzzle-2"], ages=["6-9", "10-13"],
         audience="unisex", stock=12, desc="toys"),
    dict(slug="jeu-d-echecs-en-bois", name="Jeu d'échecs en bois", category="toys-games",
         brand=None, price=3500, compare=None, sold=180, rating="4.8", rating_count=52,
         images=["echecs-1", "echecs-2"], ages=["6-9", "10-13", "14-18"], audience="unisex",
         stock=5, desc="toys", attrs=[("Plateau", "30 × 30 cm, pliable")]),
    dict(slug="voiture-telecommandee-tout-terrain", name="Voiture télécommandée tout-terrain",
         category="toys-vehicles", brand=None, price=7500, compare=8900, sold=220,
         rating="4.4", rating_count=76, images=["voiture-rc-1", "voiture-rc-2"],
         ages=["6-9", "10-13"], audience="boy", colors=["Rouge", "Bleu"], stock=4,
         desc="toys", attrs=[("Vitesse", "20 km/h"), ("Batterie", "Rechargeable USB")]),
    # --- Sport ------------------------------------------------------------------------
    dict(slug="ballon-de-football-taille-4", name="Ballon de football taille 4",
         category="sports-football", brand="Decathlon", price=1600, compare=None, sold=760,
         rating="4.6", rating_count=240, images=["ballon-foot-1", "ballon-foot-2"],
         ages=["6-9", "10-13", "14-18"], audience="unisex", stock=20, desc="other"),
    dict(slug="velo-enfant-16-pouces", name="Vélo enfant 16 pouces", category="sports-bikes",
         brand="Decathlon", price=24000, compare=27000, sold=90, rating="4.8",
         rating_count=37, images=["velo-enfant-1", "velo-enfant-2"], ages=["3-5", "6-9"],
         audience="unisex", colors=["Rouge", "Bleu"], stock=2, desc="other",
         attrs=[("Roues", "16 pouces + stabilisateurs"), ("Taille enfant", "1,05 à 1,20 m")]),
    dict(slug="trottinette-pliable-enfant", name="Trottinette pliable enfant",
         category="sports-bikes", brand="Decathlon", price=8900, compare=None, sold=200,
         rating="4.6", rating_count=71, images=["trottinette-1", "trottinette-2"],
         ages=["6-9", "10-13"], audience="unisex", colors=["Bleu", "Rose"], stock=4,
         desc="other"),
    dict(slug="kimono-de-judo-enfant", name="Kimono de judo enfant",
         category="sports-martial", brand="Decathlon", price=3900, compare=None, sold=140,
         rating="4.5", rating_count=44, images=["judo-1"], ages=["6-9", "10-13"],
         audience="boy", sizes=["6 ans", "8 ans", "10 ans", "12 ans"], colors=["Blanc"],
         stock=5, desc="clothing", fit="Ample"),
    # --- Arts & loisirs creatifs --------------------------------------------------------
    dict(slug="coffret-aquarelle-24-couleurs", name="Coffret aquarelle 24 couleurs",
         category="arts-painting", brand="Faber-Castell", price=1500, compare=None, sold=260,
         rating="4.6", rating_count=77, images=["peinture-1", "peinture-2"],
         ages=["6-9", "10-13"], audience="unisex", stock=15, desc="toys"),
    dict(slug="pate-a-modeler-8-pots", name="Pâte à modeler 8 pots", category="arts-modeling",
         brand="Play-Doh", price=1800, compare=2200, sold=480, rating="4.7", rating_count=158,
         images=["pate-modeler-1", "pate-modeler-2"], ages=["3-5", "6-9"],
         audience="unisex", stock=18, desc="toys"),
    dict(slug="feutres-lavables-crayola-x24", name="Feutres lavables Crayola x24",
         category="arts-drawing", brand="Crayola", price=1400, compare=None, sold=540,
         rating="4.7", rating_count=171, images=["feutres-1", "feutres-2"],
         ages=["3-5", "6-9"], audience="unisex", stock=20, desc="school"),
    # --- Livres -----------------------------------------------------------------------
    dict(slug="imagier-mes-premiers-mots", name="Imagier « Mes premiers mots »",
         category="books-picture", brand="Usborne", price=1500, compare=None, sold=230,
         rating="4.8", rating_count=63, images=["livre-bebe-1"], ages=["0-2"],
         audience="unisex", stock=10, desc="other",
         attrs=[("Format", "Tout-carton, coins arrondis"), ("Pages", "24")]),
    dict(slug="album-jeunesse-contes-du-soir", name="Album jeunesse « Contes du soir »",
         category="books-picture", brand="Usborne", price=1800, compare=None, sold=190,
         rating="4.7", rating_count=51, images=["album-jeunesse-1", "album-jeunesse-2"],
         ages=["3-5", "6-9"], audience="unisex", stock=10, desc="other"),
    dict(slug="coffret-bandes-dessinees-3-tomes", name="Coffret bandes dessinées 3 tomes",
         category="books-comics", brand=None, price=4500, compare=5400, sold=120,
         rating="4.8", rating_count=39, images=["bd-1"], ages=["10-13", "14-18"],
         audience="unisex", stock=0, desc="other"),
    dict(slug="coffret-romans-ados-3-livres", name="Coffret romans ados (3 livres)",
         category="books-novels", brand=None, price=3900, compare=None, sold=95,
         rating="4.6", rating_count=28, images=["romans-1", "romans-2"], ages=["14-18"],
         audience="unisex", stock=6, desc="other"),
    # --- Musique ----------------------------------------------------------------------
    dict(slug="xylophone-en-bois-8-notes", name="Xylophone en bois 8 notes",
         category="music-toys", brand=None, price=2100, compare=None, sold=160,
         rating="4.6", rating_count=47, images=["xylophone-1"],
         ages=["0-2", "3-5"], audience="unisex", stock=8, desc="toys"),
    dict(slug="ukulele-soprano-enfant", name="Ukulélé soprano enfant",
         category="music-instruments", brand=None, price=5500, compare=6200, sold=85,
         rating="4.5", rating_count=26, images=["ukulele-1", "ukulele-2"],
         ages=["6-9", "10-13", "14-18"], audience="unisex", stock=5, desc="other"),
    # --- Puericulture -------------------------------------------------------------------
    dict(slug="poussette-compacte-pliable", name="Poussette compacte pliable",
         category="baby-strollers", brand="Chicco", price=38000, compare=42000, sold=60,
         rating="4.8", rating_count=31, images=["poussette-1", "poussette-2"],
         ages=["0-2"], audience="unisex", colors=["Rouge", "Gris"], stock=2, desc="baby",
         attrs=[("Poids", "6,9 kg"), ("Pliage", "Une main")]),
    dict(slug="siege-auto-groupe-1-2-3", name="Siège auto groupe 1/2/3",
         category="baby-car-seats", brand="Chicco", price=22000, compare=None, sold=45,
         rating="4.7", rating_count=22, images=["siege-auto-1", "siege-auto-2"],
         ages=["0-2", "3-5"], audience="unisex", colors=["Noir"], stock=3, desc="baby",
         attrs=[("Poids de l'enfant", "9 à 36 kg"), ("Norme", "ECE R44/04")]),
    dict(slug="lot-2-biberons-anti-colique", name="Lot de 2 biberons anti-colique 250 ml",
         category="baby-feeding", brand="Chicco", price=1900, compare=None, sold=410,
         rating="4.6", rating_count=133, images=["biberon-1", "biberon-2"], ages=["0-2"],
         audience="unisex", stock=20, desc="baby"),
    # --- High-tech ----------------------------------------------------------------------
    dict(slug="tablette-enfant-7-pouces", name="Tablette enfant 7 pouces avec coque",
         category="tech-tablets", brand=None, price=15900, compare=17900, sold=130,
         rating="4.4", rating_count=48, images=["tablette-1", "tablette-2"],
         ages=["3-5", "6-9"], audience="unisex", colors=["Bleu", "Rose"], stock=4,
         desc="other", attrs=[("Écran", "7 pouces"), ("Contrôle parental", "Intégré"),
                              ("Stockage", "32 Go")]),
    dict(slug="casque-audio-enfant-volume-limite", name="Casque audio enfant volume limité",
         category="tech-audio", brand=None, price=5900, compare=None, sold=210,
         rating="4.5", rating_count=66, images=["casque-1"],
         ages=["6-9", "10-13", "14-18"], audience="unisex", colors=["Noir"],
         stock=6, desc="other", attrs=[("Volume", "Limité à 85 dB"), ("Autonomie", "30 h")]),
    # --- Plein air ----------------------------------------------------------------------
    dict(slug="kit-de-plage-seau-et-pelle", name="Kit de plage seau et pelle",
         category="outdoor-beach", brand=None, price=900, compare=None, sold=350,
         rating="4.5", rating_count=82, images=["plage-1", "plage-2"], ages=["0-2", "3-5"],
         audience="unisex", stock=20, season="Summer", desc="toys"),
    dict(slug="tente-de-camping-2-places", name="Tente de camping 2 places",
         category="outdoor-camping", brand="Decathlon", price=9900, compare=11500, sold=70,
         rating="4.6", rating_count=29, images=["tente-1", "tente-2"],
         ages=["10-13", "14-18"], audience="unisex", stock=4, season="Summer",
         desc="other"),
    dict(slug="cerf-volant-enfant", name="Cerf-volant enfant", category="outdoor-play",
         brand="Decathlon", price=1500, compare=None, sold=150, rating="4.4", rating_count=40,
         images=["cerf-volant-1", "cerf-volant-2"], ages=["6-9", "10-13"],
         audience="unisex", stock=10, season="Summer", desc="toys"),
]

# Produits non publies : brouillon et lancement planifie (onglet « Drafts » de l'admin).
DRAFT_PRODUCTS = [
    dict(slug="lego-technic-voiture-de-course", name="LEGO Technic voiture de course",
         category="toys-building", brand="LEGO", price=12900, images=[], scheduled_days=None,
         ages=["10-13", "14-18"], audience="unisex"),
    dict(slug="cartable-lumineux-led", name="Cartable lumineux LED", category="school-bags",
         brand="Tann's", price=6900, images=["cartable-2"], scheduled_days=7,
         ages=["6-9"], audience="unisex"),
]

# Promotion « Soldes de la rentrée » (banniere de l'accueil) : 30 % sur ces produits.
PROMOTION_NAME = "Soldes de la rentrée"
PROMOTION_DESCRIPTION = "-30 % sur une sélection pour la rentrée"
SALE_PRODUCTS = ["t-shirt-imprime-manches-courtes", "sweat-a-capuche-ado",
                 "trousse-garnie-30-pieces", "ours-en-peluche-35-cm"]

# (titre, sous-titre, image, lien, onglet, recadrage 2:1)
BANNERS = [
    ("Rentrée scolaire", "-30 % sur une sélection de fournitures", "cartable-2",
     "category:school", "", True),
    ("Le monde des jouets", "LEGO, Playmobil, peluches et jeux de société", "lego-1",
     "category:toys", "toys", True),
    ("Bébé arrive !", "Poussettes, biberons et premiers pas", "chaussons-bebe-1",
     "category:baby-care", "baby-care", True),
]
PROMO_STRIP = "Rentrée scolaire : jusqu'à -30 % sur les cartables et fournitures"

# --- Clients -------------------------------------------------------------------------
# (cle, prenom, nom, telephone, wilaya, commune, code postal, rue)
CUSTOMERS = [
    ("yacine", "Yacine", "Beloufa", "+213555123456", 16, 557, "16020",
     "Rue des frères Bouchkara, Bât. B, Apt 12"),
    ("wanis", "Wanis", "Hadj Mohammed", "+213540503020", 16, 589, "16035",
     "12 Rue Ahmed Kara, Hydra"),
    ("amira", "Amira", "Kaci", "+213661234567", 25, 891, "25000", "Cité Daksi, Bât. 4, N° 7"),
    ("nassim", "Nassim", "Haddad", "+213770112233", 31, 1131, "31000",
     "Bd de l'ALN, Résidence El Bahia, Apt 5"),
    ("lina", "Lina", "Bensalem", "+213556778899", 19, 729, "19000",
     "Cité 1014 logements, Bloc C"),
    ("karim", "Karim", "Touati", "+213550332211", 9, 288, "09000", "Rue Kritli Mokhtar, N° 22"),
    ("sara", "Sara", "Meziane", "+213662445566", 16, 556, "16000", "5 Rue Didouche Mourad"),
    ("mohamed", "Mohamed", "Benali", "+213771998877", 23, 842, "23000", "Cité Seybouse, Bât. 12"),
]

# --- Commandes -----------------------------------------------------------------------
# Statuts : received (a confirmer) / confirmed / preparing / shipped / out_for_delivery /
# delivered / cancelled. Paiement : cod | bank_transfer.
# receipt : None | pending | approved | rejected. calls : resultats d'appels enregistres.
# (client, jours, statut, paiement, lignes [(slug, options, qte)], options)
ORDERS = [
    # --- A confirmer (file d'appels, maquette Confirmations) ---
    ("wanis", 0.1, "received", "cod",
     [("cartable-primaire-2-compartiments", {"color": "Bleu"}, 1),
      ("trousse-garnie-30-pieces", {"color": "Bleu"}, 1)], {}),
    ("yacine", 0.3, "received", "bank_transfer",
     [("t-shirt-imprime-manches-courtes", {"size": "8 ans", "color": "Blanc"}, 2),
      ("lot-10-cahiers-96-pages", {}, 1)], {"coupon": "BACK2SCHOOL"}),
    ("sara", 0.6, "received", "cod",
     [("robe-fleurie-a-volants", {"size": "4 ans", "color": "Rose"}, 1)],
     {"calls": ["unreachable"]}),
    ("mohamed", 0.9, "received", "cod",
     [("velo-enfant-16-pouces", {"color": "Rouge"}, 1)], {"calls": ["callback_requested"]}),
    ("karim", 1.3, "received", "cod",
     [("baskets-running-nike-kids", {"size": "32", "color": "Bleu marine"}, 1),
      ("ballon-de-football-taille-4", {}, 2)], {}),
    ("lina", 1.6, "received", "bank_transfer",
     [("poussette-compacte-pliable", {"color": "Gris"}, 1)], {"receipt": "pending"}),
    ("nassim", 2.1, "received", "cod",
     [("baskets-adidas-kids-superstar", {"size": "37", "color": "Blanc"}, 1)],
     {"calls": ["unreachable", "unreachable"], "mode": "stopdesk"}),
    ("amira", 2.4, "received", "cod",
     [("barboteuse-bebe-coton-bio", {"size": "6 mois", "color": "Bleu ciel"}, 1),
      ("hochet-d-eveil-bebe", {}, 1)], {}),
    # --- Confirmees / en preparation ---
    ("yacine", 3, "confirmed", "cod",
     [("lego-classic-boite-de-briques", {}, 1)], {}),
    ("wanis", 3.5, "confirmed", "bank_transfer",
     [("tablette-enfant-7-pouces", {"color": "Bleu"}, 1)], {"receipt": "pending"}),
    ("sara", 4, "confirmed", "bank_transfer",
     [("pate-a-modeler-8-pots", {}, 2), ("feutres-lavables-crayola-x24", {}, 1)],
     {"receipt": "pending"}),
    ("karim", 4.5, "preparing", "cod",
     [("sweat-a-capuche-ado", {"size": "14 ans", "color": "Gris"}, 1)], {}),
    ("mohamed", 5, "preparing", "bank_transfer",
     [("jeu-d-echecs-en-bois", {}, 1)], {"receipt": "approved"}),
    # --- Expediees / en livraison ---
    ("yacine", 6, "shipped", "cod",
     [("baskets-running-nike-kids", {"size": "30", "color": "Blanc"}, 1)],
     {"tracking": "YAL-2024-88412"}),
    ("lina", 7, "shipped", "cod",
     [("pyjama-2-pieces-etoiles", {"size": "6 ans", "color": "Rose"}, 1),
      ("jean-slim-stretch-fille", {"size": "10 ans", "color": "Bleu"}, 1)],
     {"tracking": "YAL-2024-88431", "mode": "stopdesk"}),
    ("nassim", 8, "out_for_delivery", "cod",
     [("lot-10-cahiers-96-pages", {}, 3)],
     {"tracking": "YAL-2024-88467"}),
    # --- Livrees ---
    ("amira", 12, "delivered", "cod",
     [("t-shirt-imprime-manches-courtes", {"size": "8 ans", "color": "Bleu marine"}, 1)],
     {"tracking": "YAL-2024-88102"}),
    ("wanis", 14, "delivered", "cod",
     [("t-shirt-imprime-manches-courtes", {"size": "6 ans", "color": "Blanc"}, 2)],
     {"tracking": "YAL-2024-88090"}),
    ("yacine", 18, "delivered", "bank_transfer",
     [("robe-fleurie-a-volants", {"size": "6 ans", "color": "Rouge"}, 1),
      ("casque-audio-enfant-volume-limite", {"color": "Noir"}, 1)],
     {"tracking": "YAL-2024-87950", "receipt": "approved", "coupon": "BIENVENUE500"}),
    ("karim", 21, "delivered", "cod",
     [("puzzle-100-pieces", {}, 1), ("coffret-aquarelle-24-couleurs", {}, 1)],
     {"tracking": "YAL-2024-87811"}),
    ("mohamed", 25, "delivered", "cod",
     [("ours-en-peluche-35-cm", {"color": "Marron"}, 2)], {"tracking": "YAL-2024-87702"}),
    ("lina", 28, "delivered", "cod",
     [("crayons-de-couleur-faber-castell-x24", {}, 2)], {"tracking": "YAL-2024-87655"}),
    ("sara", 33, "delivered", "cod",
     [("sac-a-dos-college-ergonomique", {"color": "Noir"}, 1)],
     {"tracking": "YAL-2024-87501"}),
    ("nassim", 40, "delivered", "cod",
     [("calculatrice-scientifique-casio", {}, 1)], {"tracking": "YAL-2024-87320"}),
    # --- Annulees ---
    ("sara", 9, "cancelled", "cod",
     [("velo-enfant-16-pouces", {"color": "Bleu"}, 1)],
     {"cancel": ("customer", "changed_mind", "")}),
    ("mohamed", 11, "cancelled", "bank_transfer",
     [("voiture-telecommandee-tout-terrain", {"color": "Rouge"}, 1)],
     {"calls": ["unreachable", "wrong_number", "unreachable"],
      "cancel": ("admin", "unreachable", "3 tentative(s) d'appel sans succès."),
      "receipt": "rejected"}),
]

# --- Avis (maquette 22 : « Avis clients ») ------------------------------------------
# (produit, client, note, titre, commentaire, jours, statut)
REVIEWS = [
    ("t-shirt-imprime-manches-courtes", "amira", 5, "Parfait",
     "Conforme à la description, mon fils de 6 ans l'adore. Livraison rapide à "
     "Constantine, emballage soigné.", 10, "approved"),
    ("t-shirt-imprime-manches-courtes", "wanis", 5, "Il ne veut plus l'enlever",
     "Coton doux et imprimé qui tient au lavage.", 12, "approved"),
    ("t-shirt-imprime-manches-courtes", "nassim", 5, "", "Deuxième commande pour la "
     "rentrée, toujours aussi satisfait.", 30, "approved"),
    ("t-shirt-imprime-manches-courtes", "karim", 3, "Correct",
     "Taille un peu petit : prendre une taille au-dessus de l'âge.", 35, "pending"),
    ("robe-fleurie-a-volants", "yacine", 5, "Superbe",
     "Ma fille l'a portée pour l'Aïd, tissu léger et joli.", 16, "approved"),
    ("casque-audio-enfant-volume-limite", "yacine", 4, "",
     "Pratique pour les trajets, le volume limité rassure.", 15, "approved"),
    ("ours-en-peluche-35-cm", "mohamed", 5, "Adorable",
     "Très doux, mon bébé ne le lâche plus !", 23, "approved"),
    ("puzzle-100-pieces", "karim", 4, "", "Pièces épaisses, idéal à partir de 6 ans.", 19,
     "approved"),
    ("coffret-aquarelle-24-couleurs", "karim", 5, "", "Couleurs vives, ma fille adore "
     "peindre avec.", 19, "approved"),
    ("crayons-de-couleur-faber-castell-x24", "lina", 4, "", "Mines solides, ne cassent pas "
     "à la taille.", 26, "approved"),
    ("sac-a-dos-college-ergonomique", "sara", 5, "", "Solide et confortable, mon fils "
     "porte tous ses livres sans mal au dos.", 31, "approved"),
    ("calculatrice-scientifique-casio", "nassim", 5, "", "Le modèle demandé par le "
     "professeur, livrée en 3 jours à Oran.", 38, "approved"),
]

# Favoris de Yacine (maquette 26) et son panier (maquette 27).
FAVORITES = ["lego-classic-boite-de-briques", "cartable-primaire-2-compartiments",
             "robe-fleurie-a-volants", "baskets-running-nike-kids",
             "velo-enfant-16-pouces", "ours-en-peluche-35-cm"]
CART = [("cartable-primaire-2-compartiments", {"color": "Rose"}, 1),
        ("t-shirt-imprime-manches-courtes", {"size": "6 ans", "color": "Bleu marine"}, 1)]

# Codes promo (Module 12) : (code, nom, type, valeur, minimum, public, description)
COUPONS = [
    ("BACK2SCHOOL", "Rentrée scolaire", "fixed", "1000", "5000", True,
     "1000 DZD offerts dès 5000 DZD d'achat pour la rentrée."),
    ("BIENVENUE500", "Bienvenue", "fixed", "500", "3000", True,
     "500 DZD offerts sur votre première commande."),
    ("LIVRAISON", "Livraison offerte", "free_shipping", "0", None, False,
     "Frais de livraison offerts."),
]

SUPPORT_TICKETS = [
    ("Karim Touati", "karim", "delivery",
     "Bonjour, la commande des baskets de mon fils n'est toujours pas arrivée à Blida, "
     "pouvez-vous vérifier ?"),
    ("Sara Meziane", "sara", "payment",
     "J'ai envoyé mon reçu CCP hier pour les fournitures scolaires, combien de temps pour "
     "la validation ?"),
]

# Produits en rupture cites par la notification admin « stock ».
OUT_OF_STOCK_LABEL = "Doudoune à capuche enfant, Coffret bandes dessinées 3 tomes"

# --- Anciennes donnees de demo (catalogue adulte avant Wladi) --------------------------
# Supprimees par `seed_demo --purge` meme si elles ne figurent plus ci-dessus.
LEGACY_PRODUCT_SLUGS = [
    "washed-baggy-jeans", "denim-baggy-jeans", "resort-shirt", "stripped-shirt",
    "the-ordinary-salicylic-acid", "the-ordinary-vitamin-c", "linen-polo",
    "wide-straight-baggy-jeans", "astro-loose-baggy-jeans", "denim-jacket",
    "zip-up-fleece-jacket", "green-bomber-jacket", "oversized-hoodie", "knit-sweater",
    "star-print-t-shirt", "football-jersey-23", "basic-white-t-shirt", "knit-cardigan",
    "yellow-knit-cardigan", "swim-shorts", "gym-tank-top", "black-slim-suit",
    "wide-leg-trousers", "cream-chino-shorts", "ribbed-tank-top", "linen-pants",
    "linen-shirt", "short-sleeve-poplin-shirt", "grey-sweatpants", "oversized-linen-shirt",
    "fujifilm-x100vi", "freshwater-pearl-bracelet", "sport-sunglasses",
    "lipstick-eyeshadow-set", "blue-ceramic-vase", "ceramic-chess-set", "indoor-plants-set",
    "pochacco-plush", "onitsuka-tiger-mexico-66", "yellow-shoulder-bag",
    "green-velvet-armchair", "wireless-headphones-pro", "denim-baggy-jeans-black",
]
LEGACY_CATEGORY_SLUGS = [
    "women", "women-tops", "women-jeans", "women-shirts", "men", "men-jeans", "men-t-shirts",
    "men-shirts", "men-pants", "men-trousers", "men-shorts", "men-cardigans", "men-jackets",
    "men-swim", "men-gym", "men-suits", "men-sweatpants", "men-hoodies", "men-sweaters",
    "men-polos", "men-tank-tops", "electronics", "cameras", "headphones",
    "jewelry-accessories", "jewelry", "bags", "sunglasses", "beauty", "skincare", "makeup",
    "home", "decor", "furniture", "games", "plants", "toys", "shoes", "sneakers",
]
LEGACY_BRANDS = [
    "Uniqlo", "Zara", "Bershka", "Levi's", "Nike", "The Ordinary", "Fujifilm", "Sanrio",
    "Onitsuka Tiger", "Pandora", "Maybelline",
]
LEGACY_COLORS = [
    "Navy blue", "Light blue", "Black", "White", "Red", "Green", "Olive", "Beige", "Cream",
    "Grey", "Brown", "Yellow", "Burgundy", "Blue",
]
LEGACY_BANNER_TITLES = ["Summer sale", "New in denim", "Skincare essentials"]
LEGACY_PROMO_STRIPS = ["Back to school discount, up to 50% off"]
LEGACY_PROMOTION_NAMES = ["Summer sale"]

ZERO = Decimal("0.00")
